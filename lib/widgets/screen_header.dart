import 'package:flutter/material.dart';

// header on the three tabs
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final Widget? trailing; // optional button on the right, the plus on all hikes

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // grey subtitle and big title
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow, style: text.bodyMedium),
              const SizedBox(height: 4),
              Text(title, style: text.headlineLarge),
            ],
          ),
        ),
        // adds the right button if one was passed
        ?trailing,
      ],
    );
  }
}
