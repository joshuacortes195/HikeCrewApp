import 'package:flutter/material.dart';

import '../data/weather_service.dart';
import '../models/forecast.dart';
import '../models/hike.dart';
import '../theme/app_theme.dart';
import 'pill_label.dart';

// week 3: the weather card on the hike details tab, the real forecast for the hike day from open-meteo
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.hike});

  final Hike hike;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  // null when we don't ask, like hikes too far out
  Future<DayForecast>? _forecast;

  // asks for the forecast once when the card shows up
  @override
  void initState() {
    super.initState();
    if (_canForecast) _forecast = _load();
  }

  // true if we know where the hike is and it's within the forecast window
  bool get _canForecast =>
      widget.hike.hasCoordinates &&
      inForecastRange(widget.hike.dateTime, DateTime.now());

  // the actual request
  Future<DayForecast> _load() => WeatherService().fetchForecast(
    widget.hike.latitude!,
    widget.hike.longitude!,
    widget.hike.dateTime,
  );

  // runs when you tap try again
  void _retry() {
    setState(() {
      _forecast = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final hike = widget.hike;
    // no coordinates or the hike already happened, no card at all
    if (!hike.hasCoordinates || !hike.isUpcoming) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;

    // white box with rounded corners, same look as the meeting spot card
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // small orange heading at the top of the card
          Text(
            'WEATHER ON HIKE DAY',
            style: text.labelLarge?.copyWith(
              color: AppColors.orange,
              fontSize: 13,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 12),
          _body(context),
          const SizedBox(height: 12),
          // the reminder at the bottom of the card
          Text(
            'Forecasts can change. Check again before leaving.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }

  // the middle of the card, too far out, loading, failed or the forecast
  Widget _body(BuildContext context) {
    final text = Theme.of(context).textTheme;
    if (_forecast == null) {
      return Text(
        'Forecast available closer to the hike',
        style: text.bodyLarge,
      );
    }
    return FutureBuilder<DayForecast>(
      future: _forecast,
      builder: (context, snapshot) {
        // small spinner while the request is out
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 44,
            child: Center(child: CircularProgressIndicator(strokeWidth: 3)),
          );
        }
        // request failed, message and a try again button
        if (snapshot.hasError || !snapshot.hasData) {
          return Row(
            children: [
              Expanded(
                child: Text(
                  'Could not load the forecast',
                  style: text.bodyLarge,
                ),
              ),
              OutlinedButton(onPressed: _retry, child: const Text('Try again')),
            ],
          );
        }
        return _forecastView(context, snapshot.data!);
      },
    );
  }

  // the temperature, condition, day line and the go or check pill
  Widget _forecastView(BuildContext context, DayForecast day) {
    final text = Theme.of(context).textTheme;
    final check = day.check;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // big temperature with the condition next to it
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${day.highF.round()}°F',
              style: text.headlineMedium?.copyWith(color: AppColors.darkGreen),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(day.condition, style: text.titleMedium)),
          ],
        ),
        const SizedBox(height: 6),
        Text(day.dayLine, style: text.bodyMedium),
        const SizedBox(height: 14),
        // go is lime, check is orange so it stands out
        Row(
          children: [
            PillLabel(
              text: check.label,
              color: check.isGo ? AppColors.lime : AppColors.orange,
              textColor: check.isGo ? AppColors.darkGreen : AppColors.white,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(check.reason, style: text.titleMedium)),
          ],
        ),
      ],
    );
  }
}
