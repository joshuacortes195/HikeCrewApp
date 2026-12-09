import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/weather_repository.dart';
import '../models/forecast.dart';
import '../models/hike.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';
import 'pill_label.dart';
import 'weather_alerts.dart';

// week 3: weather card on the details tab
// week 4: forecast and alerts from nws
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.hike});

  final Hike hike;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  // loads once when the card shows
  @override
  void initState() {
    super.initState();
    _loadIfNeeded();
  }

  // week 4: reloads if the spot or date changes
  @override
  void didUpdateWidget(WeatherCard old) {
    super.didUpdateWidget(old);
    _loadIfNeeded();
  }

  // true if we have coordinates and it's in range
  bool get _canForecast =>
      widget.hike.hasCoordinates &&
      inForecastRange(widget.hike.dateTime, DateTime.now());

  // week 4: the provider skips it if cached
  void _loadIfNeeded() {
    if (_canForecast) context.read<WeatherProvider>().load(widget.hike);
  }

  @override
  Widget build(BuildContext context) {
    final hike = widget.hike;
    // no coordinates or it's past, no card
    if (!hike.hasCoordinates || !hike.isUpcoming) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;

    // rounded white box like the meeting spot card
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
          // small orange heading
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
          // reminder at the bottom
          Text(
            'Forecasts can change. Check again before leaving.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }

  // too far out, loading, failed or the forecast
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
    // spinner while loading
    if (entry == null || entry.isLoading) {
      return const SizedBox(
        height: 44,
        child: Center(child: CircularProgressIndicator(strokeWidth: 3)),
      );
    }
    // failed, message and try again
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

  // temp, condition, details, pill and alerts
  Widget _reportView(BuildContext context, WeatherReport report) {
    final text = Theme.of(context).textTheme;
    final conditions = report.conditions;
    final status = report.status;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // big temp and the condition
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
        // go is lime, check and alert are orange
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
        // week 4: active alerts, tap to read
        if (report.alerts != null && report.alerts!.isNotEmpty) ...[
          const SizedBox(height: 8),
          WeatherAlerts(alerts: report.alerts!),
        ],
        // week 4: alerts couldn't load, so we say that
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
