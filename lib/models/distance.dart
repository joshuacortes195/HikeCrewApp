import 'dart:math';

import 'hike.dart';

// week 4: how far away hikes are, for the near me chip on all hikes

// miles between two spots on the earth, the haversine formula
double milesBetween(double lat1, double lng1, double lat2, double lng2) {
  const earthMiles = 3958.8;
  double rad(double degrees) => degrees * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      pow(sin(dLat / 2), 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * pow(sin(dLng / 2), 2);
  return earthMiles * 2 * atan2(sqrt(a), sqrt(1 - a));
}

// miles from the phone to a hike, null if the hike has no coordinates
double? milesTo(Hike hike, double lat, double lng) {
  if (!hike.hasCoordinates) return null;
  return milesBetween(lat, lng, hike.latitude!, hike.longitude!);
}

// closest hikes first, hikes without coordinates go to the end in their old order
List<Hike> sortByDistance(List<Hike> hikes, double lat, double lng) {
  final known = hikes.where((h) => h.hasCoordinates).toList()
    ..sort((a, b) => milesTo(a, lat, lng)!.compareTo(milesTo(b, lat, lng)!));
  return [...known, ...hikes.where((h) => !h.hasCoordinates)];
}

// the line on the card, like 12.4 mi away
String distanceLabel(double miles) => '${miles.toStringAsFixed(1)} mi away';
