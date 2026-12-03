// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entitlement.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in user's access right now. Recomputed when the profile
/// changes and once a minute (see [ClockTick]).

@ProviderFor(entitlement)
final entitlementProvider = EntitlementProvider._();

/// The signed-in user's access right now. Recomputed when the profile
/// changes and once a minute (see [ClockTick]).

final class EntitlementProvider
    extends $FunctionalProvider<Entitlement, Entitlement, Entitlement>
    with $Provider<Entitlement> {
  /// The signed-in user's access right now. Recomputed when the profile
  /// changes and once a minute (see [ClockTick]).
  EntitlementProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'entitlementProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$entitlementHash();

  @$internal
  @override
  $ProviderElement<Entitlement> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Entitlement create(Ref ref) {
    return entitlement(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Entitlement value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Entitlement>(value),
    );
  }
}

String _$entitlementHash() => r'a5b3361db4ef50c7042fe36a3cc503f1df479954';
