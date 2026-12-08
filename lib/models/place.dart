import 'dart:math';

import 'hike.dart';

// week 4: what google places sends back, read out of the json so it can be tested without internet

// one row in the suggestions list under the location box
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.mainText,
    required this.secondaryText,
  });

  final String placeId;
  final String mainText; // like Trippet Ranch
  final String secondaryText; // like Topanga, CA, USA, can be empty

  // reads every place suggestion out of an autocomplete answer, skips search query suggestions
  static List<PlaceSuggestion> listFromJson(Map<String, dynamic> json) {
    final suggestions = json['suggestions'] as List? ?? [];
    return [
      for (final s in suggestions)
        if ((s as Map)['placePrediction'] is Map)
          PlaceSuggestion._fromPrediction(s['placePrediction'] as Map),
    ];
  }

  // one placePrediction, falls back to the full text if there's no short version
  factory PlaceSuggestion._fromPrediction(Map p) {
    final format = p['structuredFormat'] as Map?;
    final full = (p['text'] as Map?)?['text'] as String? ?? '';
    return PlaceSuggestion(
      placeId: p['placeId'] as String? ?? '',
      mainText: (format?['mainText'] as Map?)?['text'] as String? ?? full,
      secondaryText:
          (format?['secondaryText'] as Map?)?['text'] as String? ?? '',
    );
  }
}

// the place someone picked, saved on the hike
class PlaceDetails {
  const PlaceDetails({
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });

  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  // reads every place in a nearby search answer, an empty answer means nothing close by
  static List<PlaceDetails> listFromJson(Map<String, dynamic> json) {
    final places = json['places'] as List? ?? [];
    return [
      for (final p in places) PlaceDetails.fromJson(p as Map<String, dynamic>),
    ];
  }

  // the place already saved on a hike, so manage hike starts with it picked, null for a typed spot
  static PlaceDetails? savedOn(Hike? hike) {
    if (hike == null || !hike.hasCoordinates || hike.placeName.isEmpty) {
      return null;
    }
    return PlaceDetails(
      placeId: hike.placeId ?? '',
      name: hike.placeName,
      address: hike.formattedAddress,
      latitude: hike.latitude!,
      longitude: hike.longitude!,
    );
  }

  // reads the place details answer, asked for only id, displayName, formattedAddress and location
  factory PlaceDetails.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map;
    return PlaceDetails(
      placeId: json['id'] as String? ?? '',
      name: (json['displayName'] as Map?)?['text'] as String? ?? '',
      address: json['formattedAddress'] as String? ?? '',
      latitude: (location['latitude'] as num).toDouble(),
      longitude: (location['longitude'] as num).toDouble(),
    );
  }
}

// week 4: a place's photo, ready to show, with the photographer's name google asks us to show with it
class PlacePhoto {
  const PlacePhoto({required this.url, required this.credit});

  final String url;
  final String credit; // like Mark Yen, can be empty

  // the first photo's name and who took it, from a details answer that asked for photos
  // null when the place has no photos
  static ({String name, String credit})? firstFromJson(
    Map<String, dynamic> json,
  ) {
    final photos = json['photos'] as List? ?? [];
    if (photos.isEmpty) return null;
    final first = photos.first as Map;
    final authors = first['authorAttributions'] as List? ?? [];
    return (
      name: first['name'] as String? ?? '',
      credit: authors.isEmpty
          ? ''
          : (authors.first as Map)['displayName'] as String? ?? '',
    );
  }
}

// a fresh random session token in the uuid v4 style google asks for
// one token covers all the typing plus the final pick, so google bills it as one search
String newSessionToken([Random? random]) {
  final r = random ?? Random.secure();
  final bytes = List<int>.generate(16, (_) => r.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // marks it as version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // marks the standard variant
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}';
}
