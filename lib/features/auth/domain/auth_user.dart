/// The signed-in identity, independent of the auth backend.
class AuthUser {
  const AuthUser({required this.id, this.email, this.accessToken});

  final String id;
  final String? email;

  /// Bearer token for remote calls; `null` in demo mode.
  final String? accessToken;
}

/// Typed auth error surfaced to the UI. [message] is user-facing.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => 'AuthFailure: $message';
}
