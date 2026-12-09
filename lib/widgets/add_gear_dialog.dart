import 'package:flutter/material.dart';

// week 2: add item popup, returns the name
class AddGearDialog extends StatefulWidget {
  const AddGearDialog({super.key});

  @override
  State<AddGearDialog> createState() => _AddGearDialogState();
}

class _AddGearDialogState extends State<AddGearDialog> {
  final _controller = TextEditingController();
  String? _error; // shows under the box if you try to add an empty name

  // cleans up the box
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // add tap, no empty names
  void _add() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give the item a name');
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a shared item'),
      // name box, done on the keyboard adds it too
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _add(),
        decoration: InputDecoration(errorText: _error),
      ),
      // cancel or add
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _add, child: const Text('Add')),
      ],
    );
  }
}
