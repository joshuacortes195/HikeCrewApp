import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/hike.dart';
import '../providers/hikes_provider.dart';
import '../theme/app_theme.dart';
import 'pill_label.dart';
import 'hike_photo.dart';

// one hike card, tap to open details
class HikeCard extends StatelessWidget {
  const HikeCard({
    super.key,
    required this.hike,
    required this.onTap,
    this.showJoined = false,
    this.note,
    this.distance,
  });

  final Hike hike;
  final VoidCallback onTap;
  final bool showJoined; // adds the joined pill on the photo, used on my hikes
  final String? note; // extra line like "Your gear: First-aid kit · Packed"
  final String? distance; // week 4: "12.4 mi away" when near me is on

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // week 4: host name is saved on the hike
    final hostName = hike.hostName;

    // whole card is tappable
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _photo(context),
          const SizedBox(height: 14),

          // date and time line
          Text(
            hike.shortDateLine,
            style: text.labelLarge?.copyWith(
              color: AppColors.orange,
              fontSize: 14,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),

          // title and the stats line
          // week 4: second line is the meeting spot
          Text(hike.title, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(hike.meetLine, style: text.bodyMedium),
          const SizedBox(height: 8),
          Text(
            hike.statsLine,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.darkGreen,
            ),
          ),
          // week 4: distance, only with near me on
          if (distance != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.near_me, size: 16, color: AppColors.orange),
                const SizedBox(width: 4),
                Flexible(child: Text(distance!, style: text.bodyMedium)),
              ],
            ),
          ],
          // week 2: your gear line on my hikes
          if (note != null) ...[
            const SizedBox(height: 8),
            Text(note!, style: text.bodyMedium),
          ],
          const SizedBox(height: 12),
          const Divider(),

          // going count, host and the view hike link
          Row(
            children: [
              Expanded(
                child: Text(
                  '${hike.goingCount} going · Hosted by ${hostName.split(' ').first}',
                  style: text.bodySmall,
                ),
              ),
              TextButton(onPressed: onTap, child: const Text('View hike →')),
            ],
          ),
        ],
      ),
    );
  }

  // photo with the difficulty pill and bookmark
  Widget _photo(BuildContext context) {
    final provider = context.watch<HikesProvider>();
    final saved = provider.isSaved(hike.id);

    return Stack(
      children: [
        // week 4: trail photo from places
        HikePhoto(hike: hike, height: 210, radius: 16),
        // difficulty pill, plus joined on my hikes
        Positioned(
          top: 14,
          left: 14,
          child: Row(
            children: [
              PillLabel(text: hike.difficulty.label),
              if (showJoined) ...[
                const SizedBox(width: 8),
                const PillLabel(
                  text: 'Joined',
                  color: AppColors.darkGreen,
                  textColor: AppColors.white,
                ),
              ],
            ],
          ),
        ),

        // bookmark button, filled when saved
        Positioned(
          top: 10,
          right: 10,
          child: IconButton.filled(
            onPressed: () => provider.toggleSaved(hike.id),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.darkGreen,
            ),
            tooltip: saved ? 'Remove from saved' : 'Save hike',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
          ),
        ),
      ],
    );
  }
}
