import 'package:flutter/material.dart';

import '../models/hike.dart';
import '../theme/app_theme.dart';

// week 2: the small card under "You are hosting" on my hikes, with a manage hike link
// week 4: the manage link opens manage hike now, tapping the rest of the card still opens details
class HostingCard extends StatelessWidget {
  const HostingCard({
    super.key,
    required this.hike,
    required this.onTap,
    required this.onManage,
  });

  final Hike hike;
  final VoidCallback onTap; // opens the hike details
  final VoidCallback onManage; // week 4: opens manage hike

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // white box with rounded corners, the whole thing is tappable
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // little square photo on the left
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  hike.photoPath,
                  width: 76,
                  height: 76,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 14),

              // orange date, the title, how many are going and the manage link
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hike.shortDateLine,
                      style: text.labelLarge?.copyWith(
                        color: AppColors.orange,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(hike.title, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text('${hike.goingCount} going', style: text.bodySmall),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: onManage,
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        child: const Text('Manage hike →'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
