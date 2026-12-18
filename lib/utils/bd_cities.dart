import '../models/city.dart';

/// Built-in Bangladeshi cities with coordinates, covering all 8 divisions
/// plus popular destinations. Used for instant selection without a search
/// round-trip; free-text search uses the Open-Meteo geocoding API.
abstract final class BdCities {
  static const City dhaka = City(
    name: 'Dhaka',
    latitude: 23.8103,
    longitude: 90.4125,
    division: 'Dhaka Division',
  );

  static const List<City> all = [
    dhaka,
    City(
      name: 'Chattogram',
      latitude: 22.3569,
      longitude: 91.7832,
      division: 'Chattogram Division',
    ),
    City(
      name: 'Khulna',
      latitude: 22.8456,
      longitude: 89.5403,
      division: 'Khulna Division',
    ),
    City(
      name: 'Rajshahi',
      latitude: 24.3745,
      longitude: 88.6042,
      division: 'Rajshahi Division',
    ),
    City(
      name: 'Sylhet',
      latitude: 24.9045,
      longitude: 91.8611,
      division: 'Sylhet Division',
    ),
    City(
      name: 'Barishal',
      latitude: 22.7010,
      longitude: 90.3535,
      division: 'Barishal Division',
    ),
    City(
      name: 'Rangpur',
      latitude: 25.7439,
      longitude: 89.2752,
      division: 'Rangpur Division',
    ),
    City(
      name: 'Mymensingh',
      latitude: 24.7471,
      longitude: 90.4203,
      division: 'Mymensingh Division',
    ),
    City(
      name: "Cox's Bazar",
      latitude: 21.4272,
      longitude: 92.0058,
      division: 'Chattogram Division',
    ),
    City(
      name: 'Cumilla',
      latitude: 23.4607,
      longitude: 91.1809,
      division: 'Chattogram Division',
    ),
    City(
      name: 'Narayanganj',
      latitude: 23.6238,
      longitude: 90.5000,
      division: 'Dhaka Division',
    ),
    City(
      name: 'Gazipur',
      latitude: 23.9999,
      longitude: 90.4203,
      division: 'Dhaka Division',
    ),
    City(
      name: 'Bogura',
      latitude: 24.8510,
      longitude: 89.3711,
      division: 'Rajshahi Division',
    ),
    City(
      name: 'Jashore',
      latitude: 23.1664,
      longitude: 89.2081,
      division: 'Khulna Division',
    ),
    City(
      name: 'Dinajpur',
      latitude: 25.6279,
      longitude: 88.6332,
      division: 'Rangpur Division',
    ),
    City(
      name: 'Sreemangal',
      latitude: 24.3065,
      longitude: 91.7296,
      division: 'Sylhet Division',
    ),
    City(
      name: 'Kuakata',
      latitude: 21.8175,
      longitude: 90.1200,
      division: 'Barishal Division',
    ),
    City(
      name: 'Bandarban',
      latitude: 22.1953,
      longitude: 92.2184,
      division: 'Chattogram Division',
    ),
  ];

  /// Case-insensitive filter over the built-in list.
  static List<City> filter(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where(
          (city) =>
              city.name.toLowerCase().contains(q) ||
              (city.division?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }
}
