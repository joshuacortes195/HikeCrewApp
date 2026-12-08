import 'package:hike_crew/models/app_user.dart';
import 'package:hike_crew/models/hike.dart';

// week 4: makes test hikes, the app itself starts empty so the tests bring their own
Hike testHike({
  String id = 'test',
  String title = 'Test hike',
  String trailName = 'Test trail',
  String location = 'Parking lot',
  String placeName = '',
  String formattedAddress = '',
  double miles = 4.6,
  int feet = 850,
  String hostId = 'maya',
  List<String> crew = const ['maya'],
  DateTime? when,
  HikeStatus status = HikeStatus.active,
  String? placeId,
  String? trailPlaceId,
  double? lat,
  double? lng,
}) {
  return Hike(
    id: id,
    hostId: hostId,
    hostName: 'Maya',
    title: title,
    trailName: trailName,
    location: location,
    placeName: placeName,
    formattedAddress: formattedAddress,
    dateTime: when ?? DateTime.now().add(const Duration(days: 3)),
    miles: miles,
    elevationGainFeet: feet,
    cellService: CellService.good,
    planText: '',
    participantIds: crew,
    participantNames: {for (final id in crew) id: id},
    status: status,
    placeId: placeId,
    trailPlaceId: trailPlaceId,
    latitude: lat,
    longitude: lng,
  );
}

// three hikes like the old samples, eagle rock, fern dell and griffith
List<Hike> threeHikes() => [
  testHike(
    id: 'eagle-rock',
    title: 'Sunrise at Eagle Rock',
    trailName: 'Eagle Rock Trail',
    location: 'Trippet Ranch',
    formattedAddress: 'Topanga, CA',
  ),
  testHike(
    id: 'fern-dell',
    title: 'An easy morning outside',
    trailName: 'Fern Dell',
    location: 'Fern Dell Drive entrance',
    formattedAddress: 'Los Angeles, CA',
    miles: 2.2,
    feet: 280,
    hostId: 'leo',
    crew: ['leo', 'maya'],
  ),
  testHike(
    id: 'griffith',
    title: 'Sunday at Griffith',
    trailName: 'Mount Hollywood Trail',
    location: 'Griffith Observatory lower lot',
    placeName: 'Griffith Observatory',
    formattedAddress: 'Los Angeles, CA',
    miles: 4.0,
    feet: 750,
  ),
];

// week 3: two pretend accounts so we can check each one sees their own stuff
// week 4: ids are firebase style strings now
final josh = AppUser(
  id: 'josh',
  name: 'Joshua Cortes',
  email: 'josh@test.com',
  bio: '',
  createdAt: DateTime(2026),
);
final juan = AppUser(
  id: 'juan',
  name: 'Juan',
  email: 'juan@test.com',
  bio: '',
  createdAt: DateTime(2026),
);

// week 4: lets the in memory streams deliver their latest value
Future<void> settle() => Future<void>.delayed(Duration.zero);
