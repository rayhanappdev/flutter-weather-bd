import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/city.dart';
import '../providers/weather_provider.dart';
import '../utils/bd_cities.dart';
import '../widgets/city_tile.dart';
import '../widgets/state_views.dart';

/// Search/select a city: instant filtering of the built-in Bangladeshi
/// city list, plus live Open-Meteo geocoding results for other places.
/// Pops with the chosen [City].
class CitySearchScreen extends StatefulWidget {
  const CitySearchScreen({super.key});

  @override
  State<CitySearchScreen> createState() => _CitySearchScreenState();
}

class _CitySearchScreenState extends State<CitySearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<City> _remoteResults = const [];
  bool _searching = false;
  String? _searchError;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    setState(() {
      _searchError = null;
      if (query.trim().length < 2) _remoteResults = const [];
    });
    _debounce?.cancel();
    if (query.trim().length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      setState(() => _searching = true);
      try {
        final results = await context.read<WeatherProvider>().searchCities(
          query,
        );
        if (!mounted) return;
        setState(() {
          _remoteResults = results;
          _searching = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _searching = false;
          _searchError = '$e';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();
    final query = _controller.text;
    final localResults = BdCities.filter(query);
    // Remote results that are not already in the local list.
    final extraRemote = _remoteResults
        .where((c) => !localResults.any((l) => l.name == c.name))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Choose a city')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search cities, e.g. Sylhet or Cox\'s Bazar',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _controller.clear();
                          _onQueryChanged('');
                        },
                      ),
              ),
              onChanged: _onQueryChanged,
            ),
          ),
          if (_searching) const LinearProgressIndicator(),
          Expanded(
            child: _results(context, weather, localResults, extraRemote, query),
          ),
        ],
      ),
    );
  }

  Widget _results(
    BuildContext context,
    WeatherProvider weather,
    List<City> localResults,
    List<City> extraRemote,
    String query,
  ) {
    if (localResults.isEmpty && extraRemote.isEmpty && !_searching) {
      return EmptyView(
        icon: Icons.search_off_rounded,
        title: 'No cities found',
        message:
            _searchError ??
            'Try another spelling, for example "Chattogram" or "Khulna".',
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _sectionHeader(context, 'Bangladesh'),
        for (final city in localResults)
          CityTile(
            city: city,
            isFavourite: weather.isFavourite(city),
            isSelected: city == weather.selectedCity,
            onTap: () => Navigator.of(context).pop(city),
            onToggleFavourite: () => weather.toggleFavourite(city),
          ),
        if (extraRemote.isNotEmpty) ...[
          _sectionHeader(context, 'More results'),
          for (final city in extraRemote)
            CityTile(
              city: city,
              isFavourite: weather.isFavourite(city),
              isSelected: city == weather.selectedCity,
              onTap: () => Navigator.of(context).pop(city),
              onToggleFavourite: () => weather.toggleFavourite(city),
            ),
        ],
        if (_searchError != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Online search unavailable: $_searchError',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
