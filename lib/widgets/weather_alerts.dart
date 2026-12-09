import 'package:flutter/material.dart';

import '../models/nws.dart';
import '../theme/app_theme.dart';

// week 4: nws alerts, tap to read
class WeatherAlerts extends StatelessWidget {
  const WeatherAlerts({super.key, required this.alerts});

  final List<NwsAlert> alerts;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        for (final alert in alerts)
          // one alert, opens to the headline
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 12),
            leading: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.orange,
            ),
            title: Text(alert.event, style: text.titleMedium),
            subtitle: Text('${alert.severity} severity', style: text.bodySmall),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                alert.headline.isEmpty
                    ? 'No details from the weather service.'
                    : alert.headline,
                style: text.bodyMedium,
              ),
            ],
          ),
      ],
    );
  }
}
