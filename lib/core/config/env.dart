/// Compile-time configuration from `--dart-define`.
///
/// The app runs offline on seeded demo data by default. Pass
/// `--dart-define=USE_REMOTE=true` together with the Supabase
/// values to switch every repository to its remote implementation. No URL or
/// key is hard-coded here.
abstract final class Env {
  /// `true` switches repositories to Supabase.
  static const useRemote = bool.fromEnvironment('USE_REMOTE');

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Remote mode is active only when requested and configured.
  static bool get remoteEnabled => useRemote && hasSupabase;
}
