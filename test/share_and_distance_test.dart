import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/distance.dart';
import 'package:hike_crew/models/hike.dart';
import 'package:hike_crew/models/share_text.dart';

import 'test_hikes.dart';

// week 4: the share summary and the near me sorting
void main() {
  group('share text', () {
    test('has the title, date and time, place, address, distance and gain', () {
      final hike = testHike(
        title: 'Sunrise at Eagle Rock',
        location: 'trippet lot',
        placeName: 'Trippet Ranch',
        formattedAddress: '20828 Entrada Rd, Topanga, CA',
        miles: 4.6,
        feet: 850,
        when: DateTime(2026, 12, 12, 7),
      );
      expect(
        shareText(hike),
        'Sunrise at Eagle Rock\n'
        'Saturday, December 12 at 7:00 AM\n'
        'Meet at Trippet Ranch\n'
        '20828 Entrada Rd, Topanga, CA\n'
        '4.6 mi · 850 ft gain\n'
        'Join the crew on HikeCrew.',
      );
    });

    test('skips the address line for a typed spot', () {
      final text = shareText(testHike(location: 'Back lot'));
      expect(text, contains('Meet at Back lot'));
      expect(text.split('\n').length, 5);
    });
  });

  group('near me', () {
    // downtown la, with hikes at griffith, topanga and big bear
    const lat = 34.0522, lng = -118.2437;
    final griffith = testHike(id: 'griffith', lat: 34.1184, lng: -118.3004);
    final topanga = testHike(id: 'topanga', lat: 34.0934, lng: -118.5866);
    final bigBear = testHike(id: 'big-bear', lat: 34.2439, lng: -116.9114);
    final noSpot = testHike(id: 'typed');

    List<String> ids(List<Hike> hikes) => hikes.map((h) => h.id).toList();

    test('closest hikes come first and hikes without coordinates go last', () {
      final sorted = sortByDistance(
        [noSpot, bigBear, topanga, griffith],
        lat,
        lng,
      );
      expect(ids(sorted), ['griffith', 'topanga', 'big-bear', 'typed']);
    });

    test('miles between two spots is about right', () {
      // downtown la to griffith is a little under 6 miles
      expect(milesBetween(lat, lng, 34.1184, -118.3004), closeTo(5.6, 0.3));
      expect(milesTo(noSpot, lat, lng), isNull);
    });

    test('the card label reads like 12.4 mi away', () {
      expect(distanceLabel(12.44), '12.4 mi away');
      expect(distanceLabel(3), '3.0 mi away');
    });
  });
}
