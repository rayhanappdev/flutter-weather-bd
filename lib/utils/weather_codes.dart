import 'package:material_ui/material_ui.dart';

/// Broad grouping of a WMO weather code, used for gradients and advice.
enum WeatherCategory {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  thunderstorm,
  unknown,
}

/// Human-readable condition for a WMO weather interpretation code.
class WeatherCondition {
  const WeatherCondition(this.description, this.icon, this.category);

  final String description;
  final IconData icon;
  final WeatherCategory category;
}

/// Maps Open-Meteo / WMO weather codes to descriptions and icons.
///
/// Reference: https://open-meteo.com/en/docs (WMO Weather interpretation
/// codes). [isDay] switches clear/partly-cloudy icons to their night
/// variants.
WeatherCondition describeWeatherCode(int code, {bool isDay = true}) {
  return switch (code) {
    0 => WeatherCondition(
      'Clear sky',
      isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
      WeatherCategory.clear,
    ),
    1 => WeatherCondition(
      'Mainly clear',
      isDay ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
      WeatherCategory.clear,
    ),
    2 => WeatherCondition(
      'Partly cloudy',
      isDay ? Icons.wb_cloudy_rounded : Icons.cloud_outlined,
      WeatherCategory.partlyCloudy,
    ),
    3 => const WeatherCondition(
      'Overcast',
      Icons.cloud_rounded,
      WeatherCategory.cloudy,
    ),
    45 ||
    48 => const WeatherCondition('Foggy', Icons.foggy, WeatherCategory.fog),
    51 || 53 || 55 => const WeatherCondition(
      'Drizzle',
      Icons.grain_rounded,
      WeatherCategory.drizzle,
    ),
    56 || 57 => const WeatherCondition(
      'Freezing drizzle',
      Icons.grain_rounded,
      WeatherCategory.drizzle,
    ),
    61 || 63 || 65 => const WeatherCondition(
      'Rain',
      Icons.umbrella_rounded,
      WeatherCategory.rain,
    ),
    66 || 67 => const WeatherCondition(
      'Freezing rain',
      Icons.umbrella_rounded,
      WeatherCategory.rain,
    ),
    71 || 73 || 75 || 77 => const WeatherCondition(
      'Snow',
      Icons.ac_unit_rounded,
      WeatherCategory.snow,
    ),
    80 || 81 || 82 => const WeatherCondition(
      'Rain showers',
      Icons.thunderstorm_outlined,
      WeatherCategory.rain,
    ),
    85 || 86 => const WeatherCondition(
      'Snow showers',
      Icons.ac_unit_rounded,
      WeatherCategory.snow,
    ),
    95 => const WeatherCondition(
      'Thunderstorm',
      Icons.thunderstorm_rounded,
      WeatherCategory.thunderstorm,
    ),
    96 || 99 => const WeatherCondition(
      'Thunderstorm with hail',
      Icons.thunderstorm_rounded,
      WeatherCategory.thunderstorm,
    ),
    _ => const WeatherCondition(
      'Unknown conditions',
      Icons.help_outline_rounded,
      WeatherCategory.unknown,
    ),
  };
}

/// A short, practical tip for the current category (Bangladesh context).
String weatherAdvice(WeatherCategory category, double temperatureC) {
  if (temperatureC >= 38) {
    return 'Extreme heat — stay hydrated and avoid midday sun.';
  }
  if (temperatureC >= 34) {
    return 'Very hot — drink plenty of water and seek shade.';
  }
  return switch (category) {
    WeatherCategory.clear => 'Great day to be outside. Use sunscreen.',
    WeatherCategory.partlyCloudy => 'Pleasant conditions for going out.',
    WeatherCategory.cloudy => 'Cloudy skies — a light layer may help.',
    WeatherCategory.fog => 'Low visibility — drive carefully, use fog lights.',
    WeatherCategory.drizzle => 'Light drizzle — carry a small umbrella.',
    WeatherCategory.rain => 'Rain expected — take an umbrella and extra time.',
    WeatherCategory.snow => 'Snowy conditions — dress warmly.',
    WeatherCategory.thunderstorm =>
      'Thunderstorm risk — stay indoors and away from open fields.',
    WeatherCategory.unknown => 'Check back soon for updated conditions.',
  };
}
