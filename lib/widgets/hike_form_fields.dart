import 'package:flutter/material.dart';

import '../models/hike.dart';
import 'cell_service_picker.dart';
import 'date_time_fields.dart';
import 'difficulty_card.dart';
import 'distance_fields.dart';
import 'labeled_field.dart';
import 'place_search_field.dart';

// week 4: every box on the create hike and manage hike forms, moved out of the screen to keep it short
// the screen owns the text boxes and picks, this just lays them out
class HikeFormFields extends StatelessWidget {
  const HikeFormFields({
    super.key,
    required this.title,
    required this.place,
    required this.plan,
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
  });

  final TextEditingController title;
  final TextEditingController place;
  final TextEditingController plan;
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

  // the miles and feet as real numbers, null if the box is empty or not a number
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
        // title and meeting spot, both required
        LabeledField(
          label: 'Hike title',
          controller: title,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Give your hike a title' : null,
        ),
        const SizedBox(height: 16),
        // week 4: the meeting spot is a google places search now
        PlaceSearchField(controller: place),
        const SizedBox(height: 16),

        // date and time boxes, tapping them opens the pickers
        DateTimeFields(
          date: date,
          time: time,
          dateText: dateText,
          timeText: timeText,
          onDatePicked: onDatePicked,
          onTimePicked: onTimePicked,
        ),
        const SizedBox(height: 16),

        // miles and elevation side by side, both have to be numbers
        DistanceFields(
          miles: miles,
          feet: feet,
          milesValid: _parsedMiles != null,
          feetValid: _parsedFeet != null,
        ),
        const SizedBox(height: 20),

        // none, limited or good picker for cell service
        CellServicePicker(selected: service, onChanged: onServiceChanged),
        const SizedBox(height: 24),

        // week 4: the plan, optional, a friendly default fills in if it's left empty
        LabeledField(label: 'The plan', controller: plan, maxLines: 3),
        const SizedBox(height: 24),

        // lime difficulty card that updates as you type
        DifficultyCard(miles: _parsedMiles, feet: _parsedFeet),
      ],
    );
  }
}
