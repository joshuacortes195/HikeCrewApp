import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/nws_service.dart';
import 'package:hike_crew/data/weather_repository.dart';
import 'package:hike_crew/data/weather_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'nws_test.dart' show alertsAnswer, hourlyAnswer, pointAnswer;

// week 4: a fake internet that answers like open-meteo and nws, or fails where a test says so
http.Client _fake({
  bool meteoWorks = true,
  bool inUs = true,
  bool alerts = true,
}) {
  return MockClient((request) async {
    final url = request.url.toString();
    if (url.contains('open-meteo')) {
      if (!meteoWorks) return http.Response('down', 500);
      return http.Response(jsonEncode(_meteoAnswer), 200);
    }
    // nws has to get our user agent
    expect(request.headers['User-Agent'], 'HikeCrew student project');
    if (url.contains('/points/')) {
      return inUs
          ? http.Response(jsonEncode(pointAnswer), 200)
          : http.Response('{"status":404}', 404);
    }
    if (url.contains('/alerts/active')) {
      return http.Response(
        jsonEncode(alerts ? alertsAnswer : {'features': []}),
        200,
      );
    }
    if (url.contains('/forecast/hourly')) {
      return http.Response(jsonEncode(hourlyAnswer), 200);
    }
    return http.Response('not found', 404);
  });
}

const _meteoAnswer = {
  'daily': {
    'weather_code': [0],
    'temperature_2m_max': [70.0],
    'temperature_2m_min': [50.0],
    'precipitation_probability_max': [5],
    'wind_speed_10m_max': [8.0],
  },
};

// builds the repository on top of the fake internet
WeatherRepository _repo(http.Client client) => WeatherRepository(
  openMeteo: WeatherService(client: client),
  nws: NwsService(client: client),
);

final _hikeTime = DateTime.parse('2026-12-12T07:30:00-08:00');

void main() {
  test('open-meteo numbers plus nws alerts', () async {
    final report = await _repo(_fake()).load(34.09, -118.58, _hikeTime);
    expect(report.conditions.source, 'Open-Meteo');
    expect(report.status.label, 'ALERT');
    expect(report.status.reason, 'Red Flag Warning');
  });

  test('no alerts in the us says GO, no weather alerts', () async {
    final report = await _repo(_fake(alerts: false))
        .load(34.09, -118.58, _hikeTime);
    expect(report.status.reason, 'No weather alerts');
  });

  test('falls back to the nws hourly forecast when open-meteo fails', () async {
    final report = await _repo(_fake(meteoWorks: false))
        .load(34.09, -118.58, _hikeTime);
    expect(report.conditions.source, 'National Weather Service');
    expect(report.conditions.tempF, 52);
  });

  test('outside the us shows conditions only, no alert claims', () async {
    final report = await _repo(_fake(inUs: false)).load(51.5, -0.12, _hikeTime);
    expect(report.alerts, isNull);
    expect(report.status.alertsKnown, false);
    expect(report.status.label, 'GO');
    expect(report.status.reason, 'Conditions look good');
  });

  test('fails when no forecast works at all', () async {
    final repo = _repo(_fake(meteoWorks: false, inUs: false));
    expect(repo.load(51.5, -0.12, _hikeTime), throwsException);
  });
}
