import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/date_text.dart';
import '../models/hike.dart';
import '../models/maps_link.dart';
import '../theme/app_theme.dart';

// white card under the stats on the details screen, says when and where the crew meets
class MeetingSpotCard extends StatelessWidget {
  const MeetingSpotCard({super.key, required this.hike});

  final Hike hike;

  // week 4: opens the maps app at the meeting spot, or says so if it can't
  Future<void> _openMaps(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        mapsLink(hike),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Couldn\'t open maps on this phone.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      // white box with rounded corners and a soft border
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // orange date at the top of the card, like SATURDAY, NOVEMBER 7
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

          // the meeting spot, like Trippet Ranch parking lot, with the city under it
          // week 4: the place name, with the full address under it when we have one
          Text(hike.spotName, style: text.bodyLarge),
          if (hike.formattedAddress.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(hike.formattedAddress, style: text.bodySmall),
          ],
          // week 4: view meeting spot, only when there's a real place or coordinates to open
          if (hike.hasCoordinates || hike.formattedAddress.isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openMaps(context),
              icon: const Icon(Icons.map_outlined),
              label: const Text('View meeting spot'),
            ),
          ],
        ],
      ),
    );
  }
}
