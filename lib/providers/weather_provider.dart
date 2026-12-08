import 'package:flutter/foundation.dart';

import '../data/weather_repository.dart';
import '../models/hike.dart';

// week 4: one hike's weather on the card, still loading, failed or the report
class WeatherEntry {
  const WeatherEntry({this.report, this.failed = false});

  final WeatherReport? report;
  final bool failed;

  bool get isLoading => report == null && !failed;
}

// week 4: loads the weather for hikes when their card shows up, and remembers it while the app is open
class WeatherProvider extends ChangeNotifier {
  WeatherProvider(this._repository);

  final WeatherRepository _repository;
  final Map<String, WeatherEntry> _entries = {};

  // a new key if the host moves the spot or the date, so the weather loads again
  String _key(Hike hike) =>
      '${hike.id}|${hike.latitude}|${hike.longitude}|${hike.dateTime}';

  // what the card should show right now, null before it was ever asked for
  WeatherEntry? entryFor(Hike hike) => _entries[_key(hike)];

  // loads the weather unless we already have it, try again passes force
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
