import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/forecast.dart';

void main() {
  group('forecast window', () {
    // week 4: the nws hourly forecast only reaches about a week out
    test('only asks for hikes in the next 6 days', () {
      final now = DateTime(2026, 12, 1, 10);
      expect(inForecastRange(DateTime(2026, 12, 1, 18), now), true);
      expect(inForecastRange(DateTime(2026, 12, 7, 7), now), true);
      expect(inForecastRange(DateTime(2026, 12, 8, 7), now), false);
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
