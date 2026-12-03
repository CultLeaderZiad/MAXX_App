# Engineering standards

Owner: Ziad Sabry. This is the bar for the Flutter app on `flutter-rebuild`. The table at the bottom says what is in the tree and what is still open.

## Architecture

Feature-first. A feature may have `domain`, `data`, and `presentation`.

- `presentation` draws widgets and reads Riverpod providers. It does not construct Supabase clients.
- `data` talks to a local store by default. Supabase and the FastAPI client are the remote implementations, selected with `USE_REMOTE`.
- `domain` holds pure rules: plan gates, body math, onboarding validation, conversation fallbacks.
- `core` holds theme, routing, `Result`, logging, and storage ports.

Riverpod is the dependency injection. `main` overrides `keyValueStoreProvider` and `secretStoreProvider`. Tests override auth with `overrideWithValue`.

## Analysis

`analysis_options.yaml` includes `very_good_analysis`. `flutter analyze` must report no issues. Generated Riverpod files and generated l10n are excluded. Four style rules are turned off because they fight the UI: `public_member_api_docs`, `lines_longer_than_80_chars`, `discarded_futures`, and `use_setters_to_change_properties`.

## Errors

`lib/core/result/result.dart` is `Ok` or `Err<Failure>`. `BackendApi.post` returns `Result`. It does not throw for an HTTP failure. Callers branch on the result.

Caught database and player errors are written with `MaxxLog` and then turned into an empty list, a fallback profile, or a null player. They are not empty `catch` blocks. `MaxxLog` uses `debugPrint`. Do not pass tokens, keys, or passwords to it.

## Configuration and secrets

`USE_REMOTE` defaults to false. `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `BACKEND_URL` come from `--dart-define` and are read only when `USE_REMOTE` is true. `BACKEND_URL` has no default host. They are not committed. Local accounts and content edits use `shared_preferences` (`KeyValueStore`). The demo password is the word `demo` and is not a production secret. `secretStoreProvider` is `FlutterSecureSecretStore` in `main` and `MemorySecretStore` in tests. App-owned secrets go through `SecretStore`. The Supabase session string is still stored by `supabase_flutter` when remote mode is on, not by `SecretStore`.

## Validation

`OnboardingRules` checks name, email, password, age 18+, and body ranges. Login, OTP, and password screens reject empty fields before a network call. Social posts reject a short banned-word list before moderation.

## Locale

`lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`. Welcome, home, and settings read `lookupAppLocalizations`. Settings toggles English and Arabic. Arabic sets `TextDirection.rtl`. Material's own strings stay English because the Material localizations delegate in this SDK only advertises `en`.

## Accessibility and layout

`MaxxButton` and the back button expose a semantics button label. Text scaling is not clamped. `MaxxFrame` caps page width at 840 on `MaxxPage`, so a tablet centers the page and a phone is unchanged. Brand text colors were chosen to read on the ink and paper surfaces. A contrast audit of every screen is still open.

## Performance

Train, home, social, and library use scrollable lists. Network images set an error widget. `const` is used on static subtrees. Disk image caching and a full `const` pass are still open.

## Tests and CI

`flutter test --coverage` on this machine covered **2378 / 4333 lines (54.9%)**. That includes unit tests (math, plan rules, conversation script, `Result`, secret store, local auth and content), widget tests for every route, a demo sign-in, and an Arabic direction test. There is no device integration test. `integration_test` is not in CI because this environment has no emulator.

GitHub Actions (`.github/workflows/flutter.yml`):

- `dart format --output=none --set-exit-if-changed .`
- `flutter analyze`
- `flutter test --coverage`
- `flutter build apk --debug` in a second job

## Release files

`pubspec.yaml` `version` is semantic (`1.0.0+1`). `CHANGELOG.md`, `LICENSE` (MIT), `CONTRIBUTING.md`, `.github/PULL_REQUEST_TEMPLATE.md`, and `.github/ISSUE_TEMPLATE/` are in the repo.

## Done and remaining

| Standard | State |
| --- | --- |
| Feature folders, Riverpod injection | Done. A few presentation files still import `supabase_flutter` types for realtime payloads. |
| `very_good_analysis`, zero issues | Done, with the four rules above disabled. |
| `Result` / `Failure` on the API client | Done for `BackendApi.post`. Repositories still return nullable or empty collections after a logged database error. |
| `--dart-define`, no secrets in git | Done. |
| Secure storage port | Done for app-owned secrets. Supabase still stores the session itself. |
| Input validation | Done on auth and onboarding. Not every text field has a shared validator. |
| English + Arabic, RTL | Done for welcome, home, and settings. Other screens are still English literals. Material system widgets stay LTR. |
| Semantics, text scaling | Done on primary buttons and back. Not a full screen-reader pass. |
| Phone / tablet width | Done via `MaxxFrame` on `MaxxPage`. Tab screens (home, train, focus, social, profile) are still full-bleed. |
| Lists, const, image cache | Lists and const are in use. Disk image cache is not. |
| Logging | Done. `MaxxLog` only. |
| Coverage | 54.9% line coverage from `flutter test --coverage` (2378 / 4333). No coverage gate. No device integration test. |
| CI format, analyze, test, debug APK | Done in `.github/workflows/flutter.yml`. The APK job has not been observed green on GitHub yet. |
| Changelog, semver, license, contributing, templates | Done. |
