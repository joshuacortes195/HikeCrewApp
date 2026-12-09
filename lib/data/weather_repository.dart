import '../models/conditions.dart';
import '../models/nws.dart';
import '../models/weather_status.dart';
import 'nws_service.dart';

// week 4: what the weather card shows for a hike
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

// week 4: all weather comes from nws
// one points lookup, then forecast and alerts together
class WeatherRepository {
  WeatherRepository({NwsService? nws}) : _nws = nws ?? NwsService();

  final NwsService _nws;

  // throws if nws doesn't cover the spot or the hour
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

  // null if alerts failed, so we never say none by mistake
  Future<List<NwsAlert>?> _tryAlerts(double lat, double lng) async {
    try {
      return await _nws.activeAlerts(lat, lng);
    } catch (_) {
      return null;
    }
  }
}
