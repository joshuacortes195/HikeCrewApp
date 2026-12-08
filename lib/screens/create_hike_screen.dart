import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/places_service.dart';
import '../models/date_text.dart';
import '../models/hike.dart';
import '../providers/hikes_provider.dart';
import '../providers/place_search_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/cell_service_picker.dart';
import '../widgets/date_time_fields.dart';
import '../widgets/difficulty_card.dart';
import '../widgets/distance_fields.dart';
import '../widgets/labeled_field.dart';
import '../widgets/place_search_field.dart';

// week 2: create hike form, opens from the plus button on all hikes and my hikes
class CreateHikeScreen extends StatefulWidget {
  const CreateHikeScreen({super.key});

  @override
  State<CreateHikeScreen> createState() => _CreateHikeScreenState();
}

class _CreateHikeScreenState extends State<CreateHikeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _place = TextEditingController();
  // week 4: what the crew should know, shows under "The plan" on details
  final _plan = TextEditingController();
  final _dateText = TextEditingController();
  final _timeText = TextEditingController();
  final _miles = TextEditingController();
  final _feet = TextEditingController();

  DateTime? _date;
  TimeOfDay? _time;
  CellService _service = CellService.limited;
  bool _publishing = false; // week 3: true while we look up the place and save
  // week 4: runs the google places search under the meeting spot box
  final _search = PlaceSearchProvider(PlacesService());

  // redraws the difficulty pill every time you type in miles or gain
  @override
  void initState() {
    super.initState();
    _miles.addListener(() => setState(() {}));
    _feet.addListener(() => setState(() {}));
  }

  // cleans up all the text boxes when you leave the form
  @override
  void dispose() {
    for (final c in [
      _title,
      _place,
      _plan,
      _dateText,
      _timeText,
      _miles,
      _feet,
    ]) {
      c.dispose();
    }
    _search.dispose();
    super.dispose();
  }

  // the date and time put together, null until both are picked
  DateTime? get _when {
    if (_date == null || _time == null) return null;
    return DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
  }

  // week 3: the date picker in date_time_fields hands the day back here
  void _setDate(DateTime picked) {
    setState(() {
      _date = picked;
      _dateText.text = longDate(picked);
    });
  }

  // week 3: same for the time picker
  void _setTime(TimeOfDay picked) {
    setState(() {
      _time = picked;
      _timeText.text = timeText(
        DateTime(2000, 1, 1, picked.hour, picked.minute),
      );
    });
  }

  // checks every box, and if it all looks good adds the hike and closes the form
  // week 3: looks up the town's coordinates first, if that fails the hike still publishes without weather
  // week 4: saves to firestore, the provider makes you the host and first one going
  // the place picked from google places brings its name, address and coordinates, a typed spot has none
  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    final hikes = context.read<HikesProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _publishing = true);

    final spot = _search.picked;
    final plan = _plan.text.trim();
    final hike = Hike(
      id: '', // firestore picks the id
      hostId: hikes.userId ?? '',
      hostName: hikes.userName,
      title: _title.text.trim(),
      trailName: _title.text.trim(),
      location: _place.text.trim(),
      dateTime: _when!,
      miles: double.parse(_miles.text.trim()),
      elevationGainFeet: int.parse(_feet.text.trim()),
      cellService: _service,
      planText: plan.isEmpty
          ? 'A new hike from the crew. Bring water, layers and good shoes.'
          : plan,
      participantIds: const [],
      participantNames: const {},
      placeId: spot?.placeId,
      placeName: spot?.name ?? '',
      formattedAddress: spot?.address ?? '',
      latitude: spot?.latitude,
      longitude: spot?.longitude,
    );
    final id = await hikes.addHike(hike);
    if (!mounted) return;
    // week 4: couldn't save, stay on the form so nothing typed is lost
    if (id == null) {
      setState(() => _publishing = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Couldn\'t publish. Check your connection.'),
        ),
      );
      return;
    }
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      // top bar with just the back arrow
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            // small orange "PLAN AN ADVENTURE" label and the big title
            Text(
              'PLAN AN ADVENTURE',
              style: text.labelLarge?.copyWith(
                color: AppColors.orange,
                fontSize: 13,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Text('Create hike', style: text.headlineLarge),
            const SizedBox(height: 24),

            // title and meeting spot, both required
            LabeledField(
              label: 'Hike title',
              controller: _title,
              validator: (v) => _required(v, 'Give your hike a title'),
            ),
            const SizedBox(height: 16),
            // week 4: the meeting spot is a google places search now
            ChangeNotifierProvider.value(
              value: _search,
              child: PlaceSearchField(controller: _place),
            ),
            const SizedBox(height: 16),

            // date and time boxes, tapping them opens the pickers
            DateTimeFields(
              date: _date,
              time: _time,
              dateText: _dateText,
              timeText: _timeText,
              onDatePicked: _setDate,
              onTimePicked: _setTime,
            ),
            const SizedBox(height: 16),

            // miles and elevation side by side, both have to be numbers
            DistanceFields(
              miles: _miles,
              feet: _feet,
              milesValid: _parsedMiles != null,
              feetValid: _parsedFeet != null,
            ),
            const SizedBox(height: 20),

            // none, limited or good picker for cell service
            CellServicePicker(
              selected: _service,
              onChanged: (picked) => setState(() => _service = picked),
            ),
            const SizedBox(height: 24),

            // week 4: the plan, optional, a friendly default fills in if it's left empty
            LabeledField(label: 'The plan', controller: _plan, maxLines: 3),
            const SizedBox(height: 24),

            // lime difficulty card that updates as you type
            DifficultyCard(miles: _parsedMiles, feet: _parsedFeet),
            const SizedBox(height: 28),

            // big green publish button at the bottom of the form
            // week 3: greyed out with "Publishing..." while we look up the place
            FilledButton(
              onPressed: _publishing ? null : _publish,
              child: Text(_publishing ? 'Publishing...' : 'Publish hike'),
            ),
          ],
        ),
      ),
    );
  }

  // the miles and feet as real numbers, null if the box is empty or not a number
  double? get _parsedMiles {
    final miles = double.tryParse(_miles.text.trim());
    return miles != null && miles > 0 ? miles : null;
  }

  int? get _parsedFeet {
    final feet = int.tryParse(_feet.text.trim());
    return feet != null && feet >= 0 ? feet : null;
  }

  // shows the message under a box if it's left empty
  String? _required(String? value, String message) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }
}
