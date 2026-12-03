# QA log: demo mode, end to end

Date: 3 December 2026. Build: offline demo (`flutter run`, no defines). Automated through the real screens on the headless Flutter test device; no physical phone or emulator.

## What was walked

| Area | Test | Result |
| --- | --- | --- |
| Sign up with email code, unverified sign-in sent back to the code | `integration_test/auth_flow_test.dart` | Pass |
| Login validation, wrong password | `auth_flow_test.dart` | Pass |
| Forgot password → code → new password → sign in | `auth_flow_test.dart` | Pass |
| Session restore after restart, sign-out clears it | `auth_flow_test.dart` | Pass |
| Continue with Google (demo): create, then reuse | `auth_flow_test.dart` | Pass |
| New recruit: Google sign-up → onboarding → GRIND trial with countdown → workouts, hydration calculator, NoFap streak start, books → ALPHA/SIGMA features locked (supplements, stack builder, videos) → dev menu **End trial now** → checkout, gated routes blocked → SIGMA demo checkout → supplements, stack builder, confidence modules open → edit profile → support ticket → sign out | `integration_test/qa_walkthrough_test.dart` | Pass |
| Trial countdown with a fake clock: 7d 0h → 3d 22h → expired → checkout → SIGMA → all routes unlocked | `integration_test/trial_flow_test.dart` | Pass |
| Demo account: home, calculators, mind library, NoFap start over, settings sign-out | `integration_test/core_flows_test.dart` | Pass |

## Bugs found and fixed

| # | Bug | Fix | PR |
| --- | --- | --- | --- |
| 1 | An account that never entered its email code could still sign in. | Sign-in returns `emailNotVerified`, sends a fresh code and opens the code screen. | #20 |
| 2 | Verification codes could be guessed without limit. | Five wrong codes lock the code until **Resend**. | #20 |
| 3 | Settings → Change password ignored the current password. | Checked first (demo) / re-authenticated (Supabase). | #20 |
| 4 | Sign-up detected "already registered" by matching message text. | Typed `AuthErrorCode.emailInUse`. | #20 |
| 5 | Settings said "Current plan TRIAL" for users with no plan. | Removed; the plan status card plus a "Compare plans" link. | #21 |
| 6 | Confidence modules showed "trial"/"grind" labels although ALPHA is needed to open any of them. | Modules use `PlanTier`; the label shows the plan that really opens them. | #21 |
| 7 | Support form kept the text after "Transmission Sent" and had no error path. | Clears on success; shows "Not sent" on failure. | #21 |
| 8 | The library empty state said "until Supabase has rows" in the offline demo. | Neutral text. | #21 |
| 9 | The demo account is an admin, so the trial and locks could not be seen with it. | Dev menu **Admin access** switch and **Restart trial**. | #21 |
| 10 | Price literal `$34.99` for SIGMA in the plan cards. | `PlanConfig`, SIGMA $35. | #19 |
| 11 | Opening checkout for another plan (`/payment?plan=alpha` then `?plan=sigma`) kept the old selection. | The route gets a new state per query. | #21 |
| 12 | Admins saw "SIGMA PLAN ACTIVE" while their plan was ALPHA. | The card says "ADMIN ACCESS · Everything unlocked". | #21 |

## Demo policy (4 December 2026)

Demo mode only: any account created by sign-up (`ziad@gmail.com` / `123456`, code `123456`) is an admin with everything unlocked, and 6-character passwords are accepted. Remote mode keeps strict validation and never grants admin (`test/auth_test.dart`, group "demo policy"). `integration_test/demo_admin_test.dart` signs up that account and opens 15 screens, the admin console and the locked-on-GRIND screens (library videos) with nothing locked. The trial and plan-gating tests now switch the policy off to keep testing locks.

Found while doing this: a new admin was still shown "Pick a plan. Your 7-day free trial starts right away" on the plans page. Admins now see the status card instead.

## Not covered here

- Real devices, iOS, small screens and accessibility (font scale, TalkBack).
- Live Supabase/Firebase, real Google sign-in, real payments and webhooks.
- External links (YouTube, product pages) open only in a real device browser; they were checked separately with `tool/verify_links.sh`.
