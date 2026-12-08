import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/hike.dart';
import '../providers/hikes_provider.dart';
import '../screens/create_hike_screen.dart';

// week 2: the big button stuck to the bottom of the hike details screen, join, leave or you are hosting
// week 4: shows a message if the change couldn't save
class JoinHikeButton extends StatelessWidget {
  const JoinHikeButton({super.key, required this.hike});

  final Hike hike;

  // week 4: runs join or leave and tells you if it didn't go through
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

    // week 4: a cancelled hike can't be joined or managed anymore
    if (hike.isCancelled) {
      return const FilledButton(
        onPressed: null,
        child: Text('This hike was cancelled'),
      );
    }

    // hosts can't leave their own hike, so they get a lime button that does nothing
    // week 4: now it opens manage hike
    if (hike.isHostedBy(userId)) {
      return FilledButton.icon(
        onPressed: () => openManageHike(context, hike),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Manage hike'),
      );
    }

    // already going, the outlined leave hike button takes you off the crew
    if (hike.isJoinedBy(userId)) {
      return OutlinedButton(
        onPressed: () => _run(context, () => provider.leaveHike(hike.id)),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        child: const Text('Leave hike'),
      );
    }

    // not going yet, the green join hike button adds you to the crew
    return FilledButton(
      onPressed: () => _run(context, () => provider.joinHike(hike.id)),
      child: const Text('Join hike'),
    );
  }
}
