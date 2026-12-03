# MAXX Flutter migration plan

Owner: Ziad Sabry. This document is the Phase 1 analysis of the Expo/TypeScript client and the FastAPI backend, plus the decisions for the Dart rebuild at the repository root. The TypeScript app and Python API have since been removed (see below).

## Where the Flutter app lives

The Flutter project is the **repository root** (`pubspec.yaml`, `lib/`, `android/`, `ios/`, `test/`). It was moved there from `flutter_app/` with `git mv`, so file history is preserved.

The legacy code was deleted from `main` and lives only in git history. Every `frontend/…`, `backend/…`, and `tests/…` path in this document refers to commit [`21acb88d75bf3836dd0e6c44b38a98f39cfcc84f`](https://github.com/CultLeaderZiad/MAXX_App/tree/21acb88d75bf3836dd0e6c44b38a98f39cfcc84f), the last commit that contains it. To read an old file: `git show 21acb88:frontend/app/login.tsx`.

Removed with it: the Expo app (`frontend/`), root `package.json` / `package-lock.json` / `tsconfig.json`, the FastAPI service (`backend/`) and its pytest suite (`tests/`), `dev_tst_server.py`, `scratch/`, `scratch.py`, `memory/`, `implementations/`, `test_reports/`, `design_guidelines.json`, a committed `.gitconfig` (another agent's git identity), and outdated status docs (`HANDOFF_STATUS.md`, `PROJECT_STATUS.md`, `DEEP_AUDIT.md`, `LATEST.md`, `LOL-Latest.md`, `GITHUB_ISSUE.md`, `BETA_TESTERS.md`).

- `android/` and `ios/` use application id / bundle id `com.ziad.maxxapp`, the same identity as the old Expo app. They do **not** copy EAS signing, provisioning profiles, or upload keystores. Debug builds use Flutter's debug keystore only. Release signing is not configured.
- iOS was not compiled here. This environment is Linux and has no Xcode.

## State management

**Riverpod** (`flutter_riverpod` 3.5.0 + `riverpod_annotation` 4.0.8 + `riverpod_generator` 4.0.10).

The Expo app does not use Bloc, Redux, or MobX. Session, profile, theme, and plan gating live in React context (`frontend/context/AuthContext.tsx`, `frontend/src/context/ThemeContext.tsx`, `frontend/context/PlanContext.tsx`, `frontend/hooks/usePlan.ts`) and every screen keeps the rest in local `useState`. Riverpod replaces those contexts with `AuthController`, `ThemeController`, and `PremiumPrompt`, and leaves screen-local state as `ConsumerStatefulWidget` state. Generated providers are committed (`*.g.dart`) so CI does not need `build_runner`.

`riverpod_lint` was not added. Current `riverpod_lint` releases do not solve against Riverpod 3.5 / `riverpod_annotation` 4.

## What the app is

MAXX is a men's self-improvement client: training (jaw, posture, body), nutrition and supplements, a wisdom/confidence/conversation focus area, a brotherhood feed, onboarding, a mock 7-day trial checkout, and an admin console. Accounts and rows live in Supabase. A FastAPI service on the side calls Gemini for profile audits, conversation practice, supplement stacks, and post moderation.

Tagline on the welcome screen: "Become the man you were built to be." Footer: "Developed by Ziad Sabry."

## Screens

| Route | Source | What it does |
| --- | --- | --- |
| `/` | `frontend/app/index.tsx` | Welcome. Gold wordmark, trial CTA, sign-in, theme toggle. Signed-in users are sent to onboarding or tabs. |
| `/register` | `frontend/app/register.tsx` | 5 steps: account, age 18+ and phone, body type, fitness goals + play type, photo + terms. `supabase.auth.signUp` with user metadata. Avatar is not uploaded. |
| `/login` | `frontend/app/login.tsx` | Email/password. The screen calls Supabase directly and skips the banned check in `AuthContext.signIn`. The Dart login goes through the repository, which does check `profiles.banned`. |
| `/otp` | `frontend/app/otp.tsx` | 6-digit code. `signup` tries OTP type signup then email. `recovery` uses type recovery. Resend uses `auth.resend` or `resetPasswordForEmail`. |
| `/forgot-password` | `frontend/app/forgot-password.tsx` | `resetPasswordForEmail`, then OTP in recovery mode. |
| `/reset-password` | `frontend/app/reset-password.tsx` | New password, min 8, then sign-out and login. |
| `/goals` | `frontend/app/goals.tsx` | One rank: Beginner, Intermediate, Pro, World Class. Writes `profiles.rank` and `profiles.goals` and AsyncStorage `onboarding_goals`. |
| `/weakspots` | `frontend/app/weakspots.tsx` | Multi-select weak spots. Writes `profiles.weak_spots` and AsyncStorage `onboarding_weak_spots`. |
| `/stats` | `frontend/app/stats.tsx` | Height, weight, sleep, activity. Sets `onboarding_completed`. See the unit-toggle bug below. |
| `/plans` | `frontend/app/plans.tsx` | Grind $9.99, Alpha $19.99, Sigma $34.99 in the Expo app. Flutter: Sigma is $35 (top tier); all prices live in `PlanConfig` (`lib/features/plans/domain/plan_config.dart`). Each says 7 days free. |
| `/payment` | `frontend/app/payment.tsx` | Mock checkout (Apple Pay / Stripe / PayPal UI only). Writes `plan`, `trial_start`. The Dart port also writes `trial_end` (+7 days) so the countdown the rest of the app reads is real. |
| `/(tabs)` home | `frontend/app/(tabs)/index.tsx` | Mission control: rank from XP, trial clock, onboarding checklist, four shortcuts, three missions, wisdom card. |
| `/(tabs)/train` | `frontend/app/(tabs)/train.tsx` | Jaw & Face, Body, Posture, Nutrition, Guides. Programs and exercises from Supabase. Body tab links six calculators. |
| `/(tabs)/focus` | `frontend/app/(tabs)/focus.tsx` | Wisdom, 10 confidence modules, 28 convo-lab scenarios, library slice. |
| `/(tabs)/social` | `frontend/app/(tabs)/social.tsx` | Profile audit, four dating lessons, brotherhood feed with respect. |
| `/(tabs)/profile` | `frontend/app/(tabs)/profile.tsx` | Avatar upload, streak/workouts/days/XP, a second rank scale, plan, badges, favorites. |
| `/exercise` | `frontend/app/exercise.tsx` | Form video, then set/rest timer, XP log, favorite. |
| `/emergency` | `frontend/app/emergency.tsx` | 30s SOS, then 4-4 breathing. Exit needs one physical task checked. |
| `/nofap` | `frontend/app/nofap.tsx` | Trial countdown and plan checklists. Not a relapse log, despite the route name. Dart route: `/retention`. |
| `/calculator` | `frontend/app/calculator.tsx` | Calorie, hydration, sleep, FFMI, BMI + Navy body fat, macros. +25 XP on save. |
| `/supplements` | `frontend/app/supplements.tsx` | Catalog, categories, link to stack builder and detail. |
| `/supplement-detail` | `frontend/app/supplement-detail.tsx` | Plan gate, dose, buy link. |
| `/stack-builder` | `frontend/app/stack-builder.tsx` | Goal tags filter on `supplement_catalog`, fake scan, save `supplement_stacks`. It does not call Gemini. |
| `/library`, `/library-book`, `/library-video` | matching files | Books and videos, favorites, YouTube links. |
| `/favorites` | `frontend/app/favorites.tsx` | Saved rows, delete. |
| `/support` | `frontend/app/support.tsx` | Founder links and a form. The Expo form only shows an alert. Dart also inserts `support_tickets` when Supabase is configured. |
| `/settings` | `frontend/app/settings/index.tsx` | Profile, password, theme, plan, sign-out. Delete account only signs out. Face ID is an alert. |
| `/settings/edit-profile` | `frontend/app/settings/edit-profile.tsx` | Name, username, bio. |
| `/settings/change-password` | `frontend/app/settings/change-password.tsx` | Collects the old password and does not check it. `updateUser` only. |
| `/admin` | `frontend/app/admin/index.tsx` | Admin-only. Users (ban, role, plan), content counts, subscription counts, logs. |

`frontend/app/+html.tsx` is the Expo web document shell. It has no Dart equivalent.

## User flows

1. Welcome → register → OTP (`signup`) → goals → weak spots → stats (`onboarding_completed`) → plans → mock payment → Train tab.
2. Welcome → login → tabs if onboarding is done, otherwise goals. A `profiles.banned` row is signed out.
3. Forgot password → OTP (`recovery`) → new password → login.
4. Home shortcuts: Train, Focus, Supplements, Library. Trial chip opens the retention screen.
5. Train → exercise session, or a calculator. Locked programs call the premium modal.
6. Focus convo lab and social dating lessons share scenario ids (`cold_approach`, `texting_game`, `first_date`, `number_close`, plus 24 more).
7. Social audit posts `{platform, bio}` to `/api/profile-audit`. Convo lab posts to `/api/conversation`.
8. Settings → edit profile, change password, plans, support, admin (role `admin` only), sign out.
9. Root redirect (`frontend/app/_layout.tsx`): no session leaves protected routes; incomplete onboarding is forced to `/goals`; a finished profile on a public or onboarding route is sent to the tabs.

## Current stack and versions

Taken from the manifest files, not from the older status write-ups (those disagree with the code).

| Piece | Version | Source |
| --- | --- | --- |
| Expo | `~54.0.34` | `frontend/package.json` |
| React | `19.1.0` | same |
| React Native | `0.81.5` | same |
| Expo Router | `~6.0.22` | same |
| TypeScript | `~5.9.3` | `frontend/package.json` devDependencies |
| `@supabase/supabase-js` | `^2.99.3` | `frontend/package.json` |
| FastAPI | `0.110.1` | `backend/requirements.txt` |
| Uvicorn | `0.29.0` | same |
| PyJWT | `2.8.0` | same (see the `jose` import bug) |
| Pydantic | `2.6.4` | same |
| supabase-py | `2.3.0` | same |
| google-generativeai | `0.5.4` | same |
| Python | `3.11.0` | `backend/runtime.txt` |

Flutter rebuild: Flutter **3.50.1**, Dart **3.14.0**, `very_good_analysis` 10.3.0. Package pins are in `pubspec.yaml`.

## Backend and data

`backend/server.py` is the API the client should call. `dev_tst_server.py` is a second, divergent copy and is not what the app should target.

Auth on protected routes: `Authorization: Bearer <supabase access token>`. The server decodes HS256 with `SUPABASE_JWT_SECRET`, `verify_aud` off, and uses `sub` as the user id.

| Method | Path | Auth | Notes |
| --- | --- | --- | --- |
| POST | `/api/user/onboarding` | yes | Height 100–250, weight 30–300, sleep 2–14. Writes `profiles`. |
| POST | `/api/recalculate-power` | yes | RPC `recalculate_power_level`. |
| POST | `/api/supplement-stack` | yes | Gemini, or a fixed creatine/zinc/magnesium fallback. |
| POST | `/api/profile-audit` | yes | Gemini JSON score card. |
| POST | `/api/conversation` | yes | Scenario reply. Accepts an optional client `api_key` and `image_base64`. |
| POST | `/api/moderate-post` | yes | Keyword list then Gemini yes/no. |
| POST | `/api/support` | **no** | Inserts `support_tickets`. |
| GET | `/`, `/status`, `/api/status` | no | Health. |

Supabase tables the client touches: `profiles`, `plan_features`, `streaks`, `daily_missions`, `wisdom_cards`, `wisdom_favorites`, `mentors`, `training_programs`, `exercises`, `workout_completions`, `xp_log`, `community_posts`, `post_respects`, `nutrition_guides`, `looksmaxx_guides`, `library_videos`, `library_books`, `library_creators`, `favorites`, `supplement_catalog`, `supplement_stacks`, `calculator_results`, `badges`, `support_tickets`, `admin_logs`, `notifications`, `email_logs`. Storage bucket: `avatars`.

`HANDOFF_STATUS.md` still describes MongoDB JWT auth. Current `backend/server.py` does not read `MONGO_URL` or `JWT_SECRET`.

## Environment variable names

No values belong in git. Flutter reads `--dart-define` (names only). With no defines at all the app runs the **offline demo** (see "Data modes" below).

| Flutter define | Expo / backend name |
| --- | --- |
| `USE_REMOTE` (default `false`) | — new: switches every repository to Supabase + backend |
| `SUPABASE_URL` | `EXPO_PUBLIC_SUPABASE_URL` (client), `SUPABASE_URL` (server) |
| `SUPABASE_ANON_KEY` | `EXPO_PUBLIC_SUPABASE_ANON_KEY` |
| `BACKEND_URL` (no default) | `EXPO_PUBLIC_BACKEND_URL` (the old Render and Railway hosts are dead; the hard-coded default was removed) |

Server-only, never shipped in the app: `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_JWT_SECRET`, `GEMINI_API_KEY`, `PORT`. `dev_tst_server.py` also reads `ADMIN_EMAIL`. `HANDOFF_STATUS.md` mentions `MONGO_URL` and `JWT_SECRET`; current `server.py` does not.

Run:

```bash
flutter run                      # offline demo, no keys needed
flutter run \
  --dart-define=USE_REMOTE=true \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=... \
  --dart-define=BACKEND_URL=...   # live backend
```

`USE_REMOTE=true` without the Supabase defines keeps the remote repositories but auth actions return a configuration error.

## Data modes

Every screen talks to a repository interface, never to a backend directly. `--dart-define=BACKEND=demo|supabase|firebase` picks the implementation (demo when unset). Details and the Firebase rollout guide: [`BACKEND_ADAPTERS.md`](BACKEND_ADAPTERS.md).

| Interface | Demo (default) | Supabase (`BACKEND=supabase`) | Firebase (`BACKEND=firebase`) |
| --- | --- | --- | --- |
| `AuthRepository` (`lib/features/auth/data/`) | `DemoAuthRepository`: on-device accounts, salted SHA-256 passwords, session in prefs, OTP `123456` | `SupabaseAuthRepository`: Supabase Auth; session stored with `flutter_secure_storage` (`SecureSessionStorage`) | `FirebaseAuthRepository`: skeleton, reports "not connected" |
| `ContentRepository` (`lib/features/content/data/`) | `DemoContentRepository` over `LocalDatabase` | `SupabaseContentRepository`: the original Supabase queries | `FirebaseContentRepository`: skeleton with the Firestore path for each method |

`LocalDatabase` (`lib/core/data/`) is a small JSON table store seeded from `demo_seed.dart` (programs, exercises, guides, wisdom cards, mentors, supplements, books, 9 member profiles, admin logs) and persisted to shared preferences after every write, so demo progress survives restarts. Seed dates are relative to the first launch.

Demo account: `demo@maxx.app` / `MaxxDemo1!` (admin, Alpha plan). The sign-in screen shows it and has a one-tap fill button in demo mode.

## Secrets review

No `.env`, service-role key, anon key, Gemini key, or signing keystore is committed. Checked by filename and by scanning tracked source for token-shaped strings.

Flagged, not secret keys:

- `HANDOFF_STATUS.md` contains a Supabase project hostname. It is not a key. Do not copy it into the client; use `SUPABASE_URL`.
- `tests/test_full_flow.py` and `tests/test_user_progress.py` hardcode a test password. Path only; the value is not repeated here.
- `dev_tst_server.py` has a default for `ADMIN_EMAIL` (a personal address). Prefer the env var with no default.
- `frontend/app/exercise.tsx` has public storage object URLs. Those are not credentials.
- `frontend/app.json` has a public EAS project id. Left untouched.

## Problems found

| Problem | Path |
| --- | --- |
| Imports `jose` while `requirements.txt` pins PyJWT, not `python-jose`. | `backend/server.py`, `backend/requirements.txt` |
| `/api/conversation` calls `urllib.request` with no `urllib` import. | `backend/server.py` |
| `RecalculatePowerRequest` is unused. The route ignores a body. | `backend/server.py` |
| CORS allows `*` with credentials. | `backend/server.py` |
| Support ticket route has no auth. Error strings from Gemini/Supabase are returned to the client on some failures. | `backend/server.py` |
| Conversation accepts a client-supplied `api_key` and forwards it to Google. | `backend/server.py`, `frontend/app/(tabs)/focus.tsx` |
| Stats unit toggle multiplies an already-metric value, so ft/lb mode stores the wrong cm/kg. Dart keeps one metric value and only converts the label. | `frontend/app/stats.tsx` |
| Login skips the banned-user check that `AuthContext.signIn` implements. | `frontend/app/login.tsx`, `frontend/context/AuthContext.tsx` |
| Mission completion updates XP and local state, not `daily_missions`. Dart writes the row when it has an id. | `frontend/app/(tabs)/index.tsx` |
| Goals onboarding overwrites `profiles.goals` with a single rank and drops registration `fitness_goals`. | `frontend/app/goals.tsx` |
| Two different plan systems. Screens use `frontend/hooks/usePlan.ts`. `PlanProvider` in `frontend/context/PlanContext.tsx` is mounted and mostly unused. Unknown keys such as `convo_lab` are level 0, so the "Alpha only" copy is wrong during a trial. | both files, `frontend/app/_layout.tsx` **Fixed in PR #17:** one entitlement model (`entitlements.dart`). |
| Two XP rank scales (home 500/1500/5000, profile 1000/3000/6000). Dart keeps both. | `frontend/app/(tabs)/index.tsx`, `frontend/app/(tabs)/profile.tsx` |
| Duplicate HTTP clients. `frontend/src/services/api.ts` throws at import if `EXPO_PUBLIC_BACKEND_URL` is missing. `payment.tsx` imports it and does not call it. | `frontend/src/services/api.ts`, `frontend/lib/api.ts` |
| Status docs contradict the code (Mongo JWT vs Supabase JWT, endpoints that are gone). | `HANDOFF_STATUS.md`, `PROJECT_STATUS.md`, `DEEP_AUDIT.md` |
| Second backend copy. | `dev_tst_server.py` |
| Train NoFap chip reads `profile.streaks`, which auth never loads. | `frontend/app/(tabs)/train.tsx` |
| Brotherhood scope control does not filter the query. | `frontend/app/(tabs)/social.tsx` |
| Change-password collects the old password and never checks it. Delete account only signs out. Support submit does not call the API. | `frontend/app/settings/change-password.tsx`, `frontend/app/settings/index.tsx`, `frontend/app/support.tsx` |
| Stack builder is a catalog filter plus a delay, not `/api/supplement-stack`. | `frontend/app/stack-builder.tsx` |
| Register photo is local only. Biometrics and Apple/Stripe/PayPal are UI only. | `frontend/app/register.tsx`, `frontend/app/settings/index.tsx`, `frontend/app/payment.tsx` |

## File map (`.ts` / `.tsx` → Dart)

| Source | Dart |
| --- | --- |
| `frontend/app/index.tsx` | `lib/features/welcome/presentation/welcome_screen.dart` |
| `frontend/app/_layout.tsx` | `lib/app.dart`, `lib/core/router/app_router.dart`, `lib/main.dart` |
| `frontend/app/+html.tsx` | drop — Expo web HTML shell |
| `frontend/app/login.tsx` | `lib/features/auth/presentation/login_screen.dart` |
| `frontend/app/register.tsx` | `lib/features/auth/presentation/register_screen.dart` |
| `frontend/app/otp.tsx` | `lib/features/auth/presentation/otp_screen.dart` |
| `frontend/app/forgot-password.tsx` | `lib/features/auth/presentation/password_screens.dart` (`ForgotPasswordScreen`) |
| `frontend/app/reset-password.tsx` | `lib/features/auth/presentation/password_screens.dart` (`ResetPasswordScreen`) |
| `frontend/app/goals.tsx` | `lib/features/onboarding/presentation/onboarding_screens.dart` (`GoalsScreen`) |
| `frontend/app/weakspots.tsx` | same file (`WeakSpotsScreen`) |
| `frontend/app/stats.tsx` | same file (`StatsScreen`) |
| `frontend/app/plans.tsx` | `lib/features/plans/presentation/plan_screens.dart` (`PlansScreen`) |
| `frontend/app/payment.tsx` | same file (`PaymentScreen`) |
| `frontend/app/(tabs)/_layout.tsx` | `lib/features/shell/presentation/main_shell.dart` |
| `frontend/app/(tabs)/index.tsx` | `lib/features/home/presentation/home_screen.dart` |
| `frontend/app/(tabs)/train.tsx` | `lib/features/train/presentation/train_screen.dart` |
| `frontend/app/(tabs)/focus.tsx` | `lib/features/focus/presentation/focus_screen.dart` |
| `frontend/app/(tabs)/social.tsx` | `lib/features/social/presentation/social_screen.dart` |
| `frontend/app/(tabs)/profile.tsx` | `lib/features/profile/presentation/profile_screen.dart` |
| `frontend/app/exercise.tsx` | `lib/features/exercise/presentation/exercise_screen.dart` |
| `frontend/app/emergency.tsx` | `lib/features/emergency/presentation/emergency_screen.dart` |
| `frontend/app/nofap.tsx` | `lib/features/plans/presentation/plan_screens.dart` (`RetentionScreen`) |
| `frontend/app/calculator.tsx` | `lib/features/calculator/presentation/calculator_screen.dart` |
| `frontend/app/supplements.tsx` | `lib/features/supplements/presentation/supplement_screens.dart` |
| `frontend/app/supplement-detail.tsx` | same file |
| `frontend/app/stack-builder.tsx` | same file |
| `frontend/app/library.tsx` | `lib/features/library/presentation/library_screens.dart` |
| `frontend/app/library-book.tsx` | same file |
| `frontend/app/library-video.tsx` | same file |
| `frontend/app/favorites.tsx` | same file |
| `frontend/app/support.tsx` | `lib/features/settings/presentation/settings_screens.dart` (`SupportScreen`) |
| `frontend/app/settings/index.tsx` | same file (`SettingsScreen`) |
| `frontend/app/settings/edit-profile.tsx` | same file |
| `frontend/app/settings/change-password.tsx` | same file |
| `frontend/app/admin/index.tsx` | `lib/features/admin/presentation/admin_screen.dart` |
| `frontend/context/AuthContext.tsx` | `lib/features/auth/presentation/auth_controller.dart`, `lib/features/auth/data/auth_repository.dart`, `lib/features/auth/domain/profile.dart` |
| `frontend/context/PlanContext.tsx` | `lib/features/plans/domain/entitlements.dart` (merged with `usePlan` into one model) |
| `frontend/hooks/usePlan.ts` | `lib/features/plans/domain/entitlements.dart`, `plans/presentation/entitlement.dart` |
| `frontend/src/context/ThemeContext.tsx` | `lib/core/state/app_providers.dart` (`ThemeController`) |
| `frontend/src/constants/theme.ts` | `lib/core/theme/maxx_colors.dart` |
| `frontend/src/constants/mockData.ts` | `lib/core/catalog/catalog.dart` |
| `frontend/lib/supabase.ts` | `lib/main.dart` (`Supabase.initialize`) |
| `frontend/lib/api.ts` | `lib/core/network/backend_api.dart` |
| `frontend/src/services/api.ts` | same — duplicate client, dropped as a separate type |
| `frontend/lib/safeBack.ts` | `safeBack` in `lib/core/widgets/maxx_widgets.dart` |
| `frontend/lib/youtubePlayer.ts` | `lib/features/exercise/domain/youtube_catalog.dart` |
| `frontend/src/components/Button.tsx` | `MaxxButton` in `maxx_widgets.dart` |
| `frontend/src/components/PremiumModal.tsx` | `PremiumPrompt` listener in `lib/app.dart` |
| `frontend/src/components/TrialBanner.tsx` | `PlanStatusCard` in `plans/presentation/entitlement.dart` |
| `frontend/src/components/XPToast.tsx` | `XpToast` |
| `frontend/src/components/CaptainCard.tsx` | `CaptainCard` |
| `frontend/src/components/EmptyState.tsx` | `EmptyState` |
| `frontend/src/components/ErrorMessage.tsx` | `ErrorMessage` |
| `frontend/src/components/LoadingSpinner.tsx` | `LoadingSpinner` |
| `frontend/src/components/ProgressBar.tsx` | `GoldProgress` |
| `frontend/src/components/Badge.tsx` | `BadgeChip` |
| `frontend/src/components/SectionHeader.tsx` | `SectionHeader` |
| `frontend/src/components/ThemeToggle.tsx` | `ThemeToggleButton` |
| `frontend/src/components/PressableScale.tsx` | drop — scale lives on the welcome CTA animation |
| `frontend/src/components/ErrorBoundary.tsx` | `ErrorWidget.builder` in `main.dart` |
| `frontend/src/components/Card.tsx` | drop — screens use Material containers |

Calculator formulas: `lib/features/calculator/domain/body_math.dart`. Rank and trial clock: `lib/features/home/domain/progress.dart`. Shared Supabase reads: `lib/features/content/data/content_repository.dart`.

## npm dependency map

| npm | Dart | Why |
| --- | --- | --- |
| `expo`, `react`, `react-dom`, `react-native` | Flutter SDK | UI runtime |
| `expo-router`, `@react-navigation/*` | `go_router` | routing |
| `@supabase/supabase-js` | `supabase_flutter` | auth, database, storage |
| `@react-native-async-storage/async-storage` | `shared_preferences` | theme, onboarding, convo settings |
| `expo-image-picker` | `image_picker` | avatar and attachments |
| `expo-linking`, `expo-web-browser` | `url_launcher` | YouTube, mail, WhatsApp, buy links |
| `expo-sharing` | `share_plus` | share a video link |
| `react-native-webview` | `webview_flutter` | exercise form video |
| `http` is `fetch` | `http` | FastAPI client |
| `date-fns` | `intl` | dates |
| `@expo-google-fonts/cinzel`, `@expo-google-fonts/inter` | bundled `assets/fonts` | offline Cinzel and Inter |
| `@expo/vector-icons` | Material icons | built in |
| `expo-haptics` | `HapticFeedback` | built in |
| `expo-linear-gradient` | `LinearGradient` | built in |
| `expo-image` | `Image` | built in |
| `react-native-svg` | `CustomPaint` / progress bar | no chart library was required |
| `base64-arraybuffer` | `dart:convert` | image bytes |
| `react-native-url-polyfill` | drop | Dart has `Uri` |
| `react-native-safe-area-context`, `react-native-screens`, `react-native-gesture-handler`, `react-native-reanimated`, `react-native-worklets` | drop | Flutter equivalents are in the SDK |
| `expo-blur`, `expo-font`, `expo-splash-screen`, `expo-status-bar`, `expo-system-ui`, `expo-constants`, `expo-symbols` | drop | splash color is native; status bar follows the theme |
| `expo-local-authentication` | drop | settings only shows an alert today |
| `expo-file-system` | drop | image picker owns the temp file |
| `expo-updates` | drop | EAS Update has no Flutter counterpart here |
| `react-native-dotenv` | drop | `--dart-define` |
| `react-native-phone-number-input` | drop | optional phone `TextField`, default `+20` |
| `react-native-web`, `@expo/metro-runtime`, `@expo/ngrok`, `@babel/runtime` | drop | Metro / web tooling |
| `typescript`, `eslint`, `eslint-config-expo`, `@babel/core`, `@types/react` | drop | `flutter analyze` + `very_good_analysis` |

## Not ported, and why

- EAS Update / OTA (`expo-updates`, `frontend/eas.json`, `frontend/app.json` `updates`). Different delivery system. Those files were not edited.
- Real Apple Pay, Stripe, and PayPal. The Expo payment screen does not call them.
- Face ID enrollment. The settings switch is an alert.
- Account deletion on the server. The button signs out.
- Gemini supplement generation from the stack screen. The current screen filters `supplement_catalog`. The `/api/supplement-stack` route still exists for a later pass.
- Realtime postgres channels. The Expo feed and profile subscribe; Dart refetches on action. Wiring channels needs a configured Supabase project to verify.
- `frontend/app/+html.tsx` and Expo web.
- Backend Python. This rebuild is the client. `server.py` bugs are listed above and were not changed.
- iOS binary. No macOS/Xcode in this environment. The `ios/` project is generated and the bundle id is set.

## Analysis (December 2026)

This section is the current state after PRs #6, #7, #9, #10 and the screenshot pass. "Verified" means checked on the box: an integration test in `integration_test/core_flows_test.dart`, a screenshot in `docs/screenshots/`, or both. Nothing here was run on a physical phone or on iOS.

About the old backend: `https://maxx-app.onrender.com/api/status` was re-checked on 2026-12-03 at 09:58 (Cairo). The first request timed out after 20 s (Render free-tier cold start), and the next one returned `{"status":"online","supabase":"connected"}`. So the API is alive, but slow to wake and outside this repo. The app still runs **offline by default** and only talks to it with `--dart-define=USE_REMOTE=true` plus `BACKEND_URL`.

### (a) What exists and its status

| Area | Status | Notes |
| --- | --- | --- |
| Offline demo mode | Works, verified | Seeded `LocalDatabase` (JSON tables in `shared_preferences`). Demo account `demo@maxx.app`, codes `123456`. |
| Remote mode (Supabase + MAXX API) | Built, not verified end to end | Same screens through the remote repositories. Needs a Supabase project and keys; none are in the repo. |
| Auth: sign in, sign up, email code, forgot and reset password | Works in demo, verified | Passwords hashed with salt (SHA-256) in demo; Supabase session in `flutter_secure_storage`. |
| Onboarding: goals, weak spots, stats, plans | Works, verified | PR #10 fixed `/plans` and `/payment` bouncing to Home after onboarding. |
| Payment | Provider slots, not connected | Whop and PayPal open hosted checkout when links are configured (`docs/PAYMENTS.md`). Demo checkout unlocks a plan on the device without payment. |
| Home, missions, XP, streaks | Works, verified | |
| Train programs, exercise timer | Works, verified (screenshots) | Form videos play in a WebView on devices; not rendered in tests. |
| Body calculators (6) | Works, verified | Pure functions in `body_math.dart` with unit tests. |
| Mind (was Focus): wisdom, confidence modules, library | Works, verified | Convo lab removed (off-concept); see the removed log. |
| Track: NoFap streak, training streak, rank, badges | Works, verified | New tab replacing Social. NoFap counts calendar days, keeps the best run, links to the SOS screen. |
| Profile, favorites, settings, edit profile, change password | Works, verified | Avatar is stored on the device (data URI), capped at 512 px. |
| Supplements, detail, stack builder | Works, verified (screenshots) | Stack builder filters the catalog; it does not call Gemini. |
| Support form | Works in demo | Stored as a local `support_tickets` row. |
| Admin console | Works for the admin role | The demo account is an admin. |
| Light/dark theme | Works | Dark is the default. Full token theme, l10n (EN/AR, RTL) and accessibility are PR #8's scope. |
| Android build | Works | `com.ziad.maxxapp`, min SDK 24, debug APK built in CI. No release signing in the repo. |
| iOS | Not verified | Project, Podfile and bundle id are set; there is no Mac here. |
| Tests and CI | Works | Unit, widget and 6 integration flows; CI runs format, analyze, tests and a debug APK. |

### (b) Features to ADD, ranked by value and effort

| # | Feature | Value | Effort | Why |
| --- | --- | --- | --- | --- |
| 1 | Server-side account deletion | High | Low | Required by the App Store and Play policies for apps with sign-up; today the button only signs out. |
| 2 | Release signing and a Play internal-testing track | High | Low | Needs Ziad's keystore; nothing else blocks a test release. |
| 3 | A real Supabase project for remote mode, with row-level security reviewed | High | Medium | Remote code paths exist but have not been run against a live project. |
| 4 | Daily mission reminders (local notifications) | High | Medium | Streaks are the core loop; reminders are the cheapest retention win. |
| 5 | Progress charts (XP, workouts, weight over time) | Medium | Low | The data already exists in `xp_log`, `daily_missions` and the profile. |
| 6 | Crash and error reporting (Sentry or Crashlytics) | Medium | Low | Typed errors are logged today but never leave the device. |
| 7 | Payment webhooks (Whop, PayPal) that grant `plan` on the backend, and store billing for store builds | High | Medium | The checkout slots exist (PR #14); without webhooks a payment does not unlock anything yet. |
| 8 | Move demo progress into a new account on sign-up | Medium | Medium | Lets a demo user keep their streak when they register. |
| 9 | AI stack builder through `/api/supplement-stack` | Medium | Medium | The route exists on the API; the screen only filters the catalog. |
| 10 | Biometric app lock (`local_auth`) | Low | Low | The settings switch is still an alert. |

### (c) What to REPLACE

| Today | Replace with | Reason |
| --- | --- | --- |
| ~~Mock Apple Pay / Stripe / PayPal checkout~~ | Done: `PaymentProvider` with Whop and PayPal slots (PR #14). Store builds may still need `in_app_purchase` as a third provider. | Store rules for digital subscriptions; see `docs/PAYMENTS.md`. |
| FastAPI on Render free tier (20 s cold start) | A paid always-on instance, or Supabase Edge Functions | First AI request after idle waits ~20 s or times out. |
| Two XP ladders (home 500/1500/5000, profile 1000/3000/6000) | One ladder in `domain/` | Users see different ranks on two screens. |
| Avatar as a data URI in the profile row | Supabase Storage with a URL in the profile | Keeps profile rows small and works across devices. |
| Change password without checking the old one | Re-authenticate, then update | Same weakness as the Expo screen. |
| YouTube in a WebView with unrestricted JavaScript | `youtube_player_iframe`, or open the YouTube app | Smaller attack surface and a better player. |
| JSON tables in `shared_preferences` for demo data | `drift` (SQLite) if the demo grows | Fine at today's size; it rewrites a whole table on each change. |

### (d) What was REMOVED, and why

Everything removed is listed with its reason and PR in the [Removed features log](#removed-features-log) at the end of this file. In short:

- The Expo / React Native client and the Python API code (PR #6). They are in git history at `21acb88`.
- The in-app Gemini key and model picker (PR #7). The key sat in plain storage and was sent to the server; AI keys belong on the server only.
- The hard-coded `BACKEND_URL` default (PR #7). The app must not depend on a host outside the repo to start.
- Cleartext HTTP, camera and media permissions on Android (PR #9). Nothing in the app needs them.
- Things never ported, with reasons, are under [Not ported, and why](#not-ported-and-why).

### Parity checklist: TSX → Dart → status

| Expo source (`21acb88`) | Dart | Status | Verified by |
| --- | --- | --- | --- |
| `app/index.tsx` | `welcome/presentation/welcome_screen.dart` | Done | `02_welcome`, `47_welcome_dark`, integration |
| `app/login.tsx` | `auth/presentation/login_screen.dart` | Done | `03_login`, integration |
| `app/register.tsx` | `auth/presentation/register_screen.dart` | Done; photo stays local | `04_register`, integration |
| `app/otp.tsx` | `auth/presentation/otp_screen.dart` | Done | `05_otp`, integration |
| `app/forgot-password.tsx` | `auth/presentation/password_screens.dart` | Done | `06_forgot_password` |
| `app/reset-password.tsx` | `auth/presentation/password_screens.dart` | Done | `07_reset_password` |
| `app/goals.tsx` | `onboarding/presentation/onboarding_screens.dart` | Done | `08_goals`, integration |
| `app/weakspots.tsx` | same file | Done | `09_weak_spots`, integration |
| `app/stats.tsx` | same file | Done; unit bug fixed | `10_stats`, integration |
| `app/plans.tsx` | `plans/presentation/plan_screens.dart` | Done | `11_plans`, integration |
| `app/payment.tsx` | same file | Done (mock, as in Expo) | `12_payment` |
| `app/(tabs)/_layout.tsx` | `shell/presentation/main_shell.dart` | Done | integration (tab bar) |
| `app/(tabs)/index.tsx` | `home/presentation/home_screen.dart` | Done | `13_home`, `40_home_dark`, integration |
| `app/(tabs)/train.tsx` | `train/presentation/train_screen.dart` | Done | `14_train`, `41_train_dark`, integration |
| `app/exercise.tsx` | `exercise/presentation/exercise_screen.dart` | Done | `15_exercise` |
| `app/calculator.tsx` | `calculator/presentation/calculator_screen.dart` | Done | `16_calculator`, integration, unit |
| `app/(tabs)/focus.tsx` | `focus/presentation/focus_screen.dart` | Done as the Mind tab; convo lab removed | `17_focus`, `42_focus_dark`, integration |
| `app/library.tsx` | `library/presentation/library_screens.dart` | Done | `18_library`, integration |
| `app/library-book.tsx` | same file | Done; buy button shows even with no link (PR #8 hides it) | `19_library_book` |
| `app/library-video.tsx` | same file | Done | `20_library_video` |
| `app/(tabs)/social.tsx` | none | Removed: off-concept (dating lessons, profile audit, feed) | n/a |
| (new) | `track/presentation/track_screen.dart` | Done | `21_track`, `43_track_dark`, integration |
| `app/(tabs)/profile.tsx` | `profile/presentation/profile_screen.dart` | Done | `22_profile`, `44_profile_dark`, integration |
| `app/favorites.tsx` | `library/presentation/library_screens.dart` | Done | `23_favorites` (empty state) |
| `app/supplements.tsx` | `supplements/presentation/supplement_screens.dart` | Done | `24_supplements` |
| `app/supplement-detail.tsx` | same file | Done | `25_supplement_detail` |
| `app/stack-builder.tsx` | same file | Done (catalog filter, as in Expo) | `26_stack_builder` |
| `app/emergency.tsx` | `emergency/presentation/emergency_screen.dart` | Done | `27_emergency` |
| `app/nofap.tsx` | `plans/presentation/plan_screens.dart` (`/retention`) | Done | `28_retention` |
| `app/settings/index.tsx` | `settings/presentation/settings_screens.dart` | Done; non-working Face ID, delete account, AI engine and cancel items removed | `29_settings`, integration |
| `app/settings/edit-profile.tsx` | same file | Done | `30_edit_profile` |
| `app/settings/change-password.tsx` | same file | Done; old password not checked (see REPLACE) | `31_change_password` |
| `app/support.tsx` | same file | Done; ticket is saved | `32_support` |
| `app/admin/index.tsx` | `admin/presentation/admin_screen.dart` | Done | `33_admin` |
| `app/+html.tsx` | none | Dropped (Expo web shell) | n/a |
| Native splash (`app.json`) | `flutter_native_splash.yaml` | Done | `01_splash` (composed from the splash config) |

Paths are relative to `frontend/` (Expo) and `lib/features/` (Dart). The full file map, including contexts, hooks and libraries, is in [File map](#file-map-ts--tsx--dart).

## Open questions for Ziad

1. ~~Which live API?~~ Answered: both old hosts are dead. The app runs offline by default; a new backend can be plugged in via `BACKEND_URL` + `USE_REMOTE=true`.
2. Should `profiles.goals` stay a rank (`Beginner`…) or the registration fitness-goal ids? Today the goals screen overwrites the latter.
3. Which XP ladder is real, home (500/1500/5000) or profile (1000/3000/6000)?
4. ~~User-supplied Gemini key in convo lab?~~ Removed: the key was kept in plain shared preferences and sent to the server. AI keys now live only on the backend.
5. ~~When should the Expo tree be deleted?~~ Done in PR #6.
6. Is `com.ziad.maxxapp` still the store id the Flutter app should ship with, and who holds the release keystore? None is in this repo, and none was created.

### Legacy files with no Dart counterpart

| Source (at `21acb88`) | Dart |
| --- | --- |
| `frontend/babel.config.js`, `frontend/metro.config.js`, `frontend/eslint.config.js` | drop — Expo / Metro / ESLint tooling; replaced by `analysis_options.yaml` |
| `frontend/scripts/reset-project.js` | drop — Expo template script |
| `frontend/seed_videos.js` | drop — one-off Supabase seeding script |
| `tests/__init__.py` | drop — package marker for the removed pytest suite |

## Removed features log

| Removed | Why | PR |
| --- | --- | --- |
| Convo lab "AI engine settings" (user Gemini key + model picker) | The key was stored in plain shared preferences and posted to the backend; the backend it targeted is dead. AI keys belong on the server only. | PR 2 |
| Hard-coded `BACKEND_URL` default `https://maxx-app.onrender.com` | The app must start without a host outside this repo. (Re-checked 2026-12-03: the host answers after a ~20 s cold start.) The app runs offline by default; set `BACKEND_URL` for remote mode. | PR 2 |
| ~~Library videos in demo mode~~ | Restored in PR 6 with three videos whose YouTube IDs were verified through YouTube oEmbed. | PR 2 → PR 6 |
| Social tab: Instagram/TikTok profile audit, "Dating IQ" lessons, brotherhood feed with respect votes | Off-concept: MAXX is about building body and mind from home. The audit and lessons were dating coaching; the feed had no moderation without the AI backend. Replaced by the **Track** tab. | PR 7 (#12) |
| Convo Lab (28 conversation scenarios with an AI coach) | Off-concept dating practice; the remote path needed the old FastAPI + Gemini service. | PR 7 (#12) |
| `CoachRepository`, `BackendApi`, `BACKEND_URL`, `http` dependency | Only the two features above used them. The planned backend is Firebase, which needs no extra HTTP service. | PR 7 (#12) |
| Settings: Face ID, Delete Account, AI Engine, Cancel | None did anything: Face ID showed an alert, Delete Account only signed out, AI Engine opened the removed convo lab, Cancel explained there was nothing to cancel. Account deletion is ranked #1 in "Features to ADD". | PR 7 (#12) |
| Train "NoFap" button that opened the trial page | It led to the subscription countdown, not a tracker. NoFap now has a real tracker in Track. | PR 7 (#12) |
| Stack builder "genome analyzer" (1.2 s fake scan, invented CRITICAL/HIGH/MEDIUM ranks) | Pretended to analyse something; it only filters the catalog by goal. Now says so and shows what each supplement does. | PR 7 (#12) |
| Weak-spot options "No confidence with girls" and "Weak social media" | Off-concept for a body-and-mind-at-home app. | PR 7 (#12) |
| Plan features "AI Face Coach", "Profile audit", "Convo simulator", "Brotherhood feed", "1-on-1 session" | Not built; plans now list only features that exist. | PR 7 (#12) |
| Support FAQs about face data and the AI engine | Described features that do not exist. | PR 7 (#12) |
| Checkout: Apple Pay / Stripe / PayPal radio buttons and "SSL Encrypted · Secure Payments" copy | None of them was connected: the choice was recorded only in the UI and the trial started anyway. Replaced by a `PaymentProvider` interface with Whop and PayPal hosted-checkout slots that say "Not connected" until links are configured, plus a clearly labelled demo checkout. See `docs/PAYMENTS.md`. | PR 9 (#14) |
| `fallbackVideos` ids that no longer resolve: zbZwLFBsOiM, BaNXMq0fmEo, eh2k_AC4EYo (mewing), GEUF2v-6OUo, 8p0CPiIMF50 (jawline), k3mqkYDkPsk, 2MJGi-hZ2to (chin tuck), gsNoPYwWX0M, nEQQle9GflA (squat), kwG2ipFRgFo (curl), HSoHeSjovGc (face pull), zQIr85G3BIg (wall stand), AjxopeAiMrM (cold shower) | YouTube oEmbed returned an error on 2026-12-03 (deleted, private or not embeddable). Replaced by verified ids where one existed; the "jawline exercise" key was dropped. | PR 10 (#15) |
| `containsBlockedKeyword` (post keyword filter) | Only the removed community feed used it. | PR 10 (#15) |
| Book "Models" (Mark Manson) | Dating advice, off-concept after the social features were removed. Replaced by "The Obstacle Is the Way" (Ryan Holiday). | PR 10 (#15) |
| Supplement "Coming Soon / No buy link yet" alert, "MAXX PHARMA" label, "ACQUIRE" and "+ ADD TO BIO-STACK" buttons | Every supplement now has a checked product page behind **View product**; the add button only showed "Saved locally" without saving. Replaced by "Add to a stack", which opens the stack builder. | PR 10 (#15) |
| Supplement filter chip "General" | No supplement matched it, and the other chips only matched the category field, so Testosterone, Recovery and Skin always showed nothing. Chips now match category or goal tags; "General" became "Energy". | PR 10 (#15) |
| Video page "Playback Notice — if embed fails, open YouTube." | Replaced by a thumbnail with a play button that opens YouTube. | PR 10 (#15) |
| Two plan systems: `PlanGate` (the Expo `usePlan` hook: hierarchy, `isInTrial`, `gateMessage`) next to `TrialClock` / `trialDaysLeft` / `TrialBanner` (the Expo `PlanProvider` countdown), plus the `protocols` list and per-card feature lists in `catalog.dart` | Duplicate sources of truth that disagreed. Home showed "7-DAY TRIAL REMAINING 0d 00:00:00" to an active ALPHA user because the countdown ignored the subscription. Replaced by one model: `PlanTier`, `Feature` and `Entitlement` in `features/plans/domain/entitlements.dart`, and `PlanStatusCard` for the countdown. | PR 12 (#17) |
| Trial starting at sign-up (demo sign-up wrote `plan: trial` and `trial_end`) | The trial now starts when the user picks a plan, through `SubscriptionRepository.startTrial`. | PR 12 (#17) |
| "Profile: CURRENT PLAN + UPGRADE" text row, Home "ALPHA ONBOARDING" | Replaced by the plan status card (countdown or active plan) and "Make the most of your trial", which only shows during a trial. | PR 12 (#17) |

## Content links (December 2026)

Every external link in the demo content was checked on 2026-12-03 with `tool/verify_links.sh`: web pages must answer HTTP 200, and YouTube ids must resolve through YouTube oEmbed. The last run reported `14 urls, 42 videos, 0 failed`. The script needs network, so it is not part of CI; run it whenever content changes.

| Content | Links |
| --- | --- |
| Exercises | All but "Hard Chewing" have a form video. No reliable chewing video was found, so that screen says so instead of linking to something weak. Squat, Deadlift, Overhead Press and Pull-up have a home swap with its own video: backpack squat, single-leg Romanian deadlift, pike push-up, table or bedsheet row. |
| Videos | 3 (mewing, push-up, chin tuck). |
| Podcasts | 4, new: Huberman Lab on sleep, dopamine and cold exposure, and Jocko Podcast "Good". Each has a YouTube link, plus an episode page where one exists. Stored in `library_videos` with `kind: 'podcast'` (Supabase or Firebase need that column/field; rows without it count as videos). |
| Books | Author or publisher pages; Meditations links to the free Standard Ebooks edition. |
| Supplements | Example product pages: Thorne for creatine, vitamin D, magnesium, omega-3, zinc and theanine, and the Chios Gum Mastic Growers Association for mastic gum. **No prices**: they change, so the card says to check the product page. Visuals are designed placeholders by category; an `image_url` field shows a real photo if the backend provides one. |

Videos load only when the user taps play: a thumbnail (or a designed placeholder when offline) shows first, so screens open fast and no web view is built for people who skip the video.

The demo database key moved to `maxx_demo_db_v2`, so demo installs pick up the new content.

## Free trial and plan gating (December 2026)

- **Trial.** It starts when a plan is picked, and lasts 7 days (`trialLength`).
  - The countdown shows on Home, Profile, Settings and the plans page.
  - On expiry the router sends gated pages to checkout.
  - Demo activation is client-side and demo-only. Production must grant access server-side (a `startTrial` function and the payment webhooks); see `docs/PAYMENTS.md`.
- **Single source of truth.** `lib/features/plans/domain/entitlements.dart` maps feature keys to their minimum tier. SIGMA, the top tier ($35 / month), unlocks everything. Prices and trial length live in `plan_config.dart`. ALPHA is marked "most popular" but is the middle tier.
- **Tests.**
  - `test/entitlements_test.dart` covers the feature map, the states, the ALPHA countdown bug, and trial expiry with a fast-forwarded `FakeClock`.
  - `integration_test/trial_flow_test.dart` runs sign-up → pick GRIND → countdown `7d 0h left` → `3d 22h left` → expiry → checkout → demo-activate SIGMA → every gated page unlocked.
- **Screenshots.** `11_plans` (new account), `35_trial_home` (countdown), `36_locked` (locked feature), `37_plans_trialing`, `38_trial_ended` (checkout after expiry).
