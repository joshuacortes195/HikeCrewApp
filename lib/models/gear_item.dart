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
  // week 4: the firebase uid of whoever is bringing it
  final String? claimedById;
  final String claimedByName; // week 3: their name, for the line under the item
  final bool packed;

  // true once someone has said they'll bring it
  bool get isClaimed => claimedById != null;

  // only the person who claimed it can check it off
  bool canPack(String? userId) => isClaimed && claimedById == userId;

  // week 4: you can hand back something you claimed as long as it isn't packed yet
  bool canUnclaim(String? userId) => canPack(userId) && !packed;

  // week 4: the host can remove anything, everyone else only their own unclaimed items
  bool canRemove(String? userId, {required bool isHost}) {
    if (isHost) return true;
    return addedById == userId && !isClaimed;
  }

  // week 4: builds an item from its firestore document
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

  // week 4: the item as a firestore document
  Map<String, dynamic> toMap() => {
    'name': name,
    'addedById': addedById,
    'claimedById': claimedById,
    'claimedByName': claimedByName,
    'packed': packed,
  };

  // makes a copy with a few things changed, used when you claim or pack an item
  // week 4: unclaim passes clearClaim since null can't mean "remove it" here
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
