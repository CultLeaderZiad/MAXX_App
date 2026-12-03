import 'dart:async';

import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/errors/backend_not_connected.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/data/demo_auth_repository.dart';
import 'package:maxx/features/auth/data/firebase_auth_repository.dart';
import 'package:maxx/features/auth/data/supabase_auth_repository.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return switch (ref.watch(backendKindProvider)) {
    BackendKind.demo => DemoAuthRepository(
      ref.watch(localDatabaseProvider),
      ref.watch(keyValueStoreProvider),
    ),
    BackendKind.supabase => SupabaseAuthRepository(
      ref.watch(supabaseClientProvider),
    ),
    BackendKind.firebase => const FirebaseAuthRepository(),
  };
}

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  AuthSnapshot build() {
    final repo = ref.watch(authRepositoryProvider);
    final user = repo.currentUser();
    final subscription = repo.authChanges().listen((next) {
      if (next == null) {
        state = AuthSnapshot(configured: repo.isConfigured);
        return;
      }
      state = AuthSnapshot(
        userId: next.id,
        email: next.email,
        profile: state.profile?.id == next.id ? state.profile : null,
        loading: state.profile == null,
        configured: repo.isConfigured,
      );
      unawaited(refreshProfile());
    });
    ref.onDispose(subscription.cancel);
    if (user != null) unawaited(refreshProfile());
    return AuthSnapshot(
      userId: user?.id,
      email: user?.email,
      loading: user != null,
      configured: repo.isConfigured,
    );
  }

  Future<void> refreshProfile() async {
    final repo = ref.read(authRepositoryProvider);
    final user = repo.currentUser();
    if (user == null) return;
    final userId = user.id;
    try {
      final profile = await repo.fetchProfile(userId);
      if (profile == null) return;
      state = AuthSnapshot(
        userId: userId,
        email: user.email,
        profile: profile,
        configured: repo.isConfigured,
      );
    } on AuthFailure catch (error) {
      state = AuthSnapshot(configured: repo.isConfigured);
      ref.read(premiumPromptProvider.notifier).show(error.message);
    }
  }

  Future<String?> signIn(String email, String password) {
    if (email.trim().isEmpty || password.isEmpty) {
      return Future.value('Please fill in all fields');
    }
    return _guard(
      (repo) => repo.signIn(email: email, password: password),
    );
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
  }) {
    return _guard(
      (repo) => repo.verifyOtp(email: email, token: token, mode: mode),
    );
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
    if (!repo.isConfigured) return _missing();
    if (userId == null) return 'Not logged in';
    final error = await repo.updateProfile(userId, values);
    if (error == null) await refreshProfile();
    return error;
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
    if (!repo.isConfigured) return _missing();
    return action(repo);
  }

  String _missing() => switch (ref.read(backendKindProvider)) {
    BackendKind.supabase =>
      'Supabase is selected but not configured. Set SUPABASE_URL and '
          'SUPABASE_ANON_KEY, or run without BACKEND for the offline demo.',
    final kind => BackendNotConnected(kind.label).message,
  };
}
