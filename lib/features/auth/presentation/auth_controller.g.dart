// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Google sign-in step. Demo builds get a local demo account; remote
/// builds stay unavailable until a real `GoogleAuth` is added (see
/// `docs/AUTH.md`).

@ProviderFor(googleAuth)
final googleAuthProvider = GoogleAuthProvider._();

/// The Google sign-in step. Demo builds get a local demo account; remote
/// builds stay unavailable until a real `GoogleAuth` is added (see
/// `docs/AUTH.md`).

final class GoogleAuthProvider
    extends $FunctionalProvider<GoogleAuth, GoogleAuth, GoogleAuth>
    with $Provider<GoogleAuth> {
  /// The Google sign-in step. Demo builds get a local demo account; remote
  /// builds stay unavailable until a real `GoogleAuth` is added (see
  /// `docs/AUTH.md`).
  GoogleAuthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'googleAuthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$googleAuthHash();

  @$internal
  @override
  $ProviderElement<GoogleAuth> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoogleAuth create(Ref ref) {
    return googleAuth(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoogleAuth value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoogleAuth>(value),
    );
  }
}

String _$googleAuthHash() => r'2ad01747c10fe73a3f905bc83cb732258e10e5a1';

/// Demo-only rules (relaxed password, admin on sign-up). Not used by remote
/// backends.

@ProviderFor(demoPolicy)
final demoPolicyProvider = DemoPolicyProvider._();

/// Demo-only rules (relaxed password, admin on sign-up). Not used by remote
/// backends.

final class DemoPolicyProvider
    extends $FunctionalProvider<DemoPolicy, DemoPolicy, DemoPolicy>
    with $Provider<DemoPolicy> {
  /// Demo-only rules (relaxed password, admin on sign-up). Not used by remote
  /// backends.
  DemoPolicyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'demoPolicyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$demoPolicyHash();

  @$internal
  @override
  $ProviderElement<DemoPolicy> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DemoPolicy create(Ref ref) {
    return demoPolicy(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DemoPolicy value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DemoPolicy>(value),
    );
  }
}

String _$demoPolicyHash() => r'0fcdc425cc4cf55303b5df0366b9b71a3fd41716';

/// The policy to validate with: the demo's in demo mode, `null` (strict
/// rules) for any remote backend.

@ProviderFor(activeDemoPolicy)
final activeDemoPolicyProvider = ActiveDemoPolicyProvider._();

/// The policy to validate with: the demo's in demo mode, `null` (strict
/// rules) for any remote backend.

final class ActiveDemoPolicyProvider
    extends $FunctionalProvider<DemoPolicy?, DemoPolicy?, DemoPolicy?>
    with $Provider<DemoPolicy?> {
  /// The policy to validate with: the demo's in demo mode, `null` (strict
  /// rules) for any remote backend.
  ActiveDemoPolicyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeDemoPolicyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeDemoPolicyHash();

  @$internal
  @override
  $ProviderElement<DemoPolicy?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DemoPolicy? create(Ref ref) {
    return activeDemoPolicy(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DemoPolicy? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DemoPolicy?>(value),
    );
  }
}

String _$activeDemoPolicyHash() => r'58b7ef1f4734dfce17f14e96d4d6fd9b2552d85c';

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'90b887d2d32864457b2bb6e7fbb7c05a95e4e480';

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

final class AuthControllerProvider
    extends $NotifierProvider<AuthController, AuthSnapshot> {
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthSnapshot value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthSnapshot>(value),
    );
  }
}

String _$authControllerHash() => r'57e1ed5f7b13ce4094ff5dc41fb09a65a87f83ce';

abstract class _$AuthController extends $Notifier<AuthSnapshot> {
  AuthSnapshot build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuthSnapshot, AuthSnapshot>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuthSnapshot, AuthSnapshot>,
              AuthSnapshot,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
