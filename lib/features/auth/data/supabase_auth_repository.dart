import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/data/google_auth.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

/// Supabase-backed [AuthRepository] (`--dart-define=BACKEND=supabase`).
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(
    this.client, {
    this._google = const UnconfiguredGoogleAuth(),
  });

  final SupabaseClient? client;
  final GoogleAuth _google;

  @override
  bool get isConfigured => client != null;

  SupabaseClient get _client {
    final current = client;
    if (current == null) {
      throw const AuthFailure(AuthErrorCode.notConfigured);
    }
    return current;
  }

  /// Maps a Supabase error to a typed failure.
  static AuthFailure _map(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('already')) {
      return const AuthFailure(AuthErrorCode.emailInUse);
    }
    if (message.contains('invalid login') ||
        message.contains('invalid credentials')) {
      return const AuthFailure(AuthErrorCode.invalidCredentials);
    }
    if (message.contains('not confirmed')) {
      return const AuthFailure(AuthErrorCode.emailNotVerified);
    }
    if (message.contains('expired')) {
      return const AuthFailure(AuthErrorCode.codeExpired);
    }
    if (message.contains('invalid') || message.contains('incorrect')) {
      return const AuthFailure(AuthErrorCode.invalidCode);
    }
    if (message.contains('password')) {
      return AuthFailure(AuthErrorCode.weakPassword, message: error.message);
    }
    return AuthFailure.backend(error.message);
  }

  @override
  Future<AuthFailure?> signUp({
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
        return const AuthFailure(AuthErrorCode.emailInUse);
      }
      return null;
    } on AuthException catch (error) {
      return _map(error);
    }
  }

  @override
  Future<AuthFailure?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final userId = response.user?.id;
      if (userId == null) return const AuthFailure(AuthErrorCode.unknown);
      return await _refuseBanned(userId);
    } on AuthException catch (error) {
      final failure = _map(error);
      if (failure.code == AuthErrorCode.emailNotVerified) {
        await resendOtp(email: email.trim(), mode: 'signup');
      }
      return failure;
    }
  }

  /// Exchanges the Google ID token for a Supabase session. Needs a real
  /// [GoogleAuth] and the Google provider enabled in Supabase Auth.
  @override
  Future<AuthFailure?> signInWithGoogle() async {
    if (!_google.isAvailable) {
      return const AuthFailure(AuthErrorCode.googleUnavailable);
    }
    final account = await _google.pickAccount();
    if (account == null) return const AuthFailure(AuthErrorCode.cancelled);
    final idToken = account.idToken;
    if (idToken == null) {
      return const AuthFailure(AuthErrorCode.googleUnavailable);
    }
    try {
      final response = await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: account.accessToken,
      );
      final userId = response.user?.id;
      if (userId == null) return const AuthFailure(AuthErrorCode.unknown);
      return await _refuseBanned(userId);
    } on AuthException catch (error) {
      return _map(error);
    }
  }

  Future<AuthFailure?> _refuseBanned(String userId) async {
    if (!await _isBanned(userId)) return null;
    await signOut();
    return const AuthFailure(AuthErrorCode.banned);
  }

  @override
  Future<void> signOut() async {
    await _google.signOut();
    if (client == null) return;
    await client!.auth.signOut();
  }

  @override
  Future<AuthFailure?> verifyOtp({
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
      final failure = _map(error);
      return failure.code == AuthErrorCode.unknown
          ? const AuthFailure(AuthErrorCode.invalidCode)
          : failure;
    }
  }

  @override
  Future<AuthFailure?> resendOtp({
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
      return _map(error);
    }
  }

  @override
  Future<AuthFailure?> resetPasswordForEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
      return null;
    } on AuthException {
      // Same answer whether or not the account exists.
      return null;
    }
  }

  @override
  Future<AuthFailure?> updatePassword(
    String password, {
    String? currentPassword,
  }) async {
    try {
      final email = _client.auth.currentUser?.email;
      if (email == null) return const AuthFailure(AuthErrorCode.notSignedIn);
      if (currentPassword != null) {
        // Supabase does not check the old password; re-authenticate first.
        try {
          await _client.auth.signInWithPassword(
            email: email,
            password: currentPassword,
          );
        } on AuthException {
          return const AuthFailure(AuthErrorCode.wrongCurrentPassword);
        }
      }
      await _client.auth.updateUser(UserAttributes(password: password));
      return null;
    } on AuthException catch (error) {
      return _map(error);
    }
  }

  @override
  AuthUser? currentUser() => _toUser(client?.auth.currentSession);

  @override
  Stream<AuthUser?> authChanges() {
    final current = client;
    if (current == null) return const Stream.empty();
    return current.auth.onAuthStateChange.map(
      (event) => _toUser(event.session),
    );
  }

  AuthUser? _toUser(Session? session) {
    if (session == null) return null;
    return AuthUser(
      id: session.user.id,
      email: session.user.email,
      accessToken: session.accessToken,
    );
  }

  @override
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
          throw const AuthFailure(AuthErrorCode.banned);
        }
        return profile;
      }
      return await _createDefaultProfile(userId);
    } on PostgrestException {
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
    } on PostgrestException {
      return Profile(
        id: userId,
        fullName: _metaString(meta, 'full_name', 'Brother'),
        goals: _metaList(meta, 'fitness_goals'),
      );
    }
  }

  @override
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
    } on PostgrestException {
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
