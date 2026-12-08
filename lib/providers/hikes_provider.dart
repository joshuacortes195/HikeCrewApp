import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/hike_repository.dart';
import '../models/app_user.dart';
import '../models/hike.dart';
import '../models/hike_filter.dart';

// the app's shared memory, the hike list, who's going, which chip is picked, search and bookmarks
// week 4: listens to firestore so changes from other phones show up on their own, the gear moved to its own provider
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

  // week 3: runs whenever someone logs in or out, swaps in that person's bookmarks
  // week 4: starts or stops the live firestore listeners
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

  // week 4: listens to every hike and your bookmarks, the spinner shows until the first answer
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

  // week 4: cancels the listeners when you log out
  void _stopListening() {
    _hikesSub?.cancel();
    _savedSub?.cancel();
    _hikesSub = null;
    _savedSub = null;
  }

  // week 4: the try again button when the hikes couldn't load
  void retry() {
    if (_userId == null) return;
    _stopListening();
    _listen();
    notifyListeners();
  }

  // week 4: runs a save, hands back false if it failed so the screen can say so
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

  // the cards the all hikes screen actually shows, after the chip and search bar filter them
  // week 4: only upcoming hikes, since anyone can post now and old ones would pile up
  List<Hike> get visibleHikes => filterHikes(
    _live.where((h) => h.isUpcoming).toList(),
    search: _searchText,
    difficulty: _selectedDifficulty,
    savedOnly: _savedOnly,
    savedIds: _savedIds,
  );

  // week 4: true when there are no hikes at all yet, not just none for this filter
  bool get noHikesYet => !_live.any((h) => h.isUpcoming);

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

  // week 4: ids of every hike you're part of, the gear provider listens to these for your gear line
  List<String> get myHikeIds => [
    for (final h in _live)
      if (h.isJoinedBy(_userId)) h.id,
  ];

  // week 2: the you are going cards on my hikes, upcoming hikes you joined, soonest first
  List<Hike> get upcomingJoined =>
      _live.where((h) => h.isUpcoming && h.isJoinedBy(_userId)).toList();

  // week 2: the you are hosting cards on my hikes, upcoming hikes you host
  List<Hike> get hosting =>
      _live.where((h) => h.isUpcoming && h.isHostedBy(_userId)).toList();

  // week 2: the past hikes toggle on my hikes, hikes you went on that already happened
  List<Hike> get pastHikes => _live
      .where((h) => !h.isUpcoming && h.isJoinedBy(_userId))
      .toList()
      .reversed
      .toList();

  // week 2: the hikes joined and hikes hosted numbers on the profile
  int get joinedCount => _live.where((h) => h.isJoinedBy(_userId)).length;
  int get hostedCount => _live.where((h) => h.isHostedBy(_userId)).length;

  // week 2: puts hikes in date order, soonest first
  List<Hike> _sorted(Iterable<Hike> hikes) =>
      hikes.toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  // week 2: runs when you tap join hike, adds you to the crew so the going count goes up
  // week 4: firestore shows the change on this phone right away, then on everyone else's
  Future<bool> joinHike(String hikeId) async {
    final hike = hikeById(hikeId);
    final userId = _userId;
    if (hike == null || userId == null) return false;
    if (hike.isJoinedBy(userId) || hike.isCancelled) return false;
    return _save(() => _repository.joinHike(hikeId, userId, _userName));
  }

  // week 2: runs when you tap leave hike, takes you off the crew, the host can't leave their own hike
  Future<bool> leaveHike(String hikeId) async {
    final hike = hikeById(hikeId);
    final userId = _userId;
    if (hike == null || userId == null || hike.isHostedBy(userId)) return false;
    return _save(() => _repository.leaveHike(hikeId, userId));
  }

  // week 2: adds the new hike from the create hike form
  // week 4: you're the host and the first one going, hands back the new id or null if it failed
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

  // week 4: saves the host's changes from manage hike, only the host can do this
  Future<bool> updateHike(Hike hike) async {
    final current = hikeById(hike.id);
    if (current == null || !current.isHostedBy(_userId)) return false;
    return _save(() => _repository.updateHike(hike));
  }

  // week 4: the host cancels, it drops out of everyone's lists
  Future<bool> cancelHike(String hikeId) async {
    final hike = hikeById(hikeId);
    if (hike == null || !hike.isHostedBy(_userId)) return false;
    return _save(() => _repository.cancelHike(hikeId));
  }

  // week 4: after edit profile, puts your new name on every hike you're in
  Future<bool> renameInHikes(String name) async {
    final userId = _userId;
    if (userId == null) return false;
    final mine = _hikes.where((h) => h.isJoinedBy(userId)).toList();
    if (mine.isEmpty) return true;
    return _save(() => _repository.renameInHikes(userId, name.trim(), mine));
  }

  bool isSaved(String hikeId) => _savedIds.contains(hikeId);

  // runs when you tap the bookmark on a hike card, saves or unsaves that hike
  // week 3: bookmarks are saved per account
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
