// week 2: one thing on a hike's shared checklist, like the first-aid kit
class GearItem {
  const GearItem({
    required this.id,
    required this.name,
    this.claimedById, // week 3: null means nobody is bringing it yet
    this.claimedByName = '',
    this.packed = false,
  });

  final String id;
  final String name;
  final int? claimedById; // week 3: the user id of whoever is bringing it
  final String claimedByName; // week 3: their name, for the line under the item
  final bool packed;

  // true once someone has said they'll bring it
  bool get isClaimed => claimedById != null;

  // only the person who claimed it can check it off
  bool canPack(int? userId) => isClaimed && claimedById == userId;

  // makes a copy with a few things changed, used when you claim or pack an item
  GearItem copyWith({int? claimedById, String? claimedByName, bool? packed}) {
    return GearItem(
      id: id,
      name: name,
      claimedById: claimedById ?? this.claimedById,
      claimedByName: claimedByName ?? this.claimedByName,
      packed: packed ?? this.packed,
    );
  }
}
