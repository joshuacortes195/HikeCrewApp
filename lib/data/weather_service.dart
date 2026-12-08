import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../models/forecast.dart';

// week 3: talks to open-meteo over the internet, the forecast for the weather card and the place lookup for new hikes
// week 4: the place lookup moved to google places, this is just the forecast now
// open-meteo is free and needs no api key
class WeatherService {
  // week 4: the tests hand in a fake client so they don't need internet
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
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
    final response = await _client.get(url).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('forecast request failed');
    }
    return DayForecast.fromJson(jsonDecode(response.body));
  }
}
