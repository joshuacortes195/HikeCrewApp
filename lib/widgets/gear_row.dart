import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gear_item.dart';
import '../providers/gear_provider.dart';

// week 2: one checklist row
// week 4: canClaim is false if you haven't joined
class GearRow extends StatelessWidget {
  const GearRow({
    super.key,
    required this.hikeId,
    required this.item,
    required this.canClaim,
    required this.isHost,
  });

  final String hikeId;
  final GearItem item;
  final bool canClaim;
  final bool isHost; // week 4: the host can remove any item

  // grey line like You · Packed or Unclaimed
  String _statusLine(String? userId) {
    if (!item.isClaimed) return 'Unclaimed';
    final who = item.canPack(userId)
        ? 'You'
        : item.claimedByName.split(' ').first;
    return '$who · ${item.packed ? 'Packed' : 'Not packed'}';
  }

  // week 4: claims it, says if someone beat you
  Future<void> _claim(BuildContext context, GearProvider gear) async {
    final messenger = ScaffoldMessenger.of(context);
    final problem = await gear.claim(hikeId, item.id);
    if (problem != null) {
      messenger.showSnackBar(SnackBar(content: Text(problem)));
    }
  }

  // week 4: asks, then removes it
  Future<void> _remove(BuildContext context, GearProvider gear) async {
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Remove ${item.name}?'),
        content: const Text('It comes off the checklist for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (sure == true && !await gear.remove(hikeId, item, isHost: isHost)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Couldn\'t remove it. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gear = context.read<GearProvider>();
    final text = Theme.of(context).textTheme;
    final userId = gear.userId; // week 3: the signed in account
    final mine = item.canPack(userId);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          // only the claimer can check it
          Checkbox(
            value: item.packed,
            onChanged: mine ? (_) => gear.togglePacked(hikeId, item) : null,
          ),
          const SizedBox(width: 4),

          // name and who's bringing it
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(_statusLine(userId), style: text.bodySmall),
              ],
            ),
          ),
          _trailing(context, gear),
          // week 4: trash button if you can remove it
          if (item.canRemove(userId, isHost: isHost))
            IconButton(
              onPressed: () => _remove(context, gear),
              tooltip: 'Remove ${item.name}',
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
    );
  }

  // claim button, or Claimed if someone else has it
  // week 4: or unclaim on yours before packing
  Widget _trailing(BuildContext context, GearProvider gear) {
    if (!item.isClaimed) {
      if (!canClaim) return const SizedBox.shrink();
      return OutlinedButton(
        onPressed: () => _claim(context, gear),
        style: OutlinedButton.styleFrom(minimumSize: const Size(80, 44)),
        child: const Text('Claim'),
      );
    }
    if (item.canUnclaim(gear.userId)) {
      return TextButton(
        onPressed: () => gear.unclaim(hikeId, item),
        child: const Text('Unclaim'),
      );
    }
    if (!item.canPack(gear.userId) && !item.packed) {
      return Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Text('Claimed', style: Theme.of(context).textTheme.bodySmall),
      );
    }
    return const SizedBox.shrink();
  }
}
