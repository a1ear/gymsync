import 'package:flutter/material.dart';

import '../../data/member_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

/// Workouts the coach sent: pending ones can be accepted or rejected,
/// accepted ones can be logged each time they are done.
class WorkoutsScreen extends StatelessWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MemberRepository();
    return Scaffold(
      appBar: AppBar(title: const Text('My workouts')),
      body: AsyncList<Assignment>(
        load: repo.assignments,
        emptyText: 'No workouts yet. Your coach will send you one.',
        itemBuilder: (context, a, reload) => _AssignmentCard(assignment: a, repo: repo, reload: reload),
      ),
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({required this.assignment, required this.repo, required this.reload});

  final Assignment assignment;
  final MemberRepository repo;
  final VoidCallback reload;

  Future<void> _answer(BuildContext context, bool accept) async {
    final ok = await runAction(
      context,
      () => repo.answer(assignment.id, accept: accept),
      success: accept ? 'Workout accepted.' : 'Workout rejected.',
    );
    if (ok) reload();
  }

  Future<void> _log(BuildContext context) async {
    final text = await promptText(
      context,
      title: 'Log "${assignment.name}"',
      action: 'Log workout',
      message: 'Records that you did this workout today. Your coach is notified.',
      label: 'Notes (optional)',
    );
    if (text == null || !context.mounted) return;
    await runAction(context, () => repo.logWorkout(assignmentId: assignment.id, notes: text), success: 'Workout logged. Nice work!');
  }

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    final pending = a.status == 'pending';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(a.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600))),
                StatusPill(pending ? 'New' : 'Accepted', tone: pending ? PillTone.accent : PillTone.success),
              ],
            ),
            Text([
              if (a.otherPartyName != null) 'From ${a.otherPartyName}',
              if (a.timesPerWeek != null) '${a.timesPerWeek}× a week',
            ].join(' · ')),
            if (a.notes != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(a.notes!)),
            const SizedBox(height: 8),
            for (final e in a.exercises)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('• ${e.name}${e.setsReps.isEmpty ? '' : ' — ${e.setsReps}'}'
                    '${e.notes == null ? '' : ' (${e.notes})'}'),
              ),
            const SizedBox(height: 12),
            if (pending)
              _AnswerButtons(onAnswer: (accept) => _answer(context, accept))
            else
              FilledButton.icon(
                onPressed: () => _log(context),
                icon: const Icon(Icons.check),
                label: const Text('I did this today'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Accept / Reject, disabled while a request is in flight so a double tap
/// can't send two answers.
class _AnswerButtons extends StatefulWidget {
  const _AnswerButtons({required this.onAnswer});

  final Future<void> Function(bool accept) onAnswer;

  @override
  State<_AnswerButtons> createState() => _AnswerButtonsState();
}

class _AnswerButtonsState extends State<_AnswerButtons> {
  bool _busy = false;

  Future<void> _tap(bool accept) async {
    setState(() => _busy = true);
    try {
      await widget.onAnswer(accept);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FilledButton(onPressed: _busy ? null : () => _tap(true), child: const Text('Accept')),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: _busy ? null : () => _tap(false), child: const Text('Reject')),
      ],
    );
  }
}
