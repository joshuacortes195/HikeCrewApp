import 'dart:math';

// week 4: turns a walking route and its elevations into the miles and feet for the create hike form
// the route comes from google's routes api and the heights from google's elevation api

// how far apart the meeting spot and trail can be before the guess stops making sense
const maxOneWayMeters = 25000.0;
// how many heights we ask for, one elevation request covers them all
const maxElevationPoints = 100;

// the guess itself, a round trip from the meeting spot to the trail and back
class TrailEstimate {
  const TrailEstimate({required this.miles, required this.gainFeet});

  final double miles;
  final int gainFeet;

  // miles with one decimal, ready for the distance box
  String get milesText => miles.toStringAsFixed(1);
}

// one walking route, its length in meters and the points along it as [lat, lng]
class WalkingRoute {
  const WalkingRoute({required this.meters, required this.points});

  final double meters;
  final List<List<double>> points;

  // reads the first route out of the routes api answer, null if there isn't one
  // google sends back an empty answer when it can't find a walking route
  static WalkingRoute? fromJson(Map<String, dynamic> json) {
    final routes = json['routes'] as List? ?? [];
    if (routes.isEmpty) return null;
    final route = routes.first as Map;
    final line = (route['polyline'] as Map?)?['geoJsonLinestring'] as Map?;
    final coords = line?['coordinates'] as List? ?? [];
    final meters = route['distanceMeters'] as num?;
    if (meters == null || coords.isEmpty) return null;
    return WalkingRoute(
      meters: meters.toDouble(),
      // the answer lists points as [lng, lat], we flip them to [lat, lng]
      points: [
        for (final c in coords)
          [((c as List)[1] as num).toDouble(), (c[0] as num).toDouble()],
      ],
    );
  }
}

// picks evenly spaced points along the route, always keeping the first and last
List<List<double>> samplePoints(
  List<List<double>> points, [
  int max = maxElevationPoints,
]) {
  if (points.length <= max) return points;
  return [
    for (var i = 0; i < max; i++)
      points[(i * (points.length - 1) / (max - 1)).round()],
  ];
}

// height data has some noise, so a winding path can jump up and down a little
// we smooth it out and ignore wiggles smaller than this before adding up the climbs
const minClimbMeters = 10.0;

// adds up every real climb along the way out, downhill bits don't count
int climbFeet(List<double> elevationsMeters) {
  final heights = smoothHeights(elevationsMeters);
  if (heights.isEmpty) return 0;
  var meters = 0.0;
  var last = heights.first; // the height we last counted from
  for (final h in heights.skip(1)) {
    if (h - last >= minClimbMeters) {
      meters += h - last;
      last = h;
    } else if (last - h >= minClimbMeters) {
      last = h; // a real drop, start counting the next climb from here
    }
  }
  return (meters * 3.28084).round();
}

// each height becomes the average of itself and up to 4 neighbors on each side
// short lists are left alone since there's nothing to smooth
List<double> smoothHeights(List<double> heights) {
  final reach = min(4, heights.length ~/ 20);
  return [
    for (var i = 0; i < heights.length; i++)
      _average(
        heights.sublist(max(0, i - reach), min(heights.length, i + reach + 1)),
      ),
  ];
}

double _average(List<double> values) =>
    values.reduce((a, b) => a + b) / values.length;

// the full guess, null when the route is too short or too long to be a real hike
TrailEstimate? estimateFrom(WalkingRoute route, List<double> elevationsMeters) {
  if (route.meters < 100 || route.meters > maxOneWayMeters) return null;
  final roundTripMiles = route.meters * 2 / 1609.344;
  return TrailEstimate(
    miles: (roundTripMiles * 10).round() / 10,
    gainFeet: climbFeet(elevationsMeters),
  );
}

// reads the heights out of google's elevation answer, throws if google said no
List<double> elevationsFromJson(Map<String, dynamic> json) {
  if (json['status'] != 'OK') throw Exception('elevation ${json['status']}');
  final results = json['results'] as List? ?? [];
  return [for (final r in results) ((r as Map)['elevation'] as num).toDouble()];
}
