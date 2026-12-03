import 'package:maxx/features/payments/data/hosted_checkout_provider.dart';
import 'package:maxx/features/payments/data/payment_config.dart';
import 'package:maxx/features/payments/domain/payment_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'payment_providers.g.dart';

/// Opens links outside the app (the provider's page in the browser).
@Riverpod(keepAlive: true)
UrlOpener urlOpener(Ref ref) =>
    (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

/// The payment providers offered at checkout, in display order. Add a
/// provider by implementing [PaymentProvider] and listing it here.
@Riverpod(keepAlive: true)
List<PaymentProvider> paymentProviders(Ref ref) {
  final open = ref.watch(urlOpenerProvider);
  return [
    HostedCheckoutProvider(
      id: 'whop',
      label: 'Whop',
      description: 'Secure checkout on whop.com',
      links: PaymentConfig.whop,
      open: open,
    ),
    HostedCheckoutProvider(
      id: 'paypal',
      label: 'PayPal',
      description: 'Secure checkout on paypal.com',
      links: PaymentConfig.paypal,
      open: open,
    ),
  ];
}
