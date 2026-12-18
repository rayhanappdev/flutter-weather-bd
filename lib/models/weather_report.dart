import 'city.dart';

double _asDouble(Object? value, [double fallback = 0]) =>
    value is num ? value.toDouble() : fallback;

int _asInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

/// Current conditions from the Open-Meteo `current` block.
class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temperatureC,
    required this.feelsLikeC,
    required this.humidityPercent,
    required this.weatherCode,
    required this.isDay,
    required this.windSpeedKmh,
    required this.windDirectionDeg,
    required this.windGustsKmh,
    required this.pressureHpa,
    required this.precipitationMm,
  });

  final DateTime time;
  final double temperatureC;
  final double feelsLikeC;
  final int humidityPercent;
  final int weatherCode;
  final bool isDay;
  final double windSpeedKmh;
  final double windDirectionDeg;
  final double windGustsKmh;
  final double pressureHpa;
  final double precipitationMm;

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
      temperatureC: _asDouble(json['temperature_2m']),
      feelsLikeC: _asDouble(json['apparent_temperature']),
      humidityPercent: _asInt(json['relative_humidity_2m']),
      weatherCode: _asInt(json['weather_code']),
      isDay: _asInt(json['is_day'], 1) == 1,
      windSpeedKmh: _asDouble(json['wind_speed_10m']),
      windDirectionDeg: _asDouble(json['wind_direction_10m']),
      windGustsKmh: _asDouble(json['wind_gusts_10m']),
      pressureHpa: _asDouble(json['pressure_msl'], 1013),
      precipitationMm: _asDouble(json['precipitation']),
    );
  }
}

/// One hour of forecast.
class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperatureC,
    required this.weatherCode,
    required this.precipitationProbability,
    required this.humidityPercent,
    required this.uvIndex,
  });

  final DateTime time;
  final double temperatureC;
  final int weatherCode;
  final int precipitationProbability;
  final int humidityPercent;
  final double uvIndex;
}

/// One day of forecast.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTempC,
    required this.minTempC,
    required this.sunrise,
    required this.sunset,
    required this.uvIndexMax,
    required this.precipitationProbabilityMax,
    required this.windSpeedMaxKmh,
  });

  final DateTime date;
  final int weatherCode;
  final double maxTempC;
  final double minTempC;
  final DateTime sunrise;
  final DateTime sunset;
  final double uvIndexMax;
  final int precipitationProbabilityMax;
  final double windSpeedMaxKmh;
}

/// Air quality snapshot (Open-Meteo air-quality API, optional).
class AirQuality {
  const AirQuality({
    required this.usAqi,
    required this.pm25,
    required this.pm10,
  });

  final int usAqi;
  final double pm25;
  final double pm10;

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>? ?? const {};
    return AirQuality(
      usAqi: _asInt(current['us_aqi']),
      pm25: _asDouble(current['pm2_5']),
      pm10: _asDouble(current['pm10']),
    );
  }
}

/// Everything the UI needs for one city.
class WeatherReport {
  const WeatherReport({
    required this.city,
    required this.current,
    required this.hourly,
    required this.daily,
    required this.fetchedAt,
    this.airQuality,
    this.isDemo = false,
  });

  final City city;
  final CurrentWeather current;

  /// Full hourly series returned by the API (7 days); the UI slices the
  /// next 24 hours with [next24Hours].
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;
  final DateTime fetchedAt;
  final AirQuality? airQuality;

  /// True when this is bundled demo/offline fallback data, not live data.
  final bool isDemo;

  /// UV index for the current hour, if present in the hourly series.
  double? get currentUvIndex {
    final currentHour = DateTime(
      current.time.year,
      current.time.month,
      current.time.day,
      current.time.hour,
    );
    for (final hour in hourly) {
      if (!hour.time.isBefore(currentHour)) return hour.uvIndex;
    }
    return hourly.isEmpty ? null : hourly.last.uvIndex;
  }

  /// The next [count] hours starting from the current hour.
  List<HourlyForecast> nextHours([int count = 24]) {
    final start = hourly.indexWhere(
      (h) => !h.time.isBefore(
        DateTime(
          current.time.year,
          current.time.month,
          current.time.day,
          current.time.hour,
        ),
      ),
    );
    if (start < 0) return hourly.take(count).toList();
    return hourly.skip(start).take(count).toList();
  }

  WeatherReport copyWith({AirQuality? airQuality, bool? isDemo}) {
    return WeatherReport(
      city: city,
      current: current,
      hourly: hourly,
      daily: daily,
      fetchedAt: fetchedAt,
      airQuality: airQuality ?? this.airQuality,
      isDemo: isDemo ?? this.isDemo,
    );
  }

  /// Parses an Open-Meteo forecast response for [city].
  factory WeatherReport.fromOpenMeteoJson(
    City city,
    Map<String, dynamic> json, {
    DateTime? fetchedAt,
  }) {
    final currentJson = json['current'] as Map<String, dynamic>? ?? const {};
    final hourlyJson = json['hourly'] as Map<String, dynamic>? ?? const {};
    final dailyJson = json['daily'] as Map<String, dynamic>? ?? const {};

    List<dynamic> listOf(Map<String, dynamic> map, String key) =>
        map[key] as List<dynamic>? ?? const [];

    final hourlyTimes = listOf(hourlyJson, 'time');
    final hourly = <HourlyForecast>[
      for (var i = 0; i < hourlyTimes.length; i++)
        HourlyForecast(
          time: DateTime.tryParse('${hourlyTimes[i]}') ?? DateTime.now(),
          temperatureC: _asDouble(_at(listOf(hourlyJson, 'temperature_2m'), i)),
          weatherCode: _asInt(_at(listOf(hourlyJson, 'weather_code'), i)),
          precipitationProbability: _asInt(
            _at(listOf(hourlyJson, 'precipitation_probability'), i),
          ),
          humidityPercent: _asInt(
            _at(listOf(hourlyJson, 'relative_humidity_2m'), i),
          ),
          uvIndex: _asDouble(_at(listOf(hourlyJson, 'uv_index'), i)),
        ),
    ];

    final dailyTimes = listOf(dailyJson, 'time');
    final daily = <DailyForecast>[
      for (var i = 0; i < dailyTimes.length; i++)
        DailyForecast(
          date: DateTime.tryParse('${dailyTimes[i]}') ?? DateTime.now(),
          weatherCode: _asInt(_at(listOf(dailyJson, 'weather_code'), i)),
          maxTempC: _asDouble(_at(listOf(dailyJson, 'temperature_2m_max'), i)),
          minTempC: _asDouble(_at(listOf(dailyJson, 'temperature_2m_min'), i)),
          sunrise:
              DateTime.tryParse('${_at(listOf(dailyJson, 'sunrise'), i)}') ??
              DateTime.now(),
          sunset:
              DateTime.tryParse('${_at(listOf(dailyJson, 'sunset'), i)}') ??
              DateTime.now(),
          uvIndexMax: _asDouble(_at(listOf(dailyJson, 'uv_index_max'), i)),
          precipitationProbabilityMax: _asInt(
            _at(listOf(dailyJson, 'precipitation_probability_max'), i),
          ),
          windSpeedMaxKmh: _asDouble(
            _at(listOf(dailyJson, 'wind_speed_10m_max'), i),
          ),
        ),
    ];

    return WeatherReport(
      city: city,
      current: CurrentWeather.fromJson(currentJson),
      hourly: hourly,
      daily: daily,
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
  }

  static Object? _at(List<dynamic> list, int index) =>
      index < list.length ? list[index] : null;
}
