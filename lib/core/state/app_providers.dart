import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/core/storage/secret_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'app_providers.g.dart';

enum ThemeChoice { dark, light }

@Riverpod(keepAlive: true)
KeyValueStore keyValueStore(Ref ref) => MemoryStore();

/// Tests and demo mode use memory. `main` overrides this with secure storage.
final Provider<SecretStore> secretStoreProvider = Provider<SecretStore>(
  (ref) => MemorySecretStore(),
);

@Riverpod(keepAlive: true)
SupabaseClient? supabaseClient(Ref ref) => null;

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
