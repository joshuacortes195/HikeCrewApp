import 'package:flutter/material.dart';

// week 4: simple popup for privacy and help
class InfoDialog extends StatelessWidget {
  const InfoDialog({super.key, required this.title, required this.paragraphs});

  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AlertDialog(
      title: Text(title),
      // scrolls with big text
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in paragraphs)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(p, style: text.bodyMedium),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Got it'),
        ),
      ],
    );
  }
}
