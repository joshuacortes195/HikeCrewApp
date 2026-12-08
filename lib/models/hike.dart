import 'date_text.dart';

// how much signal you get on the trail, shows as "Limited service" on cards and "Limited" in the details stats
enum CellService {
  none('None'),
  limited('Limited'),
  good('Good');

  const CellService(this.label);
  final String label;
}

// how hard a hike is, this is the green pill on the photo and what the filter chips check
enum Difficulty {
  easy('Easy'),
  moderate('Moderate'),
  hard('Hard');

  const Difficulty(this.label);
  final String label;
}

// week 4: active hikes show up everywhere, cancelled ones drop out of the lists
enum HikeStatus { active, cancelled }

// the easy, moderate or hard rule, shared by every hike and the live pill on the create hike form
Difficulty difficultyFor(double miles, int elevationGainFeet) {
  if (miles >= 8 || elevationGainFeet >= 1500) return Difficulty.hard;
  if (miles < 3 && elevationGainFeet < 400) return Difficulty.easy;
  return Difficulty.moderate;
}

// the two trail photos, each hike gets one picked from its id
const _photos = ['assets/images/rock.jpg', 'assets/images/forest.jpg'];

// one group hike, everything a hike card and the details screen need to show
// week 4: matches the hikes/{hikeId} document in firestore, the gear lives in its own collection now
class Hike {
  const Hike({
    required this.id,
    required this.hostId,
    required this.hostName,
    required this.title,
    required this.trailName,
    required this.location,
    required this.dateTime,
    required this.miles,
    required this.elevationGainFeet,
    required this.cellService,
    required this.planText,
    required this.participantIds,
    required this.participantNames,
    this.placeId,
    this.trailPlaceId,
    this.placeName = '',
    this.formattedAddress = '',
    this.latitude,
    this.longitude,
    this.status = HikeStatus.active,
    this.createdAt,
  });

  final String id;
  final String hostId; // week 4: the host's firebase uid
  final String hostName;
  final String title;
  final String trailName;
  final String
  location; // week 4: the plain text someone typed for where to meet
  final DateTime dateTime;
  final double miles;
  final int elevationGainFeet;
  final CellService cellService;
  final String planText;
  // week 4: uids of everyone going, the host is always first
  final List<String> participantIds;
  // week 4: uid to name, so the going list can show names without looking anyone up
  final Map<String, String> participantNames;
  // week 4: filled in when a place gets picked from the search, empty for a typed location
  final String? placeId;
  // week 4: the google place id of the trail that was picked, its photo shows on the cards
  final String? trailPlaceId;
  final String placeName;
  final String formattedAddress;
  // week 3: where the trail is, null if we couldn't find it so the weather card is skipped
  final double? latitude;
  final double? longitude;
  final HikeStatus status;
  final DateTime?
  createdAt; // null for a split second until firestore stamps it

  // week 3: true when we know where the hike is, the weather card needs this
  bool get hasCoordinates => latitude != null && longitude != null;

  // figures out the easy, moderate or hard pill from miles and elevation gain
  Difficulty get difficulty => difficultyFor(miles, elevationGainFeet);

  // week 2: "8 going" counts the people on the list, so joining updates it right away
  int get goingCount => participantIds.length;

  // week 2: true if the hike hasn't happened yet, splits my hikes into upcoming and past
  bool get isUpcoming => dateTime.isAfter(DateTime.now());

  // week 4: true once the host cancels it
  bool get isCancelled => status == HikeStatus.cancelled;

  // week 4: checks by firebase uid
  bool isJoinedBy(String? userId) => participantIds.contains(userId);
  bool isHostedBy(String? userId) => hostId == userId;

  // week 4: the meeting spot name, the picked place or whatever was typed
  String get spotName => placeName.isNotEmpty ? placeName : location;

  // week 4: the line under the card title, the trail is the title now so it just says where to meet
  String get meetLine => trailName.isEmpty || trailName == title
      ? 'Meet at $spotName'
      : '$trailName · $spotName';

  // week 4: which place's photo to show, the trail's if we have it, otherwise the meeting spot's
  String? get photoPlaceId => trailPlaceId ?? placeId;

  // week 4: same stock photo every time for the same hike, used when there's no place photo
  String get photoPath => _photos[id.codeUnits.fold(0, (a, b) => a + b) % 2];

  // miles for the cards and details stats, shows 4.6 as 4.6 and 5.0 as 5
  String get milesText =>
      miles == miles.roundToDouble() ? miles.toInt().toString() : '$miles';

  // the orange date line on each hike card, like SAT, NOV 7 · 7:00 AM
  String get shortDateLine =>
      '${shortDate(dateTime)} · ${timeText(dateTime)}'.toUpperCase();

  // the "4.6 mi / 850 ft gain / Limited service" line on each hike card
  String get statsLine =>
      '$milesText mi  /  $elevationGainFeet ft gain  /  ${cellService.label} service';

  // week 2: makes a copy with a new crew, used when you join or leave
  // week 4: also the status, used when the host cancels, and the id once a new hike is saved
  Hike copyWith({
    String? id,
    List<String>? participantIds,
    Map<String, String>? participantNames,
    HikeStatus? status,
  }) {
    return Hike(
      id: id ?? this.id,
      hostId: hostId,
      hostName: hostName,
      title: title,
      trailName: trailName,
      location: location,
      dateTime: dateTime,
      miles: miles,
      elevationGainFeet: elevationGainFeet,
      cellService: cellService,
      planText: planText,
      participantIds: participantIds ?? this.participantIds,
      participantNames: participantNames ?? this.participantNames,
      placeId: placeId,
      trailPlaceId: trailPlaceId,
      placeName: placeName,
      formattedAddress: formattedAddress,
      latitude: latitude,
      longitude: longitude,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
