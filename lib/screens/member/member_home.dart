import 'package:flutter/material.dart';

import '../../data/auth_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../notifications_screen.dart';
import '../profile_screen.dart';
import 'feedback_screen.dart';
import 'history_screen.dart';
import 'report_screen.dart';
import 'stats_screen.dart';
import 'weight_screen.dart';
import 'workouts_screen.dart';

class MemberHome extends StatelessWidget {
  const MemberHome({super.key, required this.profile});

  final Profile profile;

  void _open(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final firstName = profile.fullName.split(' ').first;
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
          PageHeader(eyebrow: 'Member', title: 'Hi, $firstName', subtitle: 'The only bad workout is the one that didn’t happen.'),
          Row(
            children: [
              Expanded(
                child: QuickAction(
                  icon: Icons.fitness_center,
                  label: 'My workouts',
                  filled: true,
                  onTap: () => _open(context, const WorkoutsScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QuickAction(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Log weight',
                  onTap: () => _open(context, const WeightScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          GroupedSection(
            title: 'Progress',
            children: [
              MenuTile(icon: Icons.show_chart, title: 'My progress', subtitle: 'Weight and workouts per week',
                  onTap: () => _open(context, const StatsScreen())),
              MenuTile(icon: Icons.history, title: 'Workout history', onTap: () => _open(context, const HistoryScreen())),
              MenuTile(icon: Icons.chat_bubble_outline, title: 'Coach feedback', onTap: () => _open(context, const FeedbackScreen())),
            ],
          ),
          GroupedSection(
            title: 'Gym',
            children: [
              MenuTile(icon: Icons.report_outlined, title: 'Report a problem', subtitle: 'Sent to the gym owner',
                  onTap: () => _open(context, ReportScreen(gymId: profile.gymId))),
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
