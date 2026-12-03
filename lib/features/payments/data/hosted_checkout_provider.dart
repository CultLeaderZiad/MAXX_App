import 'package:maxx/features/payments/domain/payment_provider.dart';

/// Opens a URL; returns `false` when nothing could handle it.
typedef UrlOpener = Future<bool> Function(Uri uri);

/// A provider whose checkout is a hosted page per plan: Whop checkout links
/// and PayPal subscription or payment links both work this way.
///
/// Only `https` links are accepted. Without a link for the plan the provider
/// reports itself as not connected instead of pretending to charge.
class HostedCheckoutProvider implements PaymentProvider {
  const HostedCheckoutProvider({
    required this.id,
    required this.label,
    required this.description,
    required this.links,
    required this.open,
  });

  @override
  final String id;

  @override
  final String label;

  @override
  final String description;

  /// Plan key → hosted checkout URL (empty when not configured).
  final Map<String, String> links;

  final UrlOpener open;

  @override
  Uri? checkoutUri(CheckoutRequest request) {
    final raw = (links[request.planKey] ?? '').trim();
    if (raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return uri;
  }

  @override
  Future<CheckoutResult> startCheckout(CheckoutRequest request) async {
    final uri = checkoutUri(request);
    if (uri == null) {
      return CheckoutNotConnected(
        '$label is not connected for ${request.planName} in this build.',
      );
    }
    final opened = await open(uri);
    if (!opened) {
      return CheckoutFailed('Could not open $label. Check your browser.');
    }
    return CheckoutOpened(uri);
  }
}
