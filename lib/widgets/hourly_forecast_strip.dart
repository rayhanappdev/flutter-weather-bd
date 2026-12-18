import 'package:material_ui/material_ui.dart';

import '../models/weather_report.dart';
import '../utils/formatters.dart';
import '../utils/weather_codes.dart';

/// Horizontally scrolling next-24-hours forecast with a temperature bar
/// chart underneath each hour.
class HourlyForecastStrip extends StatelessWidget {
  const HourlyForecastStrip({
    super.key,
    required this.hours,
    required this.unit,
  });

  final List<HourlyForecast> hours;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    if (hours.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('Hourly forecast is not available right now.'),
        ),
      );
    }
    final temps = hours.map((h) => h.temperatureC).toList();
    final minTemp = temps.reduce((a, b) => a < b ? a : b);
    final maxTemp = temps.reduce((a, b) => a > b ? a : b);
    final range = (maxTemp - minTemp).clamp(1, 100).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Next 24 hours',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: hours.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final hour = hours[index];
                  final isNow = index == 0;
                  final condition = describeWeatherCode(
                    hour.weatherCode,
                    isDay: hour.time.hour >= 6 && hour.time.hour < 18,
                  );
                  final barFraction =
                      0.25 + 0.75 * (hour.temperatureC - minTemp) / range;
                  final scheme = Theme.of(context).colorScheme;
                  return Container(
                    width: 62,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isNow
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest.withValues(
                              alpha: 0.55,
                            ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          isNow ? 'Now' : formatHour(hour.time),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isNow
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Icon(condition.icon, size: 24),
                        const SizedBox(height: 6),
                        Text(
                          formatTemperature(hour.temperatureC, unit),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 26,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 8,
                              height: 26 * barFraction,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.water_drop_rounded, size: 11),
                            Text(
                              '${hour.precipitationProbability}%',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
