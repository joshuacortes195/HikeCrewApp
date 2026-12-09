// week 2: one thing on a hike's shared checklist, like the first-aid kit
class GearItem {
  const GearItem({
    required this.id,
    required this.name,
    this.addedById = '', // week 4: whoever put it on the list
    this.claimedById, // week 3: null means nobody is bringing it yet
    this.claimedByName = '',
    this.packed = false,
  });

  final String id;
  final String name;
  final String addedById;
  // week 4: uid of who's bringing it
  final String? claimedById;
  final String claimedByName; // week 3: their name, for the line under the item
  final bool packed;

  // true once someone claims it
  bool get isClaimed => claimedById != null;

  // only the person who claimed it can check it off
  bool canPack(String? userId) => isClaimed && claimedById == userId;

  // week 4: you can unclaim until it's packed
  bool canUnclaim(String? userId) => canPack(userId) && !packed;

  // week 4: host removes anything, others their own unclaimed items
  bool canRemove(String? userId, {required bool isHost}) {
    if (isHost) return true;
    return addedById == userId && !isClaimed;
  }

  // week 4: from a firestore doc
  factory GearItem.fromMap(String id, Map<String, dynamic> data) {
    return GearItem(
      id: id,
      name: data['name'] as String? ?? '',
      addedById: data['addedById'] as String? ?? '',
      claimedById: data['claimedById'] as String?,
      claimedByName: data['claimedByName'] as String? ?? '',
      packed: data['packed'] as bool? ?? false,
    );
  }

  // week 4: as a firestore doc
  Map<String, dynamic> toMap() => {
    'name': name,
    'addedById': addedById,
    'claimedById': claimedById,
    'claimedByName': claimedByName,
    'packed': packed,
  };

  // copy with changes, for claim and pack
  // week 4: clearClaim since null can't mean remove
  GearItem copyWith({
    String? claimedById,
    String? claimedByName,
    bool? packed,
    bool clearClaim = false,
  }) {
    return GearItem(
      id: id,
      name: name,
      addedById: addedById,
      claimedById: clearClaim ? null : claimedById ?? this.claimedById,
      claimedByName: clearClaim ? '' : claimedByName ?? this.claimedByName,
      packed: packed ?? this.packed,
    );
  }
}
