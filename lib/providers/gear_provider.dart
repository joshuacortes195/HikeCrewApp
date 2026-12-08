import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/hike_repository.dart';
import '../models/app_user.dart';
import '../models/gear_item.dart';

// week 4: the shared checklists, one live firestore listener per hike you're in or have open
class GearProvider extends ChangeNotifier {
  GearProvider(this._repository);

  final HikeRepository _repository;
  final Map<String, List<GearItem>> _gear = {}; // hike id to its checklist
  final Map<String, StreamSubscription<List<GearItem>>> _subs = {};
  final Set<String> _failed = {}; // hikes whose checklist wouldn't load
  String? _userId;
  String _userName = '';

  String? get userId => _userId;

  // runs whenever someone logs in or out, drops the last person's checklists
  void setUser(AppUser? user) {
    _userName = user?.name ?? '';
    if (user?.id == _userId) return;
    _userId = user?.id;
    for (final sub in _subs.values) {
      sub.cancel();
    }
    _subs.clear();
    _gear.clear();
    _failed.clear();
  }

  // starts listening to one hike's checklist, does nothing if we already are
  void listenTo(String hikeId) {
    if (_userId == null || _subs.containsKey(hikeId)) return;
    _subs[hikeId] = _repository
        .watchGear(hikeId)
        .listen(
          (items) {
            _gear[hikeId] = items;
            _failed.remove(hikeId);
            notifyListeners();
          },
          onError: (_) {
            _failed.add(hikeId);
            _subs.remove(hikeId)?.cancel();
            notifyListeners();
          },
        );
  }

  // listens to every hike you're part of, for the your gear line on my hikes
  void listenToAll(Iterable<String> hikeIds) {
    for (final id in hikeIds) {
      listenTo(id);
    }
  }

  // the checklist for one hike, null while it's still loading
  List<GearItem>? gearFor(String hikeId) => _gear[hikeId];

  // true if that hike's checklist couldn't load
  bool failedFor(String hikeId) => _failed.contains(hikeId);

  // the try again button on the gear tab
  void retry(String hikeId) {
    _failed.remove(hikeId);
    notifyListeners();
    listenTo(hikeId);
  }

  // the gear you're bringing on one hike, for "Your gear: First-aid kit · Packed"
  List<GearItem> claimedByMe(String hikeId) => [
    for (final item in _gear[hikeId] ?? const <GearItem>[])
      if (item.claimedById == _userId) item,
  ];

  // runs when you tap claim, hands back a message if it didn't work
  Future<String?> claim(String hikeId, String gearId) async {
    final userId = _userId;
    if (userId == null) return null;
    try {
      final got = await _repository.claimGear(
        hikeId,
        gearId,
        userId,
        _userName,
      );
      return got ? null : 'Someone else just claimed that one.';
    } catch (_) {
      return 'Couldn\'t claim it. Check your connection and try again.';
    }
  }

  // runs when you tap a checkbox, only the person who claimed it can check it off
  Future<void> togglePacked(String hikeId, GearItem item) async {
    if (!item.canPack(_userId)) return;
    try {
      await _repository.setPacked(hikeId, item.id, !item.packed);
    } catch (_) {
      // the live list puts the checkbox back the way it really is
    }
  }

  // hands back an item you claimed but haven't packed
  Future<void> unclaim(String hikeId, GearItem item) async {
    if (!item.canUnclaim(_userId)) return;
    try {
      await _repository.unclaimGear(hikeId, item.id);
    } catch (_) {
      // same here, the live list shows what's really saved
    }
  }

  // takes an item off the list, the host can remove anything, others only their own unclaimed items
  Future<bool> remove(
    String hikeId,
    GearItem item, {
    required bool isHost,
  }) async {
    if (!item.canRemove(_userId, isHost: isHost)) return false;
    try {
      await _repository.removeGear(hikeId, item.id);
      return true;
    } catch (_) {
      return false;
    }
  }

  // runs from the add a shared item popup, adds the item as unclaimed
  Future<bool> add(String hikeId, String name) async {
    final userId = _userId;
    final cleanName = name.trim();
    if (userId == null || cleanName.isEmpty) return false;
    try {
      await _repository.addGear(hikeId, cleanName, userId);
      return true;
    } catch (_) {
      return false;
    }
  }

  // stops every listener when the app closes
  @override
  void dispose() {
    for (final sub in _subs.values) {
      sub.cancel();
    }
    super.dispose();
  }
}
