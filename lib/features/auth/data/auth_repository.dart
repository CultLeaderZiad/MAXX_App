import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/profile.dart';

/// Auth and profile operations. Implemented by `DemoAuthRepository`
/// (offline, default), `SupabaseAuthRepository` (`BACKEND=supabase`) and the
/// `FirebaseAuthRepository` skeleton (`BACKEND=firebase`).
///
/// Auth methods return `null` on success and a typed [AuthFailure] on
/// failure. Input is validated in `AuthController` first (see
/// `AuthValidation`); repositories still enforce their own rules.
abstract interface class AuthRepository {
  /// `false` when remote mode was requested without configuration.
  bool get isConfigured;

  /// Creates an unverified account and sends a verification code. The user
  /// is signed in only after [verifyOtp].
  Future<AuthFailure?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  });

  /// Email + password. Returns [AuthErrorCode.emailNotVerified] (and resends
  /// the code) for accounts that never confirmed their email.
  Future<AuthFailure?> signIn({
    required String email,
    required String password,
  });

  /// Google account sign-in (creates the account on first use). Returns
  /// [AuthErrorCode.cancelled] when the user closes the picker.
  Future<AuthFailure?> signInWithGoogle();

  Future<void> signOut();

  /// [mode] is `signup` or `recovery`.
  Future<AuthFailure?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  });

  Future<AuthFailure?> resendOtp({required String email, required String mode});

  /// Sends a reset code. Answers the same way whether or not the account
  /// exists, so it cannot be used to discover accounts.
  Future<AuthFailure?> resetPasswordForEmail(String email);

  /// Sets a new password for the signed-in user. When [currentPassword] is
  /// given (Settings → Change password) it is checked first.
  Future<AuthFailure?> updatePassword(
    String password, {
    String? currentPassword,
  });

  AuthUser? currentUser();

  /// Emits the signed-in user, or `null` after sign-out.
  Stream<AuthUser?> authChanges();

  /// Loads (or creates) the profile. Throws [AuthFailure] for banned users.
  Future<Profile?> fetchProfile(String userId);

  Future<String?> updateProfile(String userId, JsonMap values);
}
