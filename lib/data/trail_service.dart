import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/trail_estimate.dart';

// week 4: guesses a hike's distance and climb from the meeting spot to the trail
// walking directions come from google's routes api and the heights from google's elevation api
// both use the same google key as places
class TrailService {
  TrailService({http.Client? client, String? key})
    : _client = client ?? http.Client(),
      _key = key ?? _envKey;

  final http.Client _client;
  final String _key;
  static const _envKey = String.fromEnvironment('PLACES_API_KEY');
  static const _timeout = Duration(seconds: 15);

  // the round trip guess, null if there's no walking route between the two spots
  Future<TrailEstimate?> estimate({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) async {
    if (_key.isEmpty) return null; // no key, the host types the numbers
    final route = await _walkingRoute(fromLat, fromLng, toLat, toLng);
    if (route == null) return null;
    final heights = await _elevations(samplePoints(route.points));
    return estimateFrom(route, heights);
  }

  // walking directions, with every point along the way
  // the field mask asks for just the length and the line so it stays in the cheapest tier
  Future<WalkingRoute?> _walkingRoute(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) async {
    Map<String, dynamic> spot(double lat, double lng) => {
      'location': {
        'latLng': {'latitude': lat, 'longitude': lng},
      },
    };
    final response = await _client
        .post(
          Uri.https('routes.googleapis.com', '/directions/v2:computeRoutes'),
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': _key,
            'X-Goog-FieldMask':
                'routes.distanceMeters,routes.polyline.geoJsonLinestring',
          },
          body: jsonEncode({
            'origin': spot(fromLat, fromLng),
            'destination': spot(toLat, toLng),
            'travelMode': 'WALK',
            // plain [lng, lat] points instead of google's squashed polyline text
            'polylineEncoding': 'GEO_JSON_LINESTRING',
          }),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('walking route failed');
    }
    return WalkingRoute.fromJson(jsonDecode(response.body));
  }

  // the height of each point in one request
  // this api only takes the key in the link, so the link never gets printed or logged
  Future<List<double>> _elevations(List<List<double>> points) async {
    final url = Uri.https('maps.googleapis.com', '/maps/api/elevation/json', {
      'locations': points
          .map((p) => '${p[0].toStringAsFixed(5)},${p[1].toStringAsFixed(5)}')
          .join('|'),
      'key': _key,
    });
    final response = await _client.get(url).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('elevation failed');
    }
    return elevationsFromJson(jsonDecode(response.body));
  }
}
