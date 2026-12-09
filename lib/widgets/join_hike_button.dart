import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hike.dart';
import '../providers/hikes_provider.dart';
import '../screens/create_hike_screen.dart';

// week 2: join, leave or hosting button
// week 4: says if the change didn't save
class JoinHikeButton extends StatelessWidget {
  const JoinHikeButton({super.key, required this.hike});

  final Hike hike;

  // week 4: joins or leaves, says if it failed
  Future<void> _run(
    BuildContext context,
    Future<bool> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await action()) {
      messenger.showSnackBar(
        const SnackBar(content: Text('That didn\'t go through. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HikesProvider>();
    final userId = provider.userId; // week 3: the signed in account

    // week 4: cancelled hikes can't be joined or managed
    if (hike.isCancelled) {
      return const FilledButton(
        onPressed: null,
        child: Text('This hike was cancelled'),
      );
    }

    // hosts can't leave their own hike
    // week 4: their button opens manage hike
    if (hike.isHostedBy(userId)) {
      return FilledButton.icon(
        onPressed: () => openManageHike(context, hike),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Manage hike'),
      );
    }

    // going, the outlined leave button
    if (hike.isJoinedBy(userId)) {
      return OutlinedButton(
        onPressed: () => _run(context, () => provider.leaveHike(hike.id)),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        child: const Text('Leave hike'),
      );
    }

    // not going, the green join button
    return FilledButton(
      onPressed: () => _run(context, () => provider.joinHike(hike.id)),
      child: const Text('Join hike'),
    );
  }
}
