import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather_bd/utils/formatters.dart';

void main() {
  group('temperature conversion', () {
    test('celsius stays unchanged', () {
      expect(convertTemperature(30, TemperatureUnit.celsius), 30);
    });

    test('celsius to fahrenheit', () {
      expect(convertTemperature(0, TemperatureUnit.fahrenheit), 32);
      expect(convertTemperature(100, TemperatureUnit.fahrenheit), 212);
      expect(convertTemperature(30, TemperatureUnit.fahrenheit), 86);
    });

    test('formatting with and without unit', () {
      expect(formatTemperature(29.6, TemperatureUnit.celsius), '30°');
      expect(
        formatTemperature(30, TemperatureUnit.fahrenheit, showUnit: true),
        '86°F',
      );
    });
  });

  group('compassDirection', () {
    test('cardinal and intercardinal points', () {
      expect(compassDirection(0), 'N');
      expect(compassDirection(90), 'E');
      expect(compassDirection(180), 'S');
      expect(compassDirection(270), 'W');
      expect(compassDirection(135), 'SE');
      expect(compassDirection(360), 'N');
      expect(compassDirection(-45), 'NW');
    });
  });

  group('uv and aqi labels', () {
    test('uv bands', () {
      expect(uvLabel(1), 'Low');
      expect(uvLabel(4), 'Moderate');
      expect(uvLabel(7), 'High');
      expect(uvLabel(12), 'Extreme');
    });

    test('aqi bands', () {
      expect(aqiLabel(40), 'Good');
      expect(aqiLabel(90), 'Moderate');
      expect(aqiLabel(180), 'Unhealthy');
      expect(aqiLabel(350), 'Hazardous');
    });
  });

  group('date labels', () {
    test('today and tomorrow', () {
      final now = DateTime(2026, 12, 18, 10);
      expect(formatDay(DateTime(2026, 12, 18), now: now), 'Today');
      expect(formatDay(DateTime(2026, 12, 19), now: now), 'Tomorrow');
      expect(formatDay(DateTime(2026, 12, 21), now: now), 'Mon 21 Dec');
    });

    test('hour and time formatting', () {
      expect(formatHour(DateTime(2026, 12, 18, 15)), '3 PM');
      expect(formatTime(DateTime(2026, 12, 18, 6, 24)), '6:24 AM');
    });
  });
}
