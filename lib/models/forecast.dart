import 'conditions.dart';

// week 3: the weather for a hike day, read out of the open-meteo answer so it can be tested without internet

// open-meteo only forecasts about 16 days out, today plus 15 more
const forecastDays = 15;

// true if the hike is close enough for a real forecast
bool inForecastRange(DateTime hikeDay, DateTime now) {
  final hike = DateTime.utc(hikeDay.year, hikeDay.month, hikeDay.day);
  final today = DateTime.utc(now.year, now.month, now.day);
  final daysAway = hike.difference(today).inDays;
  return daysAway >= 0 && daysAway <= forecastDays;
}

// turns the weather code number into a short word for the card
String conditionFor(int code) {
  if (code == 0) return 'Clear skies';
  if (code == 1) return 'Mostly sunny';
  if (code == 2) return 'Partly cloudy';
  if (code == 3) return 'Cloudy';
  if (code == 45 || code == 48) return 'Foggy';
  if (code >= 51 && code <= 57) return 'Drizzle';
  if (code >= 61 && code <= 67) return 'Rain';
  if (code >= 71 && code <= 77) return 'Snow';
  if (code >= 80 && code <= 82) return 'Rain showers';
  if (code == 85 || code == 86) return 'Snow showers';
  if (code >= 95) return 'Thunderstorms';
  return 'Mixed weather';
}

// the go or check pill on the card, with the reason next to it
class WeatherCheck {
  const WeatherCheck({required this.isGo, required this.reason});

  final bool isGo;
  final String reason;

  String get label => isGo ? 'GO' : 'CHECK';
}

// the go rule, rain under 40 percent, wind under 25 mph and a high between 40 and 95, otherwise the main reason why not
// week 4: tempLabel lets the hourly nws forecast say "at the start" instead of "high of"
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

// one day of weather, in fahrenheit and mph
class DayForecast {
  const DayForecast({
    required this.highF,
    required this.lowF,
    required this.rainChance,
    required this.windMph,
    required this.weatherCode,
  });

  final double highF;
  final double lowF;
  final int rainChance; // percent
  final double windMph;
  final int weatherCode;

  // reads the first day out of the "daily" part of the open-meteo answer
  factory DayForecast.fromJson(Map<String, dynamic> json) {
    final daily = json['daily'] as Map<String, dynamic>;
    num? first(String key) => (daily[key] as List).first as num?;
    return DayForecast(
      highF: first('temperature_2m_max')!.toDouble(),
      lowF: first('temperature_2m_min')!.toDouble(),
      rainChance: (first('precipitation_probability_max') ?? 0).round(),
      windMph: (first('wind_speed_10m_max') ?? 0).toDouble(),
      weatherCode: (first('weather_code') ?? -1).toInt(),
    );
  }

  // week 4: the same day in the shape the weather card uses for either source
  Conditions toConditions() => Conditions(
    tempF: highF,
    summary: conditionFor(weatherCode),
    detailLine: dayLine,
    check: check,
    source: 'Open-Meteo',
  );

  // the short word like Mostly sunny
  String get condition => conditionFor(weatherCode);

  // the go or check pill for this day
  WeatherCheck get check =>
      weatherCheck(rainChance: rainChance, windMph: windMph, highF: highF);

  // the hike day line, like High 72° · Low 55° · 10% rain · Wind 8 mph
  String get dayLine =>
      'High ${highF.round()}° · Low ${lowF.round()}° · '
      '$rainChance% rain · Wind ${windMph.round()} mph';
}
