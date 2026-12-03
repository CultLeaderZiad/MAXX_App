// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Opens links outside the app (the provider's page in the browser).

@ProviderFor(urlOpener)
final urlOpenerProvider = UrlOpenerProvider._();

/// Opens links outside the app (the provider's page in the browser).

final class UrlOpenerProvider
    extends $FunctionalProvider<UrlOpener, UrlOpener, UrlOpener>
    with $Provider<UrlOpener> {
  /// Opens links outside the app (the provider's page in the browser).
  UrlOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'urlOpenerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$urlOpenerHash();

  @$internal
  @override
  $ProviderElement<UrlOpener> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UrlOpener create(Ref ref) {
    return urlOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UrlOpener value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UrlOpener>(value),
    );
  }
}

String _$urlOpenerHash() => r'd2502ceeca87dbac1517b37cb66a60198f971d01';

/// The payment providers offered at checkout, in display order. Add a
/// provider by implementing [PaymentProvider] and listing it here.

@ProviderFor(paymentProviders)
final paymentProvidersProvider = PaymentProvidersProvider._();

/// The payment providers offered at checkout, in display order. Add a
/// provider by implementing [PaymentProvider] and listing it here.

final class PaymentProvidersProvider
    extends
        $FunctionalProvider<
          List<PaymentProvider>,
          List<PaymentProvider>,
          List<PaymentProvider>
        >
    with $Provider<List<PaymentProvider>> {
  /// The payment providers offered at checkout, in display order. Add a
  /// provider by implementing [PaymentProvider] and listing it here.
  PaymentProvidersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'paymentProvidersProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$paymentProvidersHash();

  @$internal
  @override
  $ProviderElement<List<PaymentProvider>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<PaymentProvider> create(Ref ref) {
    return paymentProviders(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<PaymentProvider> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<PaymentProvider>>(value),
    );
  }
}

String _$paymentProvidersHash() => r'1f92e8896dbbf2c8cbe2d8025ff649b3fb70d1a2';
