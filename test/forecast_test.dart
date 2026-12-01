import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/forecast.dart';

// week 3: a saved copy of a real open-meteo answer, so the test runs without internet
const _sampleAnswer = {
  'daily': {
    'time': ['2026-12-04'],
    'weather_code': [1],
    'temperature_2m_max': [59.2],
    'temperature_2m_min': [49.6],
    'precipitation_probability_max': [33],
    'wind_speed_10m_max': [12.0],
  },
};

void main() {
  group('reading the forecast', () {
    test('pulls the numbers out of the open-meteo answer', () {
      final day = DayForecast.fromJson(_sampleAnswer);
      expect(day.highF, 59.2);
      expect(day.lowF, 49.6);
      expect(day.rainChance, 33);
      expect(day.windMph, 12.0);
      expect(day.condition, 'Mostly sunny');
      expect(day.dayLine, 'High 59° · Low 50° · 33% rain · Wind 12 mph');
    });

    test('weather codes turn into short words', () {
      expect(conditionFor(0), 'Clear skies');
      expect(conditionFor(3), 'Cloudy');
      expect(conditionFor(63), 'Rain');
      expect(conditionFor(95), 'Thunderstorms');
    });

    test('only asks for hikes in the next 16 days', () {
      final now = DateTime(2026, 12, 1, 10);
      expect(inForecastRange(DateTime(2026, 12, 1, 18), now), true);
      expect(inForecastRange(DateTime(2026, 12, 16, 7), now), true);
      expect(inForecastRange(DateTime(2026, 12, 17, 7), now), false);
    });
  });

  group('go or check rule', () {
    test('nice day is a go', () {
      final check = weatherCheck(rainChance: 10, windMph: 8, highF: 70);
      expect(check.label, 'GO');
      expect(check.reason, 'Conditions look good');
    });

    test('rain at 40 percent or more says check', () {
      final check = weatherCheck(rainChance: 40, windMph: 8, highF: 70);
      expect(check.label, 'CHECK');
      expect(check.reason, '40% chance of rain');
    });

    test('wind at 25 mph or more says check', () {
      final check = weatherCheck(rainChance: 0, windMph: 25, highF: 70);
      expect(check.reason, 'Wind up to 25 mph');
    });

    test('too cold or too hot says check', () {
      expect(weatherCheck(rainChance: 0, windMph: 5, highF: 39).isGo, false);
      expect(weatherCheck(rainChance: 0, windMph: 5, highF: 96).isGo, false);
      expect(weatherCheck(rainChance: 0, windMph: 5, highF: 40).isGo, true);
      expect(weatherCheck(rainChance: 0, windMph: 5, highF: 95).isGo, true);
    });
  });
}
