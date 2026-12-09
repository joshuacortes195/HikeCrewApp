import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/hike_repository.dart';
import '../models/app_user.dart';
import '../models/hike.dart';
import '../models/hike_filter.dart';

// shared app state, hikes, filters, search and bookmarks
// week 4: live from firestore, gear has its own provider
class HikesProvider extends ChangeNotifier {
  HikesProvider(this._repository);

  final HikeRepository _repository;
  StreamSubscription<List<Hike>>? _hikesSub;
  StreamSubscription<Set<String>>? _savedSub;

  List<Hike> _hikes = [];
  bool _isLoading = false;
  bool _loadFailed = false; // week 3: true if the hikes wouldn't load
  Difficulty? _selectedDifficulty; // null means the all hikes chip is picked
  bool _savedOnly = false; // week 3: true when the saved chip is picked
  String _searchText = '';
  Set<String> _savedIds = {};
  String?
  _userId; // week 4: the signed in firebase uid, null on the login screen
  String _userName = '';

  bool get isLoading => _isLoading;
  bool get loadFailed => _loadFailed;
  Difficulty? get selectedDifficulty => _selectedDifficulty;
  bool get savedOnly => _savedOnly;
  bool get isSearching => _searchText.isNotEmpty;
  String? get userId => _userId;
  String get userName => _userName;

  // week 3: on log in or out, loads that person's bookmarks
  // week 4: starts or stops the firestore listeners
  void setUser(AppUser? user) {
    _userName = user?.name ?? '';
    if (user?.id == _userId) return;
    _userId = user?.id;
    _stopListening();
    // fresh filters for the new person
    _hikes = [];
    _savedIds = {};
    _savedOnly = false;
    _selectedDifficulty = null;
    _searchText = '';
    if (_userId != null) _listen();
  }

  // week 4: listens to hikes and bookmarks, spinner until first data
  void _listen() {
    final userId = _userId!;
    _isLoading = true;
    _loadFailed = false;
    _hikesSub = _repository.watchHikes().listen(
      (hikes) {
        _hikes = hikes;
        _isLoading = false;
        _loadFailed = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _loadFailed = true;
        notifyListeners();
      },
    );
    _savedSub = _repository.watchSaved(userId).listen((ids) {
      _savedIds = ids;
      notifyListeners();
    }, onError: (_) {});
  }

  // week 4: stops listening on log out
  void _stopListening() {
    _hikesSub?.cancel();
    _savedSub?.cancel();
    _hikesSub = null;
    _savedSub = null;
  }

  // week 4: try again when hikes didn't load
  void retry() {
    if (_userId == null) return;
    _stopListening();
    _listen();
    notifyListeners();
  }

