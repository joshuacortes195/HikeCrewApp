import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/sample_data.dart';
import 'package:hike_crew/models/hike.dart';
import 'package:hike_crew/models/hike_filter.dart';

// week 3: checks the all hikes search bar and how it works with the chips
void main() {
  final hikes = sampleHikes();

  // the ids of whatever the filter lets through
  List<String> ids(List<Hike> found) => found.map((h) => h.id).toList();

  test('empty search shows every hike', () {
    expect(filterHikes(hikes).length, 3);
  });

  test('search matches the title, trail, location and meeting spot', () {
    expect(ids(filterHikes(hikes, search: 'sunrise')), ['eagle-rock']);
    expect(ids(filterHikes(hikes, search: 'mount hollywood')), ['griffith']);
    expect(ids(filterHikes(hikes, search: 'topanga')), ['eagle-rock']);
    expect(ids(filterHikes(hikes, search: 'observatory')), ['griffith']);
  });

  test('search ignores caps and extra spaces', () {
    expect(ids(filterHikes(hikes, search: '  FERN dell ')), ['fern-dell']);
  });

  test('search and the difficulty chip work together', () {
    final la = filterHikes(hikes, search: 'los angeles');
    expect(la.length, 2);
    final easyLa = filterHikes(
      hikes,
      search: 'los angeles',
      difficulty: Difficulty.easy,
    );
    expect(ids(easyLa), ['fern-dell']);
  });

  test('no match gives an empty list', () {
    expect(filterHikes(hikes, search: 'yosemite'), isEmpty);
  });

  test('saved only keeps bookmarked hikes', () {
    final saved = filterHikes(hikes, savedOnly: true, savedIds: {'griffith'});
    expect(ids(saved), ['griffith']);
  });
}
