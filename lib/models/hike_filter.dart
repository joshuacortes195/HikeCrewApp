import 'hike.dart';

// week 3: the search bar rule, matches the title, trail, location or meeting spot, ignoring caps
bool matchesSearch(Hike hike, String search) {
  final words = search.trim().toLowerCase();
  if (words.isEmpty) return true;
  return [
    hike.title,
    hike.trailName,
    hike.location,
    hike.meetingSpot,
  ].any((field) => field.toLowerCase().contains(words));
}

// week 3: the cards all hikes shows, the search bar and the chips work together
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
