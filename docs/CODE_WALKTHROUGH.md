# Code walkthrough

A guided tour of the MAXX Flutter app, from "what runs first" to the patterns an experienced Flutter developer will want to check. Every snippet below is copied from the repo; paths are relative to the repo root.

**How to read it**
- **New to Flutter?** Read sections 1 to 5 in order, with the files open next to you.
- **Know Flutter already?** Skim the map, then jump to Riverpod (3), the data layer (4) and tests (7).

## 0. Map of the repo

```
lib/
  main.dart                 app start: plugins, storage, ProviderScope
  app.dart                  MaterialApp.router, theme, the premium dialog
  core/
    config/env.dart         build-time settings (--dart-define), BackendKind
    time/clock.dart         Clock (system / fake) and the once-a-minute tick
    router/app_router.dart  every route, plus the sign-in / onboarding redirect
    state/app_providers.dart app-wide providers (storage, backend, theme)
    data/                   LocalDatabase (demo store) and demoSeed()
    storage/                key-value store and secure session storage
    theme/                  colours, radii, ThemeData, context.maxx
    widgets/                shared widgets (buttons, page frame, CoverArt)
    catalog/catalog.dart    fixed copy and option lists
    network/json_read.dart  safe readers for JSON maps (readString, readInt)
    errors/                 BackendNotConnected
  features/<name>/
    domain/                 pure Dart rules, unit-tested (no Flutter)
    data/                   repositories: demo, Supabase, Firebase skeleton
    presentation/           screens and their widgets
test/                       unit and widget tests
integration_test/           whole-app flows on the headless test device
tool/screenshots/           screenshot capture (goldens) for the README
tool/verify_links.sh        checks every external link in the content
docs/                       this file, backend, payments, migration plan
```

The `features/` folders all use the same three layers. When you look for something, ask whether it is a rule (`domain`), data (`data`) or something on screen (`presentation`).

## 1. App start: `lib/main.dart`

`main()` runs once. It prepares the plugins, picks storage, and hands everything to Riverpod's `ProviderScope`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  SupabaseClient? client;
  // Firebase: call `await Firebase.initializeApp(...)` here once the
  // firebase_core package and the platform config files are added.
  if (Env.supabaseEnabled) {
    await Supabase.initialize(...);
    client = Supabase.instance.client;
  }
  ...
  runApp(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(PrefsStore(prefs)),
        if (client != null) supabaseClientProvider.overrideWithValue(client),
      ],
      child: const MaxxApp(),
    ),
  );
}
```

Things to notice:

- **`ensureInitialized()`** must come before any plugin call (`SharedPreferences`, orientation).
- **Overrides.** `keyValueStoreProvider` defaults to an in-memory store (see section 3). In the real app it is overridden with `SharedPreferences`; tests keep the memory store, so every test starts clean. This is the main trick that makes the app testable.
- **No backend needed.** Supabase only starts when `Env.supabaseEnabled` is true, which requires `--dart-define=BACKEND=supabase` plus keys. By default nothing remote starts.
- **`ErrorWidget.builder`** replaces Flutter's red error box with a calm message in release builds.

`lib/app.dart` builds `MaterialApp.router` with the theme the user chose and the router from `appRouterProvider`. It also listens to `premiumPromptProvider` and shows the "Premium" dialog whenever any screen asks for it:

```dart
final choice = ref.watch(themeControllerProvider);
final router = ref.watch(appRouterProvider);
...
return MaterialApp.router(
  title: 'MAXX',
  debugShowCheckedModeBanner: false,
  theme: maxxThemeData(colors),
  routerConfig: router,
);
```

### Build-time settings: `lib/core/config/env.dart`

Settings come from `--dart-define` (or `--dart-define-from-file=config/remote.json`), read with `String.fromEnvironment`. They are compile-time constants, so a release build cannot be reconfigured at run time and no `.env` file ships in the app. `BACKEND` picks the data layer:

```dart
enum BackendKind { demo, supabase, firebase }
```

## 2. Routing: `lib/core/router/app_router.dart`

The app uses [go_router](https://pub.dev/packages/go_router). Every screen has a path (`/home`, `/exercise?id=...`) and one `redirect` function guards all of them:

```dart
redirect: (context, state) {
  final auth = ref.read(authControllerProvider);
  final path = state.uri.path;
  final isPublic = _public.contains(path);
  final isOnboarding = _onboarding.contains(path);
  final isReset = path == '/reset-password';
  if (!auth.isSignedIn && !isPublic && !isReset) return '/';
  if (!auth.isSignedIn) return null;
  if (auth.loading && auth.profile == null) return null;
  if (isReset) return null;
  final done = auth.profile?.onboardingCompleted ?? false;
  if (!done && !isOnboarding) return '/goals';
  if (done && (isPublic || _onboardingSteps.contains(path))) return '/home';
  final access = ref.read(entitlementProvider);
  if (done && access.needsPlan && !_openWithoutPlan(path)) {
    return _planRoute(access);
  }
  return null;
},
```

Read it top to bottom:

1. Signed out and the page is private? Go to the welcome page.
2. Signed in but onboarding is not finished? Go to `/goals`.
3. Finished, but trying to open login or an onboarding step? Go home.
4. No active plan or trial (never picked one, or the trial ran out)? Go to the plan picker, or to checkout when a trial has expired. Settings, support and the SOS page stay open.
5. Returning `null` means "stay where you asked to go".

The router also listens to `entitlementProvider`, so when a trial runs out it re-runs the redirect by itself. Gated routes are wrapped in `FeatureGate` (section 5b).

`refreshListenable` re-runs the redirect whenever the auth state changes. The router listens to `authControllerProvider` and bumps a `ValueNotifier`, so signing in or out moves you to the right page without any screen calling `go()`.

**Tabs.** The five tabs (Home, Train, Mind, Track, Profile) are a `StatefulShellRoute.indexedStack`. Each tab keeps its own navigation stack and scroll position when you switch away. `MainShell` (`lib/features/shell/presentation/main_shell.dart`) draws the bottom bar.

**Passing data.** Most routes take query parameters (`/exercise?id=ex-squat&name=Squat&...`), which survive restarts and deep links. A few detail pages take an object through `extra` (`/supplement-detail`).

## 3. State with Riverpod: `lib/core/state/app_providers.dart`

[Riverpod](https://riverpod.dev) holds app state outside the widget tree. A *provider* is a function that builds a value; widgets `watch` it and rebuild when it changes. The project uses code generation: you write an annotated function and `dart run build_runner build -d` writes the `*.g.dart` file next to it.

```dart
@Riverpod(keepAlive: true)
KeyValueStore keyValueStore(Ref ref) => MemoryStore();

