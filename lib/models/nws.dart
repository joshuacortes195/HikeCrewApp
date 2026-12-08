import 'conditions.dart';
import 'forecast.dart';

// week 4: what the national weather service at api.weather.gov sends back, read out so it can be tested without internet

// the hourly forecast link from a points lookup, null if it isn't there
String? hourlyLinkFromPoint(Map<String, dynamic> json) {
  final properties = json['properties'] as Map?;
  return properties?['forecastHourly'] as String?;
}

// one active weather alert, like a wind advisory
class NwsAlert {
  const NwsAlert({
    required this.event,
    required this.severity,
    required this.headline,
  });

  final String event; // like Wind Advisory
  final String severity; // Extreme, Severe, Moderate, Minor or Unknown
  final String headline; // the longer line you see when you open the alert

  // reads every alert out of the answer, most serious first
  static List<NwsAlert> listFromJson(Map<String, dynamic> json) {
    final features = json['features'] as List? ?? [];
    final alerts = [
      for (final f in features)
        if ((f as Map)['properties'] is Map)
          NwsAlert._fromProperties(f['properties'] as Map),
    ];
    alerts.sort((a, b) => _rank(a.severity).compareTo(_rank(b.severity)));
    return alerts;
  }

  // one alert's properties
  factory NwsAlert._fromProperties(Map p) {
    return NwsAlert(
      event: p['event'] as String? ?? 'Weather alert',
      severity: p['severity'] as String? ?? 'Unknown',
      headline: p['headline'] as String? ?? p['description'] as String? ?? '',
    );
  }

  // lower is more serious, so sorting puts extreme first
  static int _rank(String severity) {
    const order = ['Extreme', 'Severe', 'Moderate', 'Minor'];
    final i = order.indexOf(severity);
    return i == -1 ? order.length : i;
  }
}

// one hour of the nws hourly forecast
class NwsPeriod {
  const NwsPeriod({
    required this.start,
    required this.end,
    required this.tempF,
    required this.rainChance,
    required this.windMph,
    required this.shortForecast,
  });

  final DateTime start;
  final DateTime end;
  final double tempF;
  final int rainChance;
  final double windMph;
  final String shortForecast;

  // reads every hour out of the hourly forecast answer
  static List<NwsPeriod> listFromJson(Map<String, dynamic> json) {
    final periods = (json['properties'] as Map?)?['periods'] as List? ?? [];
    return [for (final p in periods) NwsPeriod._fromJson(p as Map)];
  }

  // one period, the rain chance can be null and the wind comes as text like "5 to 10 mph"
  factory NwsPeriod._fromJson(Map p) {
    final rain = (p['probabilityOfPrecipitation'] as Map?)?['value'] as num?;
    return NwsPeriod(
      start: DateTime.parse(p['startTime'] as String),
      end: DateTime.parse(p['endTime'] as String),
      tempF: _temperature(p),
      rainChance: (rain ?? 0).round(),
      windMph: parseWindMph(p['windSpeed']),
      shortForecast: p['shortForecast'] as String? ?? '',
    );
  }

  // the temperature in fahrenheit, nws sometimes sends celsius
  static double _temperature(Map p) {
    final value = (p['temperature'] as num? ?? 0).toDouble();
    return p['temperatureUnit'] == 'C' ? value * 9 / 5 + 32 : value;
  }

  // the hike hour in the shape the weather card uses
  Conditions toConditions() {
    return Conditions(
      tempF: tempF,
      summary: shortForecast,
      detailLine:
          '${tempF.round()}° at the start · $rainChance% rain · '
          'Wind ${windMph.round()} mph',
      check: weatherCheck(
        rainChance: rainChance,
        windMph: windMph,
        highF: tempF,
        tempLabel: 'at the start',
      ),
      source: 'National Weather Service',
    );
  }
}

// the biggest number in wind text like "5 to 10 mph", or a {value, unitCode} in km per hour
double parseWindMph(Object? wind) {
  if (wind is Map) {
    final value = (wind['value'] as num? ?? 0).toDouble();
    final isKmh = (wind['unitCode'] as String? ?? '').contains('km_h');
    return isKmh ? value * 0.621371 : value;
  }
  final numbers = RegExp(r'\d+(\.\d+)?')
      .allMatches('${wind ?? ''}')
      .map((m) => double.parse(m.group(0)!));
  return numbers.isEmpty ? 0 : numbers.reduce((a, b) => a > b ? a : b);
}

// the hour the hike starts in, null if the forecast doesn't reach that far
NwsPeriod? periodAt(List<NwsPeriod> periods, DateTime when) {
  for (final p in periods) {
    if (!when.isBefore(p.start) && when.isBefore(p.end)) return p;
  }
  return null;
}
