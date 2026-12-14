import 'package:flutter/material.dart';

import '../../data/coach_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

class SentWorkoutsScreen extends StatelessWidget {
  const SentWorkoutsScreen({super.key});

  static const _labels = {'pending': 'Waiting', 'accepted': 'Accepted', 'rejected': 'Rejected'};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sent workouts')),
      body: AsyncList<Assignment>(
        load: CoachRepository().sentAssignments,
        emptyText: 'Nothing sent yet. Send a template from Workout templates.',
        itemBuilder: (context, a, _) => Card(
          child: ListTile(
            title: Text(a.name),
            subtitle: Text('${a.otherPartyName ?? 'Member'} · sent ${dateFmt.format(a.sentAt.toLocal())}'),
            trailing: StatusPill(
              _labels[a.status] ?? a.status,
              tone: switch (a.status) { 'accepted' => PillTone.success, 'pending' => PillTone.accent, _ => PillTone.neutral },
            ),
          ),
        ),
      ),
    );
  }
}
