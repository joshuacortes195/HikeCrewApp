import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';
import '../models/gear_item.dart';
import '../models/hike.dart';
import 'hike_docs.dart';
import 'hike_repository.dart';

// week 4: the real repository, reads and writes everything in firestore so every phone sees the same hikes
class FirestoreHikeRepository implements HikeRepository {
  final _db = FirebaseFirestore.instance;

  // the hikes collection and the paths under it
  CollectionReference<Map<String, dynamic>> get _hikes =>
      _db.collection('hikes');
  CollectionReference<Map<String, dynamic>> _gear(String hikeId) =>
      _hikes.doc(hikeId).collection('gear');
  CollectionReference<Map<String, dynamic>> _messages(String hikeId) =>
      _hikes.doc(hikeId).collection('messages');
  CollectionReference<Map<String, dynamic>> _saved(String userId) =>
      _db.collection('users').doc(userId).collection('saved');

  // listens to the whole hikes collection, sorting and filtering happen on the phone so no extra indexes are needed
  @override
  Stream<List<Hike>> watchHikes() {
    return _hikes.snapshots().map(
      (snap) => [for (final doc in snap.docs) hikeFromMap(doc.id, doc.data())],
    );
  }

  // saves a new hike with a fresh id, the server stamps createdAt
  @override
  Future<String> addHike(Hike hike) async {
    final doc = _hikes.doc();
    await doc.set({
      ...hikeToMap(hike),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  // saves the host's changes, only the fields manage hike can touch
  @override
  Future<void> updateHike(Hike hike) {
    return _hikes.doc(hike.id).update(editableFields(hike));
  }

  // cancels the hike, it stays saved so people who open it see it was cancelled
  @override
  Future<void> cancelHike(String hikeId) {
    return _hikes.doc(hikeId).update({'status': HikeStatus.cancelled.name});
  }

  // adds just your uid and your name, so two people joining at once can't wipe each other out
  @override
  Future<void> joinHike(String hikeId, String userId, String userName) {
    return _hikes.doc(hikeId).update({
      'participantIds': FieldValue.arrayUnion([userId]),
      'participantNames.$userId': userName,
    });
  }

  // takes just your uid and your name back off
  @override
  Future<void> leaveHike(String hikeId, String userId) {
    return _hikes.doc(hikeId).update({
      'participantIds': FieldValue.arrayRemove([userId]),
      'participantNames.$userId': FieldValue.delete(),
    });
  }

  // updates your name on every hike you're in all at once, plus the host name on the ones you host
  @override
  Future<void> renameInHikes(String userId, String name, List<Hike> myHikes) {
    final batch = _db.batch();
    for (final hike in myHikes) {
      batch.update(_hikes.doc(hike.id), {
        'participantNames.$userId': name,
        if (hike.isHostedBy(userId)) 'hostName': name,
      });
    }
    return batch.commit();
  }

  // listens to one hike's checklist, oldest items first like the order they were added
  @override
  Stream<List<GearItem>> watchGear(String hikeId) {
    return _gear(hikeId)
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snap) => [
            for (final doc in snap.docs) GearItem.fromMap(doc.id, doc.data()),
          ],
        );
  }

  // adds an unclaimed item to the checklist
  @override
  Future<void> addGear(String hikeId, String name, String userId) {
    return _gear(hikeId).add({
      ...GearItem(id: '', name: name, addedById: userId).toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // claims the gear in a transaction so two people cannot take it
  // the transaction reads the item fresh from the server, and if two phones tap claim at the same moment
  // firestore reruns the slower one, which then sees the item is taken and backs off
  @override
  Future<bool> claimGear(
    String hikeId,
    String gearId,
    String userId,
    String userName,
  ) {
    final ref = _gear(hikeId).doc(gearId);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists || snap.data()?['claimedById'] != null) return false;
      tx.update(ref, {'claimedById': userId, 'claimedByName': userName});
      return true;
    });
  }

  // hands an item back so someone else can claim it
  @override
  Future<void> unclaimGear(String hikeId, String gearId) {
    return _gear(hikeId)
        .doc(gearId)
        .update({'claimedById': null, 'claimedByName': '', 'packed': false});
  }

  // checks or unchecks an item you claimed
  @override
  Future<void> setPacked(String hikeId, String gearId, bool packed) {
    return _gear(hikeId).doc(gearId).update({'packed': packed});
  }

  // takes an item off the checklist
  @override
  Future<void> removeGear(String hikeId, String gearId) {
    return _gear(hikeId).doc(gearId).delete();
  }

  // listens for new chat messages, newest 100 from the server then flipped so the newest sits at the bottom
  @override
  Stream<List<ChatMessage>> watchMessages(String hikeId) {
    return _messages(hikeId)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snap) => [
            for (final doc in snap.docs.reversed)
              ChatMessage.fromMap(doc.id, doc.data()),
          ],
        );
  }

  // posts a message, the server stamps the time so everyone's clocks agree
  @override
  Future<void> sendMessage(
    String hikeId,
    String authorId,
    String authorName,
    String text,
  ) {
    return _messages(hikeId).add({
      'authorId': authorId,
      'authorName': authorName,
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // deletes one message
  @override
  Future<void> deleteMessage(String hikeId, String messageId) {
    return _messages(hikeId).doc(messageId).delete();
  }

  // listens to your bookmarks, the document ids are the hike ids
  @override
  Stream<Set<String>> watchSaved(String userId) {
    return _saved(userId)
        .snapshots()
        .map((snap) => {for (final doc in snap.docs) doc.id});
  }

  // saves or removes one bookmark
  @override
  Future<void> setSaved(String userId, String hikeId, bool saved) {
    final doc = _saved(userId).doc(hikeId);
    if (!saved) return doc.delete();
    return doc.set({'savedAt': FieldValue.serverTimestamp()});
  }
}
