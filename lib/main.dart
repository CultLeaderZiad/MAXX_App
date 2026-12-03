import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/storage/prefs_store.dart';
import 'package:maxx/core/storage/secure_session_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Starts MAXX. Offline demo data by default; pass
/// `--dart-define=BACKEND=supabase` (plus the Supabase defines) for the live
/// backend. `BACKEND=firebase` selects the Firebase skeleton; see
/// `docs/BACKEND_ADAPTERS.md` for wiring it up.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  SupabaseClient? client;
  // Firebase: call `await Firebase.initializeApp(...)` here once the
  // firebase_core package and the platform config files are added.
  if (Env.supabaseEnabled) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        localStorage: SecureSessionStorage(),
      ),
    );
    client = Supabase.instance.client;
  }
  ErrorWidget.builder = (details) {
    return const Material(
      color: Color(0xFF0A0A0A),
      child: Center(
        child: Text(
          'MAXX hit an unexpected error.',
          style: TextStyle(color: Color(0xFFC8A96E)),
        ),
      ),
    );
  };
  runApp(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(PrefsStore(prefs)),
        if (client != null) supabaseClientProvider.overrideWithValue(client),
      ],
      child: const MaxxApp(),
    ),
  );
}
