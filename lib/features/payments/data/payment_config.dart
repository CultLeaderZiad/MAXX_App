/// Hosted checkout links, one per plan and provider, from `--dart-define`.
///
/// They are public links (anyone can open them), but they are still kept out
/// of the repo so each build chooses its own store. Put them in
/// `config/payments.json` (git-ignored) and pass
/// `--dart-define-from-file=config/payments.json`; see `docs/PAYMENTS.md`.
abstract final class PaymentConfig {
  static const whop = <String, String>{
    'grind': String.fromEnvironment('WHOP_CHECKOUT_GRIND'),
    'alpha': String.fromEnvironment('WHOP_CHECKOUT_ALPHA'),
    'sigma': String.fromEnvironment('WHOP_CHECKOUT_SIGMA'),
  };

  static const paypal = <String, String>{
    'grind': String.fromEnvironment('PAYPAL_CHECKOUT_GRIND'),
    'alpha': String.fromEnvironment('PAYPAL_CHECKOUT_ALPHA'),
    'sigma': String.fromEnvironment('PAYPAL_CHECKOUT_SIGMA'),
  };
}
