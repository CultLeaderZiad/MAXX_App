// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(keyValueStore)
final keyValueStoreProvider = KeyValueStoreProvider._();

final class KeyValueStoreProvider
    extends $FunctionalProvider<KeyValueStore, KeyValueStore, KeyValueStore>
    with $Provider<KeyValueStore> {
  KeyValueStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'keyValueStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$keyValueStoreHash();

  @$internal
  @override
  $ProviderElement<KeyValueStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  KeyValueStore create(Ref ref) {
    return keyValueStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KeyValueStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KeyValueStore>(value),
    );
  }
}

String _$keyValueStoreHash() => r'ff795c171cb6101f293fceac8dfbcda6dae61b6c';

@ProviderFor(supabaseClient)
final supabaseClientProvider = SupabaseClientProvider._();

final class SupabaseClientProvider
    extends
        $FunctionalProvider<SupabaseClient?, SupabaseClient?, SupabaseClient?>
    with $Provider<SupabaseClient?> {
  SupabaseClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'supabaseClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$supabaseClientHash();

  @$internal
  @override
  $ProviderElement<SupabaseClient?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SupabaseClient? create(Ref ref) {
    return supabaseClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SupabaseClient? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SupabaseClient?>(value),
    );
  }
}

String _$supabaseClientHash() => r'e034314418ad8d758342b69de8cf5438dfb7b7e1';

/// The backend chosen at build time (`--dart-define=BACKEND=...`).

@ProviderFor(backendKind)
final backendKindProvider = BackendKindProvider._();

/// The backend chosen at build time (`--dart-define=BACKEND=...`).

final class BackendKindProvider
    extends $FunctionalProvider<BackendKind, BackendKind, BackendKind>
    with $Provider<BackendKind> {
  /// The backend chosen at build time (`--dart-define=BACKEND=...`).
  BackendKindProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backendKindProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backendKindHash();

  @$internal
  @override
  $ProviderElement<BackendKind> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackendKind create(Ref ref) {
    return backendKind(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackendKind value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackendKind>(value),
    );
  }
}

String _$backendKindHash() => r'049ffb9496e4a118261195d92bd4c7546f1db9f4';

/// `true` for any backend other than the on-device demo.

@ProviderFor(remoteMode)
final remoteModeProvider = RemoteModeProvider._();

/// `true` for any backend other than the on-device demo.

final class RemoteModeProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// `true` for any backend other than the on-device demo.
  RemoteModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remoteModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remoteModeHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return remoteMode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$remoteModeHash() => r'5ef93684fd315d1a1757143297d3d4bc1e95a3de';

/// Debug-only developer tools (the dev menu and its trial clock). Never on
/// in release/profile builds or with a remote backend.

@ProviderFor(devToolsEnabled)
final devToolsEnabledProvider = DevToolsEnabledProvider._();

/// Debug-only developer tools (the dev menu and its trial clock). Never on
/// in release/profile builds or with a remote backend.

final class DevToolsEnabledProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Debug-only developer tools (the dev menu and its trial clock). Never on
  /// in release/profile builds or with a remote backend.
  DevToolsEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'devToolsEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$devToolsEnabledHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return devToolsEnabled(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$devToolsEnabledHash() => r'bfa6655dc31ede2e82d93d54f635a40610716d61';

/// On-device database behind every demo repository.

@ProviderFor(localDatabase)
final localDatabaseProvider = LocalDatabaseProvider._();

/// On-device database behind every demo repository.

final class LocalDatabaseProvider
    extends $FunctionalProvider<LocalDatabase, LocalDatabase, LocalDatabase>
    with $Provider<LocalDatabase> {
  /// On-device database behind every demo repository.
  LocalDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localDatabaseHash();

  @$internal
  @override
  $ProviderElement<LocalDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocalDatabase create(Ref ref) {
    return localDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalDatabase>(value),
    );
  }
}

String _$localDatabaseHash() => r'70fba620a6046ff6c48a21844fd2a7d6f74678d6';

@ProviderFor(ThemeController)
final themeControllerProvider = ThemeControllerProvider._();

final class ThemeControllerProvider
    extends $NotifierProvider<ThemeController, ThemeChoice> {
  ThemeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeControllerHash();

  @$internal
  @override
  ThemeController create() => ThemeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeChoice value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeChoice>(value),
    );
  }
}

String _$themeControllerHash() => r'e5d95ad8e7cfb26c2d574b1910cc004c46e18f98';

abstract class _$ThemeController extends $Notifier<ThemeChoice> {
  ThemeChoice build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThemeChoice, ThemeChoice>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeChoice, ThemeChoice>,
              ThemeChoice,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(PremiumPrompt)
final premiumPromptProvider = PremiumPromptProvider._();

final class PremiumPromptProvider
    extends $NotifierProvider<PremiumPrompt, String?> {
  PremiumPromptProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'premiumPromptProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$premiumPromptHash();

  @$internal
  @override
  PremiumPrompt create() => PremiumPrompt();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$premiumPromptHash() => r'40b1376f8cba61e46352cce7970fbd785acdafb1';

abstract class _$PremiumPrompt extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
