import 'package:flutter/foundation.dart';

import '../data/places_service.dart';
import '../models/place.dart';

// week 4: the google places photo for each hike's trail, looked up once and remembered while the app is open
class PhotoProvider extends ChangeNotifier {
  // tests turn it on without a real key
  PhotoProvider(this._places, {bool? enabled})
    : _enabled = enabled ?? _places.hasKey;

  final PlacesService _places;
  // off when there's no places key, cards just say couldn't find image
  final bool _enabled;
  // place id to its photo, null means it has none
  final Map<String, PlacePhoto?> _photos = {};
  final Set<String> _loading = {};

  // the photo for a place, or null while it loads, if it has none, or if places is off
  // the first ask starts the lookup and the screen redraws when it lands
  PlacePhoto? photoFor(String? placeId) {
    if (!_enabled || placeId == null || placeId.isEmpty) return null;
    if (_photos.containsKey(placeId)) return _photos[placeId];
    if (_loading.add(placeId)) _load(placeId);
    return null;
  }

  // true while we're still waiting on places for this one, so the card can say image loading
  bool isLoading(String? placeId) =>
      _enabled && placeId != null && _loading.contains(placeId);

  // asks places once, a failure counts as no photo so it doesn't keep retrying
  Future<void> _load(String placeId) async {
    PlacePhoto? photo;
    try {
      photo = await _places.photo(placeId);
    } catch (_) {
      photo = null;
    }
    _photos[placeId] = photo;
    _loading.remove(placeId);
    notifyListeners();
  }
}
