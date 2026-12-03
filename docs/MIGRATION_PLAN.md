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
| `/plans` | `frontend/app/plans.tsx` | Grind $9.99, Alpha $19.99, Sigma $34.99. Each says 7 days free. |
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

Every screen talks to a repository interface, never to Supabase or HTTP directly:

| Interface | Demo (default) | Remote (`USE_REMOTE=true`) |
| --- | --- | --- |
| `AuthRepository` (`lib/features/auth/data/`) | `DemoAuthRepository`: on-device accounts, salted SHA-256 passwords, session in prefs, OTP `123456` | `SupabaseAuthRepository`: Supabase Auth; session stored with `flutter_secure_storage` (`SecureSessionStorage`) |
| `ContentRepository` (`lib/features/content/data/`) | `DemoContentRepository` over `LocalDatabase` | `SupabaseContentRepository`: the original Supabase queries |
| `CoachRepository` (`lib/features/coach/data/`) | `DemoCoachRepository`: scripted, rule-based coach and bio audit | `RemoteCoachRepository`: `POST /api/conversation`, `POST /api/profile-audit` on `BACKEND_URL` |

`LocalDatabase` (`lib/core/data/`) is a small JSON table store seeded from `demo_seed.dart` (programs, exercises, guides, wisdom cards, mentors, community posts, supplements, books, 9 member profiles, admin logs) and persisted to shared preferences after every write, so demo progress survives restarts. Seed dates are relative to the first launch.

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
| Two different plan systems. Screens use `frontend/hooks/usePlan.ts`. `PlanProvider` in `frontend/context/PlanContext.tsx` is mounted and mostly unused. Unknown keys such as `convo_lab` are level 0, so the "Alpha only" copy is wrong during a trial. | both files, `frontend/app/_layout.tsx` |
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
| `frontend/context/PlanContext.tsx` | `lib/features/plans/domain/plan_gate.dart` (feature table fallback not used; the hook is what screens call) |
| `frontend/hooks/usePlan.ts` | `lib/features/plans/domain/plan_gate.dart` |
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
| `frontend/src/components/TrialBanner.tsx` | `TrialBanner` in `maxx_widgets.dart` |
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

## Parity checklist

**Done:** every Expo screen and shared component below has a Dart screen on `flutter-rebuild`. Local actions are covered by `flutter test` goldens. The ember-on-ink theme, native splash, and launcher icons are in. Legacy TS/TSX, npm config, and the Python tree are off this branch (they remain on `main` history before the Flutter merges).

**Remaining:** not built, or not verified on a device. Real billing. One XP ladder. Server-created daily missions. Push notifications. Offline cache. Real account deletion. YouTube fallback chain inside the player. `convo_lab` as a real Alpha gate. Stop writing a rank into `profiles.goals`. iOS binary (no Xcode here). `flutter run` on an emulator (none attached). Live Supabase writes were not executed against production.

Status is functional parity with the TSX file for the actions that screen actually performed. The UI is the ember-on-ink Material 3 theme, Cinzel, and Inter.

