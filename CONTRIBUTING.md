# Contributing to Abhawa BD

Thanks for your interest! Contributions are welcome.

## Getting started

1. Fork the repository and clone your fork.
2. Run `flutter pub get` to install dependencies.
3. Run the app with `flutter run` (no API key needed — data comes from the
   free [Open-Meteo](https://open-meteo.com) APIs).

## Before opening a pull request

- Run `flutter analyze` and fix every issue.
- Run `flutter test` and make sure all tests pass.
- Add or update tests for any behaviour you change.
- Keep the project structure: models in `lib/models/`, API code in
  `lib/services/`, state in `lib/providers/`, UI in `lib/screens/` and
  `lib/widgets/`, helpers in `lib/utils/`.
- Use conventional commit messages (`feat:`, `fix:`, `docs:`, `test:`,
  `chore:`).

## Ideas

- Persist favourites/settings across restarts.
- Bengali (বাংলা) localisation.
- Severe-weather alerts and home-screen widgets.
