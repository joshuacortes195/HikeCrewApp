import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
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
    // week 4: also shows while your profile loads from firestore
    if (!auth.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // the database wouldn't open, friendly message with a retry button
    // week 4: now it's your profile that couldn't load, try again listens to it once more
    if (auth.failed) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: RetryMessage(
              message: 'We couldn\'t load your profile. Check your connection.',
              onRetry: auth.retry,
            ),
          ),
        ),
      );
    }
    // signed in goes straight home, otherwise the login screen
    return auth.user == null ? const LoginScreen() : const HomeShell();
  }
}