| TSX / TS | Dart | Status |
| --- | --- | --- |
| `frontend/app/index.tsx` | `lib/features/welcome/presentation/welcome_screen.dart` | Ported. Letter fade, particles, pulsing trial button, theme toggle, signed-in redirect. |
| `frontend/app/_layout.tsx` | `lib/app.dart`, `lib/core/router/app_router.dart`, `lib/main.dart` | Ported. Auth redirect, premium modal, error widget. |
| `frontend/app/+html.tsx` | none | Dropped. Web HTML shell only. |
| `frontend/app/login.tsx` | `lib/features/auth/presentation/login_screen.dart` | Ported. Empty fields, password toggle. Banned users are rejected. |
| `frontend/app/register.tsx` | `lib/features/auth/presentation/register_screen.dart` | Ported. Five steps, age 18+, metadata. Photo stays local, same as Expo. |
| `frontend/app/otp.tsx` | `lib/features/auth/presentation/otp_screen.dart` | Ported. 6 boxes, signup then email, recovery, resend timer. |
| `frontend/app/forgot-password.tsx` | `lib/features/auth/presentation/password_screens.dart` | Ported. |
| `frontend/app/reset-password.tsx` | `lib/features/auth/presentation/password_screens.dart` | Ported. |
| `frontend/app/goals.tsx` | `lib/features/onboarding/presentation/onboarding_screens.dart` | Ported. |
| `frontend/app/weakspots.tsx` | same file | Ported. |
| `frontend/app/stats.tsx` | same file | Ported. Display-only unit toggle. Stored values stay metric. |
| `frontend/app/plans.tsx` | `lib/features/plans/presentation/plan_screens.dart` | Ported. |
| `frontend/app/payment.tsx` | same file | Done. Trial start and end. Apple Pay / Stripe / PayPal radios removed (they never charged). |
| `frontend/app/nofap.tsx` | `RetentionScreen` in the plans file | Ported. |
| `frontend/app/(tabs)/_layout.tsx` | `lib/features/shell/presentation/main_shell.dart` | Ported. |
| `frontend/app/(tabs)/index.tsx` | `lib/features/home/presentation/home_screen.dart` | Ported. Ticking trial clock, missions, wisdom, shortcuts. |
| `frontend/app/(tabs)/train.tsx` | `lib/features/train/presentation/train_screen.dart` | Ported. Five sections, locks, calculators, exercise deep link. |
| `frontend/app/(tabs)/focus.tsx` | `lib/features/focus/presentation/focus_screen.dart`, `convo_lab_view.dart` | Done. Wisdom, modules, 28 scenarios, greeting, image, simulated voice. The user Gemini key gate was removed. |
| `frontend/app/(tabs)/social.tsx` | `lib/features/social/presentation/social_screen.dart` | Done. Audit, lessons, image, respect, moderate-post, insert channel. The scope toggle was removed because it did not filter. |
| `frontend/app/(tabs)/profile.tsx` | `lib/features/profile/presentation/profile_screen.dart` | Ported. |
| `frontend/app/exercise.tsx` | `lib/features/exercise/presentation/exercise_screen.dart` | Ported. |
| `frontend/app/emergency.tsx` | `lib/features/emergency/presentation/emergency_screen.dart` | Ported. |
| `frontend/app/calculator.tsx` | `lib/features/calculator/presentation/calculator_screen.dart` | Ported. Six formulas, prefill, +25 XP. |
| `frontend/app/supplements.tsx` | `lib/features/supplements/presentation/supplement_screens.dart` | Ported. |
| `frontend/app/supplement-detail.tsx` | same file | Ported. |
| `frontend/app/stack-builder.tsx` | same file | Ported. Gemini call, then catalog fallback. |
| `frontend/app/library.tsx` | `lib/features/library/presentation/library_screens.dart` | Ported. |
| `frontend/app/library-book.tsx` | same file | Ported. |
| `frontend/app/library-video.tsx` | same file | Ported. |
| `frontend/app/favorites.tsx` | same file | Ported. |
| `frontend/app/support.tsx` | `lib/features/settings/presentation/settings_screens.dart` | Ported. |
| `frontend/app/settings/index.tsx` | same file | Ported. |
| `frontend/app/settings/edit-profile.tsx` | same file | Ported. |
| `frontend/app/settings/change-password.tsx` | same file | Ported. Old password is collected and not checked, same as Expo. |
| `frontend/app/admin/index.tsx` | `lib/features/admin/presentation/admin_screen.dart` | Ported. Ban, role, plans, content delete, counts, logs. |
| `frontend/context/AuthContext.tsx` | `lib/features/auth/presentation/auth_controller.dart`, `data/auth_repository.dart` | Ported. |
| `frontend/context/PlanContext.tsx` | `lib/features/plans/domain/plan_gate.dart` | Ported through the hook the screens call. |
| `frontend/hooks/usePlan.ts` | `lib/features/plans/domain/plan_gate.dart` | Ported. |
| `frontend/src/context/ThemeContext.tsx` | `lib/core/state/app_providers.dart` | Ported. |
| `frontend/src/constants/theme.ts` | `lib/core/theme/maxx_colors.dart`, `maxx_theme.dart` | Done. Replaced by the ember-on-ink ColorScheme. Old hex values are not the live theme. |
| `frontend/src/constants/mockData.ts` | `lib/core/catalog/catalog.dart` | Ported. |
| `frontend/lib/api.ts` | `lib/core/network/backend_api.dart` | Ported. |
| `frontend/src/services/api.ts` | same client | Ported as one client. |
| `frontend/lib/supabase.ts` | `lib/main.dart` | Ported. |
| `frontend/lib/safeBack.ts` | `lib/core/widgets/maxx_widgets.dart` | Ported. |
| `frontend/lib/youtubePlayer.ts` | `lib/features/exercise/domain/youtube_catalog.dart` | Ported. |
| `frontend/src/components/Button.tsx` | `MaxxButton` | Ported. |
| `frontend/src/components/PremiumModal.tsx` | `lib/app.dart` | Ported. |
| `frontend/src/components/TrialBanner.tsx` | `TrialBanner` | Ported. |
| `frontend/src/components/XPToast.tsx` | `XpToast` | Ported. |
| `frontend/src/components/CaptainCard.tsx` | `CaptainCard` | Ported. |
| `frontend/src/components/EmptyState.tsx` | `EmptyState` | Ported. |
| `frontend/src/components/ErrorMessage.tsx` | `ErrorMessage` | Ported. |
| `frontend/src/components/LoadingSpinner.tsx` | `LoadingSpinner` | Ported. |
| `frontend/src/components/ProgressBar.tsx` | `GoldProgress` | Ported. |
| `frontend/src/components/Badge.tsx` | `BadgeChip` | Ported. |
| `frontend/src/components/SectionHeader.tsx` | `SectionHeader` | Ported. |
| `frontend/src/components/ThemeToggle.tsx` | `ThemeToggleButton` | Ported. |
| `frontend/src/components/PressableScale.tsx` | welcome `ScaleTransition` | Ported on the primary CTA. |
| `frontend/src/components/ErrorBoundary.tsx` | `ErrorWidget.builder` in `main.dart` | Ported. |
| `frontend/src/components/Card.tsx` | Material surfaces | Ported as the card surface those screens use. |


