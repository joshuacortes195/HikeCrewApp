import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/places_service.dart';
import 'package:hike_crew/data/trail_service.dart';
import 'package:hike_crew/models/place.dart';
import 'package:hike_crew/models/trail_estimate.dart';
import 'package:hike_crew/providers/trail_plan_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// week 4: picking a trail fills in the meeting spot, miles and climb

// the peak someone picked, mt rubidoux in riverside
const _peak = PlaceDetails(
  placeId: 'peak',
  name: 'Mount Rubidoux',
  address: 'Riverside, CA, USA',
  latitude: 33.9839,
  longitude: -117.3931,
);

// a saved nearby search answer with the two closest parking lots
final _parkingAnswer = {
  'places': [
    {
      'id': 'lot1',
      'displayName': {'text': 'Mount Rubidoux Parking'},
      'formattedAddress': '5000 Tequesquite Ave, Riverside, CA 92506, USA',
      'location': {'latitude': 33.9763, 'longitude': -117.3937},
    },
    {
      'id': 'lot2',
      'displayName': {'text': 'Ryan Bonaminio Park Parking Lot'},
      'formattedAddress': '5000 Tequesquite Ave, Riverside, CA 92506, USA',
      'location': {'latitude': 33.9758, 'longitude': -117.3947},
    },
  ],
};

// a google routes answer for walking, 2214 meters from the lot to the top
final _routeAnswer = {
  'routes': [
    {
      'distanceMeters': 2214,
      'polyline': {
        'geoJsonLinestring': {
          'type': 'LineString',
          'coordinates': [
            [-117.3937, 33.9763],
            [-117.3940, 33.9800],
            [-117.3931, 33.9839],
          ],
        },
      },
    },
  ],
};

// google's elevation answer, heights in meters along that route
final _heightsAnswer = {
  'status': 'OK',
  'results': [
    {'elevation': 237.0},
    {'elevation': 300.0},
    {'elevation': 381.0},
  ],
};

// bumpy heights in meters every few steps up the real mt rubidoux route
const _rubidouxHeights = <double>[
  237,
  237,
  237,
  237,
  244,
  244,
  244,
  244,
  244,
  252,
  267,
  261,
  261,
  261,
  279,
  279,
  279,
  279,
  279,
  279,
  279,
  279,
  295,
  295,
  295,
  295,
  295,
  295,
  309,
  309,
  309,
  309,
  309,
  311,
  311,
  311,
  332,
  332,
  332,
  332,
  332,
  311,
  348,
  348,
  369,
  341,
  341,
  341,
  341,
  328,
  346,
  346,
  346,
  346,
  319,
  319,
  319,
  319,
  319,
  308,
  308,
  308,
  308,
  308,
  308,
  302,
  302,
  344,
  344,
  344,
  344,
  344,
  344,
  347,
  347,
  347,
  347,
  347,
  347,
  347,
  347,
  347,
  347,
  347,
  347,
  343,
  343,
  343,
  343,
  343,
  367,
  367,
  367,
  367,
  367,
  367,
  343,
  381,
  381,
  381,
];

// a fake internet that answers like google places, routes and elevation
http.Client _fake({bool parking = true, bool route = true}) {
  return MockClient((request) async {
    final url = request.url.toString();
    if (url.contains('searchNearby')) {
      return http.Response(jsonEncode(parking ? _parkingAnswer : {}), 200);
    }
    if (url.contains('computeRoutes')) {
      expect(request.method, 'POST');
      expect(jsonDecode(request.body)['travelMode'], 'WALK');
      // google sends an empty answer when there's no walking route
      if (!route) return http.Response('{}', 200);
      return http.Response(jsonEncode(_routeAnswer), 200);
    }
    if (url.contains('/maps/api/elevation/')) {
      expect(request.url.queryParameters['locations']!.split('|').length, 3);
      return http.Response(jsonEncode(_heightsAnswer), 200);
    }
    return http.Response('not found', 404);
  });
}

