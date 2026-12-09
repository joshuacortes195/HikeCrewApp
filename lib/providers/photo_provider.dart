import 'package:flutter/foundation.dart';

import '../data/places_service.dart';
import '../models/place.dart';

// week 4: trail photos from places, cached while the app is open
class PhotoProvider extends ChangeNotifier {
  // tests turn it on without a real key
  PhotoProvider(this._places, {bool? enabled})
    : _enabled = enabled ?? _places.hasKey;

  final PlacesService _places;
  // off without a places key
  final bool _enabled;
  // place id to photo, null means none
  final Map<String, PlacePhoto?> _photos = {};
  final Set<String> _loading = {};

  // the photo, null while loading, missing or off
  // first ask starts the lookup, the screen redraws after
  PlacePhoto? photoFor(String? placeId) {
    if (!_enabled || placeId == null || placeId.isEmpty) return null;
    if (_photos.containsKey(placeId)) return _photos[placeId];
    if (_loading.add(placeId)) _load(placeId);
    return null;
  }

  // true while loading, for the image loading text
  bool isLoading(String? placeId) =>
      _enabled && placeId != null && _loading.contains(placeId);

  // asks once, a failure counts as no photo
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
