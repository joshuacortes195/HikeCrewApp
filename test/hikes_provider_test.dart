import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/in_memory_hike_repository.dart';
import 'package:hike_crew/models/app_user.dart';
import 'package:hike_crew/models/gear_item.dart';
import 'package:hike_crew/providers/hikes_provider.dart';

// week 3: two pretend accounts so we can check each one sees their own stuff
final _josh = AppUser(
  id: 100,
  name: 'Joshua Cortes',
  email: 'josh@test.com',
  bio: '',
  createdAt: DateTime(2026),
);
final _juan = AppUser(
  id: 101,
  name: 'Juan',
  email: 'juan@test.com',
  bio: '',
  createdAt: DateTime(2026),
);

// week 2: grabs one gear item off eagle rock so the tests read easier
GearItem _gear(HikesProvider provider, String gearId) {
  return provider
      .hikeById('eagle-rock')!
      .gear
      .firstWhere((item) => item.id == gearId);
}

void main() {
  late HikesProvider provider;

  // fresh sample hikes before every test
  // week 3: signed in as josh, using the in memory repository so no database is needed
  setUp(() async {
    provider = HikesProvider(InMemoryHikeRepository());
    await provider.loadHikes();
    provider.setUser(_josh);
    await Future<void>.delayed(Duration.zero); // lets josh's bookmarks load
  });

  // claiming an unclaimed item gives it to you
  test('claim assigns the item to the signed in user', () async {
    await provider.claimGear('eagle-rock', 'er-blanket');
    expect(_gear(provider, 'er-blanket').claimedById, _josh.id);
    expect(_gear(provider, 'er-blanket').claimedByName, 'Joshua Cortes');
  });

  // you can't take an item someone else already claimed
  test('claim does nothing if someone already has it', () async {
    await provider.claimGear('eagle-rock', 'er-map');
    expect(_gear(provider, 'er-map').claimedByName, 'Priya');
  });

  // only the person who claimed it can check it off
  test('you can only pack your own items', () async {
    await provider.togglePacked('eagle-rock', 'er-map');
    expect(_gear(provider, 'er-map').packed, false);

    await provider.claimGear('eagle-rock', 'er-filter');
    await provider.togglePacked('eagle-rock', 'er-filter');
    expect(_gear(provider, 'er-filter').packed, true);
  });

  // empty names don't get added to the checklist
  test('add gear skips empty names', () async {
    await provider.addGear('eagle-rock', '   ');
    expect(provider.hikeById('eagle-rock')!.gear.length, 5);
    await provider.addGear('eagle-rock', 'Headlamps');
    expect(provider.hikeById('eagle-rock')!.gear.length, 6);
  });

  // joining and leaving moves the going count
  test('join and leave update the going count', () async {
    await provider.joinHike('fern-dell');
    expect(provider.hikeById('fern-dell')!.goingCount, 5);
    await provider.leaveHike('fern-dell');
    expect(provider.hikeById('fern-dell')!.goingCount, 4);
  });

  // week 3: two accounts on one phone each see their own my hikes and bookmarks
  test('each account sees its own hikes and bookmarks', () async {
    await provider.joinHike('fern-dell');
    await provider.toggleSaved('griffith');
    expect(provider.upcomingJoined.map((h) => h.id), ['fern-dell']);
    expect(provider.isSaved('griffith'), true);

    provider.setUser(_juan);
    await Future<void>.delayed(Duration.zero); // lets juan's bookmarks load
    expect(provider.upcomingJoined, isEmpty);
    expect(provider.isSaved('griffith'), false);
  });

  // week 3: the saved chip only shows bookmarked hikes
  test('saved chip shows only bookmarked hikes', () async {
    await provider.toggleSaved('eagle-rock');
    provider.showSaved();
    expect(provider.visibleHikes.map((h) => h.id), ['eagle-rock']);
  });
}