/// The backend chosen at build time (`--dart-define=BACKEND=...`).
@Riverpod(keepAlive: true)
BackendKind backendKind(Ref ref) => Env.backend;

/// On-device database behind every demo repository.
@Riverpod(keepAlive: true)
LocalDatabase localDatabase(Ref ref) {
  return LocalDatabase.open(ref.watch(keyValueStoreProvider), seed: demoSeed);
}
```

- **`keepAlive: true`** keeps the value for the whole app session. Without it, a provider is disposed when no widget watches it.
- **Providers depend on providers.** `localDatabase` watches `keyValueStore`, so overriding the store in `main.dart` (or in a test) changes the database underneath every screen.
- **Classes for state that changes.** `ThemeController` extends the generated `_$ThemeController`. `build()` returns the first value; assigning `state = next` notifies every watcher.

The four ways you will see providers used:

| Call | Where | Meaning |
| --- | --- | --- |
| `ref.watch(p)` | in `build` | Read and rebuild when it changes. |
| `ref.read(p)` | in callbacks (`onPressed`) | Read once, no rebuild. |
| `ref.listen(p, ...)` | in `build` or providers | Run a side effect on change (`app.dart` shows dialogs this way). |
| `ref.read(p.notifier).method()` | in callbacks | Call a method on a class provider (`.toggle()`, `.signIn()`). |

**Auth state.** `AuthController` (`lib/features/auth/presentation/auth_controller.dart`) exposes an immutable `AuthSnapshot` (user id, email, profile, loading). It subscribes to `repo.authChanges()` and reloads the profile when a user signs in. Screens read `ref.watch(authControllerProvider).profile`.

## 4. Data layer and demo mode

### Repositories: one interface, several implementations

Screens never talk to a database directly. They call a repository interface:

- `AuthRepository` (`lib/features/auth/data/auth_repository.dart`): sign in, sign up, codes, profile.
- `ContentRepository` (`lib/features/content/data/content_repository.dart`): programs, exercises, library, supplements, streaks, favorites, admin.

A provider picks the implementation from `BACKEND`, and the `switch` is exhaustive, so adding a `BackendKind` will not compile until every repository handles it:

```dart
@Riverpod(keepAlive: true)
ContentRepository contentRepository(Ref ref) {
  return switch (ref.watch(backendKindProvider)) {
    BackendKind.demo => DemoContentRepository(ref.watch(localDatabaseProvider)),
    BackendKind.supabase => SupabaseContentRepository(
      ref.watch(supabaseClientProvider),
    ),
    BackendKind.firebase => const FirebaseContentRepository(),
  };
}
```

| Implementation | Status |
| --- | --- |
| `Demo*Repository` | Default. Works fully offline on `LocalDatabase`. |
| `Supabase*Repository` | Wired to the original Supabase tables; needs keys at build time. |
| `Firebase*Repository` | Skeleton. Every method's doc comment says which Firebase call replaces it; see `docs/BACKEND_ADAPTERS.md`. |

### `LocalDatabase` (`lib/core/data/local_database.dart`)

A tiny table store: a map of table name → list of JSON rows, saved as one JSON document after every write.

```dart
/// Returns copies of every row in [table] that matches [where].
List<JsonMap> select(String table, [bool Function(JsonMap row)? where]) {
  final rows = _tables[table] ?? const <JsonMap>[];
  return [
    for (final row in rows)
      if (where == null || where(row)) Map.of(row),
  ];
}
```

- It returns **copies** (`Map.of`), so a screen can never change stored data by accident.
- On first launch it is filled from `demoSeed()` (`lib/core/data/demo_seed.dart`). The seed holds the demo account, programs, exercises with verified videos, books, podcasts, supplements with product links, and a 9-day NoFap streak.
- `storageKey` carries a version (`maxx_demo_db_v2`). Bump it when the seed changes, and demo installs start fresh.

The demo login is `demo@maxx.app` / `MaxxDemo1!`, and the email code is `123456`. The login screen shows an **OFFLINE DEMO** card with a "Use demo account" button.

### A demo repository method

`DemoContentRepository.saveStreak` is an "upsert": update the row if it exists, otherwise insert it.

```dart
@override
Future<void> saveStreak(String userId, String type, JsonMap values) async {
  bool match(JsonMap row) =>
      row['user_id'] == userId && row['streak_type'] == type;
  final changed = await _db.update('streaks', values, match);
  if (changed == 0) {
    await _db.insert('streaks', {
      'user_id': userId,
      'streak_type': type,
      ...values,
    });
  }
}
```

The Supabase version does the same with `.upsert(..., onConflict: 'user_id,streak_type')`. Same interface, so the screen does not care which one runs.

## 5. One screen end to end: Track → NoFap streak

Follow one feature from rule to pixels.

**Rule (pure Dart):** `lib/features/track/domain/habit_streak.dart`. `HabitStreak` counts calendar days since a start date and knows the milestones. It has no Flutter import, so it is trivial to test:

```dart
/// Whole calendar days since the start; 0 on the first day.
int daysAt(DateTime now) {
  final start = startedAt;
  if (start == null) return 0;
  final days = _day(now).difference(_day(start)).inDays;
  return max(0, days);
}

