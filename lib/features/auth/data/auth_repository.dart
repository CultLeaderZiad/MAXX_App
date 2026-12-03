import 'package:maxx/core/logging/maxx_log.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository(this.client);

  final SupabaseClient? client;

  bool get isConfigured => client != null;

  SupabaseClient get _client {
    final current = client;
    if (current == null) {
      throw const AuthException('Supabase is not configured.');
    }
    return current;
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': fullName.trim(),
          'phone': phone,
          'date_of_birth': dob,
          ...extra,
        },
      );
      final identities = response.user?.identities;
      if (identities != null && identities.isEmpty) {
        return 'This email is already registered. Please sign in instead.';
      }
      return null;
    } on AuthException catch (error) {
      if (error.message.toLowerCase().contains('already')) {
        return 'This email is already registered. Please sign in instead.';
      }
      return error.message;
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final userId = response.user?.id;
      if (userId == null) return 'Sign in failed';
      final banned = await _isBanned(userId);
      if (banned) {
        await _client.auth.signOut();
        return 'Your account has been banned. Contact support.';
      }
      return null;
    } on AuthException catch (error) {
      return error.message;
    }
  }

  Future<void> signOut() async {
    if (client == null) return;
    await client!.auth.signOut();
  }

  Future<String?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  }) async {
    try {
      if (mode == 'recovery') {
        await _client.auth.verifyOTP(
          email: email,
          token: token,
          type: OtpType.recovery,
        );
        return null;
      }
      try {
        await _client.auth.verifyOTP(
          email: email,
          token: token,
          type: OtpType.signup,
        );
        return null;
      } on AuthException {
        await _client.auth.verifyOTP(
          email: email,
          token: token,
          type: OtpType.email,
        );
        return null;
      }
    } on AuthException catch (error) {
      final message = error.message.toLowerCase();
      if (message.contains('expired')) {
        return 'Code expired. Tap Resend to get a new code.';
      }
      if (message.contains('invalid') || message.contains('incorrect')) {
        return 'Invalid code. Check your email and try again.';
      }
      return error.message.isEmpty ? 'Verification failed' : error.message;
    }
  }

  Future<String?> resendOtp({
    required String email,
    required String mode,
  }) async {
    try {
      if (mode == 'recovery') {
        await _client.auth.resetPasswordForEmail(email);
        return null;
      }
      if (mode == 'signup') {
        try {
          await _client.auth.resend(type: OtpType.signup, email: email);
          return null;
        } on AuthException {
          await _client.auth.signInWithOtp(
            email: email,
            shouldCreateUser: false,
          );
          return null;
        }
      }
      await _client.auth.signInWithOtp(email: email, shouldCreateUser: false);
      return null;
    } on AuthException catch (error) {
      return error.message;
    }
  }

  Future<String?> resetPasswordForEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
      return null;
    } on AuthException catch (error) {
      return error.message;
    }
  }

  Future<String?> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
      return null;
    } on AuthException catch (error) {
      return error.message;
    }
  }

  String? currentUserId() => client?.auth.currentUser?.id;

  String? currentEmail() => client?.auth.currentUser?.email;

  Session? currentSession() => client?.auth.currentSession;

  Stream<AuthState> authChanges() {
    final current = client;
    if (current == null) return const Stream.empty();
    return current.auth.onAuthStateChange;
  }

  Future<Profile?> fetchProfile(String userId) async {
    try {
      final row = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      final map = asJsonMap(row);
      if (map != null) {
        final profile = Profile.fromJson(map);
        if (profile.banned) {
          await signOut();
          throw const AuthException(
            'Your account has been banned. Contact support.',
          );
        }
        return profile;
      }
      return await _createDefaultProfile(userId);
    } on AuthException {
      rethrow;
    } on PostgrestException catch (error, stack) {
      MaxxLog.error('profile fetch failed', error, stack);
      return _createDefaultProfile(userId);
    }
  }

  Future<Profile?> _createDefaultProfile(String userId) async {
    final user = _client.auth.currentUser;
    final meta = user?.userMetadata ?? <String, dynamic>{};
    final payload = <String, Object?>{
      'id': userId,
      'full_name': _metaString(meta, 'full_name', 'Brother'),
      'role': 'user',
      'xp': 0,
      'power_level': 0,
      'onboarding_completed': false,
      'level_title': 'Beginner',
      'goals': _metaList(meta, 'fitness_goals'),
      'weak_spots': <String>[],
      'height_cm': meta['height_cm'],
      'weight_kg': meta['weight_kg'],
      'body_type': meta['body_type'],
      'play_type': meta['play_type'],
    };
    try {
      final inserted = await _client
          .from('profiles')
          .insert(payload)
          .select()
          .maybeSingle();
      final map = asJsonMap(inserted);
      if (map == null) return null;
      return Profile.fromJson(map);
    } on PostgrestException catch (error, stack) {
      MaxxLog.error('profile insert failed', error, stack);
      return Profile(
        id: userId,
        fullName: _metaString(meta, 'full_name', 'Brother'),
        goals: _metaList(meta, 'fitness_goals'),
      );
    }
  }

  Future<String?> updateProfile(String userId, JsonMap values) async {
    try {
      await _client.from('profiles').update(values).eq('id', userId);
      return null;
    } on PostgrestException catch (error) {
      return error.message;
    }
  }

  Future<bool> _isBanned(String userId) async {
    try {
      final row = await _client
          .from('profiles')
          .select('banned')
          .eq('id', userId)
          .maybeSingle();
      final map = asJsonMap(row);
      if (map == null) return false;
      return readBool(map, 'banned');
    } on PostgrestException catch (error, stack) {
      MaxxLog.error('banned check failed', error, stack);
      return false;
    }
  }

  String _metaString(Map<String, dynamic> meta, String key, String fallback) {
    final value = meta[key];
    if (value == null) return fallback;
    final text = '$value';
    return text.isEmpty ? fallback : text;
  }

  List<String> _metaList(Map<String, dynamic> meta, String key) {
    final value = meta[key];
    if (value is List) return [for (final item in value) '$item'];
    return const [];
  }
}
