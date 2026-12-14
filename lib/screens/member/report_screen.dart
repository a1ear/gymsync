import 'package:flutter/material.dart';

import '../../data/member_repository.dart';
import '../../widgets/common.dart';

/// Sends a report to the gym owner (shown on the owner web dashboard).
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.gymId});

  final String gymId;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _form = GlobalKey<FormState>();
  final _description = TextEditingController();
  String _type = 'facility';
  bool _busy = false;

  static const _types = {
    'coach': 'About a coach',
    'facility': 'Equipment or facility',
    'app': 'The app',
    'other': 'Something else',
  };

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => MemberRepository().sendReport(gymId: widget.gymId, type: _type, description: _description.text),
      success: 'Report sent to the gym.',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report a problem')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'What is it about?'),
              items: [
                for (final e in _types.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              maxLines: 6,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'What happened?',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Describe the problem' : null,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _submit,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: Text(_busy ? 'Sending…' : 'Send report'),
            ),
          ],
        ),
      ),
    );
  }
}
