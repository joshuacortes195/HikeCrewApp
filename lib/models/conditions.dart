import 'forecast.dart';

// week 4: the weather for the hike, the same shape whether it came from open-meteo or the national weather service
class Conditions {
  const Conditions({
    required this.tempF,
    required this.summary,
    required this.detailLine,
    required this.check,
    required this.source,
  });

  final double tempF; // the big number on the card
  final String summary; // like Mostly sunny
  final String detailLine; // the smaller line under it
  final WeatherCheck
  check; // go or check from the rain, wind and temperature rule
  final String
  source; // which service it came from, shown at the bottom of the card
}
