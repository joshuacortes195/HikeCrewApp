import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/gear_item.dart';
import '../models/hike.dart';
import 'hike_docs.dart';
import 'hike_repository.dart';

// week 4: reads and writes hikes in firestore
class FirestoreHikeRepository implements HikeRepository {
  final _db = FirebaseFirestore.instance;

  // the hikes collection and the paths under it
  CollectionReference<Map<String, dynamic>> get _hikes =>
      _db.collection('hikes');
  CollectionReference<Map<String, dynamic>> _gear(String hikeId) =>
      _hikes.doc(hikeId).collection('gear');
  CollectionReference<Map<String, dynamic>> _saved(String userId) =>
      _db.collection('users').doc(userId).collection('saved');

  // every hike, sorted and filtered on the phone
  @override
  Stream<List<Hike>> watchHikes() {
    return _hikes.snapshots().map(
      (snap) => [for (final doc in snap.docs) hikeFromMap(doc.id, doc.data())],
    );
  }

  // saves a new hike, the server stamps createdAt
  @override
  Future<String> addHike(Hike hike) async {
    final doc = _hikes.doc();
    await doc.set({
      ...hikeToMap(hike),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  // saves the host's edits
  @override
  Future<void> updateHike(Hike hike) {
    return _hikes.doc(hike.id).update(editableFields(hike));
  }

  // marks it cancelled, it stays saved
  @override
  Future<void> cancelHike(String hikeId) {
    return _hikes.doc(hikeId).update({'status': HikeStatus.cancelled.name});
  }

  // adds just you, so two joins can't clash
  @override
  Future<void> joinHike(String hikeId, String userId, String userName) {
    return _hikes.doc(hikeId).update({
      'participantIds': FieldValue.arrayUnion([userId]),
      'participantNames.$userId': userName,
    });
  }

  // takes just you back off
  @override
  Future<void> leaveHike(String hikeId, String userId) {
    return _hikes.doc(hikeId).update({
      'participantIds': FieldValue.arrayRemove([userId]),
      'participantNames.$userId': FieldValue.delete(),
    });
  }

  // puts your new name on all your hikes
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

  // one hike's checklist, oldest first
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

  // claims it in a transaction so only one person gets it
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

  // your bookmarks, doc ids are hike ids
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
