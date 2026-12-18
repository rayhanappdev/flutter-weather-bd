# Changelog

All notable changes to Abhawa BD are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] - 2026-12-18

### Added
- Live weather for 18 built-in Bangladeshi cities (all 8 divisions) plus
  free-text city search via the Open-Meteo geocoding API.
- Current conditions: temperature, feels-like, humidity, wind speed /
  direction / gusts, pressure, precipitation, UV index and air quality
  (US AQI, PM2.5).
- Next-24-hours forecast strip with temperature bars and rain probability.
- 7-day forecast with temperature range bars and per-day detail
  (sunrise, sunset, max UV, rain chance, max wind, advice).
- Condition- and time-aware gradient hero card with practical weather advice.
- Favourite cities, °C/°F toggle, light/dark/system theme.
- Pull-to-refresh, loading/error/empty states, and a clearly-labelled
  offline demo-data fallback when live data cannot be loaded.
- Settings and About screens.
- Unit tests for weather-code mapping, Open-Meteo JSON parsing,
  temperature conversion and formatters.