/// The row to save when starting (or starting over) on [now]. The best run
/// is kept.
JsonMap restartRow(DateTime now) => {
  'started_at': _day(now).toIso8601String(),
  'longest_streak': bestAt(now),
};
```

**Data:** `repo.streak(userId, 'nofap')` reads the row, and `repo.saveStreak(...)` writes it (section 4).

**Screen:** `lib/features/track/presentation/track_screen.dart`. A `ConsumerStatefulWidget` loads everything once, keeps loading and error state, and turns the row into a `HabitStreak`:

```dart
Future<void> _load() async {
  final userId = ref.read(authControllerProvider).userId;
  if (userId == null) return;
  final repo = ref.read(contentRepositoryProvider);
  try {
    final nofap = await repo.streak(userId, 'nofap');
    ...
    setState(() {
      _nofap = HabitStreak.fromRow(nofap);
      ...
      _loading = false;
    });
  } on Exception catch (error) {
    ...
  }
}
```

**Action:** "START OVER" asks for confirmation, saves `restartRow`, then reloads:

```dart
await ref
    .read(contentRepositoryProvider)
    .saveStreak(userId, 'nofap', _nofap.restartRow(DateTime.now()));
await _load();
```

**Tests at each layer:**

- `test/habit_streak_test.dart` checks the rules, for example "counts calendar days, not 24-hour blocks".
- `test/demo_data_test.dart` checks that the demo repository stores the streak.
- `integration_test/core_flows_test.dart` taps through the real app:

```dart
await signInWithDemo(tester);
await tapText(tester, 'Track');
expect(find.text('NOFAP STREAK'), findsOneWidget);
expect(find.text('9 days'), findsOneWidget);
await tapText(tester, 'START OVER');
await tapText(tester, 'Start over');
expect(find.text('0 days'), findsOneWidget);
```

Every feature follows this shape. Supplements, for example, use `supplementMatches` (rule), `catalog()` (data), and `SupplementsScreen` / `SupplementCard` (screen), tested in `test/content_links_test.dart`.

## 5b. Free trial and plan gating

Prices and the trial length live in `lib/features/plans/domain/plan_config.dart` (`PlanConfig.offers`: GRIND $9.99, ALPHA $19.99, SIGMA $35). Screens read `offer.price` / `offer.pricePerPeriod`; there are no price literals elsewhere in `lib/`.

Who can open what is decided in **one file**: `lib/features/plans/domain/entitlements.dart`. Each `Feature` names the lowest `PlanTier` that unlocks it:

```dart
enum Feature {
  homeWorkouts('Home workout programs, no gym needed', PlanTier.grind),
  calculators('Body calculators by weight and goal', PlanTier.grind),
  tracking('Streak and NoFap tracker', PlanTier.grind),
  dailyWisdom('Daily wisdom and missions', PlanTier.grind),
  books('Mind library: books', PlanTier.grind),
  fullLibrary('Full mind library: videos and podcasts', PlanTier.alpha),
  confidenceModules('Confidence modules', PlanTier.alpha),
  supplementGuide('Supplement guide', PlanTier.alpha),
  stackBuilder('Supplement stack builder', PlanTier.sigma),
  premiumPrograms('All premium programs and early access', PlanTier.sigma);
  ...
}
```

`Entitlement.of(profile, now)` turns the profile (`plan`, `subscription_status`, `trial_end`, `role`) and the current time into a state: `none`, `trialing`, `active` or `expired`. It is pure Dart, so the tests pass any `now`:

```dart
clock.advance(const Duration(days: 6, hours: 23, minutes: 59));
expect((await access()).isTrialing, isTrue);
clock.advance(const Duration(minutes: 1));
expect((await access()).state, AccessState.expired);
```

How the pieces fit:

| Piece | File | Role |
| --- | --- | --- |
| `clockProvider`, `clockTickProvider` | `core/time/clock.dart` | "Now" (a `FakeClock` in tests) and a once-a-minute tick. |
| `entitlementProvider` | `plans/presentation/entitlement.dart` | Recomputes access on every profile change or tick. |
| `SubscriptionRepository` | `plans/data/subscription_repository.dart` | `startTrial` and `activateDemoPlan`. Today they write profile fields; in production a server function and the payment webhooks do. |
| `FeatureGate` / `LockedFeature` | `plans/presentation/entitlement.dart` | Wraps gated routes and shows a lock card with an Upgrade button instead of a broken page. |
| `PlanStatusCard` | same | The trial countdown ("4d 13h left"), "ALPHA PLAN ACTIVE" or "ADMIN ACCESS", on Home, Profile, Settings and Plans. |
| Router redirect | `core/router/app_router.dart` | No active plan → `/plans`, or `/payment?…&expired=1` after a trial. |

The end-to-end test, `integration_test/trial_flow_test.dart`, overrides the clock and walks the whole path:

```dart
final clock = FakeClock(DateTime.utc(2026, 12, 3, 9));
await launchApp(tester, overrides: [clockProvider.overrideWithValue(clock)]);
...
clock.advance(const Duration(days: 4));
container.read(clockTickProvider.notifier).bump();
await settle(tester);
expect(find.text('Your free trial has ended. Choose a plan to keep going.'),
    findsOneWidget);
