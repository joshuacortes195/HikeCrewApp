import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/retry_message.dart';
import 'home_shell.dart';
import 'login_screen.dart';

// week 3: shows login or home based on who's signed in
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // spinner while checking
    // week 4: and while your profile loads
    if (!auth.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // week 4: profile didn't load, try again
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
    // signed in goes home, otherwise login
    return auth.user == null ? const LoginScreen() : const HomeShell();
  }
}
