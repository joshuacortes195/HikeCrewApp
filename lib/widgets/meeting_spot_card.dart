import 'package:flutter/material.dart';

import '../models/date_text.dart';
import '../models/hike.dart';
import '../theme/app_theme.dart';

// when and where the crew meets
class MeetingSpotCard extends StatelessWidget {
  const MeetingSpotCard({super.key, required this.hike});

  final Hike hike;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      // rounded white box
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // orange date line
          Text(
            longDate(hike.dateTime).toUpperCase(),
            style: text.labelLarge?.copyWith(
              color: AppColors.orange,
              fontSize: 13,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${timeText(hike.dateTime)} · Meet at the trailhead',
            style: text.titleMedium,
          ),
          const SizedBox(height: 12),

          // meeting spot name
          // week 4: with the address under it
          Text(hike.spotName, style: text.bodyLarge),
          if (hike.formattedAddress.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(hike.formattedAddress, style: text.bodySmall),
          ],
        ],
      ),
    );
  }
}
