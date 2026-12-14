import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

import '../data/coach_repository.dart';
import '../data/common_repository.dart';
import '../data/member_repository.dart';
import '../data/models.dart';
import '../widgets/common.dart';

/// Profile for members and coaches: avatar upload plus the fields each role
/// may edit (goal for members, specialty for coaches).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileData {
  _ProfileData(this.profile, {this.details, this.latestWeight, this.specialty});

  final Profile profile;
  final MemberDetails? details;
  final double? latestWeight;
  final String? specialty;
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<_ProfileData> _future = _load();
  bool _uploading = false;

  Future<_ProfileData> _load() async {
    final profile = await CommonRepository().myProfile();
    if (profile == null) throw const AuthException('This account is no longer active.');
    if (profile.role == AppRole.coach) {
      return _ProfileData(profile, specialty: await CoachRepository().specialty());
    }
    final repo = MemberRepository();
    final results = await Future.wait([repo.details(), repo.measurements()]);
    final weights = results[1] as List<Measurement>;
    return _ProfileData(
      profile,
      details: results[0] as MemberDetails,
      latestWeight: weights.isEmpty ? null : weights.last.weightKg,
    );
  }

  void _reload() => setState(() { _future = _load(); });

  Future<void> _pickAvatar() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (file == null || !mounted) return;
    setState(() => _uploading = true);
    final bytes = await file.readAsBytes();
    final ext = (file.mimeType?.split('/').last) ?? file.name.split('.').last;
    if (!mounted) return;
    final ok = await runAction(context, () => CommonRepository().uploadAvatar(bytes, ext), success: 'Photo updated.');
    if (!mounted) return;
    setState(() => _uploading = false);
    if (ok) _reload();
  }

  Future<void> _editText({
    required String title,
    required String? initial,
    required int maxLength,
    required Future<void> Function(String) save,
  }) async {
    final value = await promptText(context,
        title: title, action: 'Save', initial: initial, maxLength: maxLength, maxLines: null);
    if (value == null || !mounted) return;
    if (await runAction(context, () => save(value), success: 'Saved.')) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<_ProfileData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) return ErrorRetry(message: friendlyError(snap.error!), onRetry: _reload);
          final d = snap.data!;
          final p = d.profile;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(child: Avatar(path: p.avatarPath, name: p.fullName, radius: 56)),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: _uploading ? null : _pickAvatar,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(_uploading ? 'Uploading…' : 'Change photo'),
                ),
              ),
              const SizedBox(height: 8),
              Center(child: Text(p.fullName, style: Theme.of(context).textTheme.titleLarge)),
              Center(child: Text('@${p.username}')),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    _row(Icons.cake_outlined, 'Birthday', p.birthday == null ? '—' : dateFmt.format(p.birthday!)),
                    _row(Icons.wc, 'Sex', p.sex ?? '—'),
                    if (p.role == AppRole.member) ...[
                      _row(Icons.sports, 'Coach', d.details?.coachName ?? 'Not assigned yet'),
                      _row(Icons.height, 'Height',
                          d.details?.heightM == null ? '—' : '${(d.details!.heightM! * 100).round()} cm'),
                      _row(Icons.monitor_weight_outlined, 'Latest weight',
                          d.latestWeight == null ? '—' : '${d.latestWeight} kg'),
                      ListTile(
                        leading: const Icon(Icons.flag_outlined),
                        title: const Text('Goal'),
                        subtitle: Text(d.details?.goal ?? 'Add a goal'),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () => _editText(
                          title: 'Your goal',
                          initial: d.details?.goal,
                          maxLength: 500,
                          save: MemberRepository().updateGoal,
                        ),
                      ),
                    ] else
                      ListTile(
                        leading: const Icon(Icons.workspace_premium_outlined),
                        title: const Text('Specialty'),
                        subtitle: Text(d.specialty ?? 'Add your specialty'),
                        trailing: const Icon(Icons.edit_outlined),
                        onTap: () => _editText(
                          title: 'Your specialty',
                          initial: d.specialty,
                          maxLength: 200,
                          save: CoachRepository().updateSpecialty,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) =>
      ListTile(leading: Icon(icon), title: Text(label), trailing: Text(value));
}
