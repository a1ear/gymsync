import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_repository.dart';
import '../data/common_repository.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import 'coach/coach_home.dart';
import 'member/member_home.dart';
import 'sign_in_screen.dart';

/// Decides what to show from the session: sign-in, the member app, or the
/// coach app. The role comes from the database, never from the device.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: db.auth.onAuthStateChange,
      builder: (context, _) {
        final session = db.auth.currentSession;
        if (session == null) return const SignInScreen();
        return _RoleRouter(key: ValueKey(session.user.id));
      },
    );
  }
}

class _RoleRouter extends StatefulWidget {
  const _RoleRouter({super.key});

  @override
  State<_RoleRouter> createState() => _RoleRouterState();
}

class _RoleRouterState extends State<_RoleRouter> {
  late Future<Profile?> _profile = _load();

  Future<Profile?> _load() async {
    try {
      await AuthRepository().applyPendingDetails();
    } catch (_) {
      // Optional extras; never block opening the app.
    }
    return CommonRepository().myProfile();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Profile?>(
      future: _profile,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Scaffold(
            body: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ErrorRetry(
                  message: friendlyError(snap.error!),
                  onRetry: () => setState(() {
                    _profile = _load();
                  }),
                ),
                TextButton(onPressed: AuthRepository().signOut, child: const Text('Sign out')),
              ],
            ),
          );
        }
        final profile = snap.data;
        if (profile == null || profile.deactivatedAt != null) {
          return const _SignedOutNotice('This account has been deactivated. Ask the gym if this is a mistake.');
        }
        return switch (profile.role) {
          AppRole.member => MemberHome(profile: profile),
          AppRole.coach => CoachHome(profile: profile),
          AppRole.owner => const _SignedOutNotice('Gym owners use the GymSync web dashboard, not the mobile app.'),
        };
      },
    );
  }
}

class _SignedOutNotice extends StatelessWidget {
  const _SignedOutNotice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: AuthRepository().signOut, child: const Text('Sign out')),
            ],
          ),
        ),
      ),
    );
  }
}
