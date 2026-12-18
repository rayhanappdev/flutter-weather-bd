import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather_bd/utils/weather_codes.dart';

void main() {
  group('describeWeatherCode', () {
    test('clear sky differs day vs night', () {
      final day = describeWeatherCode(0, isDay: true);
      final night = describeWeatherCode(0, isDay: false);
      expect(day.description, 'Clear sky');
      expect(day.category, WeatherCategory.clear);
      expect(day.icon, isNot(night.icon));
    });

    test('maps common Bangladesh monsoon codes', () {
      expect(describeWeatherCode(61).category, WeatherCategory.rain);
      expect(describeWeatherCode(80).description, 'Rain showers');
      expect(describeWeatherCode(95).category, WeatherCategory.thunderstorm);
      expect(describeWeatherCode(45).category, WeatherCategory.fog);
      expect(describeWeatherCode(3).description, 'Overcast');
    });

    test('unknown codes fall back safely', () {
      final condition = describeWeatherCode(1234);
      expect(condition.category, WeatherCategory.unknown);
      expect(condition.description, isNotEmpty);
    });
  });

  group('weatherAdvice', () {
    test('extreme heat overrides category advice', () {
      expect(
        weatherAdvice(WeatherCategory.clear, 39),
        contains('Extreme heat'),
      );
    });

    test('thunderstorm advice warns to stay indoors', () {
      expect(
        weatherAdvice(WeatherCategory.thunderstorm, 30),
        contains('indoors'),
      );
    });
  });
}
