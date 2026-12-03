# MAXX Flutter migration plan

Owner: Ziad Sabry. This document is the Phase 1 analysis of the Expo/TypeScript client and the FastAPI backend, plus the decisions for the Dart rebuild. On `flutter-rebuild` the repository root **is** the Flutter app. The TypeScript client, the Python API, and the old status notes stay on `main`.

## Where the Flutter app lives

`pubspec.yaml`, `lib/`, `android/`, `ios/`, and `test/` are at the repository root on this branch.

- The Expo tree (`frontend/`), root `package.json`, `tsconfig.json`, and `backend/` were removed from `flutter-rebuild` so GitHub language stats read Dart. They are still on `main` and in git history.
- `.gitattributes` marks `android/**`, `ios/**`, images, and fonts as vendored, and turns off Linguist detection for Markdown and YAML, so the language bar is the Dart in `lib/` and `test/`.
- `android/` and `ios/` use application id / bundle id `com.ziad.maxxapp` and display name MAXX. They do **not** copy EAS signing, provisioning profiles, or upload keystores. Debug builds use Flutter's debug keystore only. The release build type still points at the debug signing config that the Flutter template ships. No keystore was created.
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

No values belong in git. Flutter reads `--dart-define` (names only):

| Flutter define | Expo / backend name |
| --- | --- |
| `SUPABASE_URL` | `EXPO_PUBLIC_SUPABASE_URL` (client), `SUPABASE_URL` (server) |
| `SUPABASE_ANON_KEY` | `EXPO_PUBLIC_SUPABASE_ANON_KEY` |
| `BACKEND_URL` | `EXPO_PUBLIC_BACKEND_URL` (code default host is `https://maxx-app.onrender.com` in `frontend/lib/api.ts`) |

Server-only, never shipped in the app: `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_JWT_SECRET`, `GEMINI_API_KEY`, `PORT`. `dev_tst_server.py` also reads `ADMIN_EMAIL`. `HANDOFF_STATUS.md` mentions `MONGO_URL` and `JWT_SECRET`; current `server.py` does not.

Run:

```bash
flutter run \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=... \
  --dart-define=BACKEND_URL=...
```

Without the Supabase defines the UI still opens and auth actions return a configuration error. That is what the widget tests use.

## Secrets review

No `.env`, service-role key, anon key, Gemini key, or signing keystore is committed. Checked by filename and by scanning tracked source for token-shaped strings.

Flagged, not secret keys:

- `HANDOFF_STATUS.md` contains a Supabase project hostname. It is not a key. Do not copy it into the client; use `SUPABASE_URL`.
- `tests/test_full_flow.py` and `tests/test_user_progress.py` hardcode a test password. Path only; the value is not repeated here.
- `dev_tst_server.py` has a default for `ADMIN_EMAIL` (a personal address). Prefer the env var with no default.
- `frontend/app/exercise.tsx` has public storage object URLs. Those are not credentials.
- `frontend/app.json` on `main` has a public EAS project id. It is not on this branch.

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

These stay out because the Expo screen does not perform them, or this machine cannot build them:

- EAS Update / OTA (`expo-updates`, `frontend/eas.json`, `frontend/app.json` on `main`). Those files are not on this branch, and they were not edited on `main`.
- A live Apple Pay, Stripe, or PayPal charge. `payment.tsx` only writes the trial fields.
- Device biometric enrollment. Settings shows "Configure in your device settings."
- A server delete-account endpoint. The button signs the user out after the erasure alert.
- `frontend/app/+html.tsx` (Expo web document).
- The Python API itself. Client calls are ported. `server.py` was not changed.
- An iOS binary. Linux has no Xcode. `ios/` is present with bundle id `com.ziad.maxxapp`.

Profile, brotherhood, and the auth profile listener subscribe when Supabase is configured. The stack builder calls `POST /api/supplement-stack` and falls back to the catalog filter.

## Parity checklist

Status is functional parity with the TSX file: same actions, validation, and writes. The UI uses the same dark/gold palette, Cinzel, and Inter.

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
| `frontend/app/payment.tsx` | same file | Ported. Mock methods, trial start and end. |
| `frontend/app/nofap.tsx` | `RetentionScreen` in the plans file | Ported. |
| `frontend/app/(tabs)/_layout.tsx` | `lib/features/shell/presentation/main_shell.dart` | Ported. |
| `frontend/app/(tabs)/index.tsx` | `lib/features/home/presentation/home_screen.dart` | Ported. Ticking trial clock, missions, wisdom, shortcuts. |
| `frontend/app/(tabs)/train.tsx` | `lib/features/train/presentation/train_screen.dart` | Ported. Five sections, locks, calculators, exercise deep link. |
| `frontend/app/(tabs)/focus.tsx` | `lib/features/focus/presentation/focus_screen.dart`, `convo_lab_view.dart` | Ported. Wisdom, modules, 28 scenarios, API key gate, greeting, image, simulated voice. |
| `frontend/app/(tabs)/social.tsx` | `lib/features/social/presentation/social_screen.dart` | Ported. Audit, lessons, scopes, image, respect, moderate-post, insert channel. |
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
| `frontend/src/constants/theme.ts` | `lib/core/theme/maxx_colors.dart` | Ported. |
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


