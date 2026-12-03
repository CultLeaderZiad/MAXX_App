# Authentication

Every auth flow works offline in demo mode. The same screens and controller run against Supabase today and Firebase later, because they only talk to the `AuthRepository` interface.

## Flows

| Flow | Screens | What happens |
| --- | --- | --- |
| Sign up | `/register` (5 steps) → `/otp?mode=signup` | Creates an **unverified** account and sends a 6-digit code. The session starts only after the code is accepted. New accounts have no plan; the free trial starts when they pick one. |
| Email verification | `/otp` | 6 digits. Five wrong codes lock the code until **Resend**. |
| Sign in | `/login` | Email + password. An unverified account is sent back to `/otp` with a fresh code. |
| Continue with Google | `/login`, `/register` step 1 | Signs in with a Google account, creating it on first use (already verified, no password). |
| Forgot password | `/forgot-password` → `/otp?mode=recovery` → `/reset-password` | Same answer whether or not the email exists (no account discovery). After the new password is saved the user signs in again. |
| Change password | Settings → Change password | Checks the current password first, then the new-password rule. |
| Sign out | Settings → SIGN OUT | Clears the stored session and the Google account. |
| Session restore | App start | The session is read from storage, so a restart keeps the user signed in. |

## Validation and errors

- `lib/features/auth/domain/auth_validation.dart` (`AuthValidation`) holds the rules: valid email, name of 2+ characters, password of 8+ characters with a letter and a number (demo mode: 6+ characters, see below), 6-digit code. `AuthController` checks them before any backend call; repositories check again.
- Errors are typed: every call returns `AuthFailure?` with an `AuthErrorCode` (`invalidCredentials`, `emailInUse`, `emailNotVerified`, `invalidCode`, `tooManyAttempts`, `wrongCurrentPassword`, `banned`, `cancelled`, `googleUnavailable`, `notConfigured`, …). Screens branch on the code, never on message text, and show `failure.message`.

## Demo mode

- Demo account: `demo@maxx.app` / `MaxxDemo1!` (the login screen has a **USE DEMO ACCOUNT** button).
- Every verification code is `123456`.
- **Demo policy** (`lib/core/config/demo_policy.dart`, `DemoPolicy`): in demo mode **only**, (1) a password of 6+ characters is accepted, so `123456` works for sign-up, sign-in and reset, and (2) every account created in the demo (email sign-up and the Google demo account) is an **admin**: every screen unlocked, admin console visible, no trial or plan gate. Example: sign up `ziad@gmail.com` / `123456`, code `123456`.
- Remote backends (`BACKEND=supabase|firebase`) never see the policy: `activeDemoPolicyProvider` is `null`, so the strict rule (8+ characters with a letter and a number) applies and nobody becomes admin on sign-up. Roles are set on the server.
- To try the trial and plan locks with a fresh account, build with `--dart-define=DEMO_ADMIN_SIGNUP=false`, or turn **Admin access** off in the debug dev menu.
- **Continue with Google (demo)** uses the local account `demo.google@gmail.com` ("Google Demo"). No network and no keys.
- Passwords are stored hashed (SHA-256 with the email as salt) in the on-device demo database. This is a demo convenience, not real security: anyone with the device can edit demo data, including plan and trial fields.

## Google sign-in: the seam

`lib/features/auth/data/google_auth.dart`:

```dart
abstract interface class GoogleAuth {
  bool get isAvailable;
  bool get isDemo;
  Future<GoogleAccount?> pickAccount(); // null = cancelled
  Future<void> signOut();
}
```

- `DemoGoogleAuth`: demo builds.
- `UnconfiguredGoogleAuth`: remote builds until the real one is added. The button then says "Google sign-in is not set up for this build yet."
- `googleAuthProvider` (in `auth_controller.dart`) picks one; `AuthRepository.signInWithGoogle()` uses it.

### Turning on real Google sign-in (later)

1. Create OAuth client IDs in Google Cloud (Android with the release SHA-1, iOS, and a Web client ID for the ID token audience).
2. Add `google_sign_in` to `pubspec.yaml` and write `PluginGoogleAuth implements GoogleAuth`:
   - `GoogleSignIn.instance.initialize(serverClientId: Env.googleServerClientId)` once.
   - `pickAccount()`: `authenticate()`, return email, display name and `authentication.idToken`; map `GoogleSignInExceptionCode.canceled` to `null`.
   - `signOut()`: `GoogleSignIn.instance.signOut()`.
3. Pass client IDs with `--dart-define` (for example `GOOGLE_SERVER_CLIENT_ID`), never in source.
4. Backend:
   - **Firebase**: `FirebaseAuth.instance.signInWithCredential(GoogleAuthProvider.credential(idToken: account.idToken))` in `FirebaseAuthRepository.signInWithGoogle`, then create `users/{uid}` on first sign-in.
   - **Supabase**: already implemented in `SupabaseAuthRepository.signInWithGoogle` (`auth.signInWithIdToken(provider: OAuthProvider.google, ...)`); enable the Google provider in the Supabase dashboard.
5. Return the plugin implementation from `googleAuthProvider` for that backend.

Never commit `google-services.json`, `GoogleService-Info.plist` or `firebase_options.dart`; generate them in CI from secrets (see `BACKEND_ADAPTERS.md`). The server must verify the ID token; the app never trusts the email alone.

## Server responsibilities

The client checks are for fast feedback only. In production the server must:

- verify email codes and Google ID tokens, and rate-limit sign-in, codes and resets;
- own `role`, `banned`, `plan`, `subscription_status`, `trial_start`, `trial_end` and `plan_source` (clients cannot write them; see the Firestore rules in `BACKEND_ADAPTERS.md` and `PAYMENTS.md`);
- start the trial once per account and grant paid access only from payment webhooks.

## Tests

- `test/auth_test.dart`: validation, demo policy (123456 accepted, admin on sign-up, strict rules in remote mode), verification lock-out, reset and change password, session restore and sign-out, Google demo (create, reuse, cancel, unavailable).
- `integration_test/auth_flow_test.dart`: the real screens: login validation and wrong password; forgot password → code → new password → sign in → restart keeps the session → sign out; sign-up needs the code and an unverified login is sent back to it; Continue with Google (demo) creates the account once and reuses it.
- `integration_test/demo_admin_test.dart`: sign up `ziad@gmail.com` / `123456` / code `123456` → admin, 15 screens open with nothing locked, admin console visible, sign in again with `123456`.
