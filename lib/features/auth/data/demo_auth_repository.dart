import 'dart:async';

import 'package:maxx/core/config/demo_policy.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/data/local_database.dart';
import 'package:maxx/core/data/password_hash.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/data/google_auth.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/auth_validation.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';

/// Offline [AuthRepository]. Accounts live in the on-device demo database;
/// every verification code is [DemoAccount.otp]. The session (the user id)
/// is kept in the key-value store, so it survives an app restart.
///
/// Demo only: everything here runs on the device and can be changed by
/// anyone with the device. Real builds use a server (Supabase/Firebase).
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(
    this._db,
    this._store, {
    this._google = const DemoGoogleAuth(),
    this.policy = DemoPolicy.standard,
  }) {
    final id = _store.getString(sessionKey);
    if (id != null) _current = _userFor(id);
  }

  static const sessionKey = 'maxx_demo_session';
  static const maxCodeAttempts = 5;
  static const _users = 'auth_users';
  static const _profiles = 'profiles';

  final DemoPolicy policy;
  final LocalDatabase _db;
  final KeyValueStore _store;
  final GoogleAuth _google;
  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? _current;

  /// Email waiting for a code after sign-up, sign-in or reset.
  String? _pendingEmail;
  var _wrongCodes = 0;

  @override
  bool get isConfigured => true;

  @override
  AuthUser? currentUser() => _current;

  @override
  Stream<AuthUser?> authChanges() => _changes.stream;

  @override
  Future<AuthFailure?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  }) async {
    final invalid = AuthValidation.signUp(
      email: email,
      password: password,
      fullName: fullName,
      demo: policy,
    );
    if (invalid != null) return invalid;
    final normalized = AuthValidation.normalizeEmail(email);
    if (_findUser(normalized) != null) {
      return const AuthFailure(AuthErrorCode.emailInUse);
    }
    final user = await _db.insert(_users, {
      'email': normalized,
      'password_hash': hashDemoPassword(normalized, password),
      'verified': false,
      'providers': const ['password'],
    });
    await _createProfile(
      id: readString(user, 'id'),
      email: normalized,
      fullName: fullName,
      phone: phone,
      dob: dob,
      extra: extra,
    );
    _awaitCode(normalized);
    return null;
  }

  @override
  Future<AuthFailure?> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = AuthValidation.normalizeEmail(email);
    final user = _findUser(normalized);
    final hash = user == null ? null : readString(user, 'password_hash');
    if (user == null ||
        hash == null ||
        hash.isEmpty ||
        hash != hashDemoPassword(normalized, password)) {
      return const AuthFailure(AuthErrorCode.invalidCredentials);
    }
    final id = readString(user, 'id');
    if (_isBanned(id)) return const AuthFailure(AuthErrorCode.banned);
    if (!readBool(user, 'verified')) {
      _awaitCode(normalized);
      return const AuthFailure(AuthErrorCode.emailNotVerified);
    }
    await _startSession(id, normalized);
    return null;
  }

  @override
  Future<AuthFailure?> signInWithGoogle() async {
    if (!_google.isAvailable) {
      return const AuthFailure(AuthErrorCode.googleUnavailable);
    }
    final account = await _google.pickAccount();
    if (account == null) return const AuthFailure(AuthErrorCode.cancelled);
    final email = AuthValidation.normalizeEmail(account.email);
    var user = _findUser(email);
    if (user == null) {
      // First Google sign-in creates a verified account without a password.
      user = await _db.insert(_users, {
        'email': email,
        'password_hash': '',
        'verified': true,
        'providers': const ['google'],
      });
      await _createProfile(
        id: readString(user, 'id'),
        email: email,
        fullName: account.displayName,
      );
    } else {
      // Google has confirmed the address, so link it to the account.
      final providers = {...readStringList(user, 'providers'), 'google'};
      await _db.update(_users, {
        'verified': true,
        'providers': providers.toList(),
      }, (row) => row['id'] == user!['id']);
    }
    final id = readString(user, 'id');
    if (_isBanned(id)) {
      await _google.signOut();
      return const AuthFailure(AuthErrorCode.banned);
    }
    await _startSession(id, email);
    return null;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _pendingEmail = null;
    await _google.signOut();
    await _store.remove(sessionKey);
    _changes.add(null);
  }

  @override
  Future<AuthFailure?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  }) async {
    final normalized = AuthValidation.normalizeEmail(
      email.isEmpty ? _pendingEmail ?? '' : email,
    );
    if (_pendingEmail == null || _pendingEmail != normalized) {
      return const AuthFailure(AuthErrorCode.codeExpired);
    }
    if (_wrongCodes >= maxCodeAttempts) {
      return const AuthFailure(AuthErrorCode.tooManyAttempts);
    }
    if (token.trim() != DemoAccount.otp) {
      _wrongCodes += 1;
      return _wrongCodes >= maxCodeAttempts
          ? const AuthFailure(AuthErrorCode.tooManyAttempts)
          : const AuthFailure(AuthErrorCode.invalidCode);
    }
    final user = _findUser(normalized);
    if (user == null) return const AuthFailure(AuthErrorCode.invalidCode);
    final id = readString(user, 'id');
    if (_isBanned(id)) return const AuthFailure(AuthErrorCode.banned);
    await _db.update(_users, {'verified': true}, (row) => row['id'] == id);
    _pendingEmail = null;
    _wrongCodes = 0;
    await _startSession(id, normalized);
    return null;
  }

  @override
  Future<AuthFailure?> resendOtp({
    required String email,
    required String mode,
  }) async {
    _awaitCode(AuthValidation.normalizeEmail(email));
    return null;
  }

  @override
  Future<AuthFailure?> resetPasswordForEmail(String email) async {
    // Same answer whether or not the account exists (no user enumeration).
    _awaitCode(AuthValidation.normalizeEmail(email));
    return null;
  }

  @override
  Future<AuthFailure?> updatePassword(
    String password, {
    String? currentPassword,
  }) async {
    final user = _current;
    if (user == null) return const AuthFailure(AuthErrorCode.notSignedIn);
    final weak = AuthValidation.newPassword(password, demo: policy);
    if (weak != null) return weak;
    final email = user.email ?? '';
    if (currentPassword != null) {
      final row = _findUser(email);
      final hash = row == null ? '' : readString(row, 'password_hash');
      // Google-only accounts have no password yet and may set one.
      if (hash.isNotEmpty && hash != hashDemoPassword(email, currentPassword)) {
        return const AuthFailure(AuthErrorCode.wrongCurrentPassword);
      }
    }
    await _db.update(_users, {
      'password_hash': hashDemoPassword(email, password),
    }, (row) => row['id'] == user.id);
    return null;
  }

  @override
  Future<Profile?> fetchProfile(String userId) async {
    final row = _db.first(_profiles, (row) => row['id'] == userId);
    if (row == null) return null;
    final profile = Profile.fromJson(row);
    if (profile.banned) {
      await signOut();
      throw const AuthFailure(AuthErrorCode.banned);
    }
    await _db.update(_profiles, {
      'last_active': DateTime.now().toUtc().toIso8601String(),
    }, (row) => row['id'] == userId);
    return profile;
  }

  @override
  Future<String?> updateProfile(String userId, JsonMap values) async {
    final changed = await _db.update(
      _profiles,
      values,
      (row) => row['id'] == userId,
    );
    return changed == 0 ? 'Profile not found' : null;
  }

  Future<void> _createProfile({
    required String id,
    required String email,
    required String fullName,
    String phone = '',
    String dob = '',
    Map<String, Object?> extra = const {},
  }) {
    return _db.insert(_profiles, {
      'id': id,
      'email': email,
      'full_name': fullName.trim().isEmpty ? 'Brother' : fullName.trim(),
      'phone': phone,
      'date_of_birth': dob,
      // Demo policy: new demo accounts are admins (everything unlocked).
      'role': policy.adminOnSignUp ? UserRole.admin : UserRole.user,
      // No plan yet: the free trial starts when the user picks a plan.
      'plan': null,
      'subscription_status': SubscriptionStatus.none,
      'xp': 0,
      'power_level': 0,
      'level_title': 'Beginner',
      'onboarding_completed': false,
      'goals': extra['fitness_goals'] ?? const <String>[],
      'weak_spots': const <String>[],
      'height_cm': extra['height_cm'],
      'weight_kg': extra['weight_kg'],
      'body_type': extra['body_type'],
      'play_type': extra['play_type'],
      'banned': false,
    });
  }

  void _awaitCode(String email) {
    _pendingEmail = email;
    _wrongCodes = 0;
  }

  bool _isBanned(String id) {
    final profile = _db.first(_profiles, (row) => row['id'] == id);
    return profile != null && readBool(profile, 'banned');
  }

  Future<void> _startSession(String id, String email) async {
    _current = AuthUser(id: id, email: email);
    await _store.setString(sessionKey, id);
    _changes.add(_current);
  }

  AuthUser? _userFor(String id) {
    final user = _db.first(_users, (row) => row['id'] == id);
    if (user == null) return null;
    return AuthUser(id: id, email: readString(user, 'email'));
  }

  JsonMap? _findUser(String email) =>
      _db.first(_users, (row) => row['email'] == email);
}
