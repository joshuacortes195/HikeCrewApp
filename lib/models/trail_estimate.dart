import 'dart:math';

// week 4: route and heights into miles and feet

// max gap between the meeting spot and trail
const maxOneWayMeters = 25000.0;
// how many heights we ask for
const maxElevationPoints = 100;

// the round trip guess
class TrailEstimate {
  const TrailEstimate({required this.miles, required this.gainFeet});

  final double miles;
  final int gainFeet;

  // miles with one decimal, ready for the distance box
  String get milesText => miles.toStringAsFixed(1);
}

// one walking route, meters and [lat, lng] points
class WalkingRoute {
  const WalkingRoute({required this.meters, required this.points});

  final double meters;
  final List<List<double>> points;

  // first route from the answer, null if none
  // google sends {} when there's no route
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
      // flips [lng, lat] to [lat, lng]
      points: [
        for (final c in coords)
          [((c as List)[1] as num).toDouble(), (c[0] as num).toDouble()],
      ],
    );
  }
}

// evenly spaced points, keeps the first and last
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

// height data is noisy
// so we smooth it and skip tiny wiggles
const minClimbMeters = 10.0;

// adds up the climbs on the way out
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

// each height averages with up to 4 neighbors each side
// short lists stay as they are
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

// full guess, null if the route is too short or long
TrailEstimate? estimateFrom(WalkingRoute route, List<double> elevationsMeters) {
  if (route.meters < 100 || route.meters > maxOneWayMeters) return null;
  final roundTripMiles = route.meters * 2 / 1609.344;
  return TrailEstimate(
    miles: (roundTripMiles * 10).round() / 10,
    gainFeet: climbFeet(elevationsMeters),
  );
}

// reads heights, throws if google said no
List<double> elevationsFromJson(Map<String, dynamic> json) {
  if (json['status'] != 'OK') throw Exception('elevation ${json['status']}');
  final results = json['results'] as List? ?? [];
  return [for (final r in results) ((r as Map)['elevation'] as num).toDouble()];
}
