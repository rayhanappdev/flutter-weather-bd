import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/weather_report.dart';

/// Thrown when a weather request fails for a user-presentable reason.
class WeatherApiException implements Exception {
  const WeatherApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Client for the free Open-Meteo APIs. No API key is required.
///
/// - Forecast: https://api.open-meteo.com/v1/forecast
/// - Air quality: https://air-quality-api.open-meteo.com/v1/air-quality
/// - Geocoding: https://geocoding-api.open-meteo.com/v1/search
class WeatherApiService {
  WeatherApiService({
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static const String _forecastHost = 'api.open-meteo.com';
  static const String _airQualityHost = 'air-quality-api.open-meteo.com';
  static const String _geocodingHost = 'geocoding-api.open-meteo.com';

  /// Builds the forecast URI for [city] (exposed for tests).
  Uri forecastUri(City city) {
    return Uri.https(_forecastHost, '/v1/forecast', {
      'latitude': city.latitude.toString(),
      'longitude': city.longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,'
          'is_day,precipitation,weather_code,pressure_msl,wind_speed_10m,'
          'wind_direction_10m,wind_gusts_10m',
      'hourly':
          'temperature_2m,weather_code,precipitation_probability,'
          'relative_humidity_2m,uv_index',
      'daily':
          'weather_code,temperature_2m_max,temperature_2m_min,sunrise,'
          'sunset,uv_index_max,precipitation_probability_max,'
          'wind_speed_10m_max',
      'timezone': 'Asia/Dhaka',
      'forecast_days': '7',
    });
  }

  Uri airQualityUri(City city) {
    return Uri.https(_airQualityHost, '/v1/air-quality', {
      'latitude': city.latitude.toString(),
      'longitude': city.longitude.toString(),
      'current': 'us_aqi,pm2_5,pm10',
      'timezone': 'Asia/Dhaka',
    });
  }

  Uri geocodingUri(String query) {
    return Uri.https(_geocodingHost, '/v1/search', {
      'name': query,
      'count': '10',
      'language': 'en',
      'format': 'json',
    });
  }

  /// Fetches the full report for [city]. Air quality is best-effort: if
  /// that request fails the report is still returned without it.
  Future<WeatherReport> fetchWeather(City city) async {
    final json = await _getJson(forecastUri(city));
    var report = WeatherReport.fromOpenMeteoJson(city, json);
    try {
      final aqJson = await _getJson(airQualityUri(city));
      report = report.copyWith(airQuality: AirQuality.fromJson(aqJson));
    } on WeatherApiException {
      // Air quality is optional detail; ignore failures.
    }
    return report;
  }

  /// Searches places by name. Bangladeshi results are listed first.
  Future<List<City>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];
    final json = await _getJson(geocodingUri(trimmed));
    final results = json['results'] as List<dynamic>? ?? const [];
    final cities = results
        .whereType<Map<String, dynamic>>()
        .map(City.fromGeocodingJson)
        .toList();
    cities.sort((a, b) {
      final aBd = a.country == 'Bangladesh' ? 0 : 1;
      final bBd = b.country == 'Bangladesh' ? 0 : 1;
      return aBd.compareTo(bBd);
    });
    return cities;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const WeatherApiException(
        'The weather service took too long to respond. Please try again.',
      );
    } catch (_) {
      throw const WeatherApiException(
        'Could not reach the weather service. Check your internet connection.',
      );
    }
    if (response.statusCode != 200) {
      throw WeatherApiException(
        'Weather service error (HTTP ${response.statusCode}). Please try again.',
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const WeatherApiException(
        'Unexpected response from the weather service.',
      );
    }
    return decoded;
  }

  void dispose() => _client.close();
}
