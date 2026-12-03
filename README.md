# MAXX

Men's self-improvement. Train, focus, eat, and keep a brotherhood — without the noise.

Developed by Ziad Sabry.

[![Flutter CI](https://github.com/CultLeaderZiad/MAXX_App/actions/workflows/flutter.yml/badge.svg?branch=flutter-rebuild)](https://github.com/CultLeaderZiad/MAXX_App/actions/workflows/flutter.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-3.5-6C4DFF)
![go_router](https://img.shields.io/badge/go__router-18-8E24AA)
![Material 3](https://img.shields.io/badge/Material-3-6750A4)

`flutter-rebuild` is the Flutter app. `flutter run` with no keys opens a demo profile and demo content. Pass Supabase defines when you want a real account.

## Screens

| Welcome | Home | Train |
| --- | --- | --- |
| ![Welcome](test/review_shots/02_welcome_light.png) | ![Home](test/review_shots/14_home_light.png) | ![Train](test/review_shots/15_train_light.png) |

| Focus | Social | Plans |
| --- | --- | --- |
| ![Focus](test/review_shots/16_focus_light.png) | ![Social](test/review_shots/17_social_light.png) | ![Plans](test/review_shots/11_plans_light.png) |

Dark frames for the same main screens are `35_welcome_dark.png` through `42_settings_dark.png` in `test/review_shots/`.

## Features

- Welcome, five-step register, login, OTP, and password reset
- Onboarding: goals, weak spots, body stats
- Plans and a 7-day trial start (no card is charged)
- Home mission control, rank, and trial clock
- Train: jaw, body, posture, nutrition, guides, and six calculators
- Focus: daily wisdom, confidence modules, and conversation practice
- Brotherhood feed, profile audit, and dating lessons
- Supplements, stack builder, library, favorites, and emergency protocol
- Settings, theme toggle, and an admin console
- Local demo data by default, with a remote repository behind `USE_REMOTE`

## Run

```bash
flutter pub get
flutter run
```

That is local mode. `USE_REMOTE` defaults to false, so nothing calls a server. Sign in with `demo@maxx.app` / `demo`, or tap Explore Demo. Posts, favorites, missions, and profile edits stay on the device. Seeded rows live in `lib/features/content/data/demo_catalog.dart`.

```bash
flutter run \
  --dart-define=USE_REMOTE=true \
  --dart-define=SUPABASE_URL= \
  --dart-define=SUPABASE_ANON_KEY= \
  --dart-define=BACKEND_URL=
```

| Define | What it is |
| --- | --- |
| `USE_REMOTE` | `false` by default. `true` selects the Supabase and HTTP implementations. |
| `SUPABASE_URL` | Supabase project URL. Used only when `USE_REMOTE` is true. |
| `SUPABASE_ANON_KEY` | Supabase publishable key. Used only when `USE_REMOTE` is true. |
| `BACKEND_URL` | FastAPI base URL. Empty by default. There is no built-in host. |

Do not commit those values.

```bash
flutter analyze
flutter test
```

## Run in VS Code

Open the repository root, the folder that contains `pubspec.yaml`. No API key or environment variable is required. Debug and Profile already pass `--dart-define=USE_REMOTE=false`.

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) and run `flutter doctor`. An Android emulator or iOS simulator must be listed.
2. Install the Dart and Flutter extensions when VS Code offers them (`.vscode/extensions.json`).
3. From this folder, run `flutter pub get`.
4. Choose the emulator or simulator in the device picker on the status bar.
5. Press F5. Use **MAXX (debug)** for a normal session or **MAXX (profile)** for a profile build.

Android is Gradle 9.5.0, Android Gradle Plugin 9.3.1, Kotlin 2.4.20, and minSdk 24. iOS deployment target is 15.0. `ios/Podfile` is in the repo, and `flutter run` installs pods on a Mac. This Linux checkout cannot compile the iOS app.

## Architecture

```mermaid
flowchart LR
  subgraph presentation
    Screens
    Router[go_router]
  end
  subgraph state
    Riverpod
  end
  subgraph data
    AuthRepo[Auth repository]
    ContentRepo[Content repository]
    Local[Local store]
    Remote[Supabase and API]
  end
  Screens --> Router
  Screens --> Riverpod
  Riverpod --> AuthRepo
  Riverpod --> ContentRepo
  AuthRepo --> Local
  ContentRepo --> Local
  AuthRepo --> Remote
  ContentRepo --> Remote
```

Feature-first. Each feature has `data`, `domain`, and `presentation` where it needs them.

```text
lib/
  main.dart
  app.dart
  core/       theme, router, network, widgets
  features/   auth, onboarding, home, train, focus, social, ...
```

- State: Riverpod
- Routing: go_router, with a short fade and slide between pages
- Theme: Material 3 ember on ink, light and dark, in `lib/core/theme/maxx_colors.dart`
- App id: `com.ziad.maxxapp`. Release signing is not configured
- Display name: MAXX

The screen map, parity checklist, and the add / replace / removed notes are in `docs/MIGRATION_PLAN.md`.

## Icons and splash

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Both read `assets/images/icon.png`.
