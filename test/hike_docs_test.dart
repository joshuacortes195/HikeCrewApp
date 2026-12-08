import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/hike_docs.dart';
import 'package:hike_crew/models/hike.dart';

import 'test_hikes.dart';

// week 4: a hike turned into a firestore document and back should come out the same
void main() {
  test('hike survives the trip to a document and back', () {
    final hike = testHike(
      id: 'h1',
      crew: ['maya', 'josh'],
      placeName: 'Trippet Ranch',
    );
    final back = hikeFromMap('h1', hikeToMap(hike));
    expect(back.title, hike.title);
    expect(back.participantIds, ['maya', 'josh']);
    expect(back.participantNames['josh'], 'josh');
    expect(back.placeName, 'Trippet Ranch');
    expect(back.dateTime, hike.dateTime);
    expect(back.status, HikeStatus.active);
  });

  test('status and dates are saved the firestore way', () {
    final map = hikeToMap(testHike(status: HikeStatus.cancelled));
    expect(map['status'], 'cancelled');
    expect(map['dateTime'], isA<Timestamp>());
  });

  test('missing fields fall back to safe defaults', () {
    final hike = hikeFromMap('h2', {'title': 'Bare'});
    expect(hike.title, 'Bare');
    expect(hike.participantIds, isEmpty);
    expect(hike.cellService, CellService.limited);
    expect(hike.hasCoordinates, false);
  });
}