// a trail plan with the peak already picked in the trail box
TrailPlanProvider _plan(http.Client client) {
  final plan = TrailPlanProvider(
    PlacesService(client: client),
    TrailService(client: client, key: 'test-key'),
  );
  plan.trail.choose(_peak);
  return plan;
}

void main() {
  test('reads the walking route and flips points to lat, lng', () {
    final route = WalkingRoute.fromJson(_routeAnswer)!;
    expect(route.meters, 2214);
    expect(route.points.first, [33.9763, -117.3937]);
    expect(WalkingRoute.fromJson({}), isNull);
  });

  test('reads google heights and throws if google said no', () {
    expect(elevationsFromJson(_heightsAnswer), [237, 300, 381]);
    expect(
      () => elevationsFromJson({'status': 'REQUEST_DENIED', 'results': []}),
      throwsException,
    );
  });

  test('climb only counts real uphill parts', () {
    // up 10 counts, the 5 meter dip is ignored, then up 15 more, 25 meters is about 82 feet
    expect(climbFeet([100, 110, 105, 125]), 82);
    expect(climbFeet([300, 200, 100]), 0);
  });

  test('bumpy height data on a winding path is smoothed out', () {
    // the real heights along the mt rubidoux route, it jumps around on the spiral path
    // adding every bump gives 932 ft, smoothed it's close to the 490 ft hikers list
    expect(climbFeet(_rubidouxHeights), 486);
  });

  test('round trip miles and climb come from the route and heights', () {
    final route = WalkingRoute.fromJson(_routeAnswer)!;
    final guess = estimateFrom(route, [237, 300, 381])!;
    expect(guess.milesText, '2.8');
    expect(guess.gainFeet, 472);
  });

  test('no guess when the spots are on top of each other or too far apart', () {
    expect(
      estimateFrom(const WalkingRoute(meters: 20, points: []), []),
      isNull,
    );
    expect(
      estimateFrom(const WalkingRoute(meters: 40000, points: []), []),
      isNull,
    );
  });

  test('long routes are cut down to 100 evenly spaced points', () {
    final points = [
      for (var i = 0; i < 500; i++) [i.toDouble(), 0.0],
    ];
    final sampled = samplePoints(points);
    expect(sampled.length, 100);
    expect(sampled.first, points.first);
    expect(sampled.last, points.last);
  });

  test('reads the parking lots out of a nearby search', () {
    final lots = PlaceDetails.listFromJson(_parkingAnswer);
    expect(lots.map((l) => l.name), [
      'Mount Rubidoux Parking',
      'Ryan Bonaminio Park Parking Lot',
    ]);
    expect(PlaceDetails.listFromJson({}), isEmpty);
  });

  test(
    'picking a trail picks the closest parking and guesses the miles',
    () async {
      final plan = _plan(_fake());
      await plan.trailPicked();
      expect(plan.spot.picked!.name, 'Mount Rubidoux Parking');
      expect(plan.nearby.length, 2);
      expect(plan.estimate!.milesText, '2.8');
      expect(plan.estimate!.gainFeet, 472);
      expect(plan.estimateFailed, isFalse);
    },
  );

  test('tapping another lot moves the meeting spot there', () async {
    final plan = _plan(_fake());
    await plan.trailPicked();
    await plan.nearbyChosen(plan.nearby[1]);
    expect(plan.spot.picked!.name, 'Ryan Bonaminio Park Parking Lot');
    expect(plan.estimate, isNotNull);
  });

  test('with no parking nearby the crew meets at the trail', () async {
    final plan = _plan(_fake(parking: false));
    await plan.trailPicked();
    expect(plan.spot.picked!.name, 'Mount Rubidoux');
  });

  test('no walking route means the host types the miles in', () async {
    final plan = _plan(_fake(route: false));
    await plan.trailPicked();
    expect(plan.estimate, isNull);
    expect(plan.estimateFailed, isTrue);
  });
}
