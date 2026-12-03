# Configuration and client-side security

Audit of `lib/` for hard-coded values (December 2026), where each kind of value now lives, and what a user could tamper with on the device.

## Where values live

| What | Where | Notes |
| --- | --- | --- |
| Backend choice, Supabase URL and key | `lib/core/config/env.dart` (`--dart-define`) | Nothing in source. Put values in git-ignored `config/remote.json`. |
| Checkout links (Whop, PayPal) | `lib/features/payments/data/payment_config.dart` (`--dart-define`) | Git-ignored `config/payments.json`. |
| Plan prices, trial length, popular plan | `lib/features/plans/domain/plan_config.dart` (`PlanConfig`) | Display only; the provider charges its own price. |
| What each plan unlocks | `lib/features/plans/domain/entitlements.dart` (`Feature`) | One table. SIGMA unlocks everything. |
| Plan, status, source and role values | `PlanTier`, `SubscriptionStatus`, `PlanSource` (entitlements.dart), `UserRole` (profile.dart) | No `'active'`/`'admin'` string literals in screens. |
| App name, version, support WhatsApp and email | `lib/core/config/app_config.dart` (`AppConfig`) | Public values with `--dart-define` overrides (`APP_VERSION`, `SUPPORT_WHATSAPP`, `SUPPORT_EMAIL`). |
| YouTube URLs | `lib/features/exercise/domain/youtube_catalog.dart` (`youtubeWatchUrl`, `youtubeThumb`) | |
| Auth rules and messages | `lib/features/auth/domain/auth_validation.dart`, `AuthErrorCode` in `auth_user.dart` | |
| Demo-only rules: relaxed password (6+), admin on sign-up | `lib/core/config/demo_policy.dart` (`DemoPolicy`, `demoPolicyProvider`) | **Demo only.** Remote builds never read it. `--dart-define=DEMO_ADMIN_SIGNUP=false` turns admin sign-up off. |
| Demo account, demo code, demo Google account | `lib/core/data/demo_seed.dart` (`DemoAccount`) | Only the demo layer and demo-only UI (the "OFFLINE DEMO" card, the code hint) read them. |

Fixed in the audit:

- Prices and "7-day" literals in screens → `PlanConfig`.
- `'active'`, `'trialing'`, `'expired'`, `'none'`, `'admin'`, `'user'`, `'grind'`/`'alpha'`/`'sigma'` literals in the router, admin console, demo repository, subscription repository and train screen → typed constants and `PlanTier`.
- Confidence modules stored their plan as a string (including the retired `'trial'` plan) and showed it as the label, so a module tagged "trial" was really ALPHA-only. They now use `PlanTier`, and the label shows the plan that actually opens them.
- Settings showed "Current plan TRIAL" for users with no plan → replaced by the plan status card and a "Compare plans" link.
- Support WhatsApp number, support email and the app version string → `AppConfig`.
- The library's share link built its own YouTube URL → `youtubeWatchUrl`.

Not changed (and why):

- **User-facing copy** stays inline in the widgets. Moving it into ARB files belongs to the localisation and RTL work in PR #8 (owned by the other agent). New text in this series sits in one place per feature (`AuthErrorCode`, `Feature`, `PlanConfig`), which makes that move simple.
- **Seed content** (books, videos, exercises, supplements) is data in `demo_seed.dart` and `demo_content_repository.dart`; the backend serves it in remote mode.

## What can be tampered with on the device

The app is a client. Anything it stores or decides can be changed by someone with a rooted phone, a debugger or a modified build. Treat client checks as user experience, not security.

| Area | Demo build | Production requirement |
| --- | --- | --- |
| Plan, trial dates, `subscription_status`, `plan_source` | Written by the app to the on-device demo database, so they can be edited. | **Server-owned.** Firestore rules or Supabase RLS must block client writes; a Cloud Function or edge function starts the one trial per account; payment webhooks grant and revoke paid access. See `PAYMENTS.md` and `BACKEND_ADAPTERS.md`. |
| Trial expiry clock | Uses the device clock, so changing the phone's time stretches a demo trial. The debug dev menu shifts it on purpose. | Compare `trial_end` with **server time**; gate premium content server-side (RLS or signed URLs), not only in the router. |
| Feature gating | `FeatureGate` and the router hide locked screens. | Premium content must only be returned by the server to entitled users. |
| Role (`admin`) | The router and the admin screen both check `isAdmin`. | RLS or rules must check the role for every admin read and write; never trust the client's role. |
| Admin on sign-up and the 6-character password | **Demo only** (`DemoPolicy`). Any demo account is an admin; anyone with the device can do the same by editing demo data anyway. | Remote builds keep the strict password rule and never auto-grant admin. Roles are assigned on the server; the client must not be able to set `role`. |
| Demo checkout | Refuses to run unless the build is in demo mode (`ProfileSubscriptionRepository.demo`). | Real access only from webhooks. |
| Dev menu (`/dev`) | Exists only when `kDebugMode` and the backend is the offline demo. The route is not registered in release builds and the clock offset is ignored. | Nothing to do; release builds never include it. |
| Passwords | Demo stores a salted SHA-256 hash on the device. | The auth provider (Supabase/Firebase) stores and checks passwords; rate-limit sign-in, codes and resets server-side. |
| Secrets | None in the repo. Supabase anon key and checkout links come from `--dart-define` files that are git-ignored. | Keep service-role keys and webhook secrets on the server only. |
