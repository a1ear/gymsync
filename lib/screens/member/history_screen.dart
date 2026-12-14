import 'package:flutter/material.dart';

import '../../data/member_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout history')),
      body: AsyncList<WorkoutLog>(
        load: MemberRepository().logs,
        emptyText: 'No workouts logged yet.',
        itemBuilder: (context, log, _) => Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(log.title),
            subtitle: log.notes == null ? null : Text(log.notes!),
            trailing: Text(dateFmt.format(log.performedOn)),
          ),
        ),
      ),
    );
  }
}
