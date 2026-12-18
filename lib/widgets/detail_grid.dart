import 'package:material_ui/material_ui.dart';

import '../models/weather_report.dart';
import '../utils/formatters.dart';

/// Grid of detail tiles: feels-like, humidity, wind, pressure, UV,
/// precipitation, sunrise/sunset and air quality (when available).
class DetailGrid extends StatelessWidget {
  const DetailGrid({super.key, required this.report, required this.unit});

  final WeatherReport report;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final current = report.current;
    final today = report.daily.isEmpty ? null : report.daily.first;
    final uv = report.currentUvIndex;
    final aq = report.airQuality;

    final tiles = <_DetailTile>[
      _DetailTile(
        icon: Icons.thermostat_rounded,
        label: 'Feels like',
        value: formatTemperature(current.feelsLikeC, unit, showUnit: true),
        detail:
            'Actual ${formatTemperature(current.temperatureC, unit, showUnit: true)}',
      ),
      _DetailTile(
        icon: Icons.water_drop_rounded,
        label: 'Humidity',
        value: '${current.humidityPercent}%',
        detail: current.humidityPercent >= 80
            ? 'Very humid'
            : current.humidityPercent >= 60
            ? 'Humid'
            : 'Comfortable',
      ),
      _DetailTile(
        icon: Icons.air_rounded,
        label: 'Wind',
        value: formatWindSpeed(current.windSpeedKmh),
        detail:
            '${compassDirection(current.windDirectionDeg)} · gusts '
            '${formatWindSpeed(current.windGustsKmh)}',
      ),
      _DetailTile(
        icon: Icons.speed_rounded,
        label: 'Pressure',
        value: formatPressure(current.pressureHpa),
        detail: current.pressureHpa < 1000
            ? 'Low — unsettled weather'
            : 'Normal range',
      ),
      _DetailTile(
        icon: Icons.wb_sunny_rounded,
        label: 'UV index',
        value: uv == null ? '—' : uv.toStringAsFixed(1),
        detail: uv == null ? 'Not available' : uvLabel(uv),
      ),
      _DetailTile(
        icon: Icons.umbrella_rounded,
        label: 'Precipitation',
        value: '${current.precipitationMm.toStringAsFixed(1)} mm',
        detail: today == null
            ? 'Last hour'
            : 'Rain chance today ${today.precipitationProbabilityMax}%',
      ),
      if (today != null)
        _DetailTile(
          icon: Icons.wb_twilight_rounded,
          label: 'Sunrise / sunset',
          value: formatTime(today.sunrise),
          detail: 'Sunset ${formatTime(today.sunset)}',
        ),
      if (aq != null)
        _DetailTile(
          icon: Icons.masks_rounded,
          label: 'Air quality (US AQI)',
          value: '${aq.usAqi}',
          detail:
              '${aqiLabel(aq.usAqi)} · PM2.5 ${aq.pm25.toStringAsFixed(0)} µg/m³',
        ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.55,
      ),
      itemCount: tiles.length,
      itemBuilder: (context, index) => tiles[index],
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
