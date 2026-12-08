import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/maps_link.dart';
import 'package:hike_crew/models/place.dart';

import 'test_hikes.dart';

// week 4: saved copies of google places answers, shaped like the ones in their docs, so no internet is needed
const _autocompleteAnswer = {
  'suggestions': [
    {
      'placePrediction': {
        'placeId': 'ChIJ-trippet',
        'text': {'text': 'Trippet Ranch, Topanga, CA, USA'},
        'structuredFormat': {
          'mainText': {'text': 'Trippet Ranch'},
          'secondaryText': {'text': 'Topanga, CA, USA'},
        },
      },
    },
    {
      'queryPrediction': {
        'text': {'text': 'trippet ranch parking'},
      },
    },
    {
      'placePrediction': {
        'placeId': 'ChIJ-plain',
        'text': {'text': 'Eagle Rock, Topanga'},
      },
    },
  ],
};

const _detailsAnswer = {
  'id': 'ChIJ-trippet',
  'displayName': {'text': 'Trippet Ranch', 'languageCode': 'en'},
  'formattedAddress': '20828 Entrada Rd, Topanga, CA 90290, USA',
  'location': {'latitude': 34.0934, 'longitude': -118.5866},
};

void main() {
  group('places autocomplete', () {
    test('reads the place suggestions and skips search queries', () {
      final found = PlaceSuggestion.listFromJson(_autocompleteAnswer);
      expect(found.length, 2);
      expect(found.first.placeId, 'ChIJ-trippet');
      expect(found.first.mainText, 'Trippet Ranch');
      expect(found.first.secondaryText, 'Topanga, CA, USA');
    });

    test('falls back to the full text when there is no short version', () {
      final found = PlaceSuggestion.listFromJson(_autocompleteAnswer);
      expect(found.last.mainText, 'Eagle Rock, Topanga');
      expect(found.last.secondaryText, '');
    });

    test('an empty answer gives no suggestions', () {
      expect(PlaceSuggestion.listFromJson({}), isEmpty);
    });
  });

  group('place details', () {
    test('reads the name, address and coordinates', () {
      final place = PlaceDetails.fromJson(_detailsAnswer);
      expect(place.placeId, 'ChIJ-trippet');
      expect(place.name, 'Trippet Ranch');
      expect(place.address, startsWith('20828 Entrada Rd'));
      expect(place.latitude, 34.0934);
      expect(place.longitude, -118.5866);
    });
  });

  group('session token', () {
    test('looks like a version 4 uuid', () {
      final token = newSessionToken(Random(1));
      expect(token.length, 36);
      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(token),
        true,
      );
    });

    test('every new session gets a different token', () {
      expect(newSessionToken(), isNot(newSessionToken()));
    });
  });

  group('maps link', () {
    test('uses the coordinates and place id when we have them', () {
      final link = mapsLink(
        testHike(placeId: 'ChIJ-trippet', lat: 34.0934, lng: -118.5866),
      );
      expect(link.queryParameters['query'], '34.0934,-118.5866');
      expect(link.queryParameters['query_place_id'], 'ChIJ-trippet');
    });

    test('searches the typed spot when there are no coordinates', () {
      final link = mapsLink(testHike(location: 'Trailhead lot'));
      expect(link.queryParameters['query'], 'Trailhead lot');
      expect(link.queryParameters.containsKey('query_place_id'), false);
    });
  });
}
