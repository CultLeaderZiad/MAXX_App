# Payments

MAXX hands buyers off to a payment provider's **hosted checkout page**. The app never sees card data and never marks a plan as paid by itself. Two providers are wired in as slots: **Whop** and **PayPal**. Neither is connected in this repo.

## What the user sees

| Build | Checkout screen |
| --- | --- |
| Demo (default) | A **Demo checkout** card: "No payment is taken". **Activate demo plan** unlocks the plan on this device for 7 days. Whop and PayPal are listed with a **Not connected** badge. |
| Any build with checkout links | The provider shows **Connected**. **Continue to Whop/PayPal** opens that plan's hosted page in the browser, then the app says the plan unlocks once the provider confirms payment. |
| Remote build without links | Providers show **Not connected**; choosing one explains that it is not connected for this plan. Nothing is charged and no plan changes. |

Screenshot: `docs/screenshots/12_payment.png`.

## Code

| File | Role |
| --- | --- |
| `lib/features/payments/domain/payment_provider.dart` | `PaymentProvider` interface, `CheckoutRequest`, and the `CheckoutResult` sealed class (`CheckoutOpened`, `CheckoutNotConnected`, `CheckoutFailed`). |
| `lib/features/payments/data/hosted_checkout_provider.dart` | `HostedCheckoutProvider`: one hosted URL per plan; accepts only `https`; opens it with an injectable `UrlOpener`. |
| `lib/features/payments/data/payment_config.dart` | Reads the six checkout links from `--dart-define`. |
| `lib/features/payments/data/payment_providers.dart` | `paymentProvidersProvider`: the providers shown at checkout, in order. |
| `lib/features/plans/presentation/plan_screens.dart` | `PaymentScreen`: plan summary, demo checkout, provider list. |
| `test/payment_provider_test.dart` | Not connected, https-only, opens the right plan's link, reports a failed open. |

The screen only knows the interface:

```dart
final result = await provider.startCheckout(request);
_notice = switch (result) {
  CheckoutOpened() => 'Finish paying on ${provider.label}. ...',
  CheckoutNotConnected(:final message) => message,
  CheckoutFailed(:final message) => message,
};
```

To add a provider (for example Stripe Payment Links or store billing), implement `PaymentProvider` and add it to the list in `payment_providers.dart`. Nothing else changes.

## Connecting Whop and PayPal

1. **Whop.** Create a product with a plan for each MAXX tier (Grind, Alpha, Sigma), with the 7-day trial set on the plan. Copy each plan's checkout link, which looks like `https://whop.com/checkout/plan_XXXXXXXX`.
2. **PayPal.** With a PayPal Business account, go to *Subscriptions → Subscription plans* and create one plan per tier. Copy each plan's link: `https://www.paypal.com/webapps/billing/plans/subscribe?plan_id=P-XXXXXXXX`. Buyers need a PayPal account on that page.
3. Copy `config/payments.example.json` to `config/payments.json` (git-ignored) and paste the links. Leave a value empty to keep that slot "Not connected".
4. Run with `flutter run --dart-define-from-file=config/payments.json`. You can combine it with a backend, for example `--dart-define=BACKEND=firebase`.

The links are public URLs, not secrets, but they stay out of the repo so each build (test store, live store) picks its own.

## Granting the plan after payment (backend work)

The app deliberately does **not** set `plan` when the browser opens. The plan must be granted by the backend when the provider confirms payment:

- **Whop:** a webhook for membership/payment events. A plain checkout link carries no MAXX user id. To match a payment to a user, either have the backend create a checkout configuration (`POST /api/v1/checkout_configurations` with `plan_id` and `metadata: {uid}`) and open its `purchase_url`, or match on the buyer's email.
- **PayPal:** subscription webhooks (`BILLING.SUBSCRIPTION.ACTIVATED`, `.CANCELLED`, `.EXPIRED`). A plain subscription link cannot carry a custom id. Create the subscription through the API with `custom_id` for exact matching, or match by email.

With Firebase (see `docs/BACKEND_ADAPTERS.md`), that is an HTTPS Cloud Function that verifies the webhook signature and writes `plan`, `trial_start` and `trial_end` on `users/{uid}`. The security rules there already stop users from writing `plan` themselves. When the backend returns a per-user URL, `HostedCheckoutProvider` can take it as a link, or a new provider can fetch it.

## Store rules: read before shipping

Apple and Google have their own rules for selling **digital subscriptions** inside apps.

- On the **App Store**, in-app purchases of digital content generally have to use Apple's In-App Purchase. Linking out to an external checkout is allowed only in some storefronts and under conditions that have changed over time.
- On **Google Play**, digital goods generally use Play Billing, with alternative or external billing programmes only in some regions.

Check the current App Store Review Guidelines (section 3.1) and Google Play's Payments policy for the countries you launch in before turning these links on in a store build. Whop or PayPal links are safe on the web and in direct-distribution builds. A store build may need `in_app_purchase` as a third provider behind the same interface.

## What was removed

The old checkout showed **Apple Pay**, **Stripe** and **PayPal** radio buttons that did nothing: the choice was "recorded only in the UI" and the trial started without any provider. It was replaced by the provider interface above, where every option either really opens a provider page or plainly says it is not connected. See the removed features log in `docs/MIGRATION_PLAN.md`.
