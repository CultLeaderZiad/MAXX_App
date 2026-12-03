# Backend adapters

MAXX runs on **seeded demo data by default**, with no keys and no network. Every screen reads data through two repository interfaces. Each backend is a pair of classes that implement them, and a build-time switch picks the pair.

This page explains how the switch works, what each adapter can do today, and how to finish the **Firebase** adapter (the planned production backend) without touching a single screen.

## How a backend is chosen

`lib/core/config/env.dart` reads the `BACKEND` define:

```dart
enum BackendKind {
  demo,      // default: seeded data on the device
  supabase,  // SUPABASE_URL + SUPABASE_ANON_KEY
  firebase;  // skeleton today

  static BackendKind parse(String value, {bool useRemote = false}) { ... }
}
```

| Command | Backend |
| --- | --- |
| `flutter run` | demo (default) |
| `flutter run --dart-define=BACKEND=supabase --dart-define-from-file=config/remote.json` | Supabase |
| `flutter run --dart-define=BACKEND=firebase` | Firebase skeleton (sign-in says "not connected") |

VS Code has a launch config for each one in `.vscode/launch.json`. The older `USE_REMOTE=true` still selects Supabase.

`backendKindProvider` (`lib/core/state/app_providers.dart`) exposes the choice to Riverpod. The two repository providers switch on it:

```dart
// lib/features/auth/presentation/auth_controller.dart
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return switch (ref.watch(backendKindProvider)) {
    BackendKind.demo => DemoAuthRepository(
      ref.watch(localDatabaseProvider),
      ref.watch(keyValueStoreProvider),
    ),
    BackendKind.supabase => SupabaseAuthRepository(
      ref.watch(supabaseClientProvider),
    ),
    BackendKind.firebase => const FirebaseAuthRepository(),
  };
}
```

`contentRepositoryProvider` in `lib/features/content/data/content_repository.dart` does the same. Because the `switch` is exhaustive, adding a fourth backend makes the compiler point at every place that must handle it.

Tests override the provider to exercise any backend without rebuilding (`test/backend_selection_test.dart`):

```dart
ProviderContainer(overrides: [
  backendKindProvider.overrideWithValue(BackendKind.firebase),
]);
```

## The two interfaces

| Interface | File | What it covers |
| --- | --- | --- |
| `AuthRepository` | `lib/features/auth/data/auth_repository.dart` | sign up, sign in, email code, password reset, current user, auth stream, profile read/write |
| `ContentRepository` | `lib/features/content/data/content_repository.dart` | programs and exercises, wisdom, missions, streaks (incl. NoFap), XP, workouts, supplements, library, favorites, calculators, avatar upload, support, admin |

Rules every adapter follows:

- Auth methods return `null` on success and a typed `AuthFailure` (an `AuthErrorCode` plus a user-facing message) on failure. They never throw for expected failures. `fetchProfile` throws `AuthFailure(AuthErrorCode.banned)` for banned users. See [`AUTH.md`](AUTH.md).
- Rows are `JsonMap` (`Map<String, Object?>`) with the **same field names** in every backend (`full_name`, `onboarding_completed`, `started_at`, ...). Screens parse them with `readString` / `readInt` from `lib/core/network/json_read.dart`, so a new backend only has to return the same keys.
- No adapter may be imported by a screen. Screens only see the interfaces.

## Adapter status

| Adapter | Files | Status |
| --- | --- | --- |
| Demo | `demo_auth_repository.dart`, `demo_content_repository.dart`, `lib/core/data/local_database.dart`, `lib/core/data/demo_seed.dart` | Complete. Used by every test, integration flow and screenshot. |
| Supabase | `supabase_auth_repository.dart`, `supabase_content_repository.dart` | Complete code from the Expo port, kept working. **Not verified** against a live project. Session is stored with `flutter_secure_storage`. |
| Firebase | `firebase_auth_repository.dart`, `firebase_content_repository.dart` | **Skeleton.** Compiles with no Firebase package. Auth calls return "The Firebase backend is not connected yet…"; content reads return empty lists and writes throw `BackendNotConnected`. Each method's doc comment names the Firebase call or collection that replaces it. |

## Finishing the Firebase adapter

Nothing in this repo needs a Firebase project to build. Follow these steps when one exists.

### 1. Create the project and config (outside git)

1. Create a Firebase project and enable **Authentication → Email/Password**, **Cloud Firestore** and **Storage**.
2. Register the Android app `com.ziad.maxxapp` and the iOS app `com.ziad.maxxapp`.
3. Run `dart pub global activate flutterfire_cli` and then `flutterfire configure`.

