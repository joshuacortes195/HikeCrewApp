import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// week 4: the small orange label and big title at the top of create hike and manage hike
// moved out of the screen to keep it short
class FormHeader extends StatelessWidget {
  const FormHeader({super.key, required this.editing});

  final bool editing; // true on manage hike

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // small orange "PLAN AN ADVENTURE" label
        Text(
          editing ? 'UPDATE THE PLAN' : 'PLAN AN ADVENTURE',
          style: text.labelLarge?.copyWith(
            color: AppColors.orange,
            fontSize: 13,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        // the big title
        Text(
          editing ? 'Manage hike' : 'Create hike',
          style: text.headlineLarge,
        ),
      ],
    );
  }
}
