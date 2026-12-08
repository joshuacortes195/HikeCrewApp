import 'hike.dart';

// week 4: the google maps link for a hike's meeting spot, opens in the maps app on the phone
// uses the coordinates when we have them, otherwise searches the spot's name
Uri mapsLink(Hike hike) {
  final query = hike.hasCoordinates
      ? '${hike.latitude},${hike.longitude}'
      : [
          hike.spotName,
          hike.formattedAddress,
        ].where((s) => s.isNotEmpty).join(', ');
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': query,
    // the place id makes maps open the exact spot instead of just a pin
    if (hike.placeId != null && hike.placeId!.isNotEmpty)
      'query_place_id': hike.placeId!,
  });
}
