import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hike.dart';
import '../providers/photo_provider.dart';
import '../theme/app_theme.dart';

// week 4: a hike's photo, the real google places photo of the trail when there is one
// the stock photo shows while it loads, if there's none, or if it fails
class HikePhoto extends StatelessWidget {
  const HikePhoto({
    super.key,
    required this.hike,
    required this.height,
    this.width = double.infinity,
    this.radius = 0,
    this.showCredit = true,
  });

  final Hike hike;
  final double height;
  final double width;
  final double radius;
  final bool showCredit; // the tiny thumbnail has no room for the name

  @override
  Widget build(BuildContext context) {
    final photo = context.watch<PhotoProvider>().photoFor(hike.photoPlaceId);
    final stock = Image.asset(
      hike.photoPath,
      height: height,
      width: width,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: width,
        child: photo == null
            ? stock
            : Stack(
                fit: StackFit.expand,
                children: [
                  // the real photo, the stock one stays until it's downloaded
                  Image.network(
                    photo.url,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    frameBuilder: (context, child, frame, _) =>
                        frame == null ? stock : child,
                    errorBuilder: (context, error, stack) => stock,
                  ),
                  // who took it, google asks apps to show this with every photo
                  if (showCredit && photo.credit.isNotEmpty)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: _credit(context, photo.credit),
                    ),
                ],
              ),
      ),
    );
  }

  // small dark label with the photographer's name
  Widget _credit(BuildContext context, String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.darkGreen.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Photo: $name',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.white, fontSize: 11),
      ),
    );
  }
}
