import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/hike_repository.dart';
import '../models/app_user.dart';
import '../models/gear_item.dart';

// week 4: shared checklists, one listener per hike
class GearProvider extends ChangeNotifier {
  GearProvider(this._repository);

  final HikeRepository _repository;
  final Map<String, List<GearItem>> _gear = {}; // hike id to its checklist
  final Map<String, StreamSubscription<List<GearItem>>> _subs = {};
  final Set<String> _failed = {}; // hikes whose checklist wouldn't load
  String? _userId;
  String _userName = '';

  String? get userId => _userId;

  // on log in or out, drops the old checklists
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

  // starts one hike's checklist if it isn't already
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

  // listens to all your hikes for the gear line
  void listenToAll(Iterable<String> hikeIds) {
    for (final id in hikeIds) {
      listenTo(id);
    }
  }

  // one hike's checklist, null while loading
  List<GearItem>? gearFor(String hikeId) => _gear[hikeId];

  // true if that hike's checklist couldn't load
  bool failedFor(String hikeId) => _failed.contains(hikeId);

  // the try again button on the gear tab
  void retry(String hikeId) {
    _failed.remove(hikeId);
    notifyListeners();
    listenTo(hikeId);
  }

  // your gear on one hike, for the my hikes line
  List<GearItem> claimedByMe(String hikeId) => [
    for (final item in _gear[hikeId] ?? const <GearItem>[])
      if (item.claimedById == _userId) item,
  ];

  // claim tap, returns a message if it failed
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

  // checkbox tap, only the claimer can check it
  Future<void> togglePacked(String hikeId, GearItem item) async {
    if (!item.canPack(_userId)) return;
    try {
      await _repository.setPacked(hikeId, item.id, !item.packed);
    } catch (_) {
      // the live list fixes the checkbox
    }
  }

  // unclaims something you haven't packed
  Future<void> unclaim(String hikeId, GearItem item) async {
    if (!item.canUnclaim(_userId)) return;
    try {
      await _repository.unclaimGear(hikeId, item.id);
    } catch (_) {
      // same, the live list shows what's saved
    }
  }

  // removes an item if you're allowed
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

  // from the add item popup, adds it unclaimed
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
