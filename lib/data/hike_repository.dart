import '../models/chat_message.dart';
import '../models/gear_item.dart';
import '../models/hike.dart';

// where the hikes come from and where every change gets saved
// week 3: this is now just the list of jobs, the sqlite version saves to the phone and the in memory one is for tests
// week 4: the firestore version replaced sqlite, everything is a live stream so other phones' changes show up on their own
abstract class HikeRepository {
  // week 4: every hike, sent again whenever any of them changes
  Stream<List<Hike>> watchHikes();

  // week 4: saves a newly published hike and hands back its new id
  Future<String> addHike(Hike hike);

  // week 4: the host saves changes from manage hike, or cancels it
  Future<void> updateHike(Hike hike);
  Future<void> cancelHike(String hikeId);

  // week 4: join hike and leave hike, only ever touch the signed in person's own spot
  Future<void> joinHike(String hikeId, String userId, String userName);
  Future<void> leaveHike(String hikeId, String userId);

  // week 4: puts a new name on every hike you're part of, after edit profile
  Future<void> renameInHikes(String userId, String name, List<Hike> myHikes);

  // week 4: one hike's shared checklist, live
  Stream<List<GearItem>> watchGear(String hikeId);
  Future<void> addGear(String hikeId, String name, String userId);
  // hands back false if someone else got to it first
  Future<bool> claimGear(
    String hikeId,
    String gearId,
    String userId,
    String userName,
  );
  Future<void> unclaimGear(String hikeId, String gearId);
  Future<void> setPacked(String hikeId, String gearId, bool packed);
  Future<void> removeGear(String hikeId, String gearId);

  // week 4: the crew chat, the latest 100 messages, oldest first
  Stream<List<ChatMessage>> watchMessages(String hikeId);
  Future<void> sendMessage(
    String hikeId,
    String authorId,
    String authorName,
    String text,
  );
  Future<void> deleteMessage(String hikeId, String messageId);

  // week 4: the bookmarks for one account, live
  Stream<Set<String>> watchSaved(String userId);
  Future<void> setSaved(String userId, String hikeId, bool saved);
}
