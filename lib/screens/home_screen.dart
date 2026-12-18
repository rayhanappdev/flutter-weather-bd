import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../utils/bd_cities.dart';
import '../utils/formatters.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/daily_forecast_list.dart';
import '../widgets/detail_grid.dart';
import '../widgets/hourly_forecast_strip.dart';
import '../widgets/state_views.dart';
import 'city_search_screen.dart';
import 'daily_forecast_screen.dart';

/// Main screen: current conditions, hourly + 7-day forecast and details
/// for the selected city, with pull-to-refresh and quick city chips.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openSearch(BuildContext context) async {
    final weather = context.read<WeatherProvider>();
    final settings = context.read<SettingsProvider>();
    final city = await Navigator.of(
      context,
    ).push<City>(MaterialPageRoute(builder: (_) => const CitySearchScreen()));
    if (city != null) {
      await weather.load(
        city: city,
        useDemoFallback: settings.demoFallbackEnabled,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Abhawa BD'),
        actions: [
          IconButton(
            tooltip: 'Search city',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => _openSearch(context),
          ),
          IconButton(
            tooltip: settings.isFahrenheit ? 'Switch to °C' : 'Switch to °F',
            icon: Text(
              settings.unit.symbol,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            onPressed: settings.toggleUnit,
          ),
          IconButton(
            tooltip: 'Theme: ${settings.themeMode.name}',
            icon: Icon(switch (settings.themeMode) {
              ThemeMode.system => Icons.brightness_auto_rounded,
              ThemeMode.light => Icons.light_mode_rounded,
              ThemeMode.dark => Icons.dark_mode_rounded,
            }),
            onPressed: settings.cycleThemeMode,
          ),
        ],
      ),
      body: _body(context, weather, settings),
    );
  }

  Widget _body(
    BuildContext context,
    WeatherProvider weather,
    SettingsProvider settings,
  ) {
    if (weather.isLoading && !weather.hasReport) {
      return const LoadingView();
    }
    if (weather.errorMessage != null && !weather.hasReport) {
      return ErrorView(
        message: weather.errorMessage!,
        onRetry: () =>
            weather.refresh(useDemoFallback: settings.demoFallbackEnabled),
      );
    }
    final report = weather.report;
    if (report == null) {
      return const EmptyView(
        icon: Icons.cloud_outlined,
        title: 'No weather yet',
        message: 'Pick a city to see its forecast.',
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          weather.refresh(useDemoFallback: settings.demoFallbackEnabled),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (weather.noticeMessage != null) ...[
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.cloud_off_rounded),
                title: const Text('Offline demo data'),
                subtitle: Text(weather.noticeMessage!),
                trailing: IconButton(
                  tooltip: 'Retry live data',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => weather.refresh(
                    useDemoFallback: settings.demoFallbackEnabled,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Quick-pick chips for major cities.
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: BdCities.all.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final city = BdCities.all[index];
                return ChoiceChip(
                  label: Text(city.name),
                  selected: city == weather.selectedCity,
                  onSelected: (_) => weather.load(
                    city: city,
                    useDemoFallback: settings.demoFallbackEnabled,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: CurrentWeatherCard(
              key: ValueKey(report.city.id),
              report: report,
              unit: settings.unit,
              isFavourite: weather.isFavourite(report.city),
              onToggleFavourite: () => weather.toggleFavourite(report.city),
            ),
          ),
          const SizedBox(height: 14),
          HourlyForecastStrip(hours: report.nextHours(24), unit: settings.unit),
          const SizedBox(height: 14),
          DetailGrid(report: report, unit: settings.unit),
          const SizedBox(height: 14),
          DailyForecastList(
            days: report.daily,
            unit: settings.unit,
            onTapDay: (day) => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DailyForecastScreen(report: report),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Data: Open-Meteo (open-meteo.com) · '
            '${formatFullDate(DateTime.now())}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
