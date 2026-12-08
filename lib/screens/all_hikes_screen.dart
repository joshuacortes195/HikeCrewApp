import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/hikes_provider.dart';
import '../providers/near_me_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/create_hike_button.dart';
import '../widgets/difficulty_filter_bar.dart';
import '../widgets/hike_card.dart';
import '../widgets/retry_message.dart';
import '../widgets/screen_header.dart';
import 'hike_details_screen.dart';

// all hikes screen, the first tab, the list of public hikes
class AllHikesScreen extends StatelessWidget {
  const AllHikesScreen({super.key, required this.onHikePublished});

  final VoidCallback
  onHikePublished; // jumps to my hikes after you publish a hike

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HikesProvider>();
    // week 4: closest first when the near me chip is on
    final nearMe = context.watch<NearMeProvider>();
    final hikes = nearMe.sorted(provider.visibleHikes);
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          // week 2: "Find your next crew." and the big "All hikes" title, with the round plus button that opens create hike
          ScreenHeader(
            eyebrow: 'Find your next crew.',
            title: 'All hikes',
            trailing: CreateHikeButton(onPublished: onHikePublished),
          ),
          const SizedBox(height: 20),

          // search bar under the title, filters the cards as you type
          TextField(
            onChanged: provider.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              enabledBorder: _pillBorder(AppColors.border),
              focusedBorder: _pillBorder(Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(height: 16),
          // the difficulty chips under the search bar
          const DifficultyFilterBar(),
          const SizedBox(height: 20),

          // "A good weekend starts here" heading above the cards
          Text('A good weekend starts here', style: text.titleLarge),
          const SizedBox(height: 4),
          Text('Public hikes · Everyone is welcome', style: text.bodyMedium),
          const SizedBox(height: 16),

          // the bottom part, a spinner while loading, an empty message if a chip has no hikes, or the hike cards
          // week 3: or a retry message if the database couldn't load
          // week 4: and a create hike nudge when nobody has posted anything yet
          if (provider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (provider.loadFailed)
            RetryMessage(
              message: 'We couldn\'t load the hikes. Check your connection.',
              onRetry: provider.retry,
            )
          else if (provider.noHikesYet)
            _firstHike(text)
          else if (hikes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                _emptyMessage(provider),
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
            )
          else
            for (final hike in hikes)
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: HikeCard(
                  hike: hike,
                  distance: nearMe.distanceFor(hike),
                  onTap: () => openHikeDetails(context, hike),
                ),
              ),
        ],
      ),
    );
  }

  // week 4: shows when there are no hikes at all, points you to create hike
  Widget _firstHike(TextTheme text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Text('No hikes yet', style: text.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Be the first to post one. Everyone with the app will see it right away.',
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
          const SizedBox(height: 20),
          CreateHikeButton(onPublished: onHikePublished, label: 'Create hike'),
        ],
      ),
    );
  }

  // week 3: the empty message changes with what you're filtering by
  String _emptyMessage(HikesProvider provider) {
    if (provider.isSearching) {
      return 'No hikes match your search. Try other words.';
    }
    if (provider.savedOnly) {
      return 'No saved hikes yet. Tap the bookmark on a hike to save it.';
    }
    return 'No hikes here yet. Try another filter.';
  }

  // makes the search bar a rounded pill shape
  OutlineInputBorder _pillBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(999),
      borderSide: BorderSide(color: color),
    );
  }
}
