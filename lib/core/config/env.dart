/// Compile-time configuration. Values come from `--dart-define` and are never
/// hardcoded. Names map to the Expo public env vars documented in
/// `docs/MIGRATION_PLAN.md`.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'https://maxx-app.onrender.com',
  );

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
