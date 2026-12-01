import 'package:flutter/foundation.dart';

import '../data/hike_repository.dart';
import '../models/app_user.dart';
import '../models/gear_item.dart';
import '../models/hike.dart';
import '../models/hike_filter.dart';

// the app's shared memory, the hike list, who's going, the gear, which chip is picked, search and bookmarks
class HikesProvider extends ChangeNotifier {
  HikesProvider(this._repository);

  final HikeRepository _repository;

  List<Hike> _hikes = [];
  bool _isLoading = false;
  bool _loadFailed = false; // week 3: true if the database wouldn't load
  Difficulty? _selectedDifficulty; // null means the all hikes chip is picked
  bool _savedOnly = false; // week 3: true when the saved chip is picked
  String _searchText = '';
  Set<String> _savedIds = {};
  int? _userId; // week 3: the signed in account, null on the login screen
  String _userName = '';

  bool get isLoading => _isLoading;
  bool get loadFailed => _loadFailed;
  Difficulty? get selectedDifficulty => _selectedDifficulty;
  bool get savedOnly => _savedOnly;
  bool get isSearching => _searchText.isNotEmpty;
  int? get userId => _userId;

  // week 3: runs whenever someone logs in or out, swaps in that person's bookmarks
  void setUser(AppUser? user) {
    final changed = user?.id != _userId;
    _userId = user?.id;
    _userName = user?.name ?? '';
    if (!changed) return;
    // fresh filters for the new person, then their bookmarks
    _savedIds = {};
    _savedOnly = false;
    _selectedDifficulty = null;
    _searchText = '';
    _loadSaved();
  }

  // loads the hikes when the app opens, the all hikes screen shows a spinner until this finishes
  // week 3: the spinner only shows on the first load, and a failed load shows the retry message
  Future<void> loadHikes() async {
    _isLoading = _hikes.isEmpty;
    _loadFailed = false;
    notifyListeners();
    try {
      _hikes = await _repository.fetchHikes();
    } catch (_) {
      _loadFailed = true;
    }
    _isLoading = false;
    notifyListeners();
  }

