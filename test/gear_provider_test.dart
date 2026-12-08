import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/in_memory_hike_repository.dart';
import 'package:hike_crew/models/app_user.dart';
import 'package:hike_crew/models/gear_item.dart';
import 'package:hike_crew/providers/gear_provider.dart';

import 'test_hikes.dart';

// week 4: the gear checklist rules, claim, pack, unclaim and who can remove what
void main() {
  late InMemoryHikeRepository repo;
  late GearProvider gear;

  // the first item on eagle rock's list
  GearItem first() => gear.gearFor('eagle-rock')!.first;

  // one hike with one unclaimed item, signed in as josh
  setUp(() async {
    repo = InMemoryHikeRepository(hikes: threeHikes());
    await repo.addGear('eagle-rock', 'Water filter', 'maya');
    gear = GearProvider(repo)..setUser(josh);
    gear.listenTo('eagle-rock');
    await settle();
  });

  // claiming an unclaimed item gives it to you
  test('claim assigns the item to the signed in user', () async {
    expect(await gear.claim('eagle-rock', first().id), isNull);
    await settle();
    expect(first().claimedById, 'josh');
    expect(first().claimedByName, 'Joshua Cortes');
  });

  // you can't take an item someone else already claimed
  test('claim fails if someone already has it', () async {
    final id = first().id;
    await repo.claimGear('eagle-rock', id, 'juan', 'Juan');
    await settle();
    expect(await gear.claim('eagle-rock', id), isNotNull);
    await settle();
    expect(first().claimedById, 'juan');
  });

  // only the person who claimed it can check it off
  test('you can only pack your own items', () async {
    final id = first().id;
    await repo.claimGear('eagle-rock', id, 'juan', 'Juan');
    await settle();
    await gear.togglePacked('eagle-rock', first());
    await settle();
    expect(first().packed, false);

    await repo.unclaimGear('eagle-rock', id);
    await gear.claim('eagle-rock', id);
    await settle();
    await gear.togglePacked('eagle-rock', first());
    await settle();
    expect(first().packed, true);
  });

  // you can hand back an item, but not once it's packed
  test('unclaim works until the item is packed', () async {
    await gear.claim('eagle-rock', first().id);
    await settle();
    await gear.unclaim('eagle-rock', first());
    await settle();
    expect(first().isClaimed, false);

    await gear.claim('eagle-rock', first().id);
    await settle();
    await gear.togglePacked('eagle-rock', first());
    await settle();
    await gear.unclaim('eagle-rock', first());
    await settle();
    expect(first().claimedById, 'josh');
  });

  // empty names don't get added to the checklist
  test('add gear skips empty names', () async {
    expect(await gear.add('eagle-rock', '   '), false);
    expect(await gear.add('eagle-rock', 'Headlamps'), true);
    await settle();
    expect(gear.gearFor('eagle-rock')!.length, 2);
  });

  // the your gear line on my hikes
  test('claimed by me only lists your items', () async {
    await gear.claim('eagle-rock', first().id);
    await settle();
    expect(gear.claimedByMe('eagle-rock').map((i) => i.name), ['Water filter']);
    gear.setUser(juan);
    gear.listenTo('eagle-rock');
    await settle();
    expect(gear.claimedByMe('eagle-rock'), isEmpty);
  });

  // the host can remove anything, others only their own unclaimed items
  test('who can remove an item', () {
    const mine = GearItem(id: 'a', name: 'Rope', addedById: 'josh');
    const claimed = GearItem(
      id: 'b',
      name: 'Rope',
      addedById: 'josh',
      claimedById: 'juan',
    );
    expect(mine.canRemove('josh', isHost: false), true);
    expect(mine.canRemove('juan', isHost: false), false);
    expect(claimed.canRemove('josh', isHost: false), false);
    expect(claimed.canRemove('maya', isHost: true), true);
  });

  // signing out drops the old checklists
  test('a new user starts with no checklists', () async {
    gear.setUser(
      AppUser(
        id: 'x',
        name: 'X',
        email: '',
        bio: '',
        createdAt: DateTime(2026),
      ),
    );
    expect(gear.gearFor('eagle-rock'), isNull);
  });

  // week 4: removing follows the same rule
  test(
    'you can remove your own unclaimed item but not someone else\'s',
    () async {
      await gear.add('eagle-rock', 'Snacks');
      await settle();
      final snacks = gear.gearFor('eagle-rock')!.last;
      expect(await gear.remove('eagle-rock', first(), isHost: false), false);
      expect(await gear.remove('eagle-rock', snacks, isHost: false), true);
      await settle();
      expect(gear.gearFor('eagle-rock')!.length, 1);
    },
  );

  test('the host can remove anything', () async {
    await gear.claim('eagle-rock', first().id);
    await settle();
    expect(await gear.remove('eagle-rock', first(), isHost: true), true);
    await settle();
    expect(gear.gearFor('eagle-rock'), isEmpty);
  });
}
