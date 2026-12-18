import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/weather_report.dart';
import '../providers/settings_provider.dart';
import '../utils/formatters.dart';
import '../utils/weather_codes.dart';
import '../widgets/daily_forecast_list.dart';
import '../widgets/state_views.dart';

/// Full 7-day forecast detail: one expandable card per day with sunrise,
/// sunset, UV, rain chance and max wind.
class DailyForecastScreen extends StatelessWidget {
  const DailyForecastScreen({super.key, required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: Text('7-day forecast · ${report.city.name}')),
      body: report.daily.isEmpty
          ? const EmptyView(
              icon: Icons.calendar_month_outlined,
              title: 'No forecast available',
              message: 'Pull to refresh on the home screen and try again.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                DailyForecastList(days: report.daily, unit: settings.unit),
                const SizedBox(height: 14),
                for (final day in report.daily)
                  _DayDetailCard(day: day, unit: settings.unit),
              ],
            ),
    );
  }
}

class _DayDetailCard extends StatelessWidget {
  const _DayDetailCard({required this.day, required this.unit});

  final DailyForecast day;
  final TemperatureUnit unit;

  @override
  Widget build(BuildContext context) {
    final condition = describeWeatherCode(day.weatherCode);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        leading: Icon(condition.icon, size: 30),
        title: Text(
          '${formatDay(day.date)} · ${condition.description}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${formatTemperature(day.minTempC, unit, showUnit: true)} – '
          '${formatTemperature(day.maxTempC, unit, showUnit: true)} · '
          'rain chance ${day.precipitationProbabilityMax}%',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              children: [
                _row(
                  context,
                  Icons.wb_twilight_rounded,
                  'Sunrise',
                  formatTime(day.sunrise),
                ),
                _row(
                  context,
                  Icons.nights_stay_rounded,
                  'Sunset',
                  formatTime(day.sunset),
                ),
                _row(
                  context,
                  Icons.wb_sunny_rounded,
                  'Max UV index',
                  '${day.uvIndexMax.toStringAsFixed(1)} (${uvLabel(day.uvIndexMax)})',
                ),
                _row(
                  context,
                  Icons.air_rounded,
                  'Max wind',
                  formatWindSpeed(day.windSpeedMaxKmh),
                ),
                _row(
                  context,
                  Icons.tips_and_updates_rounded,
                  'Advice',
                  weatherAdvice(condition.category, day.maxTempC),
                ),
                const SizedBox(height: 4),
                Text(
                  formatFullDate(day.date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          SizedBox(width: 120, child: Text(label)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
