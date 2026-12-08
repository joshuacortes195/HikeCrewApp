import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/places_service.dart';
import 'package:hike_crew/models/place.dart';
import 'package:hike_crew/providers/photo_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'test_hikes.dart';

// week 4: hike cards show the trail's google places photo, with the photographer's name

// a saved details answer that only asked for photos
final _photosAnswer = {
  'photos': [
    {
      'name': 'places/peak/photos/abc',
      'authorAttributions': [
        {'displayName': 'Mark Yen'},
      ],
    },
    {'name': 'places/peak/photos/def'},
  ],
};

// a fake internet for the photo lookup, counts how many times places got asked
class _FakePlaces {
  int detailsCalls = 0;

  http.Client client({bool hasPhotos = true, bool works = true}) {
    return MockClient((request) async {
      if (!works) return http.Response('down', 500);
      if (request.url.path.endsWith('/media')) {
        expect(request.url.queryParameters['skipHttpRedirect'], 'true');
        return http.Response(
          jsonEncode({'photoUri': 'https://photos.example/abc.jpg'}),
          200,
        );
      }
      detailsCalls++;
      return http.Response(jsonEncode(hasPhotos ? _photosAnswer : {}), 200);
    });
  }
}

void main() {
  test('reads the first photo and who took it', () {
    final first = PlacePhoto.firstFromJson(_photosAnswer)!;
    expect(first.name, 'places/peak/photos/abc');
    expect(first.credit, 'Mark Yen');
    expect(PlacePhoto.firstFromJson({}), isNull);
  });

  test('the trail photo wins, the meeting spot is the backup', () {
    expect(testHike(placeId: 'lot').photoPlaceId, 'lot');
    expect(testHike(placeId: 'lot', trailPlaceId: 'peak').photoPlaceId, 'peak');
    expect(testHike().photoPlaceId, isNull);
  });

  test('looks a photo up once and then remembers it', () async {
    final fake = _FakePlaces();
    final photos = PhotoProvider(
      PlacesService(client: fake.client()),
      enabled: true,
    );
    expect(photos.photoFor('peak'), isNull); // still loading
    expect(photos.isLoading('peak'), true); // card says image loading
    await settle();
    expect(photos.isLoading('peak'), false);
    final photo = photos.photoFor('peak')!;
    expect(photo.url, 'https://photos.example/abc.jpg');
    expect(photo.credit, 'Mark Yen');
    photos.photoFor('peak');
    expect(fake.detailsCalls, 1);
  });

  test('no photos or a failed lookup says couldn\'t find image', () async {
    final none = PhotoProvider(
      PlacesService(client: _FakePlaces().client(hasPhotos: false)),
      enabled: true,
    );
    none.photoFor('lot');
    await settle();
    expect(none.photoFor('lot'), isNull);
    expect(none.isLoading('lot'), false); // card says couldn't find image

    final fake = _FakePlaces();
    final broken = PhotoProvider(
      PlacesService(client: fake.client(works: false)),
      enabled: true,
    );
    broken.photoFor('lot');
    await settle();
    expect(broken.photoFor('lot'), isNull);
  });

  test('without a places key it never asks', () {
    final fake = _FakePlaces();
    final photos = PhotoProvider(PlacesService(client: fake.client()));
    expect(photos.photoFor('peak'), isNull);
    expect(fake.detailsCalls, 0);
  });
}
