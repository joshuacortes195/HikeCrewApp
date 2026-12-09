import '../models/conditions.dart';
import '../models/nws.dart';
import '../models/weather_status.dart';
import 'nws_service.dart';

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

// week 4: everything weather comes from the national weather service
// one points lookup, then the hour by hour forecast and the active alerts at the same time
class WeatherRepository {
  WeatherRepository({NwsService? nws}) : _nws = nws ?? NwsService();

  final NwsService _nws;

  // throws if nws doesn't know the spot (outside the us) or has no forecast for the hike hour
  Future<WeatherReport> load(double lat, double lng, DateTime when) async {
    final link = await _nws.hourlyLink(lat, lng);
    final hourlyCall = _nws.hourly(link);
    final alerts = await _tryAlerts(lat, lng);
    final conditions = periodAt(await hourlyCall, when)?.toConditions();
    if (conditions == null) throw Exception('no forecast for that hour');

    return WeatherReport(
      conditions: conditions,
      alerts: alerts,
      status: weatherStatus(conditions, alerts),
    );
  }

  // the active alerts, null if that call failed so we never claim there are none by mistake
  Future<List<NwsAlert>?> _tryAlerts(double lat, double lng) async {
    try {
      return await _nws.activeAlerts(lat, lng);
    } catch (_) {
      return null;
    }
  }
}
