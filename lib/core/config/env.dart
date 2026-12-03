/// Compile-time configuration. Values come from `--dart-define` and are never
/// hardcoded.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Empty unless a future backend is passed in. There is no live default host.
  static const backendUrl = String.fromEnvironment('BACKEND_URL');

  /// Remote Supabase and the HTTP API stay off unless this is true.
  static const useRemote = bool.fromEnvironment('USE_REMOTE');

  static bool get hasSupabase =>
      useRemote && supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get hasBackend => useRemote && backendUrl.isNotEmpty;
}