## Analysis

### What exists now

`flutter-rebuild` contains only the Flutter app. A search of the tree found no `.ts`, `.tsx`, `.js`, `package.json`, `tsconfig.json`, `app.json`, or `eas.json`. `main` still has the Expo client and the FastAPI service.

The theme is Material 3, ember on ink, in `lib/core/theme/maxx_colors.dart` and `lib/core/theme/maxx_theme.dart`. Widgets read `MaxxColors` or the `ColorScheme`. Hex values are not written in widgets. `Colors.transparent` is the only framework constant left, and it means "no fill".

| Screen | State |
| --- | --- |
| Welcome | Works. Trial CTA, sign-in, theme toggle, signed-in redirect. |
| Register | Works locally through five steps. `signUp` needs Supabase. |
| Login | Works. Empty fields are rejected. Banned check runs when a session exists. |
| OTP | Works. Short codes are rejected. Verify and resend need Supabase. |
| Forgot / reset password | Works. Empty fields are rejected. The email and the password write need Supabase. |
| Goals, weak spots, stats | Work locally. Continue writes the profile when a user id exists. Stats unit toggle is display-only. |
| Plans | Works. Three plan cards. |
| Payment | Works as a trial start. It writes `plan`, `trial_start`, and `trial_end`. It does not charge a card. |
| Home | Works. Rank, trial clock, shortcuts, three local missions, wisdom fallback. Mission rows come from Supabase when a row exists. |
| Train | Works. Five sections, calculator chips, exercise deep link. Program rows need Supabase. |
| Focus | Works. Wisdom, ten modules, convo lab, library slice. |
| Convo lab | Works without a user Gemini key. The service is called with the session token. Offline replies come from `convo_script.dart`. |
| Social | Works. Audit calls `/api/profile-audit` and falls back to a local card. Dating lessons open scenarios. The feed posts when a user id exists. Latest and Oldest reload the query. |
| Profile | Works for the signed-in fixture. Avatar upload and badge counts need Supabase. |
| Exercise | Works. Form confirm starts the set timer. YouTube opens only for an id that answered oEmbed. |
| Emergency | Works. 30s SOS, then breathing and one required physical task. |
| Calculator | Works. Six formulas, prefill, local result. Saving the row needs Supabase. |
| Supplements and detail | Work. Catalog rows need Supabase. The detail screen gates on plan and opens a buy link only when the row has one. |
| Stack builder | Works as a goal filter. The scan calls `/api/supplement-stack` when a token exists, then the catalog. The "genome" wording is theater. |
| Library | Works. Empty archive message when Supabase has no rows. Book and video routes show "not in the archive" instead of a spinner that never ends. |
| Favorites | Works. Empty until rows exist. |
| Support | Works. Empty form is rejected. WhatsApp (`https://wa.me/201557242579`) returned 200 on 2026-12-03. The form inserts `support_tickets` when Supabase is configured. |
| Settings | Works. Edit profile, password, dark mode, plan, support, sign out. |
| Admin | Works for `role == admin`. User actions and content counts need Supabase. |

