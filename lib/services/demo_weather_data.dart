import 'dart:math' as math;

import '../models/city.dart';
import '../models/weather_report.dart';

/// Bundled demo/offline fallback data.
///
/// When the network request fails (no internet, service down), the app can
/// still show a complete UI using this clearly-labelled sample report
/// instead of a blank screen. Values are deterministic per city so the
/// demo looks stable, and [WeatherReport.isDemo] is always true so the UI
/// can show an "offline demo data" banner.
abstract final class DemoWeatherData {
  static WeatherReport forCity(City city, {DateTime? now}) {
    final base = now ?? DateTime.now();
    final seed = city.name.codeUnits.fold<int>(0, (a, b) => a + b);
    final random = math.Random(seed);
    // Coastal/southern cities run a little warmer in the demo.
    final baseTemp = 27 + (24 - city.latitude).clamp(0, 4) + random.nextInt(3);
    const codes = [1, 2, 2, 3, 61, 80, 2];

    final hourly = <HourlyForecast>[
      for (var i = 0; i < 7 * 24; i++)
        HourlyForecast(
          time: DateTime(
            base.year,
            base.month,
            base.day,
          ).add(Duration(hours: i)),
          temperatureC:
              baseTemp +
              3.5 * math.sin((i % 24 - 9) / 24 * 2 * math.pi) +
              random.nextDouble(),
          weatherCode: codes[i % codes.length],
          precipitationProbability: (i * 7 + seed) % 60,
          humidityPercent: 62 + (i * 3 + seed) % 30,
          uvIndex: math.max(0, 8 * math.sin((i % 24 - 6) / 12 * math.pi)),
        ),
    ];

    final daily = <DailyForecast>[
      for (var d = 0; d < 7; d++)
        DailyForecast(
          date: DateTime(base.year, base.month, base.day + d),
          weatherCode: codes[d % codes.length],
          maxTempC: baseTemp + 4 + random.nextDouble() * 2,
          minTempC: baseTemp - 3 - random.nextDouble() * 2,
          sunrise: DateTime(base.year, base.month, base.day + d, 6, 24),
          sunset: DateTime(base.year, base.month, base.day + d, 17, 12),
          uvIndexMax: 6 + random.nextDouble() * 4,
          precipitationProbabilityMax: (d * 13 + seed) % 80,
          windSpeedMaxKmh: 12 + random.nextDouble() * 14,
        ),
    ];

    final isDay = base.hour >= 6 && base.hour < 18;
    return WeatherReport(
      city: city,
      current: CurrentWeather(
        time: base,
        temperatureC: baseTemp + 1.5,
        feelsLikeC: baseTemp + 4.5,
        humidityPercent: 74,
        weatherCode: 2,
        isDay: isDay,
        windSpeedKmh: 11.5,
        windDirectionDeg: 135,
        windGustsKmh: 21,
        pressureHpa: 1008,
        precipitationMm: 0,
      ),
      hourly: hourly,
      daily: daily,
      fetchedAt: base,
      airQuality: const AirQuality(usAqi: 132, pm25: 48.2, pm10: 86.5),
      isDemo: true,
    );
  }
}
