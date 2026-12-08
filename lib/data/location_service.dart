import 'package:geolocator/geolocator.dart';

// week 4: why near me did or didn't get a location
enum LocationStatus { granted, denied, deniedForever, servicesOff, failed }

// week 4: asks the phone where it is, with geolocator handling the permission popups
class LocationService {
  // checks location is on, asks for permission the first time, then gets one position
  Future<({LocationStatus status, Position? position})> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (status: LocationStatus.servicesOff, position: null);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return (status: LocationStatus.deniedForever, position: null);
      }
      if (permission == LocationPermission.denied) {
        return (status: LocationStatus.denied, position: null);
      }
      // a rough fix is plenty for sorting trailheads, and it's quicker
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (status: LocationStatus.granted, position: position);
    } catch (_) {
      return (status: LocationStatus.failed, position: null);
    }
  }

  // opens the app's settings page, for when permission was turned down for good
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  // opens the phone's location settings, for when location is switched off
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
