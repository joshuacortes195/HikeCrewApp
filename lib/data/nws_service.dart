import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/nws.dart';

// week 4: national weather service, free, no key
// us only
class NwsService {
  NwsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 10);
  // nws wants every app to say who it is
  static const _headers = {
    'User-Agent': 'HikeCrew student project',
    'Accept': 'application/geo+json',
  };

  // nws wants at most 4 decimals in a coordinate
  String _point(double lat, double lng) =>
      '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

  // gets one response, throws if it failed
  Future<Map<String, dynamic>> _get(Uri url) async {
    final response = await _client
        .get(url, headers: _headers)
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw NwsException(response.statusCode);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  // finds the hourly forecast link for a spot
  // 404 means outside the us
  Future<String> hourlyLink(double lat, double lng) async {
    final json = await _get(
      Uri.https('api.weather.gov', '/points/${_point(lat, lng)}'),
    );
    final link = hourlyLinkFromPoint(json);
    if (link == null) throw NwsException(0);
    return link;
  }

  // active alerts for the hike spot
  Future<List<NwsAlert>> activeAlerts(double lat, double lng) async {
    final json = await _get(
      Uri.https('api.weather.gov', '/alerts/active', {
        'point': _point(lat, lng),
      }),
    );
    return NwsAlert.listFromJson(json);
  }

  // the hourly forecast from that link
  Future<List<NwsPeriod>> hourly(String link) async {
    return NwsPeriod.listFromJson(await _get(Uri.parse(link)));
  }
}

// week 4: nws error, 404 means outside the us
class NwsException implements Exception {
  NwsException(this.statusCode);
  final int statusCode;
}
