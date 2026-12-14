import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/auth_gate.dart';
import 'theme.dart';

// Supplied at build time, never committed:
//   flutter run --dart-define-from-file=config/local.json
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_supabaseUrl.isEmpty || _supabaseKey.isEmpty) {
    runApp(const _MissingConfig());
    return;
  }
  await Supabase.initialize(url: _supabaseUrl, publishableKey: _supabaseKey);
  // AuthGate swaps the home screen; this clears anything pushed on top of it.
  Supabase.instance.client.auth.onAuthStateChange.listen((s) {
    if (s.event == AuthChangeEvent.signedOut) {
      _navigator.currentState?.popUntil((r) => r.isFirst);
    }
  });
  runApp(const GymSyncApp());
}

final _navigator = GlobalKey<NavigatorState>();

class GymSyncApp extends StatelessWidget {
  const GymSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigator,
      debugShowCheckedModeBanner: false,
      title: 'GymSync',
      theme: buildTheme(),
      home: const AuthGate(),
    );
  }
}

class _MissingConfig extends StatelessWidget {
  const _MissingConfig();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'GymSync is missing its Supabase settings.\n\n'
              'Copy config/local.example.json to config/local.json, fill it in, then run:\n'
              'flutter run --dart-define-from-file=config/local.json',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
