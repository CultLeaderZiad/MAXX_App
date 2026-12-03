import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/core/time/clock.dart';

void main() {
  test('dev clock offset moves the app clock and survives a restart', () async {
    final store = MemoryStore();
    final container = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    expect(container.read(devToolsEnabledProvider), isTrue);
    expect(container.read(clockProvider), isA<SystemClock>());

    await container
        .read(devClockOffsetProvider.notifier)
        .advance(const Duration(days: 3));
    final clock = container.read(clockProvider);
    expect(clock, isA<OffsetClock>());
    expect(
      clock.now().difference(DateTime.now()).inHours,
      closeTo(72, 1),
    );

    final restarted = ProviderContainer(
      overrides: [keyValueStoreProvider.overrideWithValue(store)],
    );
    addTearDown(restarted.dispose);
    expect(restarted.read(devClockOffsetProvider), const Duration(days: 3));

    await restarted.read(devClockOffsetProvider.notifier).set(Duration.zero);
    expect(store.getString(DevClockOffset.storageKey), isNull);
  });

  test('remote backends never get dev tools or a shifted clock', () async {
    final store = MemoryStore();
    await store.setString(DevClockOffset.storageKey, '${60 * 24 * 7}');
    final container = ProviderContainer(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        backendKindProvider.overrideWithValue(BackendKind.supabase),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(devToolsEnabledProvider), isFalse);
    expect(container.read(devClockOffsetProvider), Duration.zero);
    expect(container.read(clockProvider), isA<SystemClock>());
    await container
        .read(devClockOffsetProvider.notifier)
        .advance(const Duration(days: 1));
    expect(container.read(devClockOffsetProvider), Duration.zero);
  });
}
