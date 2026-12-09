import 'package:geolocator/geolocator.dart';

// week 4: why near me did or didn't get a location
enum LocationStatus { granted, denied, deniedForever, servicesOff, failed }

// week 4: gets the phone's location with geolocator
class LocationService {
  // checks location is on, asks permission, gets a position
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
      // a rough fix is fine for sorting and it's faster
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

  // opens app settings if permission was denied for good
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  // opens location settings if it's off
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
