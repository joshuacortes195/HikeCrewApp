import 'conditions.dart';
import 'nws.dart';

// week 4: the pill on the weather card, alert beats check, and go only says no alerts when nws actually answered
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

// picks the pill from the conditions and the alerts, alerts is null when nws didn't answer or the spot isn't in the us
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
  // good conditions, only say no alerts if nws really checked
  return WeatherStatus(
    label: 'GO',
    reason: known ? 'No weather alerts' : conditions.check.reason,
    alertsKnown: known,
  );
}