  // week 3: loads the signed in person's bookmarks from the database
  Future<void> _loadSaved() async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final ids = await _repository.savedHikeIds(userId);
      // skip if someone else logged in meanwhile
      if (userId == _userId) _savedIds = ids;
    } catch (_) {
      _savedIds = {};
    }
    notifyListeners();
  }

  // week 3: saves a change to the database, if that fails it reloads so the screen matches what's really saved
  Future<void> _save(Future<void> Function() write) async {
    try {
      await write();
    } catch (_) {
      await loadHikes();
      await _loadSaved();
    }
  }

  // the cards the all hikes screen actually shows, after the chip and search bar filter them
  List<Hike> get visibleHikes => filterHikes(
    _hikes,
    search: _searchText,
    difficulty: _selectedDifficulty,
    savedOnly: _savedOnly,
    savedIds: _savedIds,
  );

  // runs when you tap a chip on the all hikes screen, filters the list by difficulty
  void selectDifficulty(Difficulty? difficulty) {
    _selectedDifficulty = difficulty;
    _savedOnly = false;
    notifyListeners();
  }

  // week 3: runs when you tap the saved chip, shows only your bookmarked hikes
  void showSaved() {
    _selectedDifficulty = null;
    _savedOnly = true;
    notifyListeners();
  }

  // runs as you type in the all hikes search bar, narrows the list
  void search(String text) {
    _searchText = text.trim();
    notifyListeners();
  }

  // week 2: finds one hike by id, the details screen uses this so it always shows the latest version
  Hike? hikeById(String hikeId) {
    for (final hike in _hikes) {
      if (hike.id == hikeId) return hike;
    }
    return null;
  }

  // week 2: the you are going cards on my hikes, upcoming hikes you joined, soonest first
  List<Hike> get upcomingJoined =>
      _sorted(_hikes.where((h) => h.isUpcoming && h.isJoinedBy(_userId)));

  // week 2: the you are hosting cards on my hikes, upcoming hikes you host
  List<Hike> get hosting =>
      _sorted(_hikes.where((h) => h.isUpcoming && h.isHostedBy(_userId)));

  // week 2: the past hikes toggle on my hikes, hikes you went on that already happened
  List<Hike> get pastHikes =>
      _sorted(_hikes.where((h) => !h.isUpcoming && h.isJoinedBy(_userId)))
          .reversed
          .toList();

  // week 2: the hikes joined and hikes hosted numbers on the profile
  int get joinedCount => _hikes.where((h) => h.isJoinedBy(_userId)).length;
  int get hostedCount => _hikes.where((h) => h.isHostedBy(_userId)).length;

  // week 2: puts hikes in date order, soonest first
  List<Hike> _sorted(Iterable<Hike> hikes) =>
      hikes.toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  // week 2: runs when you tap join hike, adds you to the crew so the going count goes up
  // week 3: every change below updates the screen first, then saves to the database
  Future<void> joinHike(String hikeId) async {
    final hike = hikeById(hikeId);
    final userId = _userId;
    if (hike == null || userId == null || hike.isJoinedBy(userId)) return;
    _replace(hike.copyWith(crewIds: [...hike.crewIds, userId]));
    await _save(() => _repository.joinHike(hikeId, userId));
  }

  // week 2: runs when you tap leave hike, takes you off the crew, the host can't leave their own hike
  Future<void> leaveHike(String hikeId) async {
    final hike = hikeById(hikeId);
    final userId = _userId;
    if (hike == null || userId == null || hike.isHostedBy(userId)) return;
    final crew = hike.crewIds.where((id) => id != userId).toList();
    _replace(hike.copyWith(crewIds: crew));
    await _save(() => _repository.leaveHike(hikeId, userId));
  }

  // week 2: adds the new hike from the create hike form to our list
  Future<void> addHike(Hike hike) async {
    _hikes = [..._hikes, hike];
    notifyListeners();
    await _save(() => _repository.addHike(hike));
  }

  // week 2: runs when you tap claim on the gear tab, only works if nobody has it yet
  Future<void> claimGear(String hikeId, String gearId) async {
    final userId = _userId;
    if (userId == null) return;
    await _updateGear(hikeId, gearId, (item) {
      if (item.isClaimed) return item;
      return item.copyWith(claimedById: userId, claimedByName: _userName);
    });
  }

  // week 2: runs when you tap a checkbox on the gear tab, only the person who claimed it can check it off
  Future<void> togglePacked(String hikeId, String gearId) async {
    await _updateGear(hikeId, gearId, (item) {
      if (!item.canPack(_userId)) return item;
      return item.copyWith(packed: !item.packed);
    });
  }

  // week 2: runs from the add a shared item dialog, adds the item as unclaimed
  Future<void> addGear(String hikeId, String name) async {
    final hike = hikeById(hikeId);
    final cleanName = name.trim();
    if (hike == null || cleanName.isEmpty) return;
    final item = GearItem(
      id: '$hikeId-${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
    );
    _replace(hike.copyWith(gear: [...hike.gear, item]));
    await _save(() => _repository.saveGear(hikeId, item));
  }

  // week 2: changes one gear item on one hike, shared by claim and pack
  Future<void> _updateGear(
    String hikeId,
    String gearId,
    GearItem Function(GearItem item) change,
  ) async {
    final hike = hikeById(hikeId);
    if (hike == null) return;
    final gear = [
      for (final item in hike.gear) item.id == gearId ? change(item) : item,
    ];
    _replace(hike.copyWith(gear: gear));
    // week 3: saves the changed item
    final changed = gear.firstWhere((item) => item.id == gearId);
    await _save(() => _repository.saveGear(hikeId, changed));
  }

  // week 2: swaps the old version of a hike for the new one and tells every screen to redraw
  void _replace(Hike updated) {
    _hikes = [for (final h in _hikes) h.id == updated.id ? updated : h];
    notifyListeners();
  }

  bool isSaved(String hikeId) => _savedIds.contains(hikeId);

  // runs when you tap the bookmark on a hike card, saves or unsaves that hike
  // week 3: bookmarks are saved per account in the database
  Future<void> toggleSaved(String hikeId) async {
    final userId = _userId;
    if (userId == null) return;
    final saved = !_savedIds.contains(hikeId);
    saved ? _savedIds.add(hikeId) : _savedIds.remove(hikeId);
    notifyListeners();
    await _save(() => _repository.setSaved(userId, hikeId, saved));
  }
}
