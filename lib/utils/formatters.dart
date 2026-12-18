import 'package:intl/intl.dart';

/// Temperature unit preference.
enum TemperatureUnit {
  celsius('°C'),
  fahrenheit('°F');

  const TemperatureUnit(this.symbol);

  final String symbol;
}

/// Converts a Celsius value into [unit].
double convertTemperature(double celsius, TemperatureUnit unit) {
  return unit == TemperatureUnit.fahrenheit ? celsius * 9 / 5 + 32 : celsius;
}

/// Formats a Celsius temperature in [unit], e.g. `31°` or `88°F`.
String formatTemperature(
  double celsius,
  TemperatureUnit unit, {
  bool showUnit = false,
}) {
  final value = convertTemperature(celsius, unit).round();
  return showUnit ? '$value${unit.symbol}' : '$value°';
}

/// Wind speed in km/h, rounded.
String formatWindSpeed(double kmh) => '${kmh.round()} km/h';

/// Surface pressure in hPa, rounded.
String formatPressure(double hpa) => '${hpa.round()} hPa';

/// Compass direction (16-point) for a bearing in degrees.
String compassDirection(double degrees) {
  const points = [
    'N',
    'NNE',
    'NE',
    'ENE',
    'E',
    'ESE',
    'SE',
    'SSE',
    'S',
    'SSW',
    'SW',
    'WSW',
    'W',
    'WNW',
    'NW',
    'NNW',
  ];
  final normalized = ((degrees % 360) + 360) % 360;
  final index = ((normalized + 11.25) / 22.5).floor() % 16;
  return points[index];
}

/// UV index risk label.
String uvLabel(double uv) {
  if (uv < 3) return 'Low';
  if (uv < 6) return 'Moderate';
  if (uv < 8) return 'High';
  if (uv < 11) return 'Very high';
  return 'Extreme';
}

/// US AQI category label.
String aqiLabel(int aqi) {
  if (aqi <= 50) return 'Good';
  if (aqi <= 100) return 'Moderate';
  if (aqi <= 150) return 'Unhealthy for sensitive groups';
  if (aqi <= 200) return 'Unhealthy';
  if (aqi <= 300) return 'Very unhealthy';
  return 'Hazardous';
}

/// Hour label such as `3 PM`.
String formatHour(DateTime time) => DateFormat('h a').format(time);

/// Time label such as `6:24 AM`.
String formatTime(DateTime time) => DateFormat('h:mm a').format(time);

/// Day label: `Today`, `Tomorrow`, otherwise `Mon 22 Dec`.
String formatDay(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final day = DateTime(date.year, date.month, date.day);
  final todayDay = DateTime(today.year, today.month, today.day);
  final diff = day.difference(todayDay).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  return DateFormat('EEE d MMM').format(date);
}

/// Full date label such as `Friday, 18 December 2026`.
String formatFullDate(DateTime date) =>
    DateFormat('EEEE, d MMMM yyyy').format(date);

/// "Updated 10:42 AM" style label.
String formatUpdatedAt(DateTime time) => 'Updated ${formatTime(time)}';
