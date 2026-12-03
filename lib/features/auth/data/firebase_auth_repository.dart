import 'dart:async';

import 'package:maxx/core/errors/backend_not_connected.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/profile.dart';

/// Skeleton for Firebase Auth + Cloud Firestore (`BACKEND=firebase`).
///
/// It compiles without any Firebase package and reports "not connected" for
/// every call, so the app never depends on Firebase to run. Each method names
/// the Firebase call that replaces it; `docs/BACKEND_ADAPTERS.md` has the
/// step-by-step guide.
class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository();

  static const _notConnected = BackendNotConnected('Firebase');
  static final _failure = AuthFailure(
    AuthErrorCode.notConfigured,
    message: _notConnected.message,
  );

  /// Becomes `true` once `Firebase.initializeApp` has run in `main.dart`.
  @override
  bool get isConfigured => false;

  /// `FirebaseAuth.instance.createUserWithEmailAndPassword`, then
  /// `user.sendEmailVerification()` and a `users/{uid}` profile document
  /// with [fullName], [phone], [dob] and [extra].
  @override
  Future<AuthFailure?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  }) async => _failure;

  /// `FirebaseAuth.instance.signInWithEmailAndPassword`.
  @override
  Future<AuthFailure?> signIn({
    required String email,
    required String password,
  }) async => _failure;

  /// Google: get an ID token from `GoogleAuth.pickAccount()` (the
  /// `google_sign_in` package), then
  /// `FirebaseAuth.instance.signInWithCredential(GoogleAuthProvider
  /// .credential(idToken: account.idToken))`. Create the `users/{uid}`
  /// profile on first sign-in, as [signUp] does. See `docs/AUTH.md`.
  @override
  Future<AuthFailure?> signInWithGoogle() async => _failure;

  /// `FirebaseAuth.instance.signOut()` and `GoogleAuth.signOut()`.
  @override
  Future<void> signOut() async {}

  /// Firebase verifies email with a link, not a 6-digit code. Either keep
  /// this screen for a Cloud Function that issues codes, or route sign-up to
  /// a "check your inbox" screen and reload `currentUser.emailVerified`.
  @override
  Future<AuthFailure?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  }) async => _failure;

  /// `currentUser.sendEmailVerification()` or `sendPasswordResetEmail`.
  @override
  Future<AuthFailure?> resendOtp({
    required String email,
    required String mode,
  }) async => _failure;

  /// `FirebaseAuth.instance.sendPasswordResetEmail(email: email)`.
  @override
  Future<AuthFailure?> resetPasswordForEmail(String email) async => _failure;

  /// `currentUser.updatePassword(password)`. When [currentPassword] is
  /// given, first `reauthenticateWithCredential(EmailAuthProvider
  /// .credential(email: ..., password: currentPassword))` and map
  /// `wrong-password` to `AuthErrorCode.wrongCurrentPassword`.
  @override
  Future<AuthFailure?> updatePassword(
    String password, {
    String? currentPassword,
  }) async => _failure;

  /// Map `FirebaseAuth.instance.currentUser` to [AuthUser] (uid, email).
  @override
  AuthUser? currentUser() => null;

  /// `FirebaseAuth.instance.authStateChanges().map(...)`.
  @override
  Stream<AuthUser?> authChanges() => const Stream.empty();

  /// `FirebaseFirestore.instance.doc('users/$userId').get()`, then
  /// `Profile.fromJson`. Throw `AuthFailure` when `banned` is true.
  @override
  Future<Profile?> fetchProfile(String userId) async => null;

  /// `FirebaseFirestore.instance.doc('users/$userId')`
  /// `.set(values, SetOptions(merge: true))`.
  @override
  Future<String?> updateProfile(String userId, JsonMap values) async =>
      _notConnected.message;
}
