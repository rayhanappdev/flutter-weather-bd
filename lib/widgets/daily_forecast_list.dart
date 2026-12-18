import 'package:material_ui/material_ui.dart';

import '../models/weather_report.dart';
import '../utils/formatters.dart';
import '../utils/weather_codes.dart';

/// 7-day forecast rows with a temperature range bar scaled across the week.
class DailyForecastList extends StatelessWidget {
  const DailyForecastList({
    super.key,
    required this.days,
    required this.unit,
    this.onTapDay,
  });

  final List<DailyForecast> days;
  final TemperatureUnit unit;
  final void Function(DailyForecast day)? onTapDay;

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text('Daily forecast is not available right now.'),
        ),
      );
    }
    final weekMin = days.map((d) => d.minTempC).reduce((a, b) => a < b ? a : b);
    final weekMax = days.map((d) => d.maxTempC).reduce((a, b) => a > b ? a : b);
    final range = (weekMax - weekMin).clamp(1, 100).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_month_rounded, size: 20),
                const SizedBox(width: 8),
                Text(
                  '7-day forecast',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final day in days)
              _DayRow(
                day: day,
                unit: unit,
                weekMin: weekMin,
                range: range,
                onTap: onTapDay == null ? null : () => onTapDay!(day),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.unit,
    required this.weekMin,
    required this.range,
    this.onTap,
  });

  final DailyForecast day;
  final TemperatureUnit unit;
  final double weekMin;
  final double range;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final condition = describeWeatherCode(day.weatherCode);
    final scheme = Theme.of(context).colorScheme;
    final startFraction = (day.minTempC - weekMin) / range;
    final widthFraction = ((day.maxTempC - day.minTempC) / range).clamp(
      0.05,
      1,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            SizedBox(
              width: 86,
              child: Text(
                formatDay(day.date),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Icon(condition.icon, size: 24),
            const SizedBox(width: 6),
            SizedBox(
              width: 44,
              child: Row(
                children: [
                  const Icon(Icons.water_drop_rounded, size: 12),
                  Text(
                    '${day.precipitationProbabilityMax}%',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              formatTemperature(day.minTempC, unit),
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      Positioned(
                        left: constraints.maxWidth * startFraction,
                        width: constraints.maxWidth * widthFraction,
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF29B6F6), Color(0xFFFFB300)],
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatTemperature(day.maxTempC, unit),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
