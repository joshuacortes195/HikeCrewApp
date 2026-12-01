import '../models/gear_item.dart';
import '../models/hike.dart';

// week 3: turns hikes and gear into database rows and back again

// a hike as a row for the hikes table, the crew and gear go in their own tables
Map<String, Object?> hikeToRow(Hike hike) => {
  'id': hike.id,
  'title': hike.title,
  'trail_name': hike.trailName,
  'location': hike.location,
  'meeting_spot': hike.meetingSpot,
  'date_time': hike.dateTime.toIso8601String(),
  'miles': hike.miles,
  'elevation_gain_feet': hike.elevationGainFeet,
  'cell_service': hike.cellService.name,
  'host_id': hike.hostId,
  'plan_text': hike.planText,
  'photo_path': hike.photoPath,
  'latitude': hike.latitude,
  'longitude': hike.longitude,
};

// builds a hike back from its row, plus the crew and gear we looked up separately
Hike hikeFromRow(
  Map<String, Object?> row,
  List<int> crewIds,
  List<GearItem> gear,
) {
  return Hike(
    id: row['id'] as String,
    title: row['title'] as String,
    trailName: row['trail_name'] as String,
    location: row['location'] as String,
    meetingSpot: row['meeting_spot'] as String,
    dateTime: DateTime.parse(row['date_time'] as String),
    miles: (row['miles'] as num).toDouble(),
    elevationGainFeet: row['elevation_gain_feet'] as int,
    cellService: CellService.values.byName(row['cell_service'] as String),
    hostId: row['host_id'] as int,
    hostName: row['host_name'] as String, // joined in from the users table
    crewIds: crewIds,
    gear: gear,
    planText: row['plan_text'] as String,
    photoPath: row['photo_path'] as String,
    latitude: (row['latitude'] as num?)?.toDouble(),
    longitude: (row['longitude'] as num?)?.toDouble(),
  );
}

// a gear item as a row, sqlite has no true or false so packed is 1 or 0
Map<String, Object?> gearToRow(String hikeId, GearItem item) => {
  'id': item.id,
  'hike_id': hikeId,
  'name': item.name,
  'claimed_by': item.claimedById,
  'packed': item.packed ? 1 : 0,
};

// builds a gear item back from its row, with the claimer's name joined in
GearItem gearFromRow(Map<String, Object?> row) {
  return GearItem(
    id: row['id'] as String,
    name: row['name'] as String,
    claimedById: row['claimed_by'] as int?,
    claimedByName: (row['claimer_name'] as String?) ?? '',
    packed: row['packed'] == 1,
  );
}
