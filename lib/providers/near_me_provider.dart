import 'package:flutter/foundation.dart';

import '../data/location_service.dart';
import '../models/distance.dart';
import '../models/hike.dart';

// week 4: near me chip, your location and distance sort
class NearMeProvider extends ChangeNotifier {
  NearMeProvider(this._location);

  final LocationService _location;
  bool _on = false;
  bool _busy = false; // true while we wait for the phone's location
  double? _lat;
  double? _lng;

  bool get isOn => _on;
  bool get isBusy => _busy;

  // chip tap, turning it on asks for location
  // returns why it failed, or null
  Future<LocationStatus?> toggle() async {
    if (_on) {
      _on = false;
      notifyListeners();
      return null;
    }
    _busy = true;
    notifyListeners();
    final result = await _location.current();
    _busy = false;
    // the chip only turns on with a real location
    if (result.status == LocationStatus.granted) {
      _on = true;
      _lat = result.position!.latitude;
      _lng = result.position!.longitude;
    }
    notifyListeners();
    return result.status == LocationStatus.granted ? null : result.status;
  }

  // closest first when on, untouched when off
  List<Hike> sorted(List<Hike> hikes) {
    if (!_on || _lat == null) return hikes;
    return sortByDistance(hikes, _lat!, _lng!);
  }

  // "12.4 mi away", null if off or no coordinates
  String? distanceFor(Hike hike) {
    if (!_on || _lat == null) return null;
    final miles = milesTo(hike, _lat!, _lng!);
    return miles == null ? null : distanceLabel(miles);
  }

  // settings button, picks the right page
  Future<void> openSettings(LocationStatus status) {
    return status == LocationStatus.servicesOff
        ? _location.openLocationSettings()
        : _location.openAppSettings();
  }
}
