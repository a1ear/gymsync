import 'package:flutter/material.dart';

import '../../data/member_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coach feedback')),
      body: AsyncList<FeedbackItem>(
        load: MemberRepository().feedback,
        emptyText: 'No feedback yet. It appears here when your coach reviews a workout.',
        itemBuilder: (context, f, _) => Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [f.coachName ?? 'Your coach', if (f.workoutName != null) 'on ${f.workoutName}'].join(' '),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(dateFmt.format(f.createdAt.toLocal()), style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Text(f.message),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
