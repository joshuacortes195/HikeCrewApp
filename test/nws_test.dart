import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/nws.dart';

// week 4: saved copies shaped like real api.weather.gov answers, so the tests run without internet
const pointAnswer = {
  'properties': {
    'gridId': 'TOP',
    'forecast': 'https://api.weather.gov/gridpoints/TOP/32,81/forecast',
    'forecastHourly':
        'https://api.weather.gov/gridpoints/TOP/32,81/forecast/hourly',
  },
};

const hourlyAnswer = {
  'properties': {
    'periods': [
      {
        'startTime': '2026-12-12T07:00:00-08:00',
        'endTime': '2026-12-12T08:00:00-08:00',
        'temperature': 52,
        'temperatureUnit': 'F',
        'probabilityOfPrecipitation': {
          'unitCode': 'wmoUnit:percent',
          'value': 10,
        },
        'windSpeed': '5 to 10 mph',
        'shortForecast': 'Sunny',
      },
      {
        'startTime': '2026-12-12T08:00:00-08:00',
        'endTime': '2026-12-12T09:00:00-08:00',
        'temperature': 55,
        'temperatureUnit': 'F',
        'probabilityOfPrecipitation': {
          'unitCode': 'wmoUnit:percent',
          'value': null,
        },
        'windSpeed': '30 mph',
        'shortForecast': 'Windy',
      },
    ],
  },
};

const alertsAnswer = {
  'type': 'FeatureCollection',
  'features': [
    {
      'properties': {
        'event': 'Wind Advisory',
        'severity': 'Moderate',
        'headline': 'Wind Advisory until 6 PM PST',
      },
    },
    {
      'properties': {
        'event': 'Red Flag Warning',
        'severity': 'Severe',
        'headline': 'Red Flag Warning until 8 PM PST',
      },
    },
  ],
};

void main() {
  test('points lookup gives the hourly forecast link', () {
    expect(hourlyLinkFromPoint(pointAnswer), endsWith('/forecast/hourly'));
    expect(hourlyLinkFromPoint({}), isNull);
  });

  test('alerts come back most serious first', () {
    final alerts = NwsAlert.listFromJson(alertsAnswer);
    expect(alerts.map((a) => a.event), ['Red Flag Warning', 'Wind Advisory']);
    expect(alerts.first.headline, contains('8 PM'));
  });

  test('no alerts gives an empty list', () {
    expect(NwsAlert.listFromJson({'features': []}), isEmpty);
  });

  test('hourly periods read the numbers and the null rain chance', () {
    final periods = NwsPeriod.listFromJson(hourlyAnswer);
    expect(periods.first.tempF, 52);
    expect(periods.first.rainChance, 10);
    expect(periods.first.windMph, 10);
    expect(periods.last.rainChance, 0);
  });

  test('wind text turns into mph', () {
    expect(parseWindMph('5 mph'), 5);
    expect(parseWindMph('5 to 10 mph'), 10);
    expect(
      parseWindMph({'value': 10, 'unitCode': 'wmoUnit:km_h-1'}),
      closeTo(6.2, 0.1),
    );
    expect(parseWindMph(null), 0);
  });

  test('finds the hour the hike starts in', () {
    final periods = NwsPeriod.listFromJson(hourlyAnswer);
    final start = DateTime.parse('2026-12-12T08:30:00-08:00');
    expect(periodAt(periods, start)!.shortForecast, 'Windy');
    expect(
      periodAt(periods, DateTime.parse('2026-12-13T08:00:00-08:00')),
      isNull,
    );
  });

  test('hourly backup turns into card conditions with the go rule', () {
    final windy = NwsPeriod.listFromJson(hourlyAnswer).last.toConditions();
    expect(windy.check.isGo, false);
    expect(windy.check.reason, 'Wind up to 30 mph');
    expect(windy.source, 'National Weather Service');
  });
}
