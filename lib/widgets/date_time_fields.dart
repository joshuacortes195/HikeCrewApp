import 'package:flutter/material.dart';

import 'labeled_field.dart';

// week 3: the date and time boxes on the create hike form, moved out of the form to keep it short
class DateTimeFields extends StatelessWidget {
  const DateTimeFields({
    super.key,
    required this.date,
    required this.time,
    required this.dateText,
    required this.timeText,
    required this.onDatePicked,
    required this.onTimePicked,
  });

  final DateTime? date; // null until a day is picked
  final TimeOfDay? time;
  // the form owns the text boxes so they get cleaned up with it
  final TextEditingController dateText;
  final TextEditingController timeText;
  final ValueChanged<DateTime> onDatePicked;
  final ValueChanged<TimeOfDay> onTimePicked;

  // the date and time put together, null until both are picked
  DateTime? get _when {
    if (date == null || time == null) return null;
    return DateTime(
      date!.year,
      date!.month,
      date!.day,
      time!.hour,
      time!.minute,
    );
  }

  // opens the calendar popup, past days are greyed out
  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) onDatePicked(picked);
  }

  // opens the clock popup, starts at 8 am since most hikes start early
  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: time ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) onTimePicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // date box, tapping it opens the calendar
        LabeledField(
          label: 'Date',
          hint: 'Pick a day',
          controller: dateText,
          readOnly: true,
          onTap: () => _pickDate(context),
          suffixIcon: const Icon(Icons.calendar_today_outlined),
          validator: (_) => _checkDate(),
        ),
        const SizedBox(height: 16),
        // time box, tapping it opens the clock
        LabeledField(
          label: 'Time',
          hint: 'Pick a start time',
          controller: timeText,
          readOnly: true,
          onTap: () => _pickTime(context),
          suffixIcon: const Icon(Icons.schedule),
          validator: (_) => _checkTime(),
        ),
      ],
    );
  }

  // the date can't be missing or in the past
  String? _checkDate() {
    if (date == null) return 'Pick a date for the hike';
    final now = DateTime.now();
    if (date!.isBefore(DateTime(now.year, now.month, now.day))) {
      return 'That date has already passed';
    }
    return null;
  }

  // the time can't be missing, or already gone if the hike is today
  String? _checkTime() {
    if (time == null) return 'Pick a start time';
    if (_when != null && _when!.isBefore(DateTime.now())) {
      return 'That time has already passed today';
    }
    return null;
  }
}
