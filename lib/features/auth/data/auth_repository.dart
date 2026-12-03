import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/profile.dart';

/// Auth and profile operations. Implemented by `DemoAuthRepository`
/// (offline, default), `SupabaseAuthRepository` (`BACKEND=supabase`) and the
/// `FirebaseAuthRepository` skeleton (`BACKEND=firebase`).
///
/// Methods that return `String?` return `null` on success and a user-facing
/// error message on failure.
abstract interface class AuthRepository {
  /// `false` when remote mode was requested without configuration.
  bool get isConfigured;

  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  });

  Future<String?> signIn({required String email, required String password});

  Future<void> signOut();

  Future<String?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  });

  Future<String?> resendOtp({required String email, required String mode});

  Future<String?> resetPasswordForEmail(String email);

  Future<String?> updatePassword(String password);

  AuthUser? currentUser();

  /// Emits the signed-in user, or `null` after sign-out.
  Stream<AuthUser?> authChanges();

  /// Loads (or creates) the profile. Throws [AuthFailure] for banned users.
  Future<Profile?> fetchProfile(String userId);

  Future<String?> updateProfile(String userId, JsonMap values);
}
