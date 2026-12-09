import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/places_service.dart';
import '../data/trail_service.dart';
import '../models/date_text.dart';
import '../models/hike.dart';
import '../models/place.dart';
import '../providers/hikes_provider.dart';
import '../providers/trail_plan_provider.dart';
import '../widgets/cancel_hike_button.dart';
import '../widgets/form_header.dart';
import '../widgets/hike_form_fields.dart';

// week 4: opens manage hike, same form filled in
Future<void> openManageHike(BuildContext context, Hike hike) async {
  final messenger = ScaffoldMessenger.of(context);
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => CreateHikeScreen(editing: hike)),
  );
  if (saved == true) {
    messenger.showSnackBar(const SnackBar(content: Text('Changes saved.')));
  }
}

// week 2: create hike form
// week 4: also manage hike when given a hike
class CreateHikeScreen extends StatefulWidget {
  const CreateHikeScreen({super.key, this.editing});

  final Hike? editing; // null for a brand new hike

  @override
  State<CreateHikeScreen> createState() => _CreateHikeScreenState();
}

class _CreateHikeScreenState extends State<CreateHikeScreen> {
  final _formKey = GlobalKey<FormState>();
  // week 4: the trail, also the hike name
  final _trail = TextEditingController();
  final _place = TextEditingController();
  // week 4: the plan text for details
  final _plan = TextEditingController();
  final _dateText = TextEditingController();
  final _timeText = TextEditingController();
  final _miles = TextEditingController();
  final _feet = TextEditingController();
  // week 4: trail and meeting spot search plus the guess
  late final TrailPlanProvider _trailPlan;

  DateTime? _date;
  TimeOfDay? _time;
  CellService _service = CellService.limited;
  bool _publishing = false; // week 3: true while we look up the place and save
  Object? _lastGuess; // week 4: the guess already put in the boxes

  bool get _isEditing => widget.editing != null;

  // redraws the pill when miles or gain change
  // week 4: fills the form for manage hike
  @override
  void initState() {
    super.initState();
    _miles.addListener(() => setState(() {}));
    _feet.addListener(() => setState(() {}));
    final hike = widget.editing;
    _trailPlan = TrailPlanProvider(
      PlacesService(),
      TrailService(),
      spot: PlaceDetails.savedOn(hike),
    );
    _trailPlan.addListener(_fromPlan);
    if (hike != null) _fillIn(hike);
  }

  // week 4: copies the picked spot and guessed numbers in
  void _fromPlan() {
    final spot = _trailPlan.spot.picked;
    if (spot != null && _place.text != spot.name) _place.text = spot.name;
    final guess = _trailPlan.estimate;
    if (guess == null || identical(guess, _lastGuess)) return;
    _lastGuess = guess;
    _miles.text = guess.milesText;
    _feet.text = '${guess.gainFeet}';
  }

  // week 4: fills every box for manage hike
  void _fillIn(Hike hike) {
    _trail.text = hike.title;
    _place.text = hike.spotName;
    _plan.text = hike.planText;
    _miles.text = hike.milesText;
    _feet.text = '${hike.elevationGainFeet}';
    _service = hike.cellService;
    _setDate(hike.dateTime);
    _setTime(TimeOfDay.fromDateTime(hike.dateTime));
  }

  // cleans up the boxes
  @override
  void dispose() {
    final boxes = [_trail, _place, _plan, _dateText, _timeText, _miles, _feet];
    for (final box in boxes) {
      box.dispose();
    }
    _trailPlan.dispose();
    super.dispose();
  }

  // date and time together, null until both are set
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

  // week 3: date picker result
  void _setDate(DateTime picked) {
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day);
      _dateText.text = longDate(picked);
    });
  }

  // week 3: time picker result
  void _setTime(TimeOfDay picked) {
    setState(() {
      _time = picked;
      _timeText.text = timeText(
        DateTime(2000, 1, 1, picked.hour, picked.minute),
      );
    });
  }

  // week 4: builds the hike from the form
  Hike _fromForm(HikesProvider hikes) {
    final spot = _trailPlan.spot.picked;
    final plan = _plan.text.trim();
    final old = widget.editing;
    return Hike(
      id: old?.id ?? '', // firestore picks the id for a new hike
      hostId: old?.hostId ?? hikes.userId ?? '',
      hostName: old?.hostName ?? hikes.userName,
      title: _trail.text.trim(),
      trailName: _trail.text.trim(),
      location: _place.text.trim(),
      dateTime: _when!,
      miles: double.parse(_miles.text.trim()),
      elevationGainFeet: int.parse(_feet.text.trim()),
      cellService: _service,
      planText: plan.isEmpty
          ? 'A new hike from the crew. Bring water, layers and good shoes.'
          : plan,
      participantIds: old?.participantIds ?? const [],
      participantNames: old?.participantNames ?? const {},
      placeId: spot?.placeId,
      trailPlaceId: _trailId(old),
      placeName: spot?.name ?? '',
      formattedAddress: spot?.address ?? '',
      latitude: spot?.latitude,
      longitude: spot?.longitude,
    );
  }

  // week 4: the trail's place id, or the old one if unchanged
  String? _trailId(Hike? old) {
    final picked = _trailPlan.trail.picked;
    if (picked != null) return picked.placeId;
    return old != null && _trail.text.trim() == old.title
        ? old.trailPlaceId
        : null;
  }

  // checks the form, saves, closes
  // week 4: new hike or manage hike save
  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    final hikes = context.read<HikesProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _publishing = true);

    final hike = _fromForm(hikes);
    final worked = _isEditing
        ? await hikes.updateHike(hike)
        : await hikes.addHike(hike) != null;
    if (!mounted) return;
    // week 4: save failed, stay on the form
    if (!worked) {
      setState(() => _publishing = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Couldn\'t save. Check your connection.')),
      );
      return;
    }
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // top bar with the back arrow
      appBar: AppBar(),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            // small orange label and the big title
            FormHeader(editing: _isEditing),
            const SizedBox(height: 24),

            // week 4: every form box
            HikeFormFields(
              plan: _trailPlan,
              trail: _trail,
              place: _place,
              planText: _plan,
              dateText: _dateText,
              timeText: _timeText,
              miles: _miles,
              feet: _feet,
              date: _date,
              time: _time,
              service: _service,
              onDatePicked: _setDate,
              onTimePicked: _setTime,
              onServiceChanged: (picked) => setState(() => _service = picked),
              onTrailPicked: _trailPlan.trailPicked,
              onSpotPicked: _trailPlan.spotPicked,
              onNearbyChosen: _trailPlan.nearbyChosen,
            ),
            const SizedBox(height: 28),

            // big green publish button
            // week 4: says save changes on manage hike
            FilledButton(
              onPressed: _publishing ? null : _publish,
              child: Text(_buttonText),
            ),

            // week 4: the host can cancel from manage hike
            if (_isEditing) ...[
              const SizedBox(height: 12),
              CancelHikeButton(hike: widget.editing!),
            ],
          ],
        ),
      ),
    );
  }

  // the words on the big button
  String get _buttonText {
    if (_publishing) return 'Saving...';
    return _isEditing ? 'Save changes' : 'Publish hike';
  }
}
