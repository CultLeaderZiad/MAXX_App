# MAXX

Men's self-improvement app. Flutter client for training, focus, supplements, and the brotherhood feed.

Developed by Ziad Sabry.

This branch (`flutter-rebuild`) is the Dart app. The Expo client and the FastAPI service remain on `main`.

## Requirements

- Flutter 3.50 or newer (stable)
- Dart 3.14
- Android SDK for an APK, Xcode for an iOS build

## Run

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL= \
  --dart-define=SUPABASE_ANON_KEY= \
  --dart-define=BACKEND_URL=
```

| Define | What it is |
| --- | --- |
| `SUPABASE_URL` | Supabase project URL |
| `SUPABASE_ANON_KEY` | Supabase publishable (anon) key |
| `BACKEND_URL` | FastAPI base URL. Defaults to `https://maxx-app.onrender.com` |

Do not commit those values. Without them the UI still opens and auth actions explain that Supabase is not configured.

## Checks

```bash
flutter analyze
flutter test
```

## Architecture

Feature-first, with `data`, `domain`, and `presentation` under `lib/features/`.

- State: Riverpod (`flutter_riverpod` + `riverpod_annotation`)
- Routing: `go_router`
- Theme: Material 3 ember-on-ink palette in `lib/core/theme/maxx_colors.dart`
- App id: `com.ziad.maxxapp` (same id as the Expo app; release signing is not configured)
- Display name: MAXX

```text
lib/
  main.dart
  app.dart
  core/          theme, router, network, widgets
  features/      auth, onboarding, home, train, focus, social, ...
```

The screen map and the add/remove proposals are in `docs/MIGRATION_PLAN.md`.

## Screenshots

`flutter test` writes one golden per route under `test/goldens/` (390×844). The previous gold-on-black frames are in `docs/theme/before/`. The ember-on-ink frames are in `docs/theme/after/`.

![Welcome before](docs/theme/before/welcome.png)
![Welcome after](docs/theme/after/welcome.png)
![Home after](docs/theme/after/home.png)
![Plans after](docs/theme/after/plans.png)

## Icons and splash

Launcher icons and the native splash are generated from `assets/images/icon.png`:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```
