import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../utils/formatters.dart';
import 'about_screen.dart';

/// Settings: temperature unit, theme, offline demo fallback, about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final weather = context.read<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _sectionTitle(context, 'Units'),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Temperature unit',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<TemperatureUnit>(
                    segments: const [
                      ButtonSegment(
                        value: TemperatureUnit.celsius,
                        label: Text('Celsius °C'),
                        icon: Icon(Icons.thermostat_rounded),
                      ),
                      ButtonSegment(
                        value: TemperatureUnit.fahrenheit,
                        label: Text('Fahrenheit °F'),
                        icon: Icon(Icons.thermostat_auto_rounded),
                      ),
                    ],
                    selected: {settings.unit},
                    onSelectionChanged: (selection) =>
                        settings.setUnit(selection.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(context, 'Appearance'),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (mode, label, icon) in const [
                  (
                    ThemeMode.system,
                    'System default',
                    Icons.brightness_auto_rounded,
                  ),
                  (ThemeMode.light, 'Light', Icons.light_mode_rounded),
                  (ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
                ])
                  RadioListTile<ThemeMode>(
                    value: mode,
                    // ignore: deprecated_member_use
                    groupValue: settings.themeMode,
                    // ignore: deprecated_member_use
                    onChanged: (value) {
                      if (value != null) settings.setThemeMode(value);
                    },
                    title: Text(label),
                    secondary: Icon(icon),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(context, 'Data'),
          Card(
            margin: EdgeInsets.zero,
            child: SwitchListTile(
              value: settings.demoFallbackEnabled,
              onChanged: (enabled) {
                settings.setDemoFallbackEnabled(enabled);
                weather.refresh(useDemoFallback: enabled);
              },
              title: const Text('Offline demo fallback'),
              subtitle: const Text(
                'When live data cannot be loaded, show clearly-labelled '
                'demo data instead of an error screen.',
              ),
              secondary: const Icon(Icons.cloud_off_rounded),
            ),
          ),
          const SizedBox(height: 20),
          _sectionTitle(context, 'About'),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('About Abhawa BD'),
              subtitle: const Text('Version 1.0.0 · by Md Rabbi Rayhan'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const AboutScreen())),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
