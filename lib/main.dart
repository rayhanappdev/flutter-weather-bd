import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/settings_provider.dart';
import 'providers/weather_provider.dart';

/// Abhawa BD — Bangladesh weather app by Md Rabbi Rayhan.
///
/// Data: Open-Meteo APIs (free, no API key required).
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()..load()),
      ],
      child: const AbhawaBdApp(),
    ),
  );
}
