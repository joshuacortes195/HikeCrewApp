import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/hikes_provider.dart';

// week 2: edit profile popup
class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({super.key});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  // starts with your current name and bio
  late final _name = TextEditingController(
    text: context.read<AuthProvider>().user?.name,
  );
  late final _bio = TextEditingController(
    text: context.read<AuthProvider>().user?.bio,
  );
  String? _nameError; // shows under the name box if you clear it
  bool _saving = false; // week 4: stops double taps while it saves

  // cleans up the boxes
  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  // save tap, name can't be empty
  // week 4: saves your doc, renames you on your hikes
  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = 'Your name can\'t be empty');
      return;
    }
    final hikes = context.read<HikesProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await context.read<AuthProvider>().updateProfile(_name.text, _bio.text);
      await hikes.renameInHikes(_name.text);
      navigator.pop();
    } catch (_) {
      // week 4: save failed, the popup stays open
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Couldn\'t save. Check your connection.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      // the name and bio boxes
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(errorText: _nameError),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bio,
            maxLines: 2,
            decoration: const InputDecoration(),
          ),
        ],
      ),
      // cancel or save
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}
