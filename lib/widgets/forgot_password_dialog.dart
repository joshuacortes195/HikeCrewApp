import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/account_rules.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

// week 4: the popup from "Forgot password?" on login, emails a real reset link with firebase
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({super.key, this.email = ''});

  final String email; // starts filled in with whatever was in the login box

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  late final _email = TextEditingController(text: widget.email);
  String? _error; // bad email or no connection
  bool _busy = false;
  bool _sent = false; // flips the popup to the confirmation message

  // cleans up the email box when the popup closes
  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  // checks the email, then asks firebase to send the reset link
  Future<void> _send() async {
    final problem = checkEmail(_email.text);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.read<AuthProvider>().sendReset(_email.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      _sent = error == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // after sending, just the confirmation and a done button
    if (_sent) {
      return AlertDialog(
        title: const Text('Check your email'),
        content: Text(
          'If there\'s an account for ${_email.text.trim()}, a reset link is on its way. '
          'It can take a minute, so check spam too.',
          style: text.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: const Text('Reset your password'),
      // the email box with any error under it
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'We\'ll email you a link to pick a new one.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofocus: true,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              errorText: _error,
              errorStyle: const TextStyle(color: AppColors.orange),
            ),
          ),
        ],
      ),
      // cancel closes, send asks firebase
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _busy ? null : _send,
          child: Text(_busy ? 'Sending...' : 'Send link'),
        ),
      ],
    );
  }
}
