# MAXX

[![Flutter CI](https://github.com/CultLeaderZiad/MAXX_App/actions/workflows/flutter.yml/badge.svg?branch=main)](https://github.com/CultLeaderZiad/MAXX_App/actions/workflows/flutter.yml)

A men's self-improvement app built with Flutter for building your body and mind from home: home workouts with no-gym substitutes, body calculators, streak and NoFap tracking, a mind library, and a supplement guide.

It runs fully offline out of the box on a seeded demo database, so anyone can clone it, press F5 and use every screen without keys or a server.

<table>
  <tr><td align="center"><img src="docs/screenshots/01_splash.png" width="180" alt="Splash"><br><sub>Splash</sub></td><td align="center"><img src="docs/screenshots/02_welcome.png" width="180" alt="Welcome"><br><sub>Welcome</sub></td><td align="center"><img src="docs/screenshots/03_login.png" width="180" alt="Sign in + Google (demo)"><br><sub>Sign in + Google (demo)</sub></td><td align="center"><img src="docs/screenshots/04_register.png" width="180" alt="Sign up + Google (demo)"><br><sub>Sign up + Google (demo)</sub></td></tr>
  <tr><td align="center"><img src="docs/screenshots/11_plans.png" width="180" alt="Plans"><br><sub>Plans</sub></td><td align="center"><img src="docs/screenshots/35_trial_home.png" width="180" alt="Trial countdown"><br><sub>Trial countdown</sub></td><td align="center"><img src="docs/screenshots/36_locked.png" width="180" alt="Locked feature"><br><sub>Locked feature</sub></td><td align="center"><img src="docs/screenshots/38_trial_ended.png" width="180" alt="Trial ended → checkout"><br><sub>Trial ended → checkout</sub></td></tr>
  <tr><td align="center"><img src="docs/screenshots/13_home.png" width="180" alt="Mission control"><br><sub>Mission control</sub></td><td align="center"><img src="docs/screenshots/14_train.png" width="180" alt="Train"><br><sub>Train</sub></td><td align="center"><img src="docs/screenshots/17_focus.png" width="180" alt="Mind"><br><sub>Mind</sub></td><td align="center"><img src="docs/screenshots/21_track.png" width="180" alt="Track"><br><sub>Track</sub></td></tr>
  <tr><td align="center"><img src="docs/screenshots/15_exercise.png" width="180" alt="Exercise + home swap"><br><sub>Exercise + home swap</sub></td><td align="center"><img src="docs/screenshots/24_supplements.png" width="180" alt="Supplements"><br><sub>Supplements</sub></td><td align="center"><img src="docs/screenshots/25_supplement_detail.png" width="180" alt="Supplement"><br><sub>Supplement</sub></td><td align="center"><img src="docs/screenshots/34_podcast.png" width="180" alt="Podcast"><br><sub>Podcast</sub></td></tr>
  <tr><td align="center"><img src="docs/screenshots/16_calculator.png" width="180" alt="Calculators"><br><sub>Calculators</sub></td><td align="center"><img src="docs/screenshots/18_library.png" width="180" alt="Library"><br><sub>Library</sub></td><td align="center"><img src="docs/screenshots/22_profile.png" width="180" alt="Profile"><br><sub>Profile</sub></td><td align="center"><img src="docs/screenshots/48_payment_sigma.png" width="180" alt="Checkout: SIGMA $35"><br><sub>Checkout: SIGMA $35</sub></td></tr>
  <tr><td align="center"><img src="docs/screenshots/40_home_dark.png" width="180" alt="Home · dark"><br><sub>Home · dark</sub></td><td align="center"><img src="docs/screenshots/43_track_dark.png" width="180" alt="Track · dark"><br><sub>Track · dark</sub></td><td align="center"><img src="docs/screenshots/45_supplements_dark.png" width="180" alt="Supplements · dark"><br><sub>Supplements · dark</sub></td><td align="center"><img src="docs/screenshots/46_exercise_dark.png" width="180" alt="Exercise · dark"><br><sub>Exercise · dark</sub></td></tr>
</table>

All 48 screenshots, in light and dark, are in [`docs/screenshots/`](docs/screenshots/). They are rendered from the real app with its bundled Cinzel and Inter fonts (`tool/screenshots/capture.sh`).

## Features

- **Accounts**: sign up with a 6-digit email code, sign in, **Continue with Google** (a labelled demo account offline), forgot and reset password, change password, and a session that survives restarts. Inputs are validated and errors are typed. See [`docs/AUTH.md`](docs/AUTH.md).
- **Onboarding**: 5-step sign-up with validation, email code, goals, weak spots and body stats.
- **Mission control**: daily missions with XP, streaks, a rank ladder and a trial countdown.
- **Train**: jaw, body and posture programs with set and rest timers, form videos, and six body calculators (calories, hydration, sleep, FFMI, BMI and body fat, macros).
- **Mind**: daily wisdom, confidence modules, and a library of books, videos and podcasts. Every link was checked before it went in (`tool/verify_links.sh`).
- **Track**: NoFap streak with milestones and an SOS screen for urges, training streak, rank and badges.
- **Supplements**: clean cards with a visual, a one-line explanation and a **View product** link (no prices, since they change), plus a stack builder.
- **Home training**: every exercise has a form video that loads only when tapped, and gym lifts show a no-equipment swap (backpack squat, pike push-up, table row, single-leg RDL) with its own video.
- **7-day free trial and plans**: the trial starts when you pick a plan, with a live countdown. When it ends you land on checkout. GRIND ($9.99), ALPHA ($19.99) and SIGMA ($35, the top plan that unlocks everything) unlock different features; prices live in `PlanConfig` and features in `entitlements.dart`, and locked features show a clean upgrade card. Access is server-granted in production; the demo activates plans on the device only. See [`docs/PAYMENTS.md`](docs/PAYMENTS.md).
- **Plans and checkout**: one payment-provider interface with Whop and PayPal hosted-checkout slots ("Not connected" until links are configured) and a clearly labelled demo checkout. See [`docs/PAYMENTS.md`](docs/PAYMENTS.md).
- **Favorites**: save books, videos and exercises to a wishlist.
- **Account**: profile with avatar, edit profile, change password, light and dark theme, support form, and an admin console for users, content and logs.
- **Offline demo mode** (default): every feature works on a local database stored on the device. **Remote mode** switches the same screens to Supabase and the MAXX API.

## Architecture

```mermaid
flowchart TD
  UI["Screens and widgets<br/>lib/features/*/presentation"] --> State["Riverpod controllers and providers"]
  Router["go_router<br/>auth and onboarding redirects"] --> UI
  State --> Repos{"Repository interfaces<br/>auth · content"}
  Repos -->|default| Demo["Demo repositories"]
  Repos -->|BACKEND=supabase| Remote["Supabase repositories"]
  Repos -->|BACKEND=firebase| Firebase["Firebase skeleton<br/>(planned backend)"]
  Demo --> DB["LocalDatabase<br/>seeded JSON tables"]
  DB --> KV["shared_preferences"]
  Remote --> Supabase["Supabase<br/>auth + Postgres"]
  Supabase --> Secure["Session in flutter_secure_storage"]
```

Screens never call a backend directly. They read controllers, and controllers talk to a repository interface. `backendKindProvider` picks the demo, Supabase or Firebase implementation once at start-up, so every backend runs the same UI code. How to finish the Firebase adapter is in [`docs/BACKEND_ADAPTERS.md`](docs/BACKEND_ADAPTERS.md). Errors are typed (`AuthFailure`) and shown to the user; nothing is swallowed silently.

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter 3.50 (stable), Dart 3.14, Material 3 |
| State | Riverpod 3 with code generation |
| Navigation | go_router 18 |
| Backend (optional) | Supabase adapter today; Firebase adapter skeleton (planned production backend) |
| Storage | `shared_preferences` (demo data), `flutter_secure_storage` (session) |
| Media | `webview_flutter` (form videos), `image_picker`, `url_launcher`, `share_plus` |
| Quality | `very_good_analysis` (strict), unit, widget and integration tests, GitHub Actions |
| Platforms | Android (`com.ziad.maxxapp`, min SDK 24). iOS project included (deployment target 15.0), not yet built on a Mac |

## Install on your phone (Android, offline demo)

The demo build runs entirely on the phone: seeded data, local accounts, no server and no keys. It is a design/demo build, not a store release.

1. Get the APK: build it (`flutter build apk --release`, output `build/app/outputs/flutter-apk/app-release.apk`) or download the `app-debug` artifact from the latest green run in the repo's Actions tab. Copy it to the phone (USB, Drive, AirDrop-style share).
2. On the phone, allow installs from unknown sources for the app you open the file with (Settings → Apps → Special access → Install unknown apps, or accept the prompt).
3. Open the APK and install. The app id is `com.ziad.maxxapp`.
4. Turn on airplane mode if you like: it keeps working. Only YouTube thumbnails and external links need a connection.

Sign in as an admin with every screen unlocked (demo only):

- **Create your own:** Sign up with any email (for example `ziad@gmail.com`), password `123456`, verification code `123456`. In demo mode the new account is an admin, all plans are unlocked, the admin console is visible and there is no trial gating.
- **Or use the seeded account:** `demo@maxx.app` / `MaxxDemo1!`.

These relaxed rules come from one flag, `DemoPolicy` (`lib/core/config/demo_policy.dart`), and apply to the demo backend only. A remote (Supabase) build keeps strict password rules and never auto-grants admin. The release APK is signed with the debug key, so it is for sideloading only and cannot be uploaded to Play as is. Data lives on the phone; uninstalling the app erases it.

## Run in VS Code

Zero setup: no keys, no Firebase files, no code generation. The app runs offline on demo data.

1. Install [Flutter](https://docs.flutter.dev/get-started/install) **3.50 or newer** (stable, Dart 3.14), [Android Studio](https://developer.android.com/studio) (for the Android SDK and an emulator) and VS Code. Run `flutter doctor` until Android shows a green tick.
2. Clone and open the folder in VS Code: `git clone https://github.com/CultLeaderZiad/MAXX_App && code MAXX_App`. Accept the recommended extensions (Dart, Flutter).
3. In the VS Code terminal: `flutter pub get`.
4. Start a device: an Android emulator (Command Palette → **Flutter: Launch Emulator**) or an Android phone with USB debugging. iOS needs a Mac. The app targets Android and iOS only, so Chrome/Windows are not options.
5. Press **F5**. The default launch config is **MAXX (demo, debug)**.

### What to try

| Flow | How |
| --- | --- |
| Demo account | Sign in with `demo@maxx.app` / `MaxxDemo1!` (scroll down on the sign-in screen and tap **USE DEMO ACCOUNT**). It is an admin on the ALPHA plan, so everything is open. |
| New account (admin) | **START YOUR FREE 7 DAYS** → name `Ziad`, email `ziad@gmail.com`, password `123456` → finish the steps → code `123456`. **In demo mode every new account is an admin with everything unlocked** (all screens, admin console, no trial gate), and passwords of 6+ characters are accepted. Remote builds keep strict rules and never grant admin. See `lib/core/config/demo_policy.dart`. |
| Google | **Continue with Google (demo)** on the sign-in screen or step 1 of sign-up. It creates or reuses the local account `demo.google@gmail.com`; no real Google account is used. |
| Forgot password | Sign-in → **Forgot Password?** → code `123456` → new password (demo: 6+ characters; remote builds: 8+ with a letter and a number). |
| Session restore | Sign in, stop the app, press F5 again: you are still signed in. **Settings → SIGN OUT** clears it. |
| Free trial | New accounts are admins in the demo, so first switch it off: **Settings → Developer tools → Admin access off** (debug builds), or run with `--dart-define=DEMO_ADMIN_SIGNUP=false` so new sign-ups are normal users. Then pick a plan: Home shows `GRIND · FREE TRIAL` and the days/hours left. |
| Locked features | On GRIND, open **Settings → Supplements** (ALPHA) or the confidence modules in Mind (ALPHA): you get the locked card with **UPGRADE**. |
| Trial end and checkout | Use the dev menu (below) → **End trial now**: the app moves to checkout. Pick **SIGMA** → **ACTIVATE DEMO PLAN**: everything unlocks. No payment is taken in demo mode. |

### Dev menu (debug builds only)

**Settings → Developer tools (debug only)** opens `/dev`. It only exists in debug builds of the offline demo; release builds and remote backends do not have the route, and the clock offset is ignored there.

- **+1 hour / +1 day / +3 days**: move the app clock forward; the countdown updates right away.
- **1 minute before trial ends** and **End trial now**: jump to the edge of the trial.
- **Reset clock to real time**.
- **Restart trial (clear plan)**: back to "pick a plan", with a fresh trial.
- **Admin access** switch: turn it off to test plan gating with the demo account.

The clock offset is saved, so it survives a hot restart. Reset it before judging real countdowns.

**Other launch configs**: **MAXX (demo, profile)** is for performance checks. **MAXX (supabase, debug)** reads `config/remote.json` (copy `config/remote.example.json`; the real file is git-ignored). **MAXX (firebase skeleton, debug)** shows the Firebase seam; see [`docs/BACKEND_ADAPTERS.md`](docs/BACKEND_ADAPTERS.md). Demo progress is saved on the device; uninstall the app to start from the seed again.

### From the command line

```bash
flutter pub get
flutter run                     # offline demo

flutter run --dart-define=BACKEND=supabase \
  --dart-define-from-file=config/remote.json  # live Supabase backend
```

## Quality checks

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test -d flutter-tester integration_test
```

CI runs all four on every pull request and also builds a debug APK, uploaded as a build artifact.

Integration tests drive the real app through demo sign-in, sign-up and onboarding, training, the mind library, the NoFap tracker, and profile and settings.

## Project layout

```
lib/
  app.dart, main.dart      app shell and start-up
  core/                    config, router, theme, data (local DB + demo seed), storage, network, widgets
  features/<feature>/      data (repositories), domain (models, rules), presentation (screens)
integration_test/          end-to-end flows on the demo database
test/                      unit and widget tests
tool/screenshots/          screenshot capture with real fonts
docs/                      migration plan, analysis, screenshots
```

## Docs

- [`docs/CODE_WALKTHROUGH.md`](docs/CODE_WALKTHROUGH.md): a file-by-file tour (app start, routing, Riverpod, data layer and demo mode, one screen end to end, tests and CI).
- [`docs/AUTH.md`](docs/AUTH.md): every auth flow, validation and typed errors, the Google sign-in seam and how to connect real Google sign-in.
- [`docs/CONFIG_AND_SECURITY.md`](docs/CONFIG_AND_SECURITY.md): where every config value lives, the hard-coded-value audit, and what the client can and cannot be trusted with.
- [`docs/BACKEND_ADAPTERS.md`](docs/BACKEND_ADAPTERS.md): demo, Supabase and Firebase adapters, and how to finish Firebase.
- [`docs/PAYMENTS.md`](docs/PAYMENTS.md): payment providers, connecting Whop and PayPal, webhooks, store rules.

[`docs/MIGRATION_PLAN.md`](docs/MIGRATION_PLAN.md) covers the move from the old Expo / React Native client: the screen-by-screen parity checklist, what exists and its status, features to add ranked by value and effort, what to replace, and what was removed and why.

The old Expo client and Python API are in git history at `21acb88d75bf3836dd0e6c44b38a98f39cfcc84f`.

Never commit keys: `config/remote.json` and `.env` files are git-ignored.

Developed by Ziad Sabry.
