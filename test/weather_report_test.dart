import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather_bd/models/city.dart';
import 'package:flutter_weather_bd/models/weather_report.dart';
import 'package:flutter_weather_bd/services/demo_weather_data.dart';
import 'package:flutter_weather_bd/utils/bd_cities.dart';

/// Trimmed sample in the exact shape of an Open-Meteo forecast response.
Map<String, dynamic> samplePayload() {
  return {
    'current': {
      'time': '2026-12-18T10:15',
      'temperature_2m': 29.4,
      'relative_humidity_2m': 68,
      'apparent_temperature': 33.1,
      'is_day': 1,
      'precipitation': 0.0,
      'weather_code': 2,
      'pressure_msl': 1012.3,
      'wind_speed_10m': 12.6,
      'wind_direction_10m': 140,
      'wind_gusts_10m': 24.0,
    },
    'hourly': {
      'time': [
        '2026-12-18T09:00',
        '2026-12-18T10:00',
        '2026-12-18T11:00',
        '2026-12-18T12:00',
      ],
      'temperature_2m': [28.0, 29.4, 30.2, 31.0],
      'weather_code': [1, 2, 2, 61],
      'precipitation_probability': [0, 10, 20, 60],
      'relative_humidity_2m': [72, 68, 65, 80],
      'uv_index': [3.1, 5.4, 7.2, 6.0],
    },
    'daily': {
      'time': ['2026-12-18', '2026-12-19'],
      'weather_code': [2, 61],
      'temperature_2m_max': [31.5, 29.0],
      'temperature_2m_min': [21.2, 20.8],
      'sunrise': ['2026-12-18T06:24', '2026-12-19T06:25'],
      'sunset': ['2026-12-18T17:12', '2026-12-19T17:13'],
      'uv_index_max': [7.4, 5.1],
      'precipitation_probability_max': [20, 80],
      'wind_speed_10m_max': [18.0, 26.5],
    },
  };
}

void main() {
  group('WeatherReport.fromOpenMeteoJson', () {
    test('parses current, hourly and daily blocks', () {
      final report = WeatherReport.fromOpenMeteoJson(
        BdCities.dhaka,
        samplePayload(),
        fetchedAt: DateTime(2026, 12, 18, 10, 16),
      );
      expect(report.city.name, 'Dhaka');
      expect(report.current.temperatureC, 29.4);
      expect(report.current.feelsLikeC, 33.1);
      expect(report.current.humidityPercent, 68);
      expect(report.current.isDay, isTrue);
      expect(report.hourly, hasLength(4));
      expect(report.daily, hasLength(2));
      expect(report.daily.first.maxTempC, 31.5);
      expect(report.daily.first.sunrise.hour, 6);
      expect(report.isDemo, isFalse);
    });

    test('nextHours starts at the current hour', () {
      final report = WeatherReport.fromOpenMeteoJson(
        BdCities.dhaka,
        samplePayload(),
      );
      final next = report.nextHours(24);
      expect(next.first.time.hour, 10);
      expect(next, hasLength(3));
      expect(report.currentUvIndex, 5.4);
    });

    test('tolerates missing blocks without crashing', () {
      final report = WeatherReport.fromOpenMeteoJson(BdCities.dhaka, const {});
      expect(report.hourly, isEmpty);
      expect(report.daily, isEmpty);
      expect(report.current.pressureHpa, 1013);
    });
  });

  group('City.fromGeocodingJson', () {
    test('parses a geocoding result', () {
      final city = City.fromGeocodingJson(const {
        'name': 'Sylhet',
        'latitude': 24.9045,
        'longitude': 91.8611,
        'admin1': 'Sylhet Division',
        'country': 'Bangladesh',
      });
      expect(city.name, 'Sylhet');
      expect(city.subtitle, 'Sylhet Division, Bangladesh');
    });
  });

  group('DemoWeatherData', () {
    test('produces a full, clearly-labelled demo report', () {
      final report = DemoWeatherData.forCity(
        BdCities.dhaka,
        now: DateTime(2026, 12, 18, 10),
      );
      expect(report.isDemo, isTrue);
      expect(report.daily, hasLength(7));
      expect(report.nextHours(24), hasLength(24));
      expect(report.airQuality, isNotNull);
    });
  });

  group('BdCities', () {
    test('covers all 8 divisions and filters by name', () {
      final divisions = BdCities.all.map((c) => c.division).toSet();
      expect(divisions, hasLength(8));
      expect(BdCities.filter('cox').single.name, "Cox's Bazar");
      expect(BdCities.filter(''), hasLength(BdCities.all.length));
    });
  });
}
