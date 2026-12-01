import '../models/app_user.dart';
import '../models/gear_item.dart';
import '../models/hike.dart';

// week 3: the sample crew and hikes, saved into the database the first time the app opens

// the sample crew, they show up in going counts and gear claims but have no password so nobody can log in as them
final sampleUsers = [
  for (final (id, name) in [
    (1, 'Maya'),
    (2, 'Leo'),
    (3, 'Priya'),
    (4, 'Sam'),
    (5, 'Ava'),
    (6, 'Diego'),
    (7, 'Nora'),
  ])
    AppUser(id: id, name: name, email: '', bio: '', createdAt: DateTime(2026)),
];

// the next time a weekday comes around, so the sample hikes are always upcoming
// weekday uses dart's numbers, 6 is saturday and 7 is sunday
DateTime _next(int weekday, int hour, int minute, {int extraWeeks = 0}) {
  final now = DateTime.now();
  var daysAway = (weekday - now.weekday) % 7;
  if (daysAway == 0) daysAway = 7; // today doesn't count, skip to next week
  final day = DateTime(
    now.year,
    now.month,
    now.day + daysAway + extraWeeks * 7,
  );
  return DateTime(day.year, day.month, day.day, hour, minute);
}

// the three sample hikes, eagle rock, fern dell and griffith, with rough coordinates for the weather card
List<Hike> sampleHikes() => [
  Hike(
    id: 'eagle-rock',
    title: 'Sunrise at Eagle Rock',
    trailName: 'Eagle Rock Trail',
    location: 'Topanga, CA',
    meetingSpot: 'Trippet Ranch parking lot',
    dateTime: _next(DateTime.saturday, 7, 0),
    miles: 4.6,
    elevationGainFeet: 850,
    cellService: CellService.limited,
    hostId: 1,
    hostName: 'Maya',
    crewIds: const [1, 2, 3, 4, 5, 6, 7],
    gear: const [
      GearItem(
        id: 'er-first-aid',
        name: 'First-aid kit',
        claimedById: 1,
        claimedByName: 'Maya',
        packed: true,
      ),
      GearItem(
        id: 'er-snacks',
        name: 'Trail snacks',
        claimedById: 2,
        claimedByName: 'Leo',
        packed: true,
      ),
      GearItem(
        id: 'er-map',
        name: 'Offline map',
        claimedById: 3,
        claimedByName: 'Priya',
      ),
      GearItem(id: 'er-blanket', name: 'Emergency blanket'),
      GearItem(id: 'er-filter', name: 'Water filter'),
    ],
    planText:
        'A relaxed climb, a summit snack, and a good crew. '
        'Bring 2L of water, layers, and sturdy shoes.',
    photoPath: 'assets/images/rock.jpg',
    latitude: 34.0934,
    longitude: -118.5866,
  ),
  Hike(
    id: 'fern-dell',
    title: 'An easy morning outside',
    trailName: 'Fern Dell',
    location: 'Los Angeles, CA',
    meetingSpot: 'Fern Dell Drive entrance',
    dateTime: _next(DateTime.sunday, 9, 0),
    miles: 2.2,
    elevationGainFeet: 280,
    cellService: CellService.good,
    hostId: 2,
    hostName: 'Leo',
    crewIds: const [2, 1, 3, 4],
    gear: const [
      GearItem(
        id: 'fd-sunscreen',
        name: 'Sunscreen',
        claimedById: 2,
        claimedByName: 'Leo',
        packed: true,
      ),
      GearItem(id: 'fd-bug-spray', name: 'Bug spray'),
    ],
    planText:
        'A slow walk under the trees with plenty of shade. '
        'Bring water and comfy shoes, coffee after is optional.',
    photoPath: 'assets/images/forest.jpg',
    latitude: 34.1102,
    longitude: -118.3066,
  ),
  Hike(
    id: 'griffith',
    title: 'Sunday at Griffith',
    trailName: 'Mount Hollywood Trail',
    location: 'Los Angeles, CA',
    meetingSpot: 'Griffith Observatory lower lot',
    dateTime: _next(DateTime.sunday, 8, 30, extraWeeks: 1),
    miles: 4.0,
    elevationGainFeet: 750,
    cellService: CellService.good,
    hostId: 5,
    hostName: 'Ava',
    crewIds: const [5, 1, 2, 6, 7],
    gear: const [
      GearItem(id: 'gr-first-aid', name: 'First-aid kit'),
      GearItem(id: 'gr-water', name: 'Extra water'),
    ],
    planText:
        'Up to the top for the city view, then back down for breakfast. '
        'Bring water, a hat and a light jacket.',
    photoPath: 'assets/images/rock.jpg',
    latitude: 34.1184,
    longitude: -118.3004,
  ),
];
