import 'dart:async';

import 'package:maxx/core/state/app_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Where the app gets "now". Trial expiry and countdowns read the time
/// through this, so tests can fast-forward with [FakeClock].
// An interface (not a function) so tests can hand in a FakeClock object.
// ignore: one_member_abstracts
abstract interface class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock that only moves when told to. Use with [ClockTick.bump] so
/// widgets and the router notice the jump.
class FakeClock implements Clock {
  FakeClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void advance(Duration by) => _now = _now.add(by);

  void set(DateTime value) => _now = value;
}

/// The real time shifted by [offset]. Used by the debug-only dev menu to
/// fast-forward the free trial.
class OffsetClock implements Clock {
  const OffsetClock(this.offset);

  final Duration offset;

  @override
  DateTime now() => DateTime.now().add(offset);
}

/// System time, plus the dev-menu offset in debug demo builds. Release and
/// remote builds always get the plain system clock.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) {
  final offset = ref.watch(devClockOffsetProvider);
  return offset == Duration.zero ? const SystemClock() : OffsetClock(offset);
}

/// How far the dev menu has moved the app clock. Always zero unless
/// [devToolsEnabledProvider] is true (debug build + offline demo). Stored so
/// it survives a hot restart.
@Riverpod(keepAlive: true)
class DevClockOffset extends _$DevClockOffset {
  static const storageKey = 'maxx_dev_clock_offset_minutes';

  @override
  Duration build() {
    if (!ref.watch(devToolsEnabledProvider)) return Duration.zero;
    final stored = ref.watch(keyValueStoreProvider).getString(storageKey);
    return Duration(minutes: int.tryParse(stored ?? '') ?? 0);
  }

  Future<void> advance(Duration by) => set(state + by);

  Future<void> set(Duration offset) async {
    if (!ref.read(devToolsEnabledProvider)) return;
    state = offset;
    final store = ref.read(keyValueStoreProvider);
    if (offset == Duration.zero) {
      await store.remove(storageKey);
    } else {
      await store.setString(storageKey, '${offset.inMinutes}');
    }
  }
}

/// Ticks once a minute so countdowns refresh and an expiring trial sends
/// the user to checkout without a restart. Tests call [bump] after moving
/// a [FakeClock].
@Riverpod(keepAlive: true)
class ClockTick extends _$ClockTick {
  @override
  int build() {
    final timer = Timer.periodic(const Duration(minutes: 1), (_) => bump());
    ref.onDispose(timer.cancel);
    return 0;
  }

  void bump() => state++;
}
