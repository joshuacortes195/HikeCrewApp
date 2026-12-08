import 'dart:async';

import '../models/chat_message.dart';
import '../models/gear_item.dart';
import '../models/hike.dart';
import 'hike_repository.dart';

// week 3: the old keep it in memory version, the tests use it so they don't need a real database
// week 4: works like firestore now, every change gets sent out on a stream
class InMemoryHikeRepository implements HikeRepository {
  // week 4: starts empty, tests pass in the hikes they need
  InMemoryHikeRepository({List<Hike> hikes = const []}) {
    for (final hike in hikes) {
      _hikes[hike.id] = hike;
    }
  }

  final Map<String, Hike> _hikes = {};
  final Map<String, List<GearItem>> _gear = {}; // hike id to its checklist
  final Map<String, List<ChatMessage>> _messages = {}; // hike id to its chat
  final Map<String, Set<String>> _saved = {}; // user id to bookmarked hike ids
  final _changes = StreamController<void>.broadcast();
  int _nextId = 1;

  // tells every listener something changed
  void _changed() => _changes.add(null);

  // sends the current value right away, then again after every change
  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Stream<List<Hike>> watchHikes() => _watch(() => _hikes.values.toList());

  // remembers a new hike under a made up id
  @override
  Future<String> addHike(Hike hike) async {
    final id = 'hike-${_nextId++}';
    _hikes[id] = hike.copyWith(id: id);
    _changed();
    return id;
  }

  // swaps in the host's changes, keeping the crew
  @override
  Future<void> updateHike(Hike hike) async {
    final current = _hikes[hike.id]!;
    _hikes[hike.id] = hike.copyWith(
      participantIds: current.participantIds,
      participantNames: current.participantNames,
      status: current.status,
    );
    _changed();
  }

  // marks it cancelled
  @override
  Future<void> cancelHike(String hikeId) async {
    _hikes[hikeId] = _hikes[hikeId]!.copyWith(status: HikeStatus.cancelled);
    _changed();
  }

  // adds you to the crew, same as the array update in firestore
  @override
  Future<void> joinHike(String hikeId, String userId, String userName) async {
    final hike = _hikes[hikeId]!;
    _hikes[hikeId] = hike.copyWith(
      participantIds: {...hike.participantIds, userId}.toList(),
      participantNames: {...hike.participantNames, userId: userName},
    );
    _changed();
  }

  // takes you off the crew
  @override
  Future<void> leaveHike(String hikeId, String userId) async {
    final hike = _hikes[hikeId]!;
    _hikes[hikeId] = hike.copyWith(
      participantIds: hike.participantIds.where((id) => id != userId).toList(),
      participantNames: {...hike.participantNames}..remove(userId),
    );
    _changed();
  }

  // swaps your name on each of your hikes
  @override
  Future<void> renameInHikes(
    String userId,
    String name,
    List<Hike> myHikes,
  ) async {
    for (final hike in myHikes) {
      final current = _hikes[hike.id]!;
      _hikes[hike.id] = current.copyWith(
        participantNames: {...current.participantNames, userId: name},
      );
    }
    _changed();
  }

  @override
  Stream<List<GearItem>> watchGear(String hikeId) =>
      _watch(() => [...?_gear[hikeId]]);

  // adds an unclaimed item
  @override
  Future<void> addGear(String hikeId, String name, String userId) async {
    final item = GearItem(
      id: 'gear-${_nextId++}',
      name: name,
      addedById: userId,
    );
    _gear.putIfAbsent(hikeId, () => []).add(item);
    _changed();
  }

  // claims it only if it's still free, like the firestore transaction
  @override
  Future<bool> claimGear(
    String hikeId,
    String gearId,
    String userId,
    String userName,
  ) async {
    final item = _item(hikeId, gearId);
    if (item.isClaimed) return false;
    _setItem(
      hikeId,
      item.copyWith(claimedById: userId, claimedByName: userName),
    );
    return true;
  }

  @override
  Future<void> unclaimGear(String hikeId, String gearId) async {
    _setItem(
      hikeId,
      _item(hikeId, gearId).copyWith(clearClaim: true, packed: false),
    );
  }

  @override
  Future<void> setPacked(String hikeId, String gearId, bool packed) async {
    _setItem(hikeId, _item(hikeId, gearId).copyWith(packed: packed));
  }

  @override
  Future<void> removeGear(String hikeId, String gearId) async {
    _gear[hikeId]?.removeWhere((item) => item.id == gearId);
    _changed();
  }

  // the chat, oldest first like the real one
  @override
  Stream<List<ChatMessage>> watchMessages(String hikeId) =>
      _watch(() => [...?_messages[hikeId]]);

  @override
  Future<void> sendMessage(
    String hikeId,
    String authorId,
    String authorName,
    String text,
  ) async {
    _messages
        .putIfAbsent(hikeId, () => [])
        .add(
          ChatMessage(
            id: 'msg-${_nextId++}',
            authorId: authorId,
            authorName: authorName,
            text: text,
            createdAt: DateTime.now(),
          ),
        );
    _changed();
  }

  @override
  Future<void> deleteMessage(String hikeId, String messageId) async {
    _messages[hikeId]?.removeWhere((m) => m.id == messageId);
    _changed();
  }

  @override
  Stream<Set<String>> watchSaved(String userId) =>
      _watch(() => {...?_saved[userId]});

  // saves or removes one bookmark
  @override
  Future<void> setSaved(String userId, String hikeId, bool saved) async {
    final ids = _saved.putIfAbsent(userId, () => {});
    saved ? ids.add(hikeId) : ids.remove(hikeId);
    _changed();
  }

  // finds one gear item
  GearItem _item(String hikeId, String gearId) =>
      _gear[hikeId]!.firstWhere((item) => item.id == gearId);

  // swaps in the changed version of a gear item
  void _setItem(String hikeId, GearItem changed) {
    _gear[hikeId] = [
      for (final item in _gear[hikeId]!) item.id == changed.id ? changed : item,
    ];
    _changed();
  }
}
