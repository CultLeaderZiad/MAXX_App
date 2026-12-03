/// What the user is buying. Prices are MAXX's own plan prices from
/// `PlanConfig.offers`; the provider's hosted page shows the amount it charges.
class CheckoutRequest {
  const CheckoutRequest({required this.planKey, required this.planName});

  /// `grind`, `alpha` or `sigma`.
  final String planKey;
  final String planName;
}

/// Result of asking a provider to start checkout.
sealed class CheckoutResult {
  const CheckoutResult();
}

/// The provider's hosted checkout page was opened.
class CheckoutOpened extends CheckoutResult {
  const CheckoutOpened(this.uri);

  final Uri uri;
}

/// The provider has no checkout link for this plan in this build.
class CheckoutNotConnected extends CheckoutResult {
  const CheckoutNotConnected(this.message);

  final String message;
}

/// The link exists but could not be opened.
class CheckoutFailed extends CheckoutResult {
  const CheckoutFailed(this.message);

  final String message;
}

/// A payment provider MAXX can send a buyer to. Implementations never see
/// card data: they hand off to the provider's own hosted checkout page, and
/// the plan is granted later by the provider's webhook on the backend.
abstract interface class PaymentProvider {
  /// Stable id, for example `whop`.
  String get id;

  /// Name shown to the user.
  String get label;

  /// One line under the name.
  String get description;

  /// The hosted checkout link for [request], or `null` when not connected.
  Uri? checkoutUri(CheckoutRequest request);

  /// Opens checkout for [request].
  Future<CheckoutResult> startCheckout(CheckoutRequest request);
}
