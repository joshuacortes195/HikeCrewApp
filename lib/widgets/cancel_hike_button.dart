import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hike.dart';
import '../providers/hikes_provider.dart';
import '../theme/app_theme.dart';

// week 4: the orange cancel hike link at the bottom of manage hike, asks first
class CancelHikeButton extends StatelessWidget {
  const CancelHikeButton({super.key, required this.hike});

  final Hike hike;

  // the are you sure popup, then cancels and closes manage hike
  Future<void> _cancel(BuildContext context) async {
    final hikes = context.read<HikesProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Cancel this hike?'),
        content: Text(
          'Everyone going will see it\'s cancelled, and it leaves the hike lists. '
          'This can\'t be undone.',
          style: Theme.of(dialog).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.orange),
            child: const Text('Cancel hike'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    final worked = await hikes.cancelHike(hike.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          worked ? 'Hike cancelled.' : 'Couldn\'t cancel. Try again.',
        ),
      ),
    );
    if (worked) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => _cancel(context),
      style: TextButton.styleFrom(foregroundColor: AppColors.orange),
      child: const Text('Cancel hike'),
    );
  }
}
