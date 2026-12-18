import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/city_tile.dart';
import '../widgets/state_views.dart';

/// Favourite cities. Tapping one loads it and returns to the home tab
/// via [onCitySelected].
class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key, required this.onCitySelected});

  final VoidCallback onCitySelected;

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();
    final settings = context.read<SettingsProvider>();
    final favourites = weather.favourites;

    return Scaffold(
      appBar: AppBar(title: const Text('Favourite cities')),
      body: favourites.isEmpty
          ? const EmptyView(
              icon: Icons.favorite_border_rounded,
              title: 'No favourites yet',
              message:
                  'Tap the heart on any city to keep it here for quick access.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              itemCount: favourites.length,
              itemBuilder: (context, index) {
                final city = favourites[index];
                return CityTile(
                  city: city,
                  isFavourite: true,
                  isSelected: city == weather.selectedCity,
                  onTap: () async {
                    onCitySelected();
                    await weather.load(
                      city: city,
                      useDemoFallback: settings.demoFallbackEnabled,
                    );
                  },
                  onToggleFavourite: () => weather.toggleFavourite(city),
                );
              },
            ),
    );
  }
}
