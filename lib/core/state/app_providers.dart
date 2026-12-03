import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/data/local_database.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'app_providers.g.dart';

enum ThemeChoice { dark, light }

@Riverpod(keepAlive: true)
KeyValueStore keyValueStore(Ref ref) => MemoryStore();

@Riverpod(keepAlive: true)
SupabaseClient? supabaseClient(Ref ref) => null;

/// `true` when the app was built with `--dart-define=USE_REMOTE=true`.
@Riverpod(keepAlive: true)
bool remoteMode(Ref ref) => Env.useRemote;

/// On-device database behind every demo repository.
@Riverpod(keepAlive: true)
LocalDatabase localDatabase(Ref ref) {
  return LocalDatabase.open(ref.watch(keyValueStoreProvider), seed: demoSeed);
}

@Riverpod(keepAlive: true)
class ThemeController extends _$ThemeController {
  static const storageKey = 'maxx_theme';

  @override
  ThemeChoice build() {
    final stored = ref.watch(keyValueStoreProvider).getString(storageKey);
    if (stored == 'light') return ThemeChoice.light;
    return ThemeChoice.dark;
  }

  Future<void> toggle() async {
    final next = state == ThemeChoice.dark
        ? ThemeChoice.light
        : ThemeChoice.dark;
    state = next;
    await ref.read(keyValueStoreProvider).setString(storageKey, next.name);
  }
}

@Riverpod(keepAlive: true)
class PremiumPrompt extends _$PremiumPrompt {
  @override
  String? build() => null;

  void show(String message) {
    state = message;
  }

  void clear() {
    state = null;
  }
}