`flutterfire configure` writes `lib/firebase_options.dart`, `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. These identify the project; they are not secrets in the password sense, but this repo keeps **no project config in git**. Add them to `.gitignore` and generate them in CI from a secret, the same way `config/remote.json` is handled.

### 2. Add the packages

```bash
flutter pub add firebase_core firebase_auth cloud_firestore firebase_storage
```

### 3. Initialise only when selected

In `lib/main.dart`, next to the Supabase block (there is a comment marking the spot):

```dart
if (Env.backend == BackendKind.firebase) {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
```

Then make `FirebaseAuthRepository.isConfigured` return `Firebase.apps.isNotEmpty`.

### 4. Implement the methods

Replace each stub body with the call named in its doc comment. For example:

```dart
@override
Future<AuthFailure?> signIn({required String email, required String password}) async {
  try {
    final result = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (!(result.user?.emailVerified ?? false)) {
      await result.user?.sendEmailVerification();
      return const AuthFailure(AuthErrorCode.emailNotVerified);
    }
    return null;
  } on FirebaseAuthException catch (error) {
    return switch (error.code) {
      'invalid-credential' || 'wrong-password' || 'user-not-found' =>
        const AuthFailure(AuthErrorCode.invalidCredentials),
      'too-many-requests' => const AuthFailure(AuthErrorCode.tooManyAttempts),
      _ => AuthFailure.backend(error.message ?? 'Sign-in failed.'),
    };
  }
}
```

Keep the same rule as the other adapters: map backend errors to an `AuthErrorCode` (screens branch on it), and never swallow an error silently. Google sign-in is covered in [`AUTH.md`](AUTH.md).

### 5. Data model in Firestore

| Demo table / Supabase table | Firestore path |
| --- | --- |
| `profiles` | `users/{uid}` |
| `streaks` | `users/{uid}/streaks/{streak_type}` (`daily`, `nofap`) |
| `workout_completions` | `users/{uid}/workouts/{id}` |
| `xp_log` | `users/{uid}/xp_log/{id}` (+ `FieldValue.increment` on `users/{uid}.xp`) |
| `daily_missions` | `users/{uid}/daily_missions/{yyyy-mm-dd}` |
| `favorites`, `wisdom_favorites`, `calculator_results`, `supplement_stacks`, `badges`, `notifications` | `users/{uid}/<same name>/{id}` |
| `programs`, `exercises`, `guides`, `wisdom_cards`, `mentors` | top-level, read-only for users |
| `supplement_catalog`, `library_books`, `library_videos`, `library_creators` | top-level `supplements`, `books`, `videos`, `creators`, read-only for users |
| `support_tickets` | top-level, create-only for users |
| `admin_logs` | top-level, admin-only |

Starting security rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {
    function signedIn() { return request.auth != null; }
    function isAdmin() {
      return signedIn() &&
        get(/databases/$(db)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    match /users/{uid} {
      allow read: if request.auth.uid == uid || isAdmin();
      allow update: if request.auth.uid == uid
        && !request.resource.data.diff(resource.data).affectedKeys()
             .hasAny(['role', 'banned', 'plan', 'xp', 'subscription_status',
                     'trial_start', 'trial_end', 'plan_source']);
      allow create: if request.auth.uid == uid;
      match /{sub=**} { allow read, write: if request.auth.uid == uid; }
    }
    match /{content}/{id} {
      allow read: if signedIn() && content in
        ['programs', 'exercises', 'guides', 'wisdom_cards', 'mentors',
         'supplements', 'books', 'videos', 'creators'];
      allow write: if isAdmin();
    }
    match /support_tickets/{id} { allow create: if signedIn(); allow read: if isAdmin(); }
    match /admin_logs/{id} { allow read, write: if isAdmin(); }
  }
}
```

`plan`, the trial fields, `subscription_status` and `xp` are server-owned in these rules. Grant them from Cloud Functions so a user cannot edit their own plan or extend their trial: a `startTrial` callable function, the payment webhooks (see `docs/PAYMENTS.md`, "Free trial and plan gating"), and an XP function. Then swap `ProfileSubscriptionRepository` for one that calls `startTrial`.

### 6. Email codes vs links

The demo and Supabase flows use a 6-digit email code (`/otp`). Firebase Auth verifies email with a **link**. You can either:

- keep `/otp` and issue codes from a Cloud Function, or
- after sign-up, show a "check your inbox" screen, then call `currentUser.reload()` and read `emailVerified`.

`FirebaseAuthRepository.verifyOtp` documents both options.

### 7. Test it

- Run against the **Firebase Emulator Suite** (`firebase emulators:start`) with `FirebaseAuth.instance.useAuthEmulator('localhost', 9099)` and `FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080)` in debug builds.
- Extend `test/backend_selection_test.dart`. The integration flows in `integration_test/` run unchanged against any backend that seeds the same demo content.

### 8. Seed content

Export `demoSeed()` (`lib/core/data/demo_seed.dart`) to Firestore once, with a small admin script or the emulator import, so the remote app starts with the same programs, library and supplements as the demo.

## Removing Supabase later

When Firebase is live, delete the two `supabase_*_repository.dart` files, `SecureSessionStorage`, the Supabase block in `main.dart`, `supabaseClientProvider` and the `supabase_flutter` dependency. Then remove `BackendKind.supabase`; the exhaustive `switch` statements will list every remaining reference.
