import 'dart:convert';

import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Accounts saved on the device. The demo password is the word demo.
/// It is not a production credential.
class LocalAuthRepository extends AuthRepository {
  LocalAuthRepository(this._store) : super(null) {
    _load();
  }

  static const storageKey = 'maxx_local_accounts';
  static const demoEmail = 'demo@maxx.app';
  static const demoPassword = 'demo';

  final KeyValueStore _store;
  final _users = <JsonMap>[];
  String? _sessionEmail;

  @override
  bool get isConfigured => true;

  void _load() {
    final raw = _store.getString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final map = Map<String, Object?>.from(decoded);
        _users.addAll(asJsonList(map['users']));
        final session = map['session'];
        if (session is String && session.isNotEmpty) _sessionEmail = session;
      }
    }
    if (_users.every((row) => row['email'] != demoEmail)) {
      _users.add(_demoUser());
    }
  }

  Future<void> _save() async {
    await _store.setString(
      storageKey,
      jsonEncode({'users': _users, 'session': _sessionEmail}),
    );
  }

  JsonMap? _find(String email) {
    final needle = email.trim().toLowerCase();
    for (final user in _users) {
      if ('${user['email']}'.toLowerCase() == needle) return user;
    }
    return null;
  }

  @override
  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  }) async {
    if (_find(email) != null) {
      return 'This email is already registered. Please sign in instead.';
    }
    _users.add({
      'email': email.trim(),
      'password': password,
      'profile': {
        'id': 'local-${_users.length + 1}',
        'full_name': fullName.trim(),
        'phone': phone,
        'date_of_birth': dob,
        'onboarding_completed': false,
        'xp': 0,
        'plan': 'trial',
        'email': email.trim(),
        ...extra,
      },
    });
    await _save();
    return null;
  }

  @override
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final user = _find(email);
    if (user == null || user['password'] != password) {
      return 'Wrong email or password.';
    }
    _sessionEmail = '${user['email']}';
    await _save();
    return null;
  }

  @override
  Future<void> signOut() async {
    _sessionEmail = null;
    await _save();
  }

  @override
  Future<String?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  }) async {
    if (token.trim().length != 6) {
      return 'Invalid code. Check your email and try again.';
    }
    final user = _find(email);
    if (user == null) return 'No account for that email.';
    _sessionEmail = '${user['email']}';
    await _save();
    return null;
  }

  @override
  Future<String?> resendOtp({
    required String email,
    required String mode,
  }) async {
    if (_find(email) == null) return 'No account for that email.';
    return null;
  }

  @override
  Future<String?> resetPasswordForEmail(String email) async {
    if (_find(email) == null) return 'No account for that email.';
    return null;
  }

  @override
  Future<String?> updatePassword(String password) async {
    final email = _sessionEmail;
    if (email == null) return 'Not logged in';
    final user = _find(email);
    if (user == null) return 'Not logged in';
    user['password'] = password;
    await _save();
    return null;
  }

  @override
  String? currentUserId() {
    final profile = _sessionProfile();
    if (profile == null) return null;
    return readString(profile, 'id');
  }

  @override
  String? currentEmail() => _sessionEmail;

  @override
  Session? currentSession() => null;

  @override
  Stream<AuthState> authChanges() => const Stream.empty();

  @override
  Future<Profile?> fetchProfile(String userId) async {
    for (final user in _users) {
      final profile = asJsonMap(user['profile']);
      if (profile != null && readString(profile, 'id') == userId) {
        return Profile.fromJson(profile);
      }
    }
    return null;
  }

  @override
  Future<String?> updateProfile(String userId, JsonMap values) async {
    for (final user in _users) {
      final profile = asJsonMap(user['profile']);
      if (profile == null || readString(profile, 'id') != userId) continue;
      user['profile'] = {...profile, ...values};
      await _save();
      return null;
    }
    return 'Profile was not found on this device.';
  }

  JsonMap? _sessionProfile() {
    final email = _sessionEmail;
    if (email == null) return null;
    return asJsonMap(_find(email)?['profile']);
  }

  JsonMap _demoUser() {
    final trialEnd = DateTime.now()
        .add(const Duration(days: 5))
        .toIso8601String();
    return {
      'email': demoEmail,
      'password': demoPassword,
      'profile': {
        'id': 'demo-user',
        'full_name': 'Ziad Sabry',
        'username': 'ziad',
        'bio': 'Demo profile stored on this device.',
        'onboarding_completed': true,
        'xp': 860,
        'power_level': 540,
        'plan': 'alpha',
        'subscription_status': 'trialing',
        'trial_end': trialEnd,
        'streak_days': 12,
        'rank': 'Intermediate',
        'height_cm': 180,
        'weight_kg': 78,
        'sleep_hours': 7.5,
        'email': demoEmail,
        'created_at': DateTime.now()
            .subtract(const Duration(days: 18))
            .toIso8601String(),
      },
    };
  }
}
