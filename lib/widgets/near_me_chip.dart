import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../data/location_service.dart';
import '../providers/near_me_provider.dart';
import '../theme/app_theme.dart';

// week 4: the near me chip on all hikes, sorts the hikes closest first
class NearMeChip extends StatelessWidget {
  const NearMeChip({super.key});

  // turns it on or off, and explains what to do if the location didn't come through
  Future<void> _tap(BuildContext context) async {
    final nearMe = context.read<NearMeProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final problem = await nearMe.toggle();
    if (problem == null) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(_message(problem)),
        // a settings button when there's a setting that fixes it
        action:
            problem == LocationStatus.denied || problem == LocationStatus.failed
            ? null
            : SnackBarAction(
                label: 'Settings',
                onPressed: () => nearMe.openSettings(problem),
              ),
      ),
    );
  }

  // the plain words for each problem
  String _message(LocationStatus problem) {
    switch (problem) {
      case LocationStatus.servicesOff:
        return 'Location is turned off. Turn it on to sort hikes by distance.';
      case LocationStatus.deniedForever:
        return 'Location is blocked for HikeCrew. Allow it in settings to use Near me.';
      case LocationStatus.denied:
        return 'Near me needs your location. Tap it again to allow it.';
      default:
        return 'Couldn\'t find your location. Try again in a moment.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final nearMe = context.watch<NearMeProvider>();
    final on = nearMe.isOn;

    return ChoiceChip(
      // small spinner while the phone finds itself, otherwise the pin
      avatar: nearMe.isBusy
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              Icons.near_me,
              size: 18,
              color: on ? AppColors.white : AppColors.darkGreen,
            ),
      label: const Text('Near me'),
      selected: on,
      showCheckmark: false,
      onSelected: nearMe.isBusy ? null : (_) => _tap(context),
      labelStyle: GoogleFonts.inter(
        fontWeight: FontWeight.w600,
        color: on ? AppColors.white : AppColors.darkGreen,
      ),
    );
  }
}
