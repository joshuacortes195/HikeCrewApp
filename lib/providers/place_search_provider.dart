import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/places_service.dart';
import '../models/place.dart';

// week 4: runs the location search box on create hike and manage hike
// waits until you stop typing, asks places for matches, and remembers the place you pick
class PlaceSearchProvider extends ChangeNotifier {
  // manage hike passes in the hike's saved place so it starts out picked
  PlaceSearchProvider(this._places, {PlaceDetails? picked}) {
    _picked = picked;
  }

  final PlacesService _places;
  Timer? _debounce;
  String _token = newSessionToken(); // reused for every search until a pick
  int _requestNumber = 0; // so a slow old answer can't replace a newer one

  List<PlaceSuggestion> _suggestions = [];
  PlaceDetails? _picked;
  bool _searching = false;
  bool _unavailable = false; // true when places failed or there's no key

  List<PlaceSuggestion> get suggestions => _suggestions;
  PlaceDetails? get picked => _picked;
  bool get searching => _searching;
  // true when places can't be used, the form lets you type a plain location instead
  bool get unavailable => _unavailable || !_places.hasKey;

  // runs on every keystroke, waits about 300 ms of quiet before asking places
  void onTyped(String text) {
    // typing again means the old pick doesn't match the box anymore
    if (_picked != null) _picked = null;
    _debounce?.cancel();
    final input = text.trim();
    if (input.length < 2 || unavailable) {
      _suggestions = [];
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(input));
    notifyListeners();
  }

  // asks places for matching locations
  Future<void> _search(String input) async {
    final request = ++_requestNumber;
    _searching = true;
    notifyListeners();
    try {
      final found = await _places.autocomplete(input, _token);
      if (request != _requestNumber) return;
      _suggestions = found;
    } catch (_) {
      if (request != _requestNumber) return;
      _suggestions = [];
      _unavailable = true;
    }
    _searching = false;
    notifyListeners();
  }

  // runs when you tap a suggestion, gets its details and ends the search session
  // hands back the place name to put in the box, or null if the lookup failed
  Future<String?> pick(PlaceSuggestion suggestion) async {
    _debounce?.cancel();
    _requestNumber++;
    _suggestions = [];
    _searching = true;
    notifyListeners();
    try {
      _picked = await _places.details(suggestion.placeId, _token);
    } catch (_) {
      _picked = null;
      _unavailable = true;
    }
    // a new session starts with the next search
    _token = newSessionToken();
    _searching = false;
    notifyListeners();
    return _picked?.name;
  }

  // sets the pick from code, like the parking lot closest to the trail
  void choose(PlaceDetails place) {
    _debounce?.cancel();
    _requestNumber++;
    _suggestions = [];
    _picked = place;
    notifyListeners();
  }

  // stops the timer when the form closes
  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
