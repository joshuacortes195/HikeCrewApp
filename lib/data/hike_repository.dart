import '../models/gear_item.dart';
import '../models/hike.dart';

// where the hikes come from and where every change gets saved
// week 3: this is now just the list of jobs, the sqlite version saves to the phone and the in memory one is for tests
abstract class HikeRepository {
  // week 3: every hike with its crew and gear, loaded when the app opens
  Future<List<Hike>> fetchHikes();

  // week 3: saves a newly published hike, with the host as the first one going
  Future<void> addHike(Hike hike);

  // week 3: join hike and leave hike
  Future<void> joinHike(String hikeId, int userId);
  Future<void> leaveHike(String hikeId, int userId);

  // week 3: saves a new or changed gear item, used by claim, pack and add gear
  Future<void> saveGear(String hikeId, GearItem item);

  // week 3: the bookmarks for one account
  Future<Set<String>> savedHikeIds(int userId);
  Future<void> setSaved(int userId, String hikeId, bool saved);
}
