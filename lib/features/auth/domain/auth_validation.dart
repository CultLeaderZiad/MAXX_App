import 'package:maxx/core/config/demo_policy.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';

/// Input rules shared by every auth screen and checked again in
/// `AuthController` before any backend call. The server must still enforce
/// its own rules; these only give fast, clear feedback.
abstract final class AuthValidation {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _letter = RegExp('[A-Za-z]');
  static final _digit = RegExp('[0-9]');

  static const minPasswordLength = 8;
  static const otpLength = 6;

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static AuthFailure? email(String email) {
    if (email.trim().isEmpty) {
      return const AuthFailure(AuthErrorCode.missingFields);
    }
    if (!_email.hasMatch(email.trim())) {
      return const AuthFailure(AuthErrorCode.invalidEmail);
    }
    return null;
  }

  /// New passwords: 8+ characters with at least one letter and one digit.
  /// With a [demo] policy only its (shorter) minimum length applies.
  static AuthFailure? newPassword(String password, {DemoPolicy? demo}) {
    if (demo != null) {
      if (password.length < demo.minPasswordLength) {
        return AuthFailure(
          AuthErrorCode.weakPassword,
          message:
              'Password must be at least ${demo.minPasswordLength} '
              'characters.',
        );
      }
      return null;
    }
    if (password.length < minPasswordLength ||
        !_letter.hasMatch(password) ||
        !_digit.hasMatch(password)) {
      return const AuthFailure(AuthErrorCode.weakPassword);
    }
    return null;
  }

  static AuthFailure? name(String name) {
    if (name.trim().length < 2) {
      return const AuthFailure(AuthErrorCode.invalidName);
    }
    return null;
  }

  static AuthFailure? signIn(String email, String password) {
    if (email.trim().isEmpty || password.isEmpty) {
      return const AuthFailure(AuthErrorCode.missingFields);
    }
    return AuthValidation.email(email);
  }

  static AuthFailure? signUp({
    required String email,
    required String password,
    required String fullName,
    DemoPolicy? demo,
  }) {
    return name(fullName) ??
        AuthValidation.email(email) ??
        newPassword(password, demo: demo);
  }

  static AuthFailure? otp(String code) {
    final trimmed = code.trim();
    if (trimmed.length != otpLength || int.tryParse(trimmed) == null) {
      return const AuthFailure(AuthErrorCode.invalidCode);
    }
    return null;
  }

  static AuthFailure? passwordChange(
    String next,
    String confirm, {
    DemoPolicy? demo,
  }) {
    if (next.isEmpty || confirm.isEmpty) {
      return const AuthFailure(AuthErrorCode.missingFields);
    }
    if (next != confirm) {
      return const AuthFailure(AuthErrorCode.passwordMismatch);
    }
    return newPassword(next, demo: demo);
  }
}
