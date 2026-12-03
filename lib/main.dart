import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/storage/prefs_store.dart';
import 'package:maxx/core/storage/secret_store.dart';
import 'package:maxx/core/theme/maxx_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  SupabaseClient? client;
  if (Env.hasSupabase) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseAnonKey,
    );
    client = Supabase.instance.client;
  }
  ErrorWidget.builder = (details) {
    return Material(
      color: MaxxColors.dark.bgPrimary,
      child: Center(
        child: Text(
          'MAXX hit an unexpected error.',
          style: TextStyle(color: MaxxColors.dark.gold),
        ),
      ),
    );
  };
  runApp(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(PrefsStore(prefs)),
        secretStoreProvider.overrideWithValue(FlutterSecureSecretStore()),
        if (client != null) supabaseClientProvider.overrideWithValue(client),
      ],
      child: const MaxxApp(),
    ),
  );
}
