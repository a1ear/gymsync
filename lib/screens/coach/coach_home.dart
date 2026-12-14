import 'package:flutter/material.dart';

import '../../data/auth_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../notifications_screen.dart';
import '../profile_screen.dart';
import 'members_screen.dart';
import 'sent_workouts_screen.dart';
import 'templates_screen.dart';

class CoachHome extends StatelessWidget {
  const CoachHome({super.key, required this.profile});

  final Profile profile;

  void _open(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GymSync'),
        actions: [
          const NotificationBell(),
          IconButton(
            tooltip: 'Profile',
            icon: Avatar(path: profile.avatarPath, name: profile.fullName, radius: 16),
            onPressed: () => _open(context, const ProfileScreen()),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PageHeader(eyebrow: 'Coach', title: 'Hi, ${profile.fullName.split(' ').first}'),
          Row(
            children: [
              Expanded(
                child: QuickAction(
                  icon: Icons.groups_outlined,
                  label: 'My members',
                  filled: true,
                  onTap: () => _open(context, const MembersScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QuickAction(
                  icon: Icons.list_alt,
                  label: 'Templates',
                  onTap: () => _open(context, const TemplatesScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          GroupedSection(
            title: 'Workouts',
            children: [
              MenuTile(icon: Icons.send_outlined, title: 'Sent workouts', subtitle: 'See which members accepted',
                  onTap: () => _open(context, const SentWorkoutsScreen())),
            ],
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: AuthRepository().signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
