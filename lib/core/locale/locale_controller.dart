import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/state/app_providers.dart';

const localeStorageKey = 'maxx_locale';

final localeControllerProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    final code = ref.watch(keyValueStoreProvider).getString(localeStorageKey);
    if (code == 'ar') return const Locale('ar');
    return const Locale('en');
  }

  Future<void> use(String languageCode) async {
    state = Locale(languageCode);
    await ref
        .read(keyValueStoreProvider)
        .setString(
          localeStorageKey,
          languageCode,
        );
  }
}
