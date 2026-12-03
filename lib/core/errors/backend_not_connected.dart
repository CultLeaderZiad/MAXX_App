/// Thrown by a backend adapter that is selected but not wired up yet, such
/// as the Firebase skeleton. The message is safe to show to the user.
class BackendNotConnected implements Exception {
  const BackendNotConnected(this.backend);

  final String backend;

  String get message =>
      'The $backend backend is not connected yet. Run without BACKEND for '
      'the offline demo.';

  @override
  String toString() => 'BackendNotConnected: $message';
}
