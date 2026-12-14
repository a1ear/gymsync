import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/member_repository.dart';
import '../../data/models.dart';
import '../../widgets/common.dart';

/// Log today's weight (one entry per day; logging again replaces it).
class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  final _repo = MemberRepository();
  final _form = GlobalKey<FormState>();
  final _weight = TextEditingController();
  Key _listKey = UniqueKey();
  bool _busy = false;

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final ok = await runAction(context, () => _repo.logWeight(double.parse(_weight.text)), success: 'Weight saved.');
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) {
        _weight.clear();
        _listKey = UniqueKey(); // reload the list
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log weight')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Form(
              key: _form,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _weight,
                        decoration: const InputDecoration(
                          labelText: "Today's weight (kg)",
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
                        onFieldSubmitted: (_) => _save(),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          return (n == null || n < 20 || n > 400) ? 'Enter 20–400 kg' : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _busy ? null : _save,
                      style: FilledButton.styleFrom(minimumSize: const Size(88, 56)),
                      child: Text(_busy ? 'Saving…' : 'Save'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: AsyncList<Measurement>(
              key: _listKey,
              load: () async => (await _repo.measurements()).reversed.toList(),
              emptyText: 'No weigh-ins yet.',
              itemBuilder: (context, m, _) => Card(
                child: ListTile(
                  leading: const Icon(Icons.monitor_weight_outlined),
                  title: Text('${m.weightKg} kg'),
                  trailing: Text(dateFmt.format(m.measuredOn)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
