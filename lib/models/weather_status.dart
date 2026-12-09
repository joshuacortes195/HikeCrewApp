import 'conditions.dart';
import 'nws.dart';

// week 4: the weather pill, alert beats check
class WeatherStatus {
  const WeatherStatus({
    required this.label,
    required this.reason,
    required this.alertsKnown,
  });

  final String label; // ALERT, CHECK or GO
  final String reason; // the words next to the pill
  final bool alertsKnown; // false shows the "alert data is not available" note

  bool get isGo => label == 'GO';
  bool get isAlert => label == 'ALERT';
}

// picks the pill, alerts null means nws didn't answer
WeatherStatus weatherStatus(Conditions conditions, List<NwsAlert>? alerts) {
  final known = alerts != null;
  // a real alert always wins
  if (known && alerts.isNotEmpty) {
    return WeatherStatus(
      label: 'ALERT',
      reason: alerts.first.event,
      alertsKnown: true,
    );
  }
  // rough conditions, with the main reason why
  if (!conditions.check.isGo) {
    return WeatherStatus(
      label: 'CHECK',
      reason: conditions.check.reason,
      alertsKnown: known,
    );
  }
  // good weather, only say no alerts if nws checked
  return WeatherStatus(
    label: 'GO',
    reason: known ? 'No weather alerts' : conditions.check.reason,
    alertsKnown: known,
  );
}
