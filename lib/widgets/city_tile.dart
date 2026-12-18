import 'package:material_ui/material_ui.dart';

import '../models/city.dart';

/// A city row used in search results and the favourites list.
class CityTile extends StatelessWidget {
  const CityTile({
    super.key,
    required this.city,
    required this.isFavourite,
    required this.onTap,
    required this.onToggleFavourite,
    this.isSelected = false,
  });

  final City city;
  final bool isFavourite;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      color: isSelected ? scheme.primaryContainer : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primary.withValues(alpha: 0.14),
          child: Icon(Icons.location_city_rounded, color: scheme.primary),
        ),
        title: Text(
          city.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${city.subtitle}\n'
          '${city.latitude.toStringAsFixed(2)}°, '
          '${city.longitude.toStringAsFixed(2)}°',
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
          onPressed: onToggleFavourite,
          icon: Icon(
            isFavourite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            color: isFavourite ? Colors.redAccent : null,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
