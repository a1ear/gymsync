import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

SupabaseClient get db => Supabase.instance.client;

String get myId {
  final user = db.auth.currentUser;
  if (user == null) throw const AuthException('Your session ended. Please sign in again.');
  return user.id;
}

/// Turns a Supabase/network error into a sentence a gym member can act on.
/// Database messages from our own RPCs are already written for people.
String friendlyError(Object e) {
  if (e is AuthException) {
    // The profile trigger failed: almost always a taken username.
    if (e.message.contains('Database error saving new user')) {
      return 'That username is taken. Try another one.';
    }
    return e.message;
  }
  if (e is PostgrestException) {
    if (e.code == '42501') return "You don't have permission to do that.";
    if (e.code == '23505') return 'That already exists.';
    if (e.code == '23514') return 'One of the values is out of range.';
    return e.message;
  }
  if (e is StorageException) return 'Upload failed: ${e.message}';
  return 'Something went wrong. Check your connection and try again.';
}

class CommonRepository {
  /// Null when the row is hidden, which RLS does for deactivated accounts.
  Future<Profile?> myProfile() async {
    final row = await db.from('profiles').select().eq('id', myId).maybeSingle();
    return row == null ? null : Profile.fromJson(row);
  }

  Future<List<AppNotification>> notifications() async {
    final rows = await db
        .from('notifications')
        .select()
        .eq('user_id', myId)
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map(AppNotification.fromJson).toList();
  }

  Future<int> unreadCount() async {
    final res = await db
        .from('notifications')
        .select('id')
        .eq('user_id', myId)
        .isFilter('read_at', null)
        .count(CountOption.exact);
    return res.count;
  }

  /// Only the ids shown, so one that arrives meanwhile stays unread.
  Future<void> markRead(List<String> ids) => db
      .from('notifications')
      .update({'read_at': DateTime.now().toUtc().toIso8601String()})
      .inFilter('id', ids)
      .isFilter('read_at', null);

  /// Uploads to avatars/<my id>/avatar-<time>.<ext>. Storage policies only
  /// allow writes inside the caller's own folder.
  Future<void> uploadAvatar(Uint8List bytes, String extension) async {
    final ext = extension.toLowerCase() == 'jpg' ? 'jpeg' : extension.toLowerCase();
    if (!const ['jpeg', 'png', 'webp'].contains(ext)) {
      throw const StorageException('Use a JPEG, PNG or WebP image.');
    }
    if (bytes.length > 2 * 1024 * 1024) {
      throw const StorageException('Pick an image under 2 MB.');
    }
    final path = '$myId/avatar-${DateTime.now().millisecondsSinceEpoch}.$ext';
    await db.storage.from('avatars').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: 'image/$ext'),
        );
    final old = await db.from('profiles').select('avatar_path').eq('id', myId).maybeSingle();
    await db.from('profiles').update({'avatar_path': path}).eq('id', myId);
    final oldPath = old?['avatar_path'] as String?;
    if (oldPath != null && oldPath != path) {
      try {
        await db.storage.from('avatars').remove([oldPath]);
      } catch (_) {
        // Best effort: a leftover file costs storage, not correctness.
      }
    }
  }

  /// The bucket is private, so images are shown through short-lived links.
  Future<String?> avatarUrl(String? path) async {
    if (path == null) return null;
    try {
      return await db.storage.from('avatars').createSignedUrl(path, 3600);
    } catch (_) {
      return null;
    }
  }
}
