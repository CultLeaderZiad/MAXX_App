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

String _$authRepositoryHash() => r'f2539f4429ea59d2948afb75ff5bde0ff5f471b6';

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

String _$authControllerHash() => r'b3e8a6f4a0b7cb3e9d25c3d99ed4c1ed5fca2458';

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
