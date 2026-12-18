import 'package:material_ui/material_ui.dart';

import '../utils/weather_codes.dart';

/// Sky gradient for the home header, chosen by condition and day/night.
abstract final class WeatherGradients {
  static LinearGradient forCondition(
    WeatherCategory category, {
    required bool isDay,
  }) {
    final colors = switch ((category, isDay)) {
      (_, false) => const [
        Color(0xFF0D1B3E),
        Color(0xFF1B3A6B),
        Color(0xFF2C5F8A),
      ],
      (WeatherCategory.clear, true) => const [
        Color(0xFF0288D1),
        Color(0xFF29B6F6),
        Color(0xFFFFCC80),
      ],
      (WeatherCategory.partlyCloudy, true) => const [
        Color(0xFF0277BD),
        Color(0xFF4FC3F7),
        Color(0xFFB3E5FC),
      ],
      (WeatherCategory.cloudy || WeatherCategory.fog, true) => const [
        Color(0xFF546E7A),
        Color(0xFF90A4AE),
        Color(0xFFCFD8DC),
      ],
      (WeatherCategory.drizzle || WeatherCategory.rain, true) => const [
        Color(0xFF37474F),
        Color(0xFF0277BD),
        Color(0xFF4FC3F7),
      ],
      (WeatherCategory.thunderstorm, true) => const [
        Color(0xFF311B92),
        Color(0xFF4527A0),
        Color(0xFF0277BD),
      ],
      (WeatherCategory.snow, true) => const [
        Color(0xFF78909C),
        Color(0xFFB0BEC5),
        Color(0xFFECEFF1),
      ],
      (WeatherCategory.unknown, true) => const [
        Color(0xFF0277BD),
        Color(0xFF29B6F6),
        Color(0xFF81D4FA),
      ],
    };
    return LinearGradient(
      colors: colors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}
