import 'package:flutter/material.dart';

import '../models/hike.dart';
import 'going_section.dart';
import 'hike_stats_row.dart';
import 'meeting_spot_card.dart';
import 'weather_card.dart';

// details tab, stats, meeting spot and plan
// week 3: plus the weather card
// week 4: own file now, plus who's going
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
        // "The plan" heading and text
        Text('The plan', style: text.titleLarge),
        const SizedBox(height: 8),
        Text(hike.planText, style: text.bodyMedium?.copyWith(fontSize: 16)),
        const SizedBox(height: 28),
        GoingSection(hike: hike),
      ],
    );
  }
}
