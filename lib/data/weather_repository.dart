import '../models/conditions.dart';
import '../models/nws.dart';
import '../models/weather_status.dart';
import 'nws_service.dart';
import 'weather_service.dart';

// week 4: everything the weather card shows for one hike
class WeatherReport {
  const WeatherReport({
    required this.conditions,
    required this.alerts,
    required this.status,
  });

  final Conditions conditions;
  final List<NwsAlert>? alerts; // null when nws couldn't say
  final WeatherStatus status;
}

// week 4: puts the two weather apis together
// open-meteo gives the forecast numbers, nws gives real alerts and a backup forecast if open-meteo fails
class WeatherRepository {
  WeatherRepository({WeatherService? openMeteo, NwsService? nws})
    : _openMeteo = openMeteo ?? WeatherService(),
      _nws = nws ?? NwsService();

  final WeatherService _openMeteo;
  final NwsService _nws;

  // gets the forecast and the alerts at the same time, throws only if no forecast worked at all
  Future<WeatherReport> load(double lat, double lng, DateTime when) async {
    final forecastCall = _tryOpenMeteo(lat, lng, when);
    final linkCall = _tryNwsLink(lat, lng);
    final link = await linkCall;

    // alerts only count if nws knows this spot, so we never claim there are none by mistake
    final alerts = link == null ? null : await _tryAlerts(lat, lng);
    final conditions =
        await forecastCall ??
        (link == null ? null : await _tryHourly(link, when));
    if (conditions == null) throw Exception('no forecast');

    return WeatherReport(
      conditions: conditions,
      alerts: alerts,
      status: weatherStatus(conditions, alerts),
    );
  }

  // open-meteo's day forecast, null if it failed
  Future<Conditions?> _tryOpenMeteo(
    double lat,
    double lng,
    DateTime when,
  ) async {
    try {
      final day = await _openMeteo.fetchForecast(lat, lng, when);
      return day.toConditions();
    } catch (_) {
      return null;
    }
  }

  // the nws points lookup, null if it failed or the spot is outside the us
  Future<String?> _tryNwsLink(double lat, double lng) async {
    try {
      return await _nws.hourlyLink(lat, lng);
    } catch (_) {
      return null;
    }
  }

  // the active alerts, null if that call failed
  Future<List<NwsAlert>?> _tryAlerts(double lat, double lng) async {
    try {
      return await _nws.activeAlerts(lat, lng);
    } catch (_) {
      return null;
    }
  }

  // the backup, the nws hour the hike starts in
  Future<Conditions?> _tryHourly(String link, DateTime when) async {
    try {
      return periodAt(await _nws.hourly(link), when)?.toConditions();
    } catch (_) {
      return null;
    }
  }
}
