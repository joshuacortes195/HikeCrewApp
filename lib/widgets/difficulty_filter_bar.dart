import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/hike.dart';
import '../providers/hikes_provider.dart';
import '../theme/app_theme.dart';
import 'near_me_chip.dart';

// the difficulty chips on all hikes
// week 3: plus a saved chip
// week 4: and a near me chip that sorts by distance
class DifficultyFilterBar extends StatelessWidget {
  const DifficultyFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HikesProvider>();
    // null is all hikes, then each difficulty
    final options = <Difficulty?>[null, ...Difficulty.values];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _chip(provider, option),
            ),
          // week 3: the saved chip
          ChoiceChip(
            avatar: Icon(
              Icons.bookmark,
              size: 18,
              color: provider.savedOnly ? AppColors.white : AppColors.darkGreen,
            ),
            label: const Text('Saved'),
            selected: provider.savedOnly,
            showCheckmark: false,
            onSelected: (_) => provider.showSaved(),
            labelStyle: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              color: provider.savedOnly ? AppColors.white : AppColors.darkGreen,
            ),
          ),
          const SizedBox(width: 8),
          const NearMeChip(),
        ],
      ),
    );
  }

  // one chip, dark green when picked
  Widget _chip(HikesProvider provider, Difficulty? option) {
    final selected =
        !provider.savedOnly && provider.selectedDifficulty == option;

    return ChoiceChip(
      label: Text(option?.label ?? 'All hikes'),
      selected: selected,
      onSelected: (_) => provider.selectDifficulty(option),
      labelStyle: GoogleFonts.inter(
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.white : AppColors.darkGreen,
      ),
    );
  }
}
