import 'dart:async';

import 'package:maxx/core/config/demo_policy.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/errors/backend_not_connected.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/auth/data/auth_repository.dart';
import 'package:maxx/features/auth/data/demo_auth_repository.dart';
import 'package:maxx/features/auth/data/firebase_auth_repository.dart';
import 'package:maxx/features/auth/data/google_auth.dart';
import 'package:maxx/features/auth/data/supabase_auth_repository.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/auth_validation.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

/// The Google sign-in step. Demo builds get a local demo account; remote
/// builds stay unavailable until a real `GoogleAuth` is added (see
/// `docs/AUTH.md`).
@Riverpod(keepAlive: true)
GoogleAuth googleAuth(Ref ref) => switch (ref.watch(backendKindProvider)) {
  BackendKind.demo => const DemoGoogleAuth(),
  _ => const UnconfiguredGoogleAuth(),
};

/// Demo-only rules (relaxed password, admin on sign-up). Not used by remote
/// backends.
@Riverpod(keepAlive: true)
DemoPolicy demoPolicy(Ref ref) => DemoPolicy.standard;

/// The policy to validate with: the demo's in demo mode, `null` (strict
/// rules) for any remote backend.
@riverpod
DemoPolicy? activeDemoPolicy(Ref ref) =>
    ref.watch(remoteModeProvider) ? null : ref.watch(demoPolicyProvider);

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return switch (ref.watch(backendKindProvider)) {
    BackendKind.demo => DemoAuthRepository(
      ref.watch(localDatabaseProvider),
      ref.watch(keyValueStoreProvider),
      google: ref.watch(googleAuthProvider),
      policy: ref.watch(demoPolicyProvider),
    ),
    BackendKind.supabase => SupabaseAuthRepository(
      ref.watch(supabaseClientProvider),
      google: ref.watch(googleAuthProvider),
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

  Future<AuthFailure?> signIn(String email, String password) {
    final invalid = AuthValidation.signIn(email, password);
    if (invalid != null) return Future.value(invalid);
    return _guard(
      (repo) => repo.signIn(email: email.trim(), password: password),
    );
  }

  Future<AuthFailure?> signInWithGoogle() {
    return _guard((repo) => repo.signInWithGoogle());
  }

  Future<AuthFailure?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String dob,
    Map<String, Object?> extra = const {},
  }) {
    final invalid = AuthValidation.signUp(
      email: email,
      password: password,
      fullName: fullName,
      demo: ref.read(activeDemoPolicyProvider),
    );
    if (invalid != null) return Future.value(invalid);
    return _guard(
      (repo) => repo.signUp(
        email: email.trim(),
        password: password,
        fullName: fullName,
        phone: phone,
        dob: dob,
        extra: extra,
      ),
    );
  }

  Future<AuthFailure?> verifyOtp({
    required String email,
    required String token,
    required String mode,
  }) {
    final invalid = AuthValidation.otp(token);
    if (invalid != null) return Future.value(invalid);
    return _guard(
      (repo) => repo.verifyOtp(email: email, token: token.trim(), mode: mode),
    );
  }

  Future<AuthFailure?> resendOtp({
    required String email,
    required String mode,
  }) {
    return _guard((repo) => repo.resendOtp(email: email, mode: mode));
  }

  Future<AuthFailure?> sendReset(String email) {
    final invalid = AuthValidation.email(email);
    if (invalid != null) return Future.value(invalid);
    return _guard((repo) => repo.resetPasswordForEmail(email.trim()));
  }

  /// Sets a new password. Pass [currentPassword] from Settings so it is
  /// checked first; the reset flow (after a recovery code) omits it.
  Future<AuthFailure?> updatePassword(
    String password, {
    String? confirm,
    String? currentPassword,
  }) {
    final demo = ref.read(activeDemoPolicyProvider);
    final invalid = confirm == null
        ? AuthValidation.newPassword(password, demo: demo)
        : AuthValidation.passwordChange(password, confirm, demo: demo);
    if (invalid != null) return Future.value(invalid);
    if (currentPassword != null && currentPassword.isEmpty) {
      return Future.value(const AuthFailure(AuthErrorCode.missingFields));
    }
    return _guard(
      (repo) => repo.updatePassword(password, currentPassword: currentPassword),
    );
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

  Future<AuthFailure?> _guard(
    Future<AuthFailure?> Function(AuthRepository repo) action,
  ) async {
    final repo = ref.read(authRepositoryProvider);
    if (!repo.isConfigured) {
      return AuthFailure(AuthErrorCode.notConfigured, message: _missing());
    }
    try {
      return await action(repo);
    } on AuthFailure catch (failure) {
      return failure;
    }
  }

  String _missing() => switch (ref.read(backendKindProvider)) {
    BackendKind.supabase =>
      'Supabase is selected but not configured. Set SUPABASE_URL and '
          'SUPABASE_ANON_KEY, or run without BACKEND for the offline demo.',
    final kind => BackendNotConnected(kind.label).message,
  };
}
