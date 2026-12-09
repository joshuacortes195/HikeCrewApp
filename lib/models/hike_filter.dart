import 'hike.dart';

// week 3: search matches title, trail, location or meeting spot
// week 4: meeting spot includes the picked place and address
bool matchesSearch(Hike hike, String search) {
  final words = search.trim().toLowerCase();
  if (words.isEmpty) return true;
  return [
    hike.title,
    hike.trailName,
    hike.location,
    hike.placeName,
    hike.formattedAddress,
  ].any((field) => field.toLowerCase().contains(words));
}

// week 3: what all hikes shows after search and chips
List<Hike> filterHikes(
  List<Hike> hikes, {
  String search = '',
  Difficulty? difficulty, // null means any difficulty
  bool savedOnly = false, // the saved chip
  Set<String> savedIds = const {},
}) {
  return hikes.where((hike) {
    if (difficulty != null && hike.difficulty != difficulty) return false;
    if (savedOnly && !savedIds.contains(hike.id)) return false;
    return matchesSearch(hike, search);
  }).toList();
}
