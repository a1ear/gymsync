import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/coach_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

/// Create a template with one or more exercises.
class TemplateEditorScreen extends StatefulWidget {
  const TemplateEditorScreen({super.key});

  @override
  State<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _ExerciseRow {
  final name = TextEditingController();
  final sets = TextEditingController();
  final reps = TextEditingController();

  void dispose() {
    name.dispose();
    sets.dispose();
    reps.dispose();
  }
}

class _TemplateEditorScreenState extends State<TemplateEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _notes = TextEditingController();
  int? _timesPerWeek;
  final _rows = [_ExerciseRow()];
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  String? _intRange(String? v, int min, int max) {
    if (v == null || v.isEmpty) return null;
    final n = int.tryParse(v);
    return (n == null || n < min || n > max) ? '$min–$max' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => CoachRepository().createTemplate(
        name: _name.text,
        notes: _notes.text,
        timesPerWeek: _timesPerWeek,
        exercises: [
          for (final r in _rows)
            TemplateExercise(name: r.name.text, sets: int.tryParse(r.sets.text), reps: int.tryParse(r.reps.text)),
        ],
      ),
      success: 'Template saved.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final digits = FilteringTextInputFormatter.digitsOnly;
    return Scaffold(
      appBar: AppBar(title: const Text('New template')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 120,
              decoration: const InputDecoration(labelText: 'Template name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Give it a name' : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int?>(
              value: _timesPerWeek,
              decoration: const InputDecoration(labelText: 'Times per week'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Not set')),
                for (var i = 1; i <= 7; i++) DropdownMenuItem(value: i, child: Text('$i× a week')),
              ],
              onChanged: (v) => setState(() => _timesPerWeek = v),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLength: 1000,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 16),
            Text('Exercises', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (var i = 0; i < _rows.length; i++)
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _rows[i].name,
                              decoration: InputDecoration(labelText: 'Exercise ${i + 1}'),
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Name it' : null,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove exercise ${i + 1}',
                            onPressed: _rows.length == 1
                                ? null
                                : () => setState(() => _rows.removeAt(i).dispose()),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _rows[i].sets,
                                keyboardType: TextInputType.number,
                                inputFormatters: [digits],
                                decoration: const InputDecoration(labelText: 'Sets'),
                                validator: (v) => _intRange(v, 1, 20),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _rows[i].reps,
                                keyboardType: TextInputType.number,
                                inputFormatters: [digits],
                                decoration: const InputDecoration(labelText: 'Reps'),
                                validator: (v) => _intRange(v, 1, 200),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => _rows.add(_ExerciseRow())),
                icon: const Icon(Icons.add),
                label: const Text('Add exercise'),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: Text(_busy ? 'Saving…' : 'Save template'),
            ),
          ],
        ),
      ),
    );
  }
}
