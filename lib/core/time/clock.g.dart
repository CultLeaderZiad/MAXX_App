// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// System time, plus the dev-menu offset in debug demo builds. Release and
/// remote builds always get the plain system clock.

@ProviderFor(clock)
final clockProvider = ClockProvider._();

/// System time, plus the dev-menu offset in debug demo builds. Release and
/// remote builds always get the plain system clock.

final class ClockProvider extends $FunctionalProvider<Clock, Clock, Clock>
    with $Provider<Clock> {
  /// System time, plus the dev-menu offset in debug demo builds. Release and
  /// remote builds always get the plain system clock.
  ClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockHash();

  @$internal
  @override
  $ProviderElement<Clock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Clock create(Ref ref) {
    return clock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Clock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Clock>(value),
    );
  }
}

String _$clockHash() => r'6e29ca98490b9d2a06503d1ac1d4cc41a103d131';

/// How far the dev menu has moved the app clock. Always zero unless
/// [devToolsEnabledProvider] is true (debug build + offline demo). Stored so
/// it survives a hot restart.

@ProviderFor(DevClockOffset)
final devClockOffsetProvider = DevClockOffsetProvider._();

/// How far the dev menu has moved the app clock. Always zero unless
/// [devToolsEnabledProvider] is true (debug build + offline demo). Stored so
/// it survives a hot restart.
final class DevClockOffsetProvider
    extends $NotifierProvider<DevClockOffset, Duration> {
  /// How far the dev menu has moved the app clock. Always zero unless
  /// [devToolsEnabledProvider] is true (debug build + offline demo). Stored so
  /// it survives a hot restart.
  DevClockOffsetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'devClockOffsetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$devClockOffsetHash();

  @$internal
  @override
  DevClockOffset create() => DevClockOffset();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$devClockOffsetHash() => r'7f414a3fcfe2a0a6643ea4f044d60205223d3d29';

/// How far the dev menu has moved the app clock. Always zero unless
/// [devToolsEnabledProvider] is true (debug build + offline demo). Stored so
/// it survives a hot restart.

abstract class _$DevClockOffset extends $Notifier<Duration> {
  Duration build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Duration, Duration>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Duration, Duration>,
              Duration,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Ticks once a minute so countdowns refresh and an expiring trial sends
/// the user to checkout without a restart. Tests call [bump] after moving
/// a [FakeClock].

@ProviderFor(ClockTick)
final clockTickProvider = ClockTickProvider._();

/// Ticks once a minute so countdowns refresh and an expiring trial sends
/// the user to checkout without a restart. Tests call [bump] after moving
/// a [FakeClock].
final class ClockTickProvider extends $NotifierProvider<ClockTick, int> {
  /// Ticks once a minute so countdowns refresh and an expiring trial sends
  /// the user to checkout without a restart. Tests call [bump] after moving
  /// a [FakeClock].
  ClockTickProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clockTickProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clockTickHash();

  @$internal
  @override
  ClockTick create() => ClockTick();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$clockTickHash() => r'b0591c3fcff67f2ae7eafbb0bebf385f4f951093';

/// Ticks once a minute so countdowns refresh and an expiring trial sends
/// the user to checkout without a restart. Tests call [bump] after moving
/// a [FakeClock].

abstract class _$ClockTick extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
