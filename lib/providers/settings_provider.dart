import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';

/// User preferences: temperature unit, theme mode, offline demo fallback.
///
/// Note: preferences are kept in memory for the session. Persisting them
/// across restarts would need a storage package (e.g. shared_preferences);
/// see the README roadmap.
class SettingsProvider extends ChangeNotifier {
  TemperatureUnit _unit = TemperatureUnit.celsius;
  ThemeMode _themeMode = ThemeMode.system;
  bool _demoFallbackEnabled = true;

  TemperatureUnit get unit => _unit;
  ThemeMode get themeMode => _themeMode;
  bool get demoFallbackEnabled => _demoFallbackEnabled;
  bool get isFahrenheit => _unit == TemperatureUnit.fahrenheit;

  void setUnit(TemperatureUnit unit) {
    if (_unit == unit) return;
    _unit = unit;
    notifyListeners();
  }

  void toggleUnit() => setUnit(
    isFahrenheit ? TemperatureUnit.celsius : TemperatureUnit.fahrenheit,
  );

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  /// Cycles system -> light -> dark -> system (for the app-bar button).
  void cycleThemeMode() {
    setThemeMode(switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    });
  }

  void setDemoFallbackEnabled(bool enabled) {
    if (_demoFallbackEnabled == enabled) return;
    _demoFallbackEnabled = enabled;
    notifyListeners();
  }
}
