import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../data/auth_repository.dart';
import '../widgets/common.dart';

/// Member sign-up. Coaches are not created here: the gym owner promotes a
/// member to coach from the web dashboard.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _goal = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  DateTime? _birthday;
  String? _sex;
  bool _busy = false;

  static final _decimal = FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'));

  @override
  void dispose() {
    for (final c in [_fullName, _username, _email, _password, _goal, _height, _weight]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _range(String? v, double min, double max, String unit) {
    if (v == null || v.isEmpty) return null; // optional
    final n = double.tryParse(v);
    if (n == null || n < min || n > max) return 'Enter $min–$max $unit';
    return null;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    var ready = false;
    final ok = await runAction(context, () async {
      ready = await AuthRepository().signUp(SignUpDetails(
        fullName: _fullName.text,
        username: _username.text,
        email: _email.text,
        password: _password.text,
        birthday: _birthday == null ? null : DateFormat('yyyy-MM-dd').format(_birthday!),
        sex: _sex,
        goal: _goal.text.trim(),
        heightCm: double.tryParse(_height.text),
        weightKg: double.tryParse(_weight.text),
      ));
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    if (ready) {
      Navigator.of(context).popUntil((r) => r.isFirst); // AuthGate now shows the app
    } else {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Check your email'),
          content: const Text('Open the link we sent to confirm your account, then sign in.'),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        ),
      );
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    InputDecoration deco(String label, {String? helper}) =>
        InputDecoration(labelText: label, helperText: helper);

    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  TextFormField(
                    controller: _fullName,
                    maxLength: 120,
                    decoration: deco('Full name'),
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                  ),
                  gap,
                  TextFormField(
                    controller: _username,
                    decoration: deco('Username', helper: '3–30 lowercase letters, numbers or _'),
                    autofillHints: const [AutofillHints.newUsername],
                    validator: (v) => RegExp(r'^[a-z0-9_]{3,30}$').hasMatch(v?.trim().toLowerCase() ?? '')
                        ? null
                        : 'Use 3–30 letters, numbers or _',
                  ),
                  gap,
                  TextFormField(
                    controller: _email,
                    decoration: deco('Email'),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                  ),
                  gap,
                  TextFormField(
                    controller: _password,
                    decoration: deco('Password', helper: 'At least 8 characters'),
                    obscureText: true,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: (v) => (v == null || v.length < 8) ? 'Use at least 8 characters' : null,
                  ),
                  const SizedBox(height: 28),
                  Text('About you (optional)', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _birthday ?? DateTime(now.year - 20),
                        firstDate: DateTime(1900),
                        lastDate: now,
                      );
                      if (picked != null) setState(() => _birthday = picked);
                    },
                    child: InputDecorator(
                      decoration: deco('Birthday'),
                      child: Text(_birthday == null ? 'Select date' : dateFmt.format(_birthday!)),
                    ),
                  ),
                  gap,
                  DropdownButtonFormField<String>(
                    value: _sex,
                    decoration: deco('Sex'),
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Male')),
                      DropdownMenuItem(value: 'female', child: Text('Female')),
                      DropdownMenuItem(value: 'other', child: Text('Other')),
                    ],
                    onChanged: (v) => setState(() => _sex = v),
                  ),
                  gap,
                  TextFormField(controller: _goal, decoration: deco('Goal'), maxLength: 500),
                  gap,
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _height,
                          decoration: deco('Height (cm)'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [_decimal],
                          validator: (v) => _range(v, 50, 280, 'cm'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _weight,
                          decoration: deco('Weight (kg)'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [_decimal],
                          validator: (v) => _range(v, 20, 400, 'kg'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    child: Text(_busy ? 'Creating account…' : 'Create account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
