// week 3: forecast window and the go or check rule
// week 4: the forecast itself is in nws.dart

// week 4: nws hourly goes about 6 and a half days out
const forecastDays = 6;

// true if the hike is close enough for a real forecast
bool inForecastRange(DateTime hikeDay, DateTime now) {
  final hike = DateTime.utc(hikeDay.year, hikeDay.month, hikeDay.day);
  final today = DateTime.utc(now.year, now.month, now.day);
  final daysAway = hike.difference(today).inDays;
  return daysAway >= 0 && daysAway <= forecastDays;
}

// the go or check pill on the card, with the reason next to it
class WeatherCheck {
  const WeatherCheck({required this.isGo, required this.reason});

  final bool isGo;
  final String reason;

  String get label => isGo ? 'GO' : 'CHECK';
}

// go means rain under 40%, wind under 25 mph, high 40 to 95
// week 4: tempLabel says "at the start" for hourly data
WeatherCheck weatherCheck({
  required int rainChance,
  required double windMph,
  required double highF,
  String tempLabel = 'high of',
}) {
  if (rainChance >= 40) {
    return WeatherCheck(isGo: false, reason: '$rainChance% chance of rain');
  }
  if (windMph >= 25) {
    return WeatherCheck(
      isGo: false,
      reason: 'Wind up to ${windMph.round()} mph',
    );
  }
  if (highF < 40) {
    return WeatherCheck(
      isGo: false,
      reason: 'Cold, $tempLabel ${highF.round()}°F',
    );
  }
  if (highF > 95) {
    return WeatherCheck(
      isGo: false,
      reason: 'Hot, $tempLabel ${highF.round()}°F',
    );
  }
  return const WeatherCheck(isGo: true, reason: 'Conditions look good');
}