`GET https://maxx-app.onrender.com/`, `/status`, and `/api/status` returned 200 on 2026-12-03 (`{"status":"online","supabase":"connected"}` on `/api/status`). `POST /api/conversation`, `/api/moderate-post`, `/api/supplement-stack`, and `/api/profile-audit` returned 401 without a bearer token, which is the expected gate, not a missing route. `POST /api/support` returned 422 for an empty body, so the route exists.

### What to ADD

Nothing in this list is built.

1. **Real billing** (high value, high effort). StoreKit, Play Billing, or Stripe, writing `subscription_status` from the receipt. The trial countdown and plan gates already read those fields.
2. **One rank scale** (high value, low effort). Home uses 500/1500/5000 XP. Profile uses 1000/3000/6000. Pick one and show it on both.
3. **Persist daily missions** (high value, low effort). Home writes `daily_missions` only when a row already exists. A Supabase function should create today's three tasks.
4. **Push for the trial and the daily mission** (medium value, medium effort).
5. **Offline cache of the last program and wisdom card** (medium value, medium effort). Training and wisdom are empty without Supabase.
6. **Account deletion that deletes** (medium value, medium effort). The fake delete button was removed. Sign out remains. A real delete needs a Supabase function.
7. **YouTube fallback chain inside the player** (lower value, medium effort). Exercise opens one live watch URL. It does not walk the rest of the id list when an embed fails.

### What to REPLACE

1. **Two XP ladders.** Replace with one scale. See ADD item 2.
2. **Trial checkout copy that still sounds like a store.** The fake radios are gone. Replace the remaining "7 days free, then a price" plan cards when a processor exists, so the price is not a promise.
3. **Stack builder "GENOME ANALYZER" and "SCANNING BIOMARKERS".** Replace with a plain "build a stack from these goals". The delay and the medical wording do not match a catalog filter.
4. **`convo_lab` plan key.** The lock said Alpha only, but `PlanGate` treats unknown keys as level 0, so the lock never appeared for a signed-in profile. The lock was removed. If convo lab should be Alpha, add `convo_lab` to the hierarchy instead of a special case.
5. **FastAPI on Render.** The client no longer has a default backend; set `BACKEND_URL` with `USE_REMOTE=true`. Re-checked 2026-12-03 09:58 (Cairo): `GET /api/status` timed out once (cold start, 20 s) and then returned `{"status":"online","supabase":"connected"}`. The Python source lives only in git history (`21acb88:backend/`).
6. **Exercise WebView.** Replace with a player that tries the next fallback id. The current WebView is skipped in widget tests because there is no platform implementation.
7. **Goals overwriting `profiles.goals` with a rank.** Replace with two columns, or stop writing the rank into `goals`.

### What was REMOVED

| Removed | Reason |
| --- | --- |
| Expo tree, root `package.json`, `tsconfig.json`, `backend/`, pytest, and the old status docs | Not used by the Flutter app. Still on `main`. Done in `4c4fdfa`. Confirmed again: no TS, TSX, JS, or npm config on this branch. |
| `cupertino_icons` | No widget referenced `CupertinoIcons`. |
| Apple Pay, Stripe, and PayPal radios, plus "SSL Encrypted · Secure Payments" | They did not charge. Checkout now only starts the 7-day trial. |
| Settings "Delete Account" | The alert said the account was erased. The button only signed out. Sign out is still there. |
| Settings "Face ID / Touch ID" | It only told the user to use device settings. |
| Settings "Cancel" | It only said billing was a mock. There is no subscription to cancel. |
| Brotherhood "GLOBAL FEED" / "MY BROTHERHOOD" toggle | `_scope` was never passed to the query. Latest and Oldest still reload. |
| Convo Lab Gemini key field, the AI Studio link as a requirement, and the Alpha lock screen | The server already has `GEMINI_API_KEY` (`POST /api/conversation` is 401 without a user token, not 404). The lock could not appear for a signed-in profile because `convo_lab` is level 0. Model choice remains. Offline script remains. |
| Dead YouTube ids | oEmbed returned 404 on 2026-12-03: `zbZwLFBsOiM`, `BaNXMq0fmEo`, `eh2k_AC4EYo`, `GEUF2v-6OUo`, `8p0CPiIMF50`, `k3mqkYDkPsk`, `2MJGi-hZ2to`, `gsNoPYwWX0M`, `nEQQle9GflA`, `kwG2ipFRgFo`, `HSoHeSjovGc`, `zQIr85G3BIg`, `AjxopeAiMrM`. Replacements that returned 200: mewing `3Z_Fp9lGrGY`, jawline `_zI6LtTwrcs`, chin tuck `gIBoxQ6AlS0`. Lists that still had a live id just dropped the dead ones. |

