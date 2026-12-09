import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/hike.dart';

// week 4: hikes to firestore docs and back

// a hike as a firestore doc
Map<String, dynamic> hikeToMap(Hike hike) => {
  'hostId': hike.hostId,
  'hostName': hike.hostName,
  'title': hike.title,
  'trailName': hike.trailName,
  'location': hike.location,
  'placeId': hike.placeId,
  'trailPlaceId': hike.trailPlaceId,
  'placeName': hike.placeName,
  'formattedAddress': hike.formattedAddress,
  'latitude': hike.latitude,
  'longitude': hike.longitude,
  'dateTime': Timestamp.fromDate(hike.dateTime),
  'miles': hike.miles,
  'elevationGainFeet': hike.elevationGainFeet,
  'cellService': hike.cellService.name,
  'planText': hike.planText,
  'status': hike.status.name,
  'participantIds': hike.participantIds,
  'participantNames': hike.participantNames,
};

// week 4: just the fields manage hike can change
Map<String, dynamic> editableFields(Hike hike) {
  final all = hikeToMap(hike);
  for (final key in [
    'hostId',
    'hostName',
    'status',
    'participantIds',
    'participantNames',
  ]) {
    all.remove(key);
  }
  return all;
}

// builds a hike from its doc, safe defaults for bad fields
Hike hikeFromMap(String id, Map<String, dynamic> data) {
  return Hike(
    id: id,
    hostId: data['hostId'] as String? ?? '',
    hostName: data['hostName'] as String? ?? '',
    title: data['title'] as String? ?? '',
    trailName: data['trailName'] as String? ?? '',
    location: data['location'] as String? ?? '',
    placeId: data['placeId'] as String?,
    trailPlaceId: data['trailPlaceId'] as String?,
    placeName: data['placeName'] as String? ?? '',
    formattedAddress: data['formattedAddress'] as String? ?? '',
    latitude: (data['latitude'] as num?)?.toDouble(),
    longitude: (data['longitude'] as num?)?.toDouble(),
    dateTime: (data['dateTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
    miles: (data['miles'] as num? ?? 0).toDouble(),
    elevationGainFeet: (data['elevationGainFeet'] as num? ?? 0).toInt(),
    cellService: _cellService(data['cellService']),
    planText: data['planText'] as String? ?? '',
    status: data['status'] == 'cancelled'
        ? HikeStatus.cancelled
        : HikeStatus.active,
    participantIds: List<String>.from(data['participantIds'] as List? ?? []),
    participantNames: Map<String, String>.from(
      data['participantNames'] as Map? ?? {},
    ),
    // null until the server stamps it
    createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
  );
}

// reads cell service, defaults to limited
CellService _cellService(Object? name) {
  for (final value in CellService.values) {
    if (value.name == name) return value;
  }
  return CellService.limited;
}
