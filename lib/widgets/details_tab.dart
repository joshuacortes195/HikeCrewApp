import 'package:flutter/material.dart';

import '../models/hike.dart';
import 'going_section.dart';
import 'hike_stats_row.dart';
import 'meeting_spot_card.dart';
import 'weather_card.dart';

// details tab, the three stats, the meeting spot card and the plan
// week 3: plus the weather card under the meeting spot
// week 4: moved out of the details screen to keep it short, and the who's going list at the bottom
class DetailsTab extends StatelessWidget {
  const DetailsTab({super.key, required this.hike});

  final Hike hike;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HikeStatsRow(hike: hike),
        const SizedBox(height: 24),
        MeetingSpotCard(hike: hike),
        const SizedBox(height: 16),
        // week 4: no weather for a cancelled hike
        if (!hike.isCancelled) ...[
          WeatherCard(hike: hike),
          const SizedBox(height: 28),
        ],
        // "The plan" heading and the plan text at the bottom of the details tab
        Text('The plan', style: text.titleLarge),
        const SizedBox(height: 8),
        Text(hike.planText, style: text.bodyMedium?.copyWith(fontSize: 16)),
        const SizedBox(height: 28),
        GoingSection(hike: hike),
      ],
    );
  }
}
