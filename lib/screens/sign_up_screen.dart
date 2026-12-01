import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/account_rules.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/labeled_field.dart';
import '../widgets/login_header.dart';

// week 3: sign up screen, opens from "New to the crew? Sign up" on login
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _error; // shows if the email is already taken
  bool _busy = false; // stops double taps while we save

  // cleans up the boxes when you leave sign up
  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  // checks every box, makes the account, then closes so the auth gate shows home
  Future<void> _signUp() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    String? error;
    try {
      error = await context.read<AuthProvider>().signUp(
        _name.text,
        _email.text,
        _password.text,
      );
    } catch (_) {
      error = 'Something went wrong. Try again.';
    }
    if (!mounted) return;
    if (error == null) {
      navigator.pop(); // you're signed in now, the home screen is underneath
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      // top bar with the back arrow to go back to login
      appBar: AppBar(),
      body: ListView(
        children: [
          const LoginHeader(height: 150),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // big title and the line under it
                  Text('Join the crew', style: text.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Make an account to join hikes and share gear.',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 24),

                  // name, email, password and confirm boxes, each checked before saving
                  LabeledField(
                    label: 'Name',
                    hint: 'Joshua Cortes',
                    controller: _name,
                    validator: checkName,
                  ),
                  const SizedBox(height: 16),
                  LabeledField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    validator: checkEmail,
                  ),
                  const SizedBox(height: 16),
                  LabeledField(
                    label: 'Password',
                    hint: 'At least 8 characters',
                    controller: _password,
                    obscureText: true,
                    validator: checkPassword,
                  ),
                  const SizedBox(height: 16),
                  LabeledField(
                    label: 'Confirm password',
                    hint: 'Type it again',
                    controller: _confirm,
                    obscureText: true,
                    validator: (v) => checkConfirm(v, _password.text),
                  ),

                  // the duplicate email message
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: text.bodyMedium?.copyWith(color: AppColors.orange),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // big green create account button
                  FilledButton(
                    onPressed: _busy ? null : _signUp,
                    child: Text(
                      _busy ? 'Creating account...' : 'Create account',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
