import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/gear_item.dart';
import '../models/hike.dart';
import '../providers/gear_provider.dart';
import '../providers/hikes_provider.dart';
import '../theme/app_theme.dart';
import 'add_gear_dialog.dart';
import 'gear_row.dart';
import 'lime_card.dart';
import 'retry_message.dart';
import 'hike_photo.dart';

// week 2: gear tab, packed count and checklist
// week 4: checklist comes live from firestore
class GearTab extends StatelessWidget {
  const GearTab({super.key, required this.hike, required this.onBackToDetails});

  final Hike hike;
  final VoidCallback onBackToDetails; // flips back to the details tab

  // add item tap, opens the popup
  Future<void> _addItem(BuildContext context) async {
    final gear = context.read<GearProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const AddGearDialog(),
    );
    if (name == null) return;
    // week 4: says so if it didn't save
    if (!await gear.add(hike.id, name)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Couldn\'t add it. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final gear = context.watch<GearProvider>();
    // week 4: only people going can claim or add
    final inCrew = hike.isJoinedBy(context.read<HikesProvider>().userId);
    final items = gear.gearFor(hike.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // photo strip at the top
        // week 4: trail photo from places
        HikePhoto(hike: hike, height: 110, radius: 16),
        const SizedBox(height: 20),
        Text(
          'A little teamwork. A better day outside.',
          style: text.headlineMedium,
        ),
        const SizedBox(height: 20),
        _crewGearCard(context, items ?? const []),
        const SizedBox(height: 28),

        // checklist heading and list
        Text('Shared checklist', style: text.titleLarge),
        const SizedBox(height: 12),
        // week 4: retry, spinner, then the list
        if (gear.failedFor(hike.id))
          RetryMessage(
            message: 'We couldn\'t load the checklist.',
            onRetry: () => gear.retry(hike.id),
          )
        else if (items == null)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          _checklist(context, items, inCrew),
        const SizedBox(height: 8),

        // add item link
        // week 4: a nudge if you haven't joined
        if (inCrew)
          TextButton.icon(
            onPressed: () => _addItem(context),
            icon: const Icon(Icons.add),
            label: const Text('Add a shared item'),
          )
        else
          Text('Join the hike to claim or add gear.', style: text.bodyMedium),
        const SizedBox(height: 16),

        // back to details button
        OutlinedButton(
          onPressed: onBackToDetails,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          child: const Text('Back to hike details'),
        ),
      ],
    );
  }

  // crew gear card with the progress bar
  Widget _crewGearCard(BuildContext context, List<GearItem> items) {
    final text = Theme.of(context).textTheme;
    final total = items.length;
    final packed = items.where((item) => item.packed).length;

    return LimeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Crew gear', style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            '$packed of $total packed',
            style: text.bodyMedium?.copyWith(color: AppColors.darkGreen),
          ),
          const SizedBox(height: 14),
          // fills as the crew packs
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : packed / total,
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }

  // one row per item or a message
  Widget _checklist(BuildContext context, List<GearItem> items, bool inCrew) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: items.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Nothing on the list yet. Add the first item.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          : Column(
              children: [
                for (final item in items) ...[
                  GearRow(
                    hikeId: hike.id,
                    item: item,
                    canClaim: inCrew,
                    isHost: hike.isHostedBy(
                      context.read<HikesProvider>().userId,
                    ),
                  ),
                  if (item != items.last) const Divider(),
                ],
              ],
            ),
    );
  }
}
