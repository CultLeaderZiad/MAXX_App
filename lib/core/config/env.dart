/// Which backend the repositories talk to.
enum BackendKind {
  /// Seeded data on the device. The default; needs no keys.
  demo,

  /// Supabase auth + Postgres (`SUPABASE_URL`, `SUPABASE_ANON_KEY`).
  supabase,

  /// Firebase Auth + Cloud Firestore. Skeleton only for now; see
  /// `docs/BACKEND_ADAPTERS.md`.
  firebase;

  /// Name for messages, for example "Firebase".
  String get label => name[0].toUpperCase() + name.substring(1);

  /// Parses the `BACKEND` define. Unknown or empty values fall back to
  /// [demo]; the older `USE_REMOTE=true` still means [supabase].
  static BackendKind parse(String value, {bool useRemote = false}) {
    for (final kind in values) {
      if (kind.name == value.trim().toLowerCase()) return kind;
    }
    return useRemote ? supabase : demo;
  }
}

/// Compile-time configuration from `--dart-define`.
///
/// The app runs offline on seeded demo data by default. Choose a backend
/// with `--dart-define=BACKEND=supabase` or `--dart-define=BACKEND=firebase`.
/// No URL or key is hard-coded here.
abstract final class Env {
  /// `demo` (default), `supabase` or `firebase`.
  static const backendName = String.fromEnvironment('BACKEND');

  /// Older switch (`USE_REMOTE=true`), kept so existing launch configs work.
  static const _useRemote = String.fromEnvironment('USE_REMOTE');

  static bool get useRemote => _useRemote == 'true';

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static BackendKind get backend =>
      BackendKind.parse(backendName, useRemote: useRemote);

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Supabase is initialised only when it is selected and configured.
  static bool get supabaseEnabled =>
      backend == BackendKind.supabase && hasSupabase;
}
