import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/conditions.dart';
import 'package:hike_crew/models/forecast.dart';
import 'package:hike_crew/models/nws.dart';
import 'package:hike_crew/models/weather_status.dart';

// week 4: makes conditions with just the numbers the rule looks at
Conditions _conditions({int rain = 10, double wind = 5, double temp = 70}) {
  return Conditions(
    tempF: temp,
    summary: 'Sunny',
    detailLine: '',
    check: weatherCheck(rainChance: rain, windMph: wind, highF: temp),
    source: 'National Weather Service',
  );
}

const _advisory = NwsAlert(
  event: 'Wind Advisory',
  severity: 'Moderate',
  headline: 'Wind Advisory until 6 PM',
);

void main() {
  test('an active alert shows ALERT with the event name', () {
    final status = weatherStatus(_conditions(), [_advisory]);
    expect(status.label, 'ALERT');
    expect(status.reason, 'Wind Advisory');
  });

  test('an alert beats rough conditions', () {
    expect(weatherStatus(_conditions(rain: 80), [_advisory]).label, 'ALERT');
  });

  test('good conditions and nws answered says GO, no weather alerts', () {
    final status = weatherStatus(_conditions(), []);
    expect(status.label, 'GO');
    expect(status.reason, 'No weather alerts');
    expect(status.alertsKnown, true);
  });

  test('rough conditions say CHECK with the main reason', () {
    expect(
      weatherStatus(_conditions(rain: 50), []).reason,
      '50% chance of rain',
    );
    expect(
      weatherStatus(_conditions(wind: 30), []).reason,
      'Wind up to 30 mph',
    );
    expect(weatherStatus(_conditions(temp: 30), []).label, 'CHECK');
    expect(weatherStatus(_conditions(temp: 100), []).label, 'CHECK');
  });

  test('without nws it never claims there are no alerts', () {
    final status = weatherStatus(_conditions(), null);
    expect(status.label, 'GO');
    expect(status.reason, isNot(contains('alert')));
    expect(status.alertsKnown, false);
  });

  test('without nws rough conditions still say CHECK', () {
    final status = weatherStatus(_conditions(rain: 60), null);
    expect(status.label, 'CHECK');
    expect(status.alertsKnown, false);
  });
}
