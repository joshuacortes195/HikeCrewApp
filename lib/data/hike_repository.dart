import '../models/gear_item.dart';
import '../models/hike.dart';

// where hikes get loaded and saved
// week 4: firestore version, everything streams live
abstract class HikeRepository {
  // week 4: every hike, live
  Stream<List<Hike>> watchHikes();

  // week 4: saves a new hike, returns its id
  Future<String> addHike(Hike hike);

  // week 4: host edits or cancels
  Future<void> updateHike(Hike hike);
  Future<void> cancelHike(String hikeId);

  // week 4: join and leave, only touch your own spot
  Future<void> joinHike(String hikeId, String userId, String userName);
  Future<void> leaveHike(String hikeId, String userId);

  // week 4: renames you on all your hikes
  Future<void> renameInHikes(String userId, String name, List<Hike> myHikes);

  // week 4: one hike's shared checklist, live
  Stream<List<GearItem>> watchGear(String hikeId);
  Future<void> addGear(String hikeId, String name, String userId);
  // false if someone claimed it first
  Future<bool> claimGear(
    String hikeId,
    String gearId,
    String userId,
    String userName,
  );
  Future<void> unclaimGear(String hikeId, String gearId);
  Future<void> setPacked(String hikeId, String gearId, bool packed);
  Future<void> removeGear(String hikeId, String gearId);

  // week 4: the bookmarks for one account, live
  Stream<Set<String>> watchSaved(String userId);
  Future<void> setSaved(String userId, String hikeId, bool saved);
}
