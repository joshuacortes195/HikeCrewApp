import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/account_rules.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/forgot_password_dialog.dart';
import '../widgets/labeled_field.dart';
import '../widgets/login_header.dart';
import 'sign_up_screen.dart';

// login screen
// week 4: firebase email and password log in
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController(); // week 4
  String? _error; // week 3: "no account with that email" under the email box
  bool _busy = false; // week 3: stops double taps while we check

  // cleans up the email box
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // week 3: log in tap, the auth gate goes home if it works
  Future<void> _logIn() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    String? error;
    try {
      error = await context.read<AuthProvider>().logIn(
        _emailController.text,
        _passwordController.text,
      );
    } catch (_) {
      error = 'Something went wrong. Try again.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  // week 4: reset popup with the email filled in
  void _openForgotPassword() {
    showDialog<void>(
      context: context,
      builder: (_) => ForgotPasswordDialog(email: _emailController.text),
    );
  }

  // week 3: opens the sign up screen
  void _openSignUp() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SignUpScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            const LoginHeader(),

            // headline, form and links
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Better trails.\nEven better company.',
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Find your people. Make a plan. Head outside.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Your next adventure starts here',
                      style: text.titleLarge?.copyWith(fontSize: 21),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Log in to find a hike and meet your crew.',
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: 24),

                    // the email box
                    LabeledField(
                      label: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: checkEmail,
                    ),
                    const SizedBox(height: 16),
                    // week 4: the password box, letters hidden
                    LabeledField(
                      label: 'Password',
                      controller: _passwordController,
                      obscureText: true,
                      validator: (v) =>
                          (v ?? '').isEmpty ? 'Enter your password' : null,
                    ),
                    // week 4: forgot password link under the password box
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _openForgotPassword,
                        child: const Text('Forgot password?'),
                      ),
                    ),

                    // week 3: error under the form
                    // week 4: like wrong email or password
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.orange,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // log in button, greyed out while checking
                    FilledButton(
                      onPressed: _busy ? null : _logIn,
                      child: Text(_busy ? 'Logging in...' : 'Log in'),
                    ),
                    const SizedBox(height: 12),

                    // "New to the crew? Sign up" link
                    // week 4: wraps and stays centered with big text
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'New to the crew?',
                            style: text.bodyLarge?.copyWith(
                              color: AppColors.darkGreen,
                            ),
                          ),
                          TextButton(
                            onPressed: _openSignUp,
                            child: const Text('Sign up'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // terms line at the bottom
                    Center(
                      child: Text(
                        'By continuing, you agree to our Terms & Privacy.',
                        style: text.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
