import 'package:flutter/foundation.dart';

import '../data/places_service.dart';
import '../data/trail_service.dart';
import '../models/place.dart';
import '../models/trail_estimate.dart';
import 'place_search_provider.dart';

// week 4: the trail and meeting spot boxes
// picking a trail finds parking and guesses miles and climb
class TrailPlanProvider extends ChangeNotifier {
  TrailPlanProvider(this._places, this._trails, {PlaceDetails? spot})
    : trail = PlaceSearchProvider(_places),
      spot = PlaceSearchProvider(_places, picked: spot);

  final PlacesService _places;
  final TrailService _trails;
  // the trail box and the meeting spot box
  final PlaceSearchProvider trail;
  final PlaceSearchProvider spot;

  List<PlaceDetails> _nearby = [];
  bool _estimating = false;
  TrailEstimate? _estimate;
  bool _estimateFailed = false;
  int _requestNumber = 0; // so an old guess can't replace a newer one

  List<PlaceDetails> get nearby => _nearby;
  bool get estimating => _estimating;
  TrailEstimate? get estimate => _estimate;
  bool get estimateFailed => _estimateFailed;

  // after a trail pick, the nearest parking becomes the meeting spot
  // no parking nearby means meet at the trail
  Future<void> trailPicked() async {
    final picked = trail.picked;
    if (picked == null) return;
    try {
      _nearby = await _places.nearbyParking(picked.latitude, picked.longitude);
    } catch (_) {
      _nearby = [];
    }
    spot.choose(_nearby.isNotEmpty ? _nearby.first : picked);
    await _guess();
  }

  // tapping a nearby lot
  Future<void> nearbyChosen(PlaceDetails place) async {
    spot.choose(place);
    await _guess();
  }

  // after a meeting spot pick, guesses from there
  Future<void> spotPicked() => _guess();

  // round trip guess, needs both picked
  Future<void> _guess() async {
    final from = spot.picked;
    final to = trail.picked;
    if (from == null || to == null) return;
    final request = ++_requestNumber;
    _estimating = true;
    _estimate = null;
    _estimateFailed = false;
    notifyListeners();

    TrailEstimate? result;
    try {
      result = await _trails.estimate(
        fromLat: from.latitude,
        fromLng: from.longitude,
        toLat: to.latitude,
        toLng: to.longitude,
      );
    } catch (_) {
      result = null;
    }
    if (request != _requestNumber) return;
    _estimate = result;
    _estimateFailed = result == null;
    _estimating = false;
    notifyListeners();
  }

  // closes both boxes with the form
  @override
  void dispose() {
    trail.dispose();
    spot.dispose();
    super.dispose();
  }
}
