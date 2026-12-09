import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/nws_service.dart';
import 'package:hike_crew/data/weather_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'nws_test.dart' show alertsAnswer, hourlyAnswer, pointAnswer;

// week 4: a fake internet that answers like nws, or fails where a test says so
http.Client _fake({
  bool inUs = true,
  bool alerts = true,
  bool alertsWork = true,
}) {
  return MockClient((request) async {
    final url = request.url.toString();
    // nws has to get our user agent
    expect(request.headers['User-Agent'], 'HikeCrew student project');
    if (url.contains('/points/')) {
      return inUs
          ? http.Response(jsonEncode(pointAnswer), 200)
          : http.Response('{"status":404}', 404);
    }
    if (url.contains('/alerts/active')) {
      if (!alertsWork) return http.Response('down', 500);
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

// builds the repository on top of the fake internet
WeatherRepository _repo(http.Client client) =>
    WeatherRepository(nws: NwsService(client: client));

final _hikeTime = DateTime.parse('2026-12-12T07:30:00-08:00');

void main() {
  test('the nws hourly forecast plus nws alerts', () async {
    final report = await _repo(_fake()).load(34.09, -118.58, _hikeTime);
    expect(report.conditions.source, 'National Weather Service');
    expect(report.conditions.tempF, 52);
    expect(report.status.label, 'ALERT');
    expect(report.status.reason, 'Red Flag Warning');
  });

  test('no alerts in the us says GO, no weather alerts', () async {
    final report = await _repo(_fake(alerts: false))
        .load(34.09, -118.58, _hikeTime);
    expect(report.status.reason, 'No weather alerts');
  });

  test('if the alerts call fails it never claims there are none', () async {
    final report = await _repo(_fake(alertsWork: false))
        .load(34.09, -118.58, _hikeTime);
    expect(report.alerts, isNull);
    expect(report.status.alertsKnown, false);
  });

  test('fails outside the us, where nws has no forecast', () async {
    expect(
      _repo(_fake(inUs: false)).load(51.5, -0.12, _hikeTime),
      throwsA(anything),
    );
  });

  test('fails when the forecast does not reach the hike hour', () async {
    final later = _hikeTime.add(const Duration(days: 30));
    expect(_repo(_fake()).load(34.09, -118.58, later), throwsException);
  });
}