  // week 4: runs a save, false if it failed
  Future<bool> _save(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } catch (_) {
      return false;
    }
  }

  // week 4: hikes that aren't cancelled, soonest first
  List<Hike> get _live => _sorted(_hikes.where((h) => !h.isCancelled));

  // what all hikes shows after chips and search
  // week 4: upcoming only so old ones don't pile up
  List<Hike> get visibleHikes => filterHikes(
    _live.where((h) => h.isUpcoming).toList(),
    search: _searchText,
    difficulty: _selectedDifficulty,
    savedOnly: _savedOnly,
    savedIds: _savedIds,
  );

  // week 4: true when there are no hikes at all
  bool get noHikesYet => !_live.any((h) => h.isUpcoming);

  // difficulty chip tap
  void selectDifficulty(Difficulty? difficulty) {
    _selectedDifficulty = difficulty;
    _savedOnly = false;
    notifyListeners();
  }

  // week 3: saved chip tap, bookmarks only
  void showSaved() {
    _selectedDifficulty = null;
    _savedOnly = true;
    notifyListeners();
  }

  // search bar typing
  void search(String text) {
    _searchText = text.trim();
    notifyListeners();
  }

  // week 2: one hike by id so details stays current
  Hike? hikeById(String hikeId) {
    for (final hike in _hikes) {
      if (hike.id == hikeId) return hike;
    }
    return null;
  }

  // week 4: ids of your hikes, for the gear provider
  List<String> get myHikeIds => [
    for (final h in _live)
      if (h.isJoinedBy(_userId)) h.id,
  ];

  // week 2: you are going, upcoming, soonest first
  List<Hike> get upcomingJoined =>
      _live.where((h) => h.isUpcoming && h.isJoinedBy(_userId)).toList();

  // week 2: you are hosting, upcoming
  List<Hike> get hosting =>
      _live.where((h) => h.isUpcoming && h.isHostedBy(_userId)).toList();

  // week 2: past hikes you went on
  List<Hike> get pastHikes => _live
      .where((h) => !h.isUpcoming && h.isJoinedBy(_userId))
      .toList()
      .reversed
      .toList();

  // week 2: joined and hosted counts for the profile
  int get joinedCount => _live.where((h) => h.isJoinedBy(_userId)).length;
  int get hostedCount => _live.where((h) => h.isHostedBy(_userId)).length;

  // week 2: puts hikes in date order, soonest first
  List<Hike> _sorted(Iterable<Hike> hikes) =>
      hikes.toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  // week 2: join hike, adds you to the crew
  // week 4: shows here right away, then everywhere
  Future<bool> joinHike(String hikeId) async {
    final hike = hikeById(hikeId);
    final userId = _userId;
    if (hike == null || userId == null) return false;
    if (hike.isJoinedBy(userId) || hike.isCancelled) return false;
    return _save(() => _repository.joinHike(hikeId, userId, _userName));
  }

  // week 2: leave hike, hosts can't leave
  Future<bool> leaveHike(String hikeId) async {
    final hike = hikeById(hikeId);
    final userId = _userId;
    if (hike == null || userId == null || hike.isHostedBy(userId)) return false;
    return _save(() => _repository.leaveHike(hikeId, userId));
  }

  // week 2: adds a hike from the form
  // week 4: you host it, returns the new id or null
  Future<String?> addHike(Hike hike) async {
    final userId = _userId;
    if (userId == null) return null;
    final mine = hike.copyWith(
      participantIds: [userId],
      participantNames: {userId: _userName},
    );
    try {
      return await _repository.addHike(mine);
    } catch (_) {
      return null;
    }
  }

  // week 4: host saves edits from manage hike
  Future<bool> updateHike(Hike hike) async {
    final current = hikeById(hike.id);
    if (current == null || !current.isHostedBy(_userId)) return false;
    return _save(() => _repository.updateHike(hike));
  }

  // week 4: host cancels, it leaves every list
  Future<bool> cancelHike(String hikeId) async {
    final hike = hikeById(hikeId);
    if (hike == null || !hike.isHostedBy(_userId)) return false;
    return _save(() => _repository.cancelHike(hikeId));
  }

  // week 4: puts your new name on your hikes
  Future<bool> renameInHikes(String name) async {
    final userId = _userId;
    if (userId == null) return false;
    final mine = _hikes.where((h) => h.isJoinedBy(userId)).toList();
    if (mine.isEmpty) return true;
    return _save(() => _repository.renameInHikes(userId, name.trim(), mine));
  }

  bool isSaved(String hikeId) => _savedIds.contains(hikeId);

  // bookmark tap, saves or unsaves
  // week 3: bookmarks are per account
  Future<void> toggleSaved(String hikeId) async {
    final userId = _userId;
    if (userId == null) return;
    final saved = !_savedIds.contains(hikeId);
    saved ? _savedIds.add(hikeId) : _savedIds.remove(hikeId);
    notifyListeners();
    await _save(() => _repository.setSaved(userId, hikeId, saved));
  }

  // week 4: stops listening when the app closes
  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }
}
