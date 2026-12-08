import 'package:flutter/material.dart';

import '../providers/trail_plan_provider.dart';
import '../theme/app_theme.dart';

// week 4: the line under miles and elevation that says where the numbers came from
class TrailEstimateNote extends StatelessWidget {
  const TrailEstimateNote({super.key, required this.plan});

  final TrailPlanProvider plan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // redraws while the guess is running and when it lands
    return ListenableBuilder(
      listenable: plan,
      builder: (context, _) {
        final estimate = plan.estimate;
        // small spinner while the route and heights load
        if (plan.estimating) {
          return _line(
            text,
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            'Working out the distance and climb...',
          );
        }
        // the guess worked, the boxes are already filled in
        if (estimate != null) {
          return _line(
            text,
            const Icon(Icons.route, size: 18, color: AppColors.darkGreen),
            'Filled in for you: about ${estimate.milesText} mi there and back '
            'from the meeting spot, with ${estimate.gainFeet} ft of climbing. '
            'Change them if you know the real numbers.',
          );
        }
        // no walking route found, the host types them in
        if (plan.estimateFailed) {
          return _line(
            text,
            const Icon(Icons.info_outline, size: 18, color: AppColors.grey),
            'Couldn\'t work out the distance for this trail. '
            'Add the miles and climb yourself.',
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  // an icon and a short note side by side
  Widget _line(TextTheme text, Widget icon, String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 2), child: icon),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: text.bodySmall)),
        ],
      ),
    );
  }
}
