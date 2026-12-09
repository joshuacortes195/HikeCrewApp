import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/hike.dart';

import 'test_hikes.dart';

// fake hike with just miles and feet
// week 4: uses the shared helper
Hike _hike(double miles, int feet) => testHike(
  miles: miles,
  feet: feet,
  crew: ['maya', 'leo'],
  when: DateTime(2026, 11, 7, 7),
);

void main() {
  // difficulty pill levels
  test('the card says where to meet when the trail is the title', () {
    final hike = testHike(
      title: 'Mount Rubidoux',
      trailName: 'Mount Rubidoux',
      placeName: 'Mount Rubidoux Parking',
    );
    expect(hike.meetLine, 'Meet at Mount Rubidoux Parking');
    // old hikes keep their trail name
    expect(testHike().meetLine, 'Test trail · Parking lot');
  });

  test('short and flat hikes are easy', () {
    expect(_hike(2.2, 280).difficulty, Difficulty.easy);
  });

  test('anything in the middle is moderate', () {
    expect(_hike(4.6, 850).difficulty, Difficulty.moderate);
    expect(_hike(2.5, 400).difficulty, Difficulty.moderate);
    expect(_hike(3, 100).difficulty, Difficulty.moderate);
  });

  test('long or steep hikes are hard', () {
    expect(_hike(8, 200).difficulty, Difficulty.hard);
    expect(_hike(2, 1500).difficulty, Difficulty.hard);
  });

  // week 2: the create hike pill uses the same rule as the cards
  test('create hike pill matches the card rule', () {
    expect(difficultyFor(2.2, 280), _hike(2.2, 280).difficulty);
    expect(difficultyFor(9, 300), Difficulty.hard);
  });

  // week 2: going count comes from the crew list
  test('going count is the size of the crew list', () {
    expect(_hike(4.6, 850).goingCount, 2);
  });

  // date line on cards
  test('date line reads like the design', () {
    expect(_hike(4.6, 850).shortDateLine, 'SAT, NOV 7 · 7:00 AM');
  });

  // week 4: meeting spot uses the place name or typed text
  test('spot name prefers the picked place', () {
    expect(testHike(location: 'the lot').spotName, 'the lot');
    expect(
      testHike(location: 'the lot', placeName: 'Trippet Ranch').spotName,
      'Trippet Ranch',
    );
  });
}
