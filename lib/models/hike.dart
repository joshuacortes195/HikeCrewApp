import 'date_text.dart';

// signal on the trail, like "Limited service"
enum CellService {
  none('None'),
  limited('Limited'),
  good('Good');

  const CellService(this.label);
  final String label;
}

// difficulty, the green pill and the filter chips
enum Difficulty {
  easy('Easy'),
  moderate('Moderate'),
  hard('Hard');

  const Difficulty(this.label);
  final String label;
}

// week 4: cancelled hikes drop out of the lists
enum HikeStatus { active, cancelled }

// the easy, moderate or hard rule
Difficulty difficultyFor(double miles, int elevationGainFeet) {
  if (miles >= 8 || elevationGainFeet >= 1500) return Difficulty.hard;
  if (miles < 3 && elevationGainFeet < 400) return Difficulty.easy;
  return Difficulty.moderate;
}

// one group hike
// week 4: matches hikes/{hikeId} in firestore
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
  // week 4: uid to name for the going list
  final Map<String, String> participantNames;
  // week 4: set when a place is picked, empty if typed
  final String? placeId;
  // week 4: the trail's place id, for its photo
  final String? trailPlaceId;
  final String placeName;
  final String formattedAddress;
  // week 3: where the trail is, null skips the weather card
  final double? latitude;
  final double? longitude;
  final HikeStatus status;
  final DateTime?
  createdAt; // null for a split second until firestore stamps it

  // week 3: true when we have coordinates
  bool get hasCoordinates => latitude != null && longitude != null;

  // difficulty from miles and gain
  Difficulty get difficulty => difficultyFor(miles, elevationGainFeet);

  // week 2: going count from the crew list
  int get goingCount => participantIds.length;

  // week 2: true if it hasn't happened yet
  bool get isUpcoming => dateTime.isAfter(DateTime.now());

  // week 4: true once the host cancels it
  bool get isCancelled => status == HikeStatus.cancelled;

  // week 4: checks by firebase uid
  bool isJoinedBy(String? userId) => participantIds.contains(userId);
  bool isHostedBy(String? userId) => hostId == userId;

  // week 4: meeting spot, picked place or typed text
  String get spotName => placeName.isNotEmpty ? placeName : location;

  // week 4: the line under the card title
  String get meetLine => trailName.isEmpty || trailName == title
      ? 'Meet at $spotName'
      : '$trailName · $spotName';

  // week 4: trail photo if we have it, else the meeting spot's
  String? get photoPlaceId => trailPlaceId ?? placeId;

  // miles, 4.6 stays 4.6 and 5.0 shows 5
  String get milesText =>
      miles == miles.roundToDouble() ? miles.toInt().toString() : '$miles';

  // date line like SAT, NOV 7 · 7:00 AM
  String get shortDateLine =>
      '${shortDate(dateTime)} · ${timeText(dateTime)}'.toUpperCase();

  // the miles / gain / service line on cards
  String get statsLine =>
      '$milesText mi  /  $elevationGainFeet ft gain  /  ${cellService.label} service';

  // week 2: copy with a new crew for join and leave
  // week 4: also status and id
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
