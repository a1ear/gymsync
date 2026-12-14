import 'package:supabase_flutter/supabase_flutter.dart';

import 'common_repository.dart';

class SignUpDetails {
  SignUpDetails({
    required this.fullName,
    required this.username,
    required this.email,
    required this.password,
    this.birthday,
    this.sex,
    this.goal,
    this.heightCm,
    this.weightKg,
  });

  final String fullName;
  final String username;
  final String email;
  final String password;
  final String? birthday; // yyyy-MM-dd
  final String? sex;
  final String? goal;
  final double? heightCm;
  final double? weightKg;
}

class AuthRepository {
  /// Everyone signs up as a member (the database trigger forces the role).
  /// Optional details ride along in user metadata and are applied on the
  /// first sign-in, so they survive an email-confirmation step.
  /// Returns true when the account is ready to use right away.
  Future<bool> signUp(SignUpDetails d) async {
    final res = await db.auth.signUp(
      email: d.email.trim(),
      password: d.password,
      data: {
        'username': d.username.trim().toLowerCase(),
        'full_name': d.fullName.trim(),
        'pending_details': {
          'birthday': d.birthday,
          'sex': d.sex,
          'goal': d.goal,
          'height_cm': d.heightCm,
          'weight_kg': d.weightKg,
        },
      },
    );
    return res.session != null;
  }

  Future<void> signIn(String email, String password) async {
    await db.auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> signOut() => db.auth.signOut();

  /// Copies the sign-up extras into the member's rows once. Called on every
  /// app start with a session (AuthGate), so a restored session applies them too.
  ///
  /// The metadata is cleared first, so a failure can't make this repeat (and
  /// log the sign-up weight twice). The extras are optional: a part that
  /// fails, e.g. RLS after a promotion to coach, is skipped, not retried.
  Future<void> applyPendingDetails() async {
    final user = db.auth.currentUser;
    final pending = user?.userMetadata?['pending_details'] as Map<String, dynamic>?;
    if (user == null || pending == null) return;
    await db.auth.updateUser(UserAttributes(data: {'pending_details': null}));

    Future<void> attempt(Future<void> Function() step) async {
      try {
        await step();
      } catch (_) {}
    }

    final profile = <String, dynamic>{
      if (pending['birthday'] != null) 'birthday': pending['birthday'],
      if (pending['sex'] != null) 'sex': pending['sex'],
    };
    if (profile.isNotEmpty) {
      await attempt(() => db.from('profiles').update(profile).eq('id', user.id));
    }
    final heightCm = (pending['height_cm'] as num?)?.toDouble();
    final details = <String, dynamic>{
      if (pending['goal'] != null && (pending['goal'] as String).isNotEmpty) 'goal': pending['goal'],
      if (heightCm != null) 'height_m': (heightCm / 100).toStringAsFixed(2),
    };
    if (details.isNotEmpty) {
      await attempt(() => db.from('member_details').update(details).eq('member_id', user.id));
    }
    final weight = pending['weight_kg'];
    if (weight != null) {
      // 23505 = already logged today; skipped like any other failure.
      await attempt(() => db.from('body_measurements').insert({'member_id': user.id, 'weight_kg': weight}));
    }
  }
}
