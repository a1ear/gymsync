import 'package:flutter/material.dart';

import '../../data/coach_repository.dart';
import '../../data/common_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';
import 'template_editor_screen.dart';

/// The coach's templates: send one to a member, or delete it. Members keep
/// what was already sent, because each send stores its own copy.
class TemplatesScreen extends StatefulWidget {
  const TemplatesScreen({super.key});

  @override
  State<TemplatesScreen> createState() => _TemplatesScreenState();
}

class _TemplatesScreenState extends State<TemplatesScreen> {
  final _repo = CoachRepository();
  Key _listKey = UniqueKey();

  void _reload() => setState(() => _listKey = UniqueKey());

  Future<void> _send(WorkoutTemplate t) async {
    final members = await _repo.members().catchError((Object e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
      return <CoachedMember>[];
    });
    if (!mounted) return;
    if (members.isEmpty) {
      showMessage(context, 'You have no members yet. The gym owner assigns them.');
      return;
    }
    final member = await showModalBottomSheet<CoachedMember>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Send "${t.name}" to…', style: Theme.of(c).textTheme.titleMedium),
            ),
            for (final m in members)
              ListTile(
                leading: Avatar(path: m.avatarPath, name: m.fullName),
                title: Text(m.fullName),
                subtitle: Text('@${m.username}'),
                onTap: () => Navigator.pop(c, m),
              ),
          ],
        ),
      ),
    );
    if (member == null || !mounted) return;
    await runAction(context, () => _repo.sendTemplate(t.id, member.id), success: 'Sent to ${member.fullName}.');
  }

  Future<void> _delete(WorkoutTemplate t) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Delete "${t.name}"?'),
        content: const Text('Members who already received it keep their copy.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    if (await runAction(context, () => _repo.deleteTemplate(t.id), success: 'Template deleted.')) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout templates')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const TemplateEditorScreen()),
          );
          if (saved == true) _reload();
        },
        icon: const Icon(Icons.add),
        label: const Text('New template'),
      ),
      body: AsyncList<WorkoutTemplate>(
        key: _listKey,
        load: _repo.templates,
        emptyText: 'No templates yet. Create one, then send it to a member.',
        itemBuilder: (context, t, _) => Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.name, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                Text([
                  '${t.exercises.length} exercise${t.exercises.length == 1 ? '' : 's'}',
                  if (t.timesPerWeek != null) '${t.timesPerWeek}× a week',
                ].join(' · ')),
                const SizedBox(height: 4),
                for (final e in t.exercises)
                  Text('• ${e.name}${e.setsReps.isEmpty ? '' : ' — ${e.setsReps}'}'),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => _delete(t), child: const Text('Delete')),
                    const SizedBox(width: 4),
                    FilledButton.tonalIcon(
                      onPressed: () => _send(t),
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('Send to member'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
