# Abhawa BD 🌤️ — Flutter Weather App for Bangladesh

A beautiful, modern weather app for Bangladesh built with **Flutter** and the
free **[Open-Meteo API](https://open-meteo.com)** — **no API key needed**.

Check live conditions in Dhaka, Chattogram, Khulna, Rajshahi, Sylhet,
Barishal, Rangpur, Mymensingh, Cox's Bazar, Cumilla and more, with hourly and
7-day forecasts, air quality, favourite cities and a sky gradient that changes
with the weather and time of day.

## Screenshots

<!-- Add screenshots here, e.g. docs/screenshots/home.png -->

| Home | City search | 7-day forecast | Settings |
|------|-------------|----------------|----------|
| _coming soon_ | _coming soon_ | _coming soon_ | _coming soon_ |

## Features

- **18 built-in Bangladeshi cities** covering all 8 divisions, with quick-pick
  chips on the home screen
- **City search** — instant filtering of the built-in list plus live
  Open-Meteo geocoding results (Bangladeshi places first)
- **Current conditions** — temperature, feels-like, humidity, wind
  speed/direction/gusts, pressure, precipitation, UV index, and air quality
  (US AQI + PM2.5)
- **Next 24 hours** — horizontally scrolling forecast with temperature bars
  and rain probability
- **7-day forecast** — temperature range bars, plus per-day detail:
  sunrise/sunset, max UV, rain chance, max wind and practical advice
- **Dynamic gradient UI** — hero card colours change by condition
  (clear/rain/thunderstorm/fog…) and day/night, Material 3 design
- **Favourite cities** with one-tap access
- **°C / °F toggle** and **light / dark / system theme**
- **Pull-to-refresh**, animated city switching, loading/error/empty states
- **Offline demo fallback** — if live data can't be loaded, clearly-labelled
  demo data keeps the UI usable (can be turned off in Settings)

## Tech stack

| Area | Choice |
|------|--------|
| Framework | Flutter (Dart) |
| Design | Material 3, light + dark themes |
| State management | `provider` |
| Networking | `http` |
| Date formatting | `intl` |
| Weather data | Open-Meteo forecast API |
| Air quality | Open-Meteo air-quality API |
| City search | Open-Meteo geocoding API |

No API key, account or `.env` file is required — Open-Meteo is free for
non-commercial use.

## Folder structure

```
lib/
├── main.dart                  # App entry point + providers
├── app.dart                   # MaterialApp + bottom-navigation shell
├── theme/
│   ├── app_theme.dart         # Material 3 light/dark themes
│   └── weather_gradients.dart # Condition/time sky gradients
├── models/
│   ├── city.dart              # City model (+ geocoding JSON)
│   └── weather_report.dart    # Current/hourly/daily/AQI models + parsing
├── services/
│   ├── weather_api_service.dart # Open-Meteo API client
│   └── demo_weather_data.dart   # Offline demo fallback data
├── providers/
│   ├── weather_provider.dart  # Selected city, report, favourites, state
│   └── settings_provider.dart # Unit, theme, demo fallback preferences
├── screens/
│   ├── home_screen.dart
│   ├── city_search_screen.dart
│   ├── daily_forecast_screen.dart
│   ├── favourites_screen.dart
│   ├── settings_screen.dart
│   └── about_screen.dart
├── widgets/
│   ├── current_weather_card.dart
│   ├── hourly_forecast_strip.dart
│   ├── daily_forecast_list.dart
│   ├── detail_grid.dart
│   ├── city_tile.dart
│   └── state_views.dart       # Loading / error / empty states
└── utils/
    ├── bd_cities.dart         # Built-in Bangladeshi cities
    ├── weather_codes.dart     # WMO weather-code mapping + advice
    └── formatters.dart        # Units, dates, compass, UV/AQI labels
test/
├── weather_codes_test.dart
├── weather_report_test.dart   # Open-Meteo JSON parsing tests
└── formatters_test.dart
```

## How to run

```bash
git clone https://github.com/rayhanappdev/flutter-weather-bd.git
cd flutter-weather-bd
flutter pub get
flutter run
```

Run the tests and static analysis:

```bash
flutter analyze
flutter test
```

## Notes & roadmap

- Favourites and settings are kept **in memory** for the session. Persisting
  them across restarts (e.g. with `shared_preferences`) is on the roadmap.
- Planned: Bengali (বাংলা) localisation, severe-weather alerts, home-screen
  widget, and location-based "current city" detection.

## Author

**Md Rabbi Rayhan**

## License

[MIT](LICENSE)
