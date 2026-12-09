import 'package:flutter/material.dart';

import '../providers/trail_plan_provider.dart';

// week 4: the note under miles and elevation
class TrailEstimateNote extends StatelessWidget {
  const TrailEstimateNote({super.key, required this.plan});

  final TrailPlanProvider plan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // redraws while the guess runs
    return ListenableBuilder(
      listenable: plan,
      builder: (context, _) {
        // while it loads
        if (plan.estimating) {
          return _line(text, 'Working out the distance and climb...');
        }
        // the guess worked
        if (plan.estimate != null) {
          return _line(
            text,
            'The miles and elevation may be wrong. Please change them '
            'manually if you know the actual distance.',
          );
        }
        // no walking route, type them in
        if (plan.estimateFailed) {
          return _line(
            text,
            'Couldn\'t work out the distance for this trail. '
            'Add the miles and climb yourself.',
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  // just text, no icons
  Widget _line(TextTheme text, String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(message, style: text.bodySmall),
    );
  }
}
