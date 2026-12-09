import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/place.dart';

// week 4: google places api (new)
// key comes from env.json at build time, never the repo
class PlacesService {
  PlacesService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _key = String.fromEnvironment('PLACES_API_KEY');
  static const _timeout = Duration(seconds: 10);

  // false without env.json, the form falls back to typing
  bool get hasKey => _key.isNotEmpty;

  // matching places as you type
  Future<List<PlaceSuggestion>> autocomplete(String input, String token) async {
    final response = await _client
        .post(
          Uri.https('places.googleapis.com', '/v1/places:autocomplete'),
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': _key,
            // only the fields we show
            'X-Goog-FieldMask':
                'suggestions.placePrediction.placeId,'
                'suggestions.placePrediction.text.text,'
                'suggestions.placePrediction.structuredFormat',
          },
          body: jsonEncode({'input': input, 'sessionToken': token}),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('places autocomplete failed');
    }
    return PlaceSuggestion.listFromJson(jsonDecode(response.body));
  }

  // name, address and coordinates for the picked place
  // only 4 fields so it stays in the cheapest tier
  Future<PlaceDetails> details(String placeId, String token) async {
    final response = await _client
        .get(
          Uri.https('places.googleapis.com', '/v1/places/$placeId', {
            'sessionToken': token,
          }),
          headers: {
            'X-Goog-Api-Key': _key,
            'X-Goog-FieldMask': 'id,displayName,formattedAddress,location',
          },
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('place details failed');
    }
    return PlaceDetails.fromJson(jsonDecode(response.body));
  }

  // week 4: the place's first photo, null if none
  // photo names expire so we ask each launch
  // photos only keeps it in the free tier
  Future<PlacePhoto?> photo(String placeId) async {
    final details = await _client
        .get(
          Uri.https('places.googleapis.com', '/v1/places/$placeId'),
          headers: {'X-Goog-Api-Key': _key, 'X-Goog-FieldMask': 'photos'},
        )
        .timeout(_timeout);
    if (details.statusCode != 200) throw Exception('place photos failed');
    final first = PlacePhoto.firstFromJson(jsonDecode(details.body));
    if (first == null) return null;

    // gets the image link, no redirect so the key stays out of the url
    final media = await _client
        .get(
          Uri.https('places.googleapis.com', '/v1/${first.name}/media', {
            'maxWidthPx': '1200',
            'skipHttpRedirect': 'true',
          }),
          headers: {'X-Goog-Api-Key': _key},
        )
        .timeout(_timeout);
    if (media.statusCode != 200) throw Exception('photo link failed');
    final url = (jsonDecode(media.body) as Map)['photoUri'] as String?;
    if (url == null) return null;
    return PlacePhoto(url: url, credit: first.credit);
  }

  // closest parking lots to a trail, nearest first
  // same 4 fields to keep it cheap
  Future<List<PlaceDetails>> nearbyParking(double lat, double lng) async {
    final response = await _client
        .post(
          Uri.https('places.googleapis.com', '/v1/places:searchNearby'),
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': _key,
            'X-Goog-FieldMask': 'places.id,places.displayName,places.formattedAddress,places.location',
          },
          body: jsonEncode({
            'includedTypes': ['parking'],
            'maxResultCount': 3,
            'rankPreference': 'DISTANCE',
            'locationRestriction': {
              'circle': {
                'center': {'latitude': lat, 'longitude': lng},
                'radius': 3000.0,
              },
            },
          }),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('nearby search failed');
    }
    return PlaceDetails.listFromJson(jsonDecode(response.body));
  }
}
