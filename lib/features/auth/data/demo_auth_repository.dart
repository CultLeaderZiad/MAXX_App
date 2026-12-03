import 'dart:async';

import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/data/local_database.dart';
import 'package:maxx/core/data/password_hash.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/profile.dart';

/// Offline [AuthRepository]. Accounts live in the on-device demo database;
/// every verification code is [DemoAccount.otp].
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._db, this._store) {
    final id = _store.getString(sessionKey);
    if (id != null) _current = _userFor(id);
  }

  static const sessionKey = 'maxx_demo_session';
  static const _users = 'auth_users';
  static const _profiles = 'profiles';

  final LocalDatabase _db;
  final KeyValueStore _store;
  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? _current;

  /// Email waiting for OTP confirmation after sign-up or reset.
  String? _pendingEmail;

  @override
  bool get isConfigured => true;

  @override
  AuthUser? currentUser() => _current;

  @override
  Stream<AuthUser?> authChanges() => _changes.stream;

  @override
  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  }) async {
    final normalized = _normalize(email);
    if (_findUser(normalized) != null) {
      return 'This email is already registered. Please sign in instead.';
    }
    final user = await _db.insert(_users, {
      'email': normalized,
      'password_hash': hashDemoPassword(normalized, password),
      'verified': false,
    });
    final now = DateTime.now().toUtc();
    await _db.insert(_profiles, {
      'id': readString(user, 'id'),
      'email': normalized,
      'full_name': fullName.trim().isEmpty ? 'Brother' : fullName.trim(),
      'phone': phone,
      'date_of_birth': dob,
      'role': 'user',
      'plan': 'trial',
      'subscription_status': 'trialing',
      'trial_start': now.toIso8601String(),
      'trial_end': now.add(const Duration(days: 7)).toIso8601String(),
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
    _pendingEmail = normalized;
    return null;
  }

  @override
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = _normalize(email);
    final user = _findUser(normalized);
    if (user == null ||
        readString(user, 'password_hash') !=
            hashDemoPassword(normalized, password)) {
      return 'Invalid login credentials';
    }
    final id = readString(user, 'id');
    final profile = _db.first(_profiles, (row) => row['id'] == id);
    if (profile != null && readBool(profile, 'banned')) {
      return 'Your account has been banned. Contact support.';
    }
    await _startSession(id, normalized);
    return null;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    await _store.remove(sessionKey);
    _changes.add(null);
  }

  @override
  Future<String?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  }) async {
    if (token.trim() != DemoAccount.otp) {
      return 'Invalid code. Check your email and try again.';
    }
    final normalized = _normalize(email.isEmpty ? _pendingEmail ?? '' : email);
    final user = _findUser(normalized);
    if (user == null) return 'No account found for this email.';
    final id = readString(user, 'id');
    await _db.update(_users, {'verified': true}, (row) => row['id'] == id);
    _pendingEmail = null;
    await _startSession(id, normalized);
    return null;
  }

  @override
  Future<String?> resendOtp({
    required String email,
    required String mode,
  }) async {
    return null;
  }

  @override
  Future<String?> resetPasswordForEmail(String email) async {
    // Same answer whether or not the account exists (no user enumeration).
    _pendingEmail = _normalize(email);
    return null;
  }

  @override
  Future<String?> updatePassword(String password) async {
    final user = _current;
    if (user == null) return 'Not logged in';
    final email = user.email ?? '';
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
      throw const AuthFailure('Your account has been banned. Contact support.');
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

  String _normalize(String email) => email.trim().toLowerCase();
}
