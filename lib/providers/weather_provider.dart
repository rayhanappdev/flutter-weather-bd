import 'package:material_ui/material_ui.dart';

import '../models/city.dart';
import '../models/weather_report.dart';
import '../services/demo_weather_data.dart';
import '../services/weather_api_service.dart';
import '../utils/bd_cities.dart';

/// Holds the selected city, its weather report, favourites and load state.
class WeatherProvider extends ChangeNotifier {
  WeatherProvider({WeatherApiService? service})
    : _service = service ?? WeatherApiService();

  final WeatherApiService _service;

  City _selectedCity = BdCities.dhaka;
  WeatherReport? _report;
  bool _isLoading = false;
  String? _errorMessage;
  String? _noticeMessage;
  final List<City> _favourites = [BdCities.dhaka];

  City get selectedCity => _selectedCity;
  WeatherReport? get report => _report;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Non-fatal notice, e.g. that demo/offline data is being shown.
  String? get noticeMessage => _noticeMessage;
  List<City> get favourites => List.unmodifiable(_favourites);
  bool get hasReport => _report != null;

  bool isFavourite(City city) => _favourites.contains(city);

  void toggleFavourite(City city) {
    if (_favourites.contains(city)) {
      _favourites.remove(city);
    } else {
      _favourites.add(city);
    }
    notifyListeners();
  }

  /// Loads weather for [city] (defaults to the selected city).
  ///
  /// On failure, when [useDemoFallback] is true, bundled demo data is shown
  /// with a notice; otherwise [errorMessage] is set for the error view.
  Future<void> load({City? city, bool useDemoFallback = true}) async {
    if (city != null) _selectedCity = city;
    _isLoading = true;
    _errorMessage = null;
    _noticeMessage = null;
    notifyListeners();
    try {
      _report = await _service.fetchWeather(_selectedCity);
    } on WeatherApiException catch (e) {
      if (useDemoFallback) {
        _report = DemoWeatherData.forCity(_selectedCity);
        _noticeMessage =
            'Live data unavailable (${e.message}) Showing offline demo data.';
      } else {
        _errorMessage = e.message;
        _report = null;
      }
    } catch (_) {
      if (useDemoFallback) {
        _report = DemoWeatherData.forCity(_selectedCity);
        _noticeMessage = 'Something went wrong. Showing offline demo data.';
      } else {
        _errorMessage = 'Something went wrong. Please try again.';
        _report = null;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh({bool useDemoFallback = true}) =>
      load(useDemoFallback: useDemoFallback);

  /// Free-text city search via the Open-Meteo geocoding API.
  Future<List<City>> searchCities(String query) => _service.searchCities(query);

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
