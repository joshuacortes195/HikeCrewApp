import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hike.dart';
import '../providers/photo_provider.dart';
import '../theme/app_theme.dart';

// week 4: the trail's google places photo
// says image loading or couldn't find image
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
    // asking starts the lookup, so it goes first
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
                  // the photo, image loading until it downloads
                  Image.network(
                    photo.url,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    frameBuilder: (context, child, frame, _) =>
                        frame == null ? loading : child,
                    errorBuilder: (context, error, stack) => missing,
                  ),
                  // photographer credit google asks for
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

  // plain box with one line of text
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

  // photographer label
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
