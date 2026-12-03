/// Compile-time configuration from `--dart-define`.
///
/// The app runs offline on seeded demo data by default. Pass
/// `--dart-define=USE_REMOTE=true` together with the Supabase and backend
/// values to switch every repository to its remote implementation. No URL or
/// key is hard-coded here.
abstract final class Env {
  /// `true` switches repositories to Supabase + the HTTP backend.
  static const useRemote = bool.fromEnvironment('USE_REMOTE');

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Base URL of the AI backend (conversation lab, profile audit). Empty by
  /// default: the old hosts are retired.
  static const backendUrl = String.fromEnvironment('BACKEND_URL');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get hasBackend => backendUrl.isNotEmpty;

  /// Remote mode is active only when requested and configured.
  static bool get remoteEnabled => useRemote && hasSupabase;
}
