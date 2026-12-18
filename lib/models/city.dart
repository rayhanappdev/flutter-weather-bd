/// A selectable place: a Bangladeshi city (built-in list) or a result from
/// the Open-Meteo geocoding search.
class City {
  const City({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.division,
    this.country = 'Bangladesh',
  });

  final String name;
  final double latitude;
  final double longitude;

  /// Division (for built-in cities) or admin region (for search results).
  final String? division;
  final String country;

  /// Stable identity used for favourites and equality.
  String get id =>
      '${name.toLowerCase()}@${latitude.toStringAsFixed(3)},'
      '${longitude.toStringAsFixed(3)}';

  String get subtitle => [
    if (division != null && division!.isNotEmpty) division!,
    country,
  ].join(', ');

  /// Parses one entry of the Open-Meteo geocoding `results` array.
  factory City.fromGeocodingJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String? ?? 'Unknown',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      division: json['admin1'] as String?,
      country: json['country'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) => other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'City($name, $latitude, $longitude)';
}
