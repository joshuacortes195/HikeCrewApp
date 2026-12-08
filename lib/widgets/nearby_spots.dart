import 'package:flutter/material.dart';

import '../models/place.dart';
import '../providers/trail_plan_provider.dart';
import '../theme/app_theme.dart';

// week 4: the parking lots closest to the picked trail, under the meeting spot box
// the nearest one is picked for you, tap another to meet there instead
class NearbySpots extends StatelessWidget {
  const NearbySpots({super.key, required this.plan, required this.onChosen});

  final TrailPlanProvider plan;
  final ValueChanged<PlaceDetails> onChosen; // the lot that was tapped

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // redraws when the trail or meeting spot changes
    return ListenableBuilder(
      listenable: Listenable.merge([plan, plan.spot]),
      builder: (context, _) {
        if (plan.nearby.length < 2) return const SizedBox.shrink();
        final pickedId = plan.spot.picked?.placeId;
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Parking close to the trail',
                style: text.bodySmall?.copyWith(color: AppColors.darkGreen),
              ),
              const SizedBox(height: 6),
              // one chip per lot, the picked one is filled in
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final lot in plan.nearby)
                    ChoiceChip(
                      label: Text(lot.name),
                      selected: lot.placeId == pickedId,
                      showCheckmark: false,
                      // white words on the dark green chip once it's picked
                      labelStyle: TextStyle(
                        color: lot.placeId == pickedId
                            ? AppColors.white
                            : AppColors.darkGreen,
                      ),
                      onSelected: (_) => onChosen(lot),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
