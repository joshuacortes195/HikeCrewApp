import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/weather_repository.dart';
import '../models/forecast.dart';
import '../models/hike.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';
import 'pill_label.dart';
import 'weather_alerts.dart';

// week 3: the weather card on the hike details tab, the real forecast for the hike day from open-meteo
// week 4: plus real alerts from the national weather service, and nws as a backup forecast
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.hike});

  final Hike hike;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  // asks for the weather once when the card shows up
  @override
  void initState() {
    super.initState();
    _loadIfNeeded();
  }

  // week 4: asks again if the host moved the spot or the date
  @override
  void didUpdateWidget(WeatherCard old) {
    super.didUpdateWidget(old);
    _loadIfNeeded();
  }

  // true if we know where the hike is and it's within the forecast window
  bool get _canForecast =>
      widget.hike.hasCoordinates &&
      inForecastRange(widget.hike.dateTime, DateTime.now());

  // week 4: the provider loads it, nothing happens if it already has it
  void _loadIfNeeded() {
    if (_canForecast) context.read<WeatherProvider>().load(widget.hike);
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
    if (!_canForecast) {
      return Text(
        'Forecast available closer to the hike',
        style: text.bodyLarge,
      );
    }
    final weather = context.watch<WeatherProvider>();
    final entry = weather.entryFor(widget.hike);
    // small spinner while the request is out
    if (entry == null || entry.isLoading) {
      return const SizedBox(
        height: 44,
        child: Center(child: CircularProgressIndicator(strokeWidth: 3)),
      );
    }
    // request failed, message and a try again button
    if (entry.failed) {
      return Row(
        children: [
          Expanded(
            child: Text('Could not load the forecast', style: text.bodyLarge),
          ),
          OutlinedButton(
            onPressed: () => weather.load(widget.hike, force: true),
            child: const Text('Try again'),
          ),
        ],
      );
    }
    return _reportView(context, entry.report!);
  }

  // the temperature, condition, detail line, the status pill and any alerts
  Widget _reportView(BuildContext context, WeatherReport report) {
    final text = Theme.of(context).textTheme;
    final conditions = report.conditions;
    final status = report.status;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // big temperature with the condition next to it
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${conditions.tempF.round()}°F',
              style: text.headlineMedium?.copyWith(color: AppColors.darkGreen),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(conditions.summary, style: text.titleMedium)),
          ],
        ),
        const SizedBox(height: 6),
        Text(conditions.detailLine, style: text.bodyMedium),
        const SizedBox(height: 14),
        // go is lime, check and alert are orange so they stand out
        Row(
          children: [
            PillLabel(
              text: status.label,
              color: status.isGo ? AppColors.lime : AppColors.orange,
              textColor: status.isGo ? AppColors.darkGreen : AppColors.white,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(status.reason, style: text.titleMedium)),
          ],
        ),
        // week 4: every active alert, tap to read more
        if (report.alerts != null && report.alerts!.isNotEmpty) ...[
          const SizedBox(height: 8),
          WeatherAlerts(alerts: report.alerts!),
        ],
        // week 4: we couldn't check alerts, so we say so instead of guessing
        if (!status.alertsKnown) ...[
          const SizedBox(height: 10),
          Text(
            'Alert data is not available for this spot.',
            style: text.bodySmall,
          ),
        ],
        const SizedBox(height: 6),
        Text('Forecast from ${conditions.source}', style: text.bodySmall),
      ],
    );
  }
}
