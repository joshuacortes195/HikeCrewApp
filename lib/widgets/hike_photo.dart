import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hike.dart';
import '../providers/photo_provider.dart';
import '../theme/app_theme.dart';

// week 4: a hike's photo, the real google places photo of the trail
// says image loading while it comes in, and couldn't find image if there isn't one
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
    final photos = context.watch<PhotoProvider>();
    // asking for the photo starts the lookup, so this goes before the loading check
    final photo = photos.photoFor(hike.photoPlaceId);
    final loading = _message(context, 'Image loading');
    final missing = _message(context, 'Couldn\'t find image');

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: width,
        child: photo == null
            ? (photos.isLoading(hike.photoPlaceId) ? loading : missing)
            : Stack(
                fit: StackFit.expand,
                children: [
                  // the real photo, says image loading until it's downloaded
                  Image.network(
                    photo.url,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    frameBuilder: (context, child, frame, _) =>
                        frame == null ? loading : child,
                    errorBuilder: (context, error, stack) => missing,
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

  // plain box with just a line of text in the middle, no pictures
  Widget _message(BuildContext context, String message) {
    return Container(
      color: AppColors.border,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.darkGreen),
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
