import 'dart:async';

import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/data/local_auth_repository.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  if (!Env.useRemote) {
    return LocalAuthRepository(ref.watch(keyValueStoreProvider));
  }
  return AuthRepository(ref.watch(supabaseClientProvider));
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthSnapshot build() {
    final repo = ref.watch(authRepositoryProvider);
    final session = repo.currentSession();
    final subscription = repo.authChanges().listen((event) {
      final next = event.session;
      if (next == null) {
        state = AuthSnapshot(configured: repo.isConfigured);
        return;
      }
      state = AuthSnapshot(
        userId: next.user.id,
        email: next.user.email,
        profile: state.profile?.id == next.user.id ? state.profile : null,
        loading: state.profile == null,
        configured: repo.isConfigured,
      );
      unawaited(refreshProfile());
    });
    final userId = session?.user.id ?? repo.currentUserId();
    RealtimeChannel? profileChannel;
    if (userId != null) {
      profileChannel = ref
          .read(contentRepositoryProvider)
          .listen(
            name: 'profile:$userId',
            table: 'profiles',
            event: PostgresChangeEvent.update,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: userId,
            ),
            onChange: (payload) {
              final row = asJsonMap(payload.newRecord);
              if (row == null) return;
              final profile = Profile.fromJson(row);
              if (profile.banned) {
                unawaited(signOut());
                return;
              }
              state = AuthSnapshot(
                userId: userId,
                email: repo.currentEmail(),
                profile: profile,
                configured: repo.isConfigured,
              );
            },
          );
    }
    ref.onDispose(() {
      subscription.cancel();
      if (profileChannel != null) {
        ref.read(contentRepositoryProvider).stop(profileChannel);
      }
    });
    if (userId != null) unawaited(refreshProfile());
    return AuthSnapshot(
      userId: userId,
      email: session?.user.email ?? repo.currentEmail(),
      loading: userId != null,
      configured: repo.isConfigured,
    );
  }

  Future<void> refreshProfile() async {
    final repo = ref.read(authRepositoryProvider);
    final userId = repo.currentUserId();
    if (userId == null) return;
    try {
      final profile = await repo.fetchProfile(userId);
      if (profile == null) return;
      state = AuthSnapshot(
        userId: userId,
        email: repo.currentEmail(),
        profile: profile,
        configured: repo.isConfigured,
      );
    } on AuthException catch (error) {
      state = AuthSnapshot(configured: repo.isConfigured);
      ref.read(premiumPromptProvider.notifier).show(error.message);
    }
  }

  Future<String?> signIn(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Please fill in all fields';
    }
    final error = await _guard(
      (repo) => repo.signIn(email: email, password: password),
    );
    if (error == null) await refreshProfile();
    return error;
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  }) {
    return _guard(
      (repo) => repo.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        dob: dob,
        extra: extra,
      ),
    );
  }

  Future<String?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  }) async {
    final error = await _guard(
      (repo) => repo.verifyOtp(email: email, token: token, mode: mode),
    );
    if (error == null) await refreshProfile();
    return error;
  }

  Future<String?> resendOtp({required String email, required String mode}) {
    return _guard((repo) => repo.resendOtp(email: email, mode: mode));
  }

  Future<String?> sendReset(String email) {
    if (email.trim().isEmpty) return Future.value('Please enter your email');
    return _guard((repo) => repo.resetPasswordForEmail(email));
  }

  Future<String?> updatePassword(String password) {
    return _guard((repo) => repo.updatePassword(password));
  }

  Future<String?> updateProfile(JsonMap values) async {
    final repo = ref.read(authRepositoryProvider);
    final userId = state.userId;
    if (!repo.isConfigured) return _missing;
    if (userId == null) return 'Not logged in';
    final error = await repo.updateProfile(userId, values);
    if (error == null) await refreshProfile();
    return error;
  }

  Future<void> enterDemo() async {
    if (!Env.useRemote) {
      await ref
          .read(authRepositoryProvider)
          .signIn(
            email: LocalAuthRepository.demoEmail,
            password: LocalAuthRepository.demoPassword,
          );
      await refreshProfile();
      return;
    }
    final trialEnd = DateTime.now()
        .add(const Duration(days: 5))
        .toIso8601String();
    state = AuthSnapshot(
      userId: 'demo-user',
      email: 'demo@maxx.app',
      profile: Profile(
        id: 'demo-user',
        fullName: 'Ziad Sabry',
        username: 'ziad',
        bio: 'Demo profile. Nothing here is saved.',
        onboardingCompleted: true,
        xp: 860,
        powerLevel: 540,
        plan: 'alpha',
        subscriptionStatus: 'trialing',
        trialEnd: trialEnd,
        streakDays: 12,
        rank: 'Intermediate',
        heightCm: 180,
        weightKg: 78,
        sleepHours: 7.5,
        createdAt: DateTime.now()
            .subtract(const Duration(days: 18))
            .toIso8601String(),
      ),
    );
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = AuthSnapshot(
      configured: ref.read(authRepositoryProvider).isConfigured,
    );
  }

  Future<String?> _guard(
    Future<String?> Function(AuthRepository repo) action,
  ) async {
    final repo = ref.read(authRepositoryProvider);
    if (!repo.isConfigured) return _missing;
    return action(repo);
  }

  static const _missing =
      'Supabase is not configured. Set SUPABASE_URL and SUPABASE_ANON_KEY.';
}
