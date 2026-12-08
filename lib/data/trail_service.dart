import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/trail_estimate.dart';

// week 4: guesses a hike's distance and climb from the meeting spot to the trail
// walking directions come from openstreetmap's free routing server, heights from open-meteo
class TrailService {
  TrailService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 15);
  // the routing server asks every app to say who it is
  static const _headers = {'User-Agent': 'HikeCrew student project'};

  // the round trip guess, null if there's no walking route between the two spots
  Future<TrailEstimate?> estimate({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) async {
    final route = await _walkingRoute(fromLat, fromLng, toLat, toLng);
    if (route == null) return null;
    final heights = await _elevations(samplePoints(route.points));
    return estimateFrom(route, heights);
  }

  // walking directions on trails and paths, with every point along the way
  Future<WalkingRoute?> _walkingRoute(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) async {
    final url = Uri.https(
      'routing.openstreetmap.de',
      '/routed-foot/route/v1/foot/$fromLng,$fromLat;$toLng,$toLat',
      {'overview': 'full', 'geometries': 'geojson'},
    );
    final response = await _client
        .get(url, headers: _headers)
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('walking route failed');
    }
    return WalkingRoute.fromJson(jsonDecode(response.body));
  }

  // the height of each point in one request
  Future<List<double>> _elevations(List<List<double>> points) async {
    final url = Uri.https('api.open-meteo.com', '/v1/elevation', {
      'latitude': points.map((p) => p[0].toStringAsFixed(5)).join(','),
      'longitude': points.map((p) => p[1].toStringAsFixed(5)).join(','),
    });
    final response = await _client.get(url).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('elevation failed');
    }
    return elevationsFromJson(jsonDecode(response.body));
  }
}
