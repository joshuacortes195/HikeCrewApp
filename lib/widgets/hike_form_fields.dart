import 'package:flutter/material.dart';

import '../models/hike.dart';
import '../models/place.dart';
import '../providers/trail_plan_provider.dart';
import 'cell_service_picker.dart';
import 'date_time_fields.dart';
import 'difficulty_card.dart';
import 'distance_fields.dart';
import 'labeled_field.dart';
import 'nearby_spots.dart';
import 'place_search_field.dart';
import 'trail_estimate_note.dart';

// week 4: all the form boxes, own file now
// the screen owns the boxes, this lays them out
class HikeFormFields extends StatelessWidget {
  const HikeFormFields({
    super.key,
    required this.plan,
    required this.trail,
    required this.place,
    required this.planText,
    required this.dateText,
    required this.timeText,
    required this.miles,
    required this.feet,
    required this.date,
    required this.time,
    required this.service,
    required this.onDatePicked,
    required this.onTimePicked,
    required this.onServiceChanged,
    required this.onTrailPicked,
    required this.onSpotPicked,
    required this.onNearbyChosen,
  });

  final TrailPlanProvider
  plan; // runs both place searches and the distance guess
  final TextEditingController trail;
  final TextEditingController place;
  final TextEditingController planText;
  final TextEditingController dateText;
  final TextEditingController timeText;
  final TextEditingController miles;
  final TextEditingController feet;
  final DateTime? date;
  final TimeOfDay? time;
  final CellService service;
  final ValueChanged<DateTime> onDatePicked;
  final ValueChanged<TimeOfDay> onTimePicked;
  final ValueChanged<CellService> onServiceChanged;
  final VoidCallback onTrailPicked; // a trail was picked, fill in the rest
  final VoidCallback
  onSpotPicked; // the meeting spot changed, guess the miles again
  final ValueChanged<PlaceDetails>
  onNearbyChosen; // one of the close parking lots was tapped

  // miles and feet as numbers, null if invalid
  double? get _parsedMiles {
    final value = double.tryParse(miles.text.trim());
    return value != null && value > 0 ? value : null;
  }

  int? get _parsedFeet {
    final value = int.tryParse(feet.text.trim());
    return value != null && value >= 0 ? value : null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // week 4: trail box, fills in the spot, miles and climb
        PlaceSearchField(
          search: plan.trail,
          controller: trail,
          label: 'Trail or peak',
          hint: 'Like Mt Rubidoux',
          icon: Icons.terrain_outlined,
          emptyMessage: 'Pick the trail you\'re hiking',
          onPicked: onTrailPicked,
        ),
        const SizedBox(height: 16),
        // week 4: meeting spot is a places search
        // closest parking is picked, other lots to tap
        PlaceSearchField(
          search: plan.spot,
          controller: place,
          label: 'Meeting spot',
          emptyMessage: 'Add where the crew should meet',
          onPicked: onSpotPicked,
        ),
        NearbySpots(plan: plan, onChosen: onNearbyChosen),
        const SizedBox(height: 16),

        // date and time boxes
        DateTimeFields(
          date: date,
          time: time,
          dateText: dateText,
          timeText: timeText,
          onDatePicked: onDatePicked,
          onTimePicked: onTimePicked,
        ),
        const SizedBox(height: 16),

        // miles and gain, must be numbers
        DistanceFields(
          miles: miles,
          feet: feet,
          milesValid: _parsedMiles != null,
          feetValid: _parsedFeet != null,
        ),
        // week 4: note about the guessed numbers
        TrailEstimateNote(plan: plan),
        const SizedBox(height: 20),

        // cell service picker
        CellServicePicker(selected: service, onChanged: onServiceChanged),
        const SizedBox(height: 24),

        // week 4: the plan, optional, has a default
        LabeledField(label: 'The plan', controller: planText, maxLines: 3),
        const SizedBox(height: 24),

        // difficulty card, updates as you type
        DifficultyCard(miles: _parsedMiles, feet: _parsedFeet),
      ],
    );
  }
}
