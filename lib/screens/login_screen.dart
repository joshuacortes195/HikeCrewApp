import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/account_rules.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/labeled_field.dart';
import '../widgets/login_header.dart';
import 'sign_up_screen.dart';

// login screen, the first screen you see when the app opens
// week 3: checks the email and password against the account saved on this phone
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error; // week 3: "wrong email or password" under the password box
  bool _busy = false; // week 3: stops double taps while we check

  // cleans up the email and password boxes when you leave the login screen
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // week 3: runs when you tap log in, the auth gate swaps to home if it works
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

            // everything under the photo, the headline, the form and the links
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

                    // the email and password boxes
                    LabeledField(
                      label: 'Email',
                      hint: 'you@example.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: checkEmail,
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Password',
                      hint: 'Enter your password',
                      controller: _passwordController,
                      obscureText: true,
                      validator: (v) =>
                          (v ?? '').isEmpty ? 'Enter your password' : null,
                    ),

                    // week 3: the inline error when the email or password is wrong
                    if (_error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _error!,
                        style: text.bodyMedium?.copyWith(
                          color: AppColors.orange,
                        ),
                      ),
                    ],

                    // forgot password link under the password box, does nothing yet
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text('Forgot password?'),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // big green log in button, greyed out while we check
                    FilledButton(
                      onPressed: _busy ? null : _logIn,
                      child: Text(_busy ? 'Logging in...' : 'Log in'),
                    ),
                    const SizedBox(height: 12),

                    // "New to the crew? Sign up" under the log in button, opens sign up
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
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
                    const SizedBox(height: 16),
                    // small terms line at the very bottom of the login screen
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
