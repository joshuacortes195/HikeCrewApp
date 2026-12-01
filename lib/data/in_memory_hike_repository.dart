import '../models/gear_item.dart';
import '../models/hike.dart';
import 'hike_repository.dart';
import 'sample_data.dart';

// week 3: the old keep it in memory version, the tests use it so they don't need a real database
class InMemoryHikeRepository implements HikeRepository {
  final List<Hike> _hikes = sampleHikes();
  // user id to their bookmarked hike ids
  final Map<int, Set<String>> _saved = {};

  // hands back the sample hikes
  @override
  Future<List<Hike>> fetchHikes() async => [..._hikes];

  // remembers a new hike
  @override
  Future<void> addHike(Hike hike) async => _hikes.add(hike);

  // the provider already updated its own list, so nothing else needs saving here
  @override
  Future<void> joinHike(String hikeId, int userId) async {}

  @override
  Future<void> leaveHike(String hikeId, int userId) async {}

  @override
  Future<void> saveGear(String hikeId, GearItem item) async {}

  // bookmarks per account
  @override
  Future<Set<String>> savedHikeIds(int userId) async => {...?_saved[userId]};

  @override
  Future<void> setSaved(int userId, String hikeId, bool saved) async {
    final ids = _saved.putIfAbsent(userId, () => {});
    saved ? ids.add(hikeId) : ids.remove(hikeId);
  }
}