```

Demo activation is client-side and only for the offline demo. Real access must be granted on the server by payment webhooks; see `docs/PAYMENTS.md`.

## 6. UI building blocks

- **Theme:** `lib/core/theme/`. `MaxxColors.dark` and `MaxxColors.light` hold every colour; `context.maxx` returns the active set, so widgets write `color: context.maxx.gold` instead of hard-coding colours.
- **Shared widgets:** `lib/core/widgets/maxx_widgets.dart` (`MaxxPage`, `MaxxButton`, `MaxxField`, `BadgeChip`, `EmptyState`, `showMaxxAlert`) and `media_widgets.dart` (`CoverArt`, a designed placeholder that is also the fallback when a thumbnail fails, and `PlayBadge`).
- **Imports:** Material widgets come from `package:material_ui/material_ui.dart`. In this Flutter version, `package:flutter/material.dart` is deprecated in favour of that package.
- **Videos:** the exercise screen shows a thumbnail first and builds the YouTube web view only after a tap. That keeps screens fast and lets tests and screenshots run, since a web view cannot render on the test device.
- **Payments:** `lib/features/payments/` puts a `PaymentProvider` interface in front of hosted checkout (Whop, PayPal); see `docs/PAYMENTS.md`.

## 7. Tests and CI

| Command | What it runs |
| --- | --- |
| `flutter test` | Everything in `test/`: domain rules, repositories against the demo database, widgets, content rules. Seconds. |
| `flutter test -d flutter-tester integration_test` | Full app flows on the headless test device (no emulator): demo sign-in, auth (validation, email code, forgot password, session restore, Google demo), training, mind library, NoFap tracker, settings, and the trial flow (sign-up → plan → countdown → expiry → checkout → everything unlocked). About 2 minutes. |
| `tool/screenshots/capture.sh` | Renders every screen with real fonts to `docs/screenshots/*.png`. |
| `tool/verify_links.sh` | Checks every external link and YouTube id (needs network; not in CI). |

The integration harness (`integration_test/harness.dart`) drives the real `MaxxApp`. Each test gets a fresh in-memory store, so it starts from the seed:

```dart
Future<void> signInWithDemo(WidgetTester tester) async {
  await launchApp(tester);
  await tapText(tester, 'I ALREADY HAVE AN ACCOUNT');
  await tapText(tester, 'USE DEMO ACCOUNT');
  expect(find.textContaining('OFFLINE DEMO'), findsOneWidget);
  await tapText(tester, 'SIGN IN');
  expect(find.text('MISSION CONTROL'), findsOneWidget);
}
```

`tapText` scrolls lazy lists until the text is built (`scrollUntilVisible`), because `ListView` only builds visible rows.

**CI** (`.github/workflows/flutter.yml`) runs on every pull request and on `main`:

1. *Format, analyze, test*: `dart format --set-exit-if-changed`, `flutter analyze` (very_good_analysis with strict casts, inference and raw types), unit tests, then integration tests.
2. *Build debug APK*: Java 17, `flutter build apk --debug`, uploaded as the `maxx-debug-apk` artifact for 7 days.

A PR is merged only when both jobs are green.

## 8. Everyday tasks

| Task | Steps |
| --- | --- |
| Run the app | `flutter run` (offline demo). For Supabase: `flutter run --dart-define-from-file=config/remote.json`. |
| Add a screen | Widget in `features/<x>/presentation/`, a `GoRoute` in `app_router.dart`, a test. Private pages are protected by the redirect automatically. |
| Add a provider | Annotate with `@riverpod`, add `part '<file>.g.dart';`, run `dart run build_runner build -d`. |
| Add data | Add a method to the repository interface; the compiler then lists every implementation (demo, Supabase, Firebase) to update. Seed demo rows in `demo_seed.dart` and bump `LocalDatabase.storageKey`. |
| Add content links | Add them to the seed, run `tool/verify_links.sh`, log removals in `docs/MIGRATION_PLAN.md`. |
| Update screenshots | `tool/screenshots/capture.sh`. |

## 9. For experienced readers: design choices and trade-offs

- **The repository seam over a backend SDK.** Supabase, the demo store and Firebase sit behind the same interface. `BackendNotConnected` makes a half-wired backend fail loudly instead of returning fake data.
- **JSON maps over generated models** for content rows (`JsonMap` + `readString` / `readInt`). This keeps the three backends' row shapes flexible while the schema is still moving. Typed models (`Profile`, `AuthUser`, `HabitStreak`) are used where logic depends on the fields. Moving content to `freezed` models is a reasonable next step once the backend is chosen.
- **Compile-time configuration** (`--dart-define`): nothing secret ships in the repo, and each build is explicit about its backend and payment links.
- **Entitlements are server-side in production.** In remote mode the app never grants a plan after checkout; a provider webhook must (see `docs/PAYMENTS.md`). Only demo mode writes the trial and plan locally, behind `SubscriptionRepository`, so moving that to a server function does not touch any screen.
- **Known gaps** are listed honestly in `docs/MIGRATION_PLAN.md`: no live backend has been exercised in CI, no physical-device or iOS run, and video playback is only checked through YouTube oEmbed.
