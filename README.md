# Chance of Bananas

Discover the weather in your city and plan your day correctly — a Flutter
weather app in Metro (Windows Phone) style, matching the Nanatech
website redesign: flat Live Tiles, pivot navigation, big light type,
pickable accent color (banana yellow default, cobalt in the picker),
dark or light background.

## Screens

| Screen | What it does |
| --- | --- |
| **Splash** | Flat Metro background, "chance of bananas" wordmark, accent spinner while the first weather loads |
| **Onboarding** | Big light "weather" headline, tagline, square accent arrow tile (first launch only) |
| **Home** | Small-caps app title, big light "weather" header, square search field, city Live Tiles (GPS city in your accent color, saved cities in flat weather colors) — tap a tile to open it, long-press to remove it, pull down to refresh |
| **City detail** | Metro pivot — **now** (huge light temperature, feels-like, UV / wind / humidity stat tiles, hourly tile strip, alerts) / **hourly** (full hour list) / **10-day** (Premium) — swipe sideways between cities |
| **Settings** | Appearance: accent color picker + dark/light background toggle; Premium state; weather personality (Premium) |
| **Error** | Friendly "opps!" screen with square accent retry button when nothing can load |

## How it works

- **Weather data: Open-Meteo** — free, no API key, no account:
  `api.open-meteo.com` (current + hourly + 7-day forecast, °F / mph).
- **City search: Open-Meteo geocoding** — free, no key.
- **GPS city name: BigDataCloud reverse geocode** — free, no key; falls back
  to "Current Location" if it can't resolve a name.
- **State:** `flutter_bloc` Cubit (like the original app's Bloc/cubit setup).
- **Saved cities** persist on the device (`shared_preferences`).
  First launch seeds Maui, San Diego, and Aswan (the cities from the design),
  plus your GPS city on top when location is available.

## Metro redesign status (Dec 16, 2026)

- [x] Metro theme core (`lib/theme/metro_theme.dart`): accent picker
  (banana default, cobalt + 6 more), dark/light background, flat
  square-corner ThemeData, pivot header widget. Choices persist on
  device (`metro_accent`, `metro_dark_background`).
- [x] All screens restyled: splash, onboarding, home Live Tiles,
  city detail pivot (now / hourly / 10-day), settings appearance
  section, paywall, radar chrome, error screens.
- [x] `flutter analyze` clean; tests pass (79 before + 6 Metro theme
  tests). Preview renders in `metro-screenshots/`.
- [ ] Antonio reviews on a real phone (install via CI build) and
  approves before any GitHub push — redesign is local-only until then.
- [ ] After approval: push, CI APK, delete older APK artifacts so
  only the latest build is public.
- Note: no Classic/Metro theme toggle — Metro is the look; accent +
  background personalization replaces it (keeping both layouts would
  double every future UI change).

## Run it (WSL — same as the Nanatech app)

Run these in WSL where Flutter is already set up:

```bash
cd ~/weather-app            # or wherever you copied the project
flutter pub get
flutter analyze             # static checks
flutter test                # unit tests (weather codes + date formats)
flutter run                 # run on a connected phone / emulator
flutter build apk --debug   # debug APK
```

## First run

- The app asks for **location permission** the first time it opens, so it can
  show your city's weather. If you deny it, the app still works with the
  saved cities — tap the pin button on the home screen to retry location.
- Location services (GPS) need to be on for the GPS city to appear.

## Notes

- Release builds are signed with the **debug key** for now
  (`android/app/build.gradle.kts`). Before publishing to the Play Store,
  add a real keystore (`key.properties`) and point the release signing config
  at it — same setup as the Nanatech app.
- App icon is a sun + cloud drawn for this app (Android mipmaps + iOS
  AppIcon + launch image are included).
- `Color.withOpacity` is used in a few places; newer Flutter versions may
  flag it as deprecated in `flutter analyze` — it's a warning only, the app
  still builds fine.
