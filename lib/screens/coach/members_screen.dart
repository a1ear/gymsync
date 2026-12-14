import 'package:flutter/material.dart';

import '../../data/coach_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import '../member/stats_screen.dart';

/// Members the gym owner assigned to this coach.
class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My members')),
      body: AsyncList<CoachedMember>(
        load: CoachRepository().members,
        emptyText: 'No members assigned yet. The gym owner assigns members to coaches.',
        itemBuilder: (context, m, _) => Card(
          child: ListTile(
            leading: Avatar(path: m.avatarPath, name: m.fullName),
            title: Text(m.fullName),
            subtitle: Text([
              '@${m.username}',
              if (m.heightM != null) '${(m.heightM! * 100).round()} cm',
              if (m.goal != null) 'Goal: ${m.goal}',
            ].join(' · ')),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MemberProgressScreen(member: m)),
            ),
          ),
        ),
      ),
    );
  }
}

/// One member's charts and workout log, with feedback on each workout.
class MemberProgressScreen extends StatelessWidget {
  const MemberProgressScreen({super.key, required this.member});

  final CoachedMember member;

  Future<void> _giveFeedback(BuildContext context, {WorkoutLog? log}) async {
    final message = await promptText(
      context,
      title: log == null ? 'Feedback for ${member.fullName}' : 'Feedback on ${log.title}',
      action: 'Send',
      hint: 'What went well, what to change…',
      maxLength: 2000,
      maxLines: 5,
    );
    if (message == null || message.trim().isEmpty || !context.mounted) return;
    await runAction(
      context,
      () => CoachRepository().sendFeedback(memberId: member.id, workoutLogId: log?.id, message: message),
      success: 'Feedback sent.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return StatsScreen(
      memberId: member.id,
      title: member.fullName,
      footer: (context, logs) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Workouts logged',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ),
              TextButton.icon(
                onPressed: () => _giveFeedback(context),
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('General feedback'),
              ),
            ],
          ),
          if (logs.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('No workouts logged yet.')),
          for (final log in logs)
            Card(
              child: ListTile(
                title: Text(log.title),
                subtitle: Text([dateFmt.format(log.performedOn), if (log.notes != null) log.notes!].join('\n')),
                isThreeLine: log.notes != null,
                trailing: IconButton(
                  tooltip: 'Give feedback',
                  icon: const Icon(Icons.rate_review_outlined),
                  onPressed: () => _giveFeedback(context, log: log),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
