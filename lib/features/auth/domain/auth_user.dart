/// The signed-in identity, independent of the auth backend.
class AuthUser {
  const AuthUser({required this.id, this.email, this.accessToken});

  final String id;
  final String? email;

  /// Bearer token for remote calls; `null` in demo mode.
  final String? accessToken;
}

/// Why an auth call failed. Screens branch on the code, never on message
/// text; [AuthFailure.message] is what the user sees.
enum AuthErrorCode {
  missingFields('Please fill in all fields.'),
  invalidName('Name must be at least 2 characters.'),
  invalidEmail('Enter a valid email address.'),
  weakPassword(
    'Password must be at least 8 characters and include a letter and a '
    'number.',
  ),
  passwordMismatch('Passwords do not match.'),
  emailInUse('This email is already registered. Please sign in instead.'),
  invalidCredentials('Invalid email or password.'),
  wrongCurrentPassword('Your current password is incorrect.'),
  emailNotVerified('Verify your email first. We sent you a new code.'),
  invalidCode('Invalid code. Check your email and try again.'),
  codeExpired('Code expired. Tap Resend to get a new code.'),
  tooManyAttempts('Too many wrong codes. Tap Resend to get a new code.'),
  accountNotFound('No account found for this email.'),
  banned('Your account has been banned. Contact support.'),
  notSignedIn('You are not signed in.'),
  cancelled('Sign-in was cancelled.'),
  googleUnavailable('Google sign-in is not set up for this build yet.'),
  notConfigured('The backend for this build is not configured.'),
  unknown('Something went wrong. Please try again.');

  const AuthErrorCode(this.defaultMessage);

  final String defaultMessage;
}

/// Typed auth error. Repositories return it (or `null` on success); the
/// profile loader throws it for banned users.
class AuthFailure implements Exception {
  const AuthFailure(this.code, {this._message});

  /// Wraps a backend message that has no specific code.
  const AuthFailure.backend(String message)
    : code = AuthErrorCode.unknown,
      _message = message;

  final AuthErrorCode code;
  final String? _message;

  /// User-facing text.
  String get message {
    final custom = _message;
    if (custom != null && custom.isNotEmpty) return custom;
    return code.defaultMessage;
  }

  @override
  String toString() => 'AuthFailure(${code.name}): $message';
}
