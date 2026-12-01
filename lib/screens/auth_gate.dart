import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/hikes_provider.dart';
import '../widgets/retry_message.dart';
import 'home_shell.dart';
import 'login_screen.dart';

// week 3: the first thing the app shows, picks the login screen or home depending on who's signed in
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // still checking for a saved session, quick spinner
    if (!auth.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // the database wouldn't open, friendly message with a retry button
    if (auth.failed) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: RetryMessage(
              message: 'We couldn\'t open your saved hikes.',
              // tries the session and the hikes again
              onRetry: () {
                auth.restoreSession();
                context.read<HikesProvider>().loadHikes();
              },
            ),
          ),
        ),
      );
    }
    // signed in goes straight home, otherwise the login screen
    return auth.user == null ? const LoginScreen() : const HomeShell();
  }
}
