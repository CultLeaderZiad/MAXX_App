// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(clock)
final clockProvider = ClockProvider._();

final class ClockProvider extends $FunctionalProvider<Clock, Clock, Clock>
    with $Provider<Clock> {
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

String _$clockHash() => r'55214d6539f7396a3ae1aa23b06eea79fdac0ebe';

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