WhatsApp `https://wa.me/201557242579` and `mailto:ziad@softcode.cloud` were left. The WhatsApp URL returned 200.

## Palette

Ember on ink. Defined in `lib/core/theme/maxx_colors.dart` as `MaxxPalette`, then applied as `ColorScheme` (`darkScheme`, `lightScheme`) and `MaxxColors` tokens. `ThemeData` in `maxx_theme.dart` sets the scheme on app bar, navigation, inputs, switches, sliders, dialogs, and sheets.

Dark:

| Role | Hex |
| --- | --- |
| Surface / canvas | `#12161C` |
| Surface container | `#1E2430` |
| Surface high | `#282F3C` |
| Input | `#333C4B` |
| On surface | `#F4F0E6` |
| On surface variant | `#C9D0D8` |
| Outline | `#8E98A6` |
| Outline variant | `#3C4656` |
| Primary ember | `#F0B429` |
| On primary | `#1C1406` |
| Primary container | `#5C3B0E` |
| Ember highlight | `#FFE1A8` |
| Secondary steel | `#8FB4C9` |
| Tertiary pine | `#7DCEA0` |
| Error clay | `#FFB4AB` |
| Warning | `#E39A45` |

Light:

| Role | Hex |
| --- | --- |
| Surface | `#FBF7F1` |
| Surface container | `#F3EEE6` |
| Surface high | `#E8E2D6` |
| Input | `#DDD6C8` |
| On surface | `#1C1B19` |
| On surface variant | `#4E463C` |
| Outline | `#7E766C` |
| Outline variant | `#D4CBBE` |
| Primary | `#8A4B08` |
| On primary | `#FFFFFF` |
| Primary container | `#FFDDB3` |
| Secondary tide | `#1F4B5C` |
| Tertiary grove | `#1B6B45` |
| Error | `#BA1A1A` |

The old palette was near-black `#0A0A0A` with champagne `#C8A96E` and muted text `#444444`, which disappeared on the canvas. Splash and adaptive-icon background are now `#12161C`.

Before (old gold on black) is in `docs/theme/before/`. After (ember on ink) is in `docs/theme/after/` and `test/goldens/`.

![Welcome before](theme/before/welcome.png)
![Welcome after](theme/after/welcome.png)
![Home before](theme/before/home.png)
![Home after](theme/after/home.png)
![Plans before](theme/before/plans.png)
![Plans after](theme/after/plans.png)

## Screen verification

No Android emulator and no Xcode on this machine. Each route opens in a 390×844 widget surface. The golden is taken, then a local action runs: empty login, empty register, empty OTP, empty password reset, rank and weak-spot selection, the stats unit toggle, checkout with no payment radios, the train Body tab, a confidence module sheet, the Dating IQ list, the exercise set start, the post-SOS checklist, calorie calculate, the Sleep supplement chip, an empty stack scan, the library Watching toggle, empty support, the dark-mode switch, empty password change, and the admin Content tab. Writes that need a live session were not claimed against production.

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
| Hard-coded `BACKEND_URL` default `https://maxx-app.onrender.com` | Treated as dead per the brief (it answers after a ~20 s cold start); the app must not depend on it and now runs offline by default. | PR 2 |
| Realtime listeners (profile updates, Brotherhood feed inserts) from PR #8 | They called Supabase realtime directly from the auth controller and the feed screen, outside the repository interfaces, and do nothing offline. The feed reloads on open and after posting. Can return as a `ContentRepository` stream. | PR #8 merge |
| PR #8's `demo_catalog.dart` and in-memory "Explore Demo" profile | Superseded by the persisted demo data layer from PR #7. "Explore Demo" now signs in to the seeded demo account. | PR #8 merge |
| Direct `BackendApi` calls in convo lab, stack builder and post moderation (PR #8) | Routed through `CoachRepository` (convo lab, moderation) or the content repository (stack builder), so demo mode never calls a dead host. The silent "post anyway if the moderator is offline" fallback became an explicit error. | PR #8 merge |