## Features we could ADD

Ranked for Ziad. Nothing in this list is built yet.

1. **Real billing** (high value, high effort). Replace the mock checkout with StoreKit and Play Billing, or Stripe, and write `subscription_status` from the receipt. The trial countdown and plan gates already read those fields.
2. **One rank scale** (high value, low effort). Home uses 500/1500/5000 XP and profile uses 1000/3000/6000. Pick one and show it on both screens.
3. **Persist daily missions** (high value, low effort). The home screen writes `daily_missions` when a row exists. Add a server or Supabase function that creates today's three tasks so a new account is not stuck on the local defaults.
4. **Push notifications for the trial and the daily mission** (medium value, medium effort). The countdown and mission list are the habit loop. A morning reminder is the missing piece.
5. **Offline cache of the last training program and wisdom card** (medium value, medium effort). The app is empty without Supabase. A small on-device cache would keep yesterday's workout usable on a bad connection.
6. **Account deletion that actually deletes** (medium value, medium effort). Settings only signs out. A Supabase edge function should delete the auth user and profile.
7. **In-app YouTube player with the fallback id list** (lower value, medium effort). Exercise already opens the watch URL in a WebView. Chaining the ids in `youtube_catalog.dart` when embed fails would match the old HTML player more closely.

## What should be REMOVED

Proposals only. Nothing below was deleted as a product feature.

1. **`dev_tst_server.py` and the Python pytest suite** (removed from this branch, still on `main`). They duplicated `backend/server.py` and hardcoded a test password. The FastAPI service on `main` is the API to keep.
2. **The Expo tree** (`frontend/`, root `package.json`, `tsconfig.json`). Removed from `flutter-rebuild`. It remains on `main` until Ziad says that history is enough.
3. **Client-supplied Gemini key in Convo Lab.** The server already has `GEMINI_API_KEY`. Asking every member for a key is a broken onboarding step. Recommend dropping the key field and keeping the model choice.
4. **Two plan gate implementations in the old app** (`hooks/usePlan.ts` and `context/PlanContext.tsx`). The Flutter app keeps only `PlanGate`. Do not bring `PlanContext` back.
5. **`frontend/src/services/api.ts`.** It duplicated `lib/api.ts` and threw if `EXPO_PUBLIC_BACKEND_URL` was missing. One client is enough.
6. **Mock payment methods as if they charge.** Keep the trial start, and remove the Apple Pay / Stripe / PayPal radios until a processor exists. They imply a charge the app does not make.
7. **Face ID row.** It only tells the user to use device settings. Remove it until `local_auth` is actually wired.
8. **Brotherhood feed scope toggle.** The Expo query never filtered on it. Either filter posts or remove the control.
9. **Stale status docs** (`HANDOFF_STATUS.md`, `PROJECT_STATUS.md`, `DEEP_AUDIT.md`). They describe Mongo JWT auth that `server.py` no longer uses. They were removed from this branch. Do not copy them forward.

## Screen verification

No Android emulator and no Xcode on this machine. Each route was opened in a 390×844 widget surface (`flutter test`), its marker text was asserted, and a golden PNG was written to `test/goldens/`. Local actions that do not need Supabase or the API were tapped after the screenshot: empty login, empty register, empty OTP, empty password reset, rank and weak-spot selection, the stats unit toggle, Stripe on checkout, the train Body tab, a confidence module sheet, the Dating IQ list, the exercise set start, the post-SOS checklist, calorie calculate, the Sleep supplement chip, an empty stack scan, the library Watching toggle, empty support, the dark-mode switch, empty password change, and the admin Content tab. Screens whose main write needs a live session (posting, saving a profile, charging a card, loading a library row) open and show their empty or loading state. They were not claimed against a live backend.

Commands that passed on this machine after the move to the repository root: `flutter analyze` (no issues), `flutter test` (53 tests), `flutter build apk --debug` (`build/app/outputs/flutter-apk/app-debug.apk`). iOS was not built.

## Open questions for Ziad

1. Is the live API `https://maxx-app.onrender.com` (`frontend/lib/api.ts`) or the Railway host in `HANDOFF_STATUS.md`?
2. Should `profiles.goals` stay a rank (`Beginner`…) or the registration fitness-goal ids? Today the goals screen overwrites the latter.
3. Which XP ladder is real, home (500/1500/5000) or profile (1000/3000/6000)?
4. Should convo lab keep accepting a user-supplied Gemini key, or only the server `GEMINI_API_KEY`?
5. The Expo tree is off `flutter-rebuild` and still on `main`. Should `main` stay the Expo archive?
6. Is `com.ziad.maxxapp` still the store id the Flutter app should ship with, and who holds the release keystore? None is in this repo, and none was created.
