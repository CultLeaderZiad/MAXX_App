import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/features/payments/data/hosted_checkout_provider.dart';
import 'package:maxx/features/payments/domain/payment_provider.dart';

void main() {
  const request = CheckoutRequest(planKey: 'alpha', planName: 'ALPHA');
  final opened = <Uri>[];

  HostedCheckoutProvider provider(
    Map<String, String> links, {
    bool canOpen = true,
  }) => HostedCheckoutProvider(
    id: 'whop',
    label: 'Whop',
    description: 'test',
    links: links,
    open: (uri) async {
      opened.add(uri);
      return canOpen;
    },
  );

  setUp(opened.clear);

  test('no link means not connected, and nothing is opened', () async {
    final result = await provider(const {}).startCheckout(request);
    expect(result, isA<CheckoutNotConnected>());
    expect((result as CheckoutNotConnected).message, contains('not connected'));
    expect(opened, isEmpty);
  });

  test('only https links count as connected', () {
    expect(
      provider(const {'alpha': 'http://whop.com/x'}).checkoutUri(request),
      isNull,
    );
    expect(provider(const {'alpha': 'not a url'}).checkoutUri(request), isNull);
    expect(
      provider(const {'alpha': 'https://whop.com/checkout/plan_1'})
          .checkoutUri(request)
          .toString(),
      'https://whop.com/checkout/plan_1',
    );
  });

  test('a configured link opens the hosted page for that plan', () async {
    final result = await provider(const {
      'alpha': 'https://whop.com/checkout/plan_1',
      'grind': 'https://whop.com/checkout/plan_0',
    }).startCheckout(request);
    expect(result, isA<CheckoutOpened>());
    expect(opened.single.toString(), 'https://whop.com/checkout/plan_1');
  });

  test('reports a failure when the browser cannot open', () async {
    final result = await provider(const {
      'alpha': 'https://www.paypal.com/x',
    }, canOpen: false).startCheckout(request);
    expect(result, isA<CheckoutFailed>());
  });
}
