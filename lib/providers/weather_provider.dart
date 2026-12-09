import 'package:flutter/foundation.dart';

import '../data/weather_repository.dart';
import '../models/hike.dart';

// week 4: one hike's weather state
class WeatherEntry {
  const WeatherEntry({this.report, this.failed = false});

  final WeatherReport? report;
  final bool failed;

  bool get isLoading => report == null && !failed;
}

// week 4: loads weather per hike and caches it
class WeatherProvider extends ChangeNotifier {
  WeatherProvider(this._repository);

  final WeatherRepository _repository;
  final Map<String, WeatherEntry> _entries = {};

  // new key if the spot or date changes, so it reloads
  String _key(Hike hike) =>
      '${hike.id}|${hike.latitude}|${hike.longitude}|${hike.dateTime}';

  // what the card shows, null if never asked
  WeatherEntry? entryFor(Hike hike) => _entries[_key(hike)];

  // loads unless cached, try again forces it
  Future<void> load(Hike hike, {bool force = false}) async {
    final key = _key(hike);
    final existing = _entries[key];
    if (!force && existing != null && !existing.failed) return;
    _entries[key] = const WeatherEntry();
    if (force) notifyListeners();
    try {
      final report = await _repository.load(
        hike.latitude!,
        hike.longitude!,
        hike.dateTime,
      );
      _entries[key] = WeatherEntry(report: report);
    } catch (_) {
      _entries[key] = const WeatherEntry(failed: true);
    }
    notifyListeners();
  }
}
