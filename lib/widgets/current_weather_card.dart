import 'package:material_ui/material_ui.dart';

import '../models/weather_report.dart';
import '../theme/weather_gradients.dart';
import '../utils/formatters.dart';
import '../utils/weather_codes.dart';

/// Hero card: gradient sky, big temperature, condition and advice.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.report,
    required this.unit,
    required this.isFavourite,
    required this.onToggleFavourite,
  });

  final WeatherReport report;
  final TemperatureUnit unit;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    final current = report.current;
    final condition = describeWeatherCode(
      current.weatherCode,
      isDay: current.isDay,
    );
    final today = report.daily.isEmpty ? null : report.daily.first;

    return Container(
      decoration: BoxDecoration(
        gradient: WeatherGradients.forCondition(
          condition.category,
          isDay: current.isDay,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            report.city.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${report.city.subtitle} · '
                      '${formatUpdatedAt(report.fetchedAt)}'
                      '${report.isDemo ? ' · demo data' : ''}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                onPressed: onToggleFavourite,
                icon: Icon(
                  isFavourite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(condition.icon, size: 72, color: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatTemperature(
                        current.temperatureC,
                        unit,
                        showUnit: true,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 64,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Text(
                      condition.description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Pill(
                icon: Icons.thermostat_rounded,
                label:
                    'Feels like ${formatTemperature(current.feelsLikeC, unit, showUnit: true)}',
              ),
              if (today != null)
                _Pill(
                  icon: Icons.swap_vert_rounded,
                  label:
                      'H ${formatTemperature(today.maxTempC, unit)}  '
                      'L ${formatTemperature(today.minTempC, unit)}',
                ),
              _Pill(
                icon: Icons.water_drop_rounded,
                label: 'Humidity ${current.humidityPercent}%',
              ),
              _Pill(
                icon: Icons.air_rounded,
                label:
                    'Wind ${formatWindSpeed(current.windSpeedKmh)} '
                    '${compassDirection(current.windDirectionDeg)}',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.tips_and_updates_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  weatherAdvice(condition.category, current.temperatureC),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.95),
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
