import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/in_memory_hike_repository.dart';
import 'package:hike_crew/models/app_user.dart';
import 'package:hike_crew/models/hike.dart';
import 'package:hike_crew/providers/hikes_provider.dart';

import 'test_hikes.dart';

void main() {
  late InMemoryHikeRepository repo;
  late HikesProvider provider;

  // fresh hikes before every test, signed in as josh
  setUp(() async {
    repo = InMemoryHikeRepository(hikes: threeHikes());
    provider = HikesProvider(repo);
    provider.setUser(josh);
    await settle();
  });

  // joining and leaving moves the going count
  test('join and leave update the going count', () async {
    await provider.joinHike('fern-dell');
    await settle();
    expect(provider.hikeById('fern-dell')!.goingCount, 3);
    expect(
      provider.hikeById('fern-dell')!.participantNames['josh'],
      'Joshua Cortes',
    );
    await provider.leaveHike('fern-dell');
    await settle();
    expect(provider.hikeById('fern-dell')!.goingCount, 2);
    expect(
      provider.hikeById('fern-dell')!.participantNames.containsKey('josh'),
      false,
    );
  });

  // week 4: leaving only takes you off, everyone else stays
  test('leaving only removes the signed in person', () async {
    await provider.joinHike('fern-dell');
    await settle();
    await provider.leaveHike('fern-dell');
    await settle();
    expect(provider.hikeById('fern-dell')!.participantIds, ['leo', 'maya']);
  });

  // week 4: joining twice doesn't add you twice
  test('joining twice does nothing the second time', () async {
    await provider.joinHike('eagle-rock');
    await settle();
    expect(await provider.joinHike('eagle-rock'), false);
    expect(provider.hikeById('eagle-rock')!.goingCount, 2);
  });

  // the host can't leave their own hike
  test('host cannot leave their own hike', () async {
    provider.setUser(
      AppUser(
        id: 'leo',
        name: 'Leo',
        email: '',
        bio: '',
        createdAt: DateTime(2026),
      ),
    );
    await settle();
    expect(await provider.leaveHike('fern-dell'), false);
    expect(provider.hikeById('fern-dell')!.isJoinedBy('leo'), true);
  });

  // week 4: cancelled hikes can't be joined
  test('cancelled hikes cannot be joined', () async {
    repo = InMemoryHikeRepository(
      hikes: [testHike(id: 'off', status: HikeStatus.cancelled)],
    );
    provider = HikesProvider(repo)..setUser(josh);
    await settle();
    expect(await provider.joinHike('off'), false);
    expect(provider.visibleHikes, isEmpty);
  });

  // week 4: publishing makes you the host and the first one going
  test('new hikes have the host as the first one going', () async {
    final id = await provider.addHike(
      testHike(id: '', hostId: 'josh', crew: []),
    );
    await settle();
    final hike = provider.hikeById(id!)!;
    expect(hike.participantIds, ['josh']);
    expect(provider.hosting.map((h) => h.id), contains(id));
  });

  // week 3: two accounts each see their own hikes and bookmarks
  test('each account sees its own hikes and bookmarks', () async {
    await provider.joinHike('fern-dell');
    await provider.toggleSaved('griffith');
    await settle();
    expect(provider.upcomingJoined.map((h) => h.id), ['fern-dell']);
    expect(provider.isSaved('griffith'), true);

    provider.setUser(juan);
    await settle();
    expect(provider.upcomingJoined, isEmpty);
    expect(provider.isSaved('griffith'), false);
  });

  // week 3: the saved chip only shows bookmarked hikes
  test('saved chip shows only bookmarked hikes', () async {
    await provider.toggleSaved('eagle-rock');
    await settle();
    provider.showSaved();
    expect(provider.visibleHikes.map((h) => h.id), ['eagle-rock']);
  });

  // week 4: renaming yourself updates your name on hikes you're in
  test('edit profile name shows on your hikes', () async {
    await provider.joinHike('griffith');
    await settle();
    await provider.renameInHikes('Josh C');
    await settle();
    expect(provider.hikeById('griffith')!.participantNames['josh'], 'Josh C');
  });

  // week 4: only the host can change or cancel a hike
  test('only the host can edit or cancel', () async {
    final edited = testHike(id: 'eagle-rock', title: 'New title');
    expect(await provider.updateHike(edited), false);
    expect(await provider.cancelHike('eagle-rock'), false);

    provider.setUser(
      AppUser(
        id: 'maya',
        name: 'Maya',
        email: '',
        bio: '',
        createdAt: DateTime(2026),
      ),
    );
    await settle();
    expect(await provider.updateHike(edited), true);
    await settle();
    expect(provider.hikeById('eagle-rock')!.title, 'New title');
    // editing keeps the crew as it was
    expect(provider.hikeById('eagle-rock')!.participantIds, ['maya']);
  });

  // week 4: a cancelled hike leaves the lists
  test('cancelled hikes leave all hikes and my hikes', () async {
    await provider.joinHike('griffith');
    await settle();
    provider.setUser(
      AppUser(
        id: 'maya',
        name: 'Maya',
        email: '',
        bio: '',
        createdAt: DateTime(2026),
      ),
    );
    await settle();
    await provider.cancelHike('griffith');
    await settle();
    expect(provider.visibleHikes.map((h) => h.id), isNot(contains('griffith')));
    expect(provider.hosting.map((h) => h.id), isNot(contains('griffith')));
    expect(provider.hikeById('griffith')!.isCancelled, true);
  });
}
