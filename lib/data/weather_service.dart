import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../models/forecast.dart';

// week 3: talks to open-meteo over the internet, the forecast for the weather card and the place lookup for new hikes
// open-meteo is free and needs no api key
class WeatherService {
  static const _timeout = Duration(seconds: 10);

  // gets the forecast for one day at one spot, in fahrenheit and mph
  Future<DayForecast> fetchForecast(
    double latitude,
    double longitude,
    DateTime day,
  ) async {
    final date = DateFormat('yyyy-MM-dd').format(day);
    final url = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_probability_max,wind_speed_10m_max',
      'temperature_unit': 'fahrenheit',
      'wind_speed_unit': 'mph',
      'timezone': 'auto',
      'start_date': date,
      'end_date': date,
    });
    final response = await http.get(url).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('forecast request failed');
    }
    return DayForecast.fromJson(jsonDecode(response.body));
  }

  // finds the coordinates for a place like "Topanga, CA" when you publish a hike, null if it can't
  Future<({double latitude, double longitude})?> findCoordinates(
    String place,
  ) async {
    // tries the whole thing first, then just the town before the comma
    final names = {place.trim(), place.split(',').first.trim()};
    for (final name in names) {
      if (name.isEmpty) continue;
      try {
        final found = await _lookUp(name);
        if (found != null) return found;
      } catch (_) {
        // no internet or a bad answer, the hike still publishes without weather
      }
    }
    return null;
  }

  // one search on the open-meteo geocoding api, takes the top result
  Future<({double latitude, double longitude})?> _lookUp(String name) async {
    final url = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name,
      'count': '1',
    });
    final response = await http.get(url).timeout(_timeout);
    if (response.statusCode != 200) return null;
    final results = jsonDecode(response.body)['results'] as List?;
    if (results == null || results.isEmpty) return null;
    final top = results.first as Map<String, dynamic>;
    return (
      latitude: (top['latitude'] as num).toDouble(),
      longitude: (top['longitude'] as num).toDouble(),
    );
  }
}
