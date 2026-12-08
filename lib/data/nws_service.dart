import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/nws.dart';

// week 4: talks to the national weather service at api.weather.gov, free with no key
// it only covers the united states, so a spot anywhere else gets no answer
class NwsService {
  NwsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 10);
  // nws asks every app to say who it is, no personal email in here
  static const _headers = {
    'User-Agent': 'HikeCrew student project',
    'Accept': 'application/geo+json',
  };

  // nws wants at most 4 decimals in a coordinate
  String _point(double lat, double lng) =>
      '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

  // gets one answer and reads the json, throws if it didn't work
  Future<Map<String, dynamic>> _get(Uri url) async {
    final response = await _client
        .get(url, headers: _headers)
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw NwsException(response.statusCode);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // looks up the spot, hands back the hourly forecast link
  // throws with 404 when the spot is outside the us
  Future<String> hourlyLink(double lat, double lng) async {
    final json = await _get(
      Uri.https('api.weather.gov', '/points/${_point(lat, lng)}'),
    );
    final link = hourlyLinkFromPoint(json);
    if (link == null) throw NwsException(0);
    return link;
  }

  // looks up active alerts for the hike coordinates
  Future<List<NwsAlert>> activeAlerts(double lat, double lng) async {
    final json = await _get(
      Uri.https('api.weather.gov', '/alerts/active', {
        'point': _point(lat, lng),
      }),
    );
    return NwsAlert.listFromJson(json);
  }

  // the hour by hour forecast from the link the points lookup gave us
  Future<List<NwsPeriod>> hourly(String link) async {
    return NwsPeriod.listFromJson(await _get(Uri.parse(link)));
  }
}

// week 4: nws said no, the status code tells us why, 404 means outside the us
class NwsException implements Exception {
  NwsException(this.statusCode);
  final int statusCode;
}
