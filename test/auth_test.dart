import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/core/config/demo_policy.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/data/local_database.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/features/auth/data/demo_auth_repository.dart';
import 'package:maxx/features/auth/data/google_auth.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/domain/auth_validation.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';

class _CancelledGoogle implements GoogleAuth {
  @override
  bool get isAvailable => true;
  @override
  bool get isDemo => true;
  @override
  Future<GoogleAccount?> pickAccount() async => null;
  @override
  Future<void> signOut() async {}
}

void main() {
  late MemoryStore store;
  late LocalDatabase db;
  late DemoAuthRepository auth;

  setUp(() {
    store = MemoryStore();
    db = LocalDatabase.open(store, seed: demoSeed);
    auth = DemoAuthRepository(db, store);
  });

  Future<void> signUp(String email, [String password = 'Recruit123!']) async {
    expect(
      await auth.signUp(
        email: email,
        password: password,
        fullName: 'New Recruit',
        phone: '',
        dob: '2000-01-01',
      ),
      isNull,
    );
  }

  group('validation', () {
    test('email, password, name and code rules', () {
      expect(AuthValidation.email('')?.code, AuthErrorCode.missingFields);
      expect(AuthValidation.email('nope')?.code, AuthErrorCode.invalidEmail);
      expect(AuthValidation.email('a@b.c')?.code, AuthErrorCode.invalidEmail);
      expect(AuthValidation.email(' Me@Maxx.app '), isNull);
      expect(AuthValidation.newPassword('short1')?.code, isNotNull);
      expect(AuthValidation.newPassword('allletters')?.code, isNotNull);
      expect(AuthValidation.newPassword('12345678')?.code, isNotNull);
      expect(AuthValidation.newPassword('Recruit123'), isNull);
      expect(AuthValidation.name('A')?.code, AuthErrorCode.invalidName);
      expect(AuthValidation.otp('12a456')?.code, AuthErrorCode.invalidCode);
      expect(AuthValidation.otp('123456'), isNull);
      expect(
        AuthValidation.passwordChange('Recruit123', 'Recruit124')?.code,
        AuthErrorCode.passwordMismatch,
      );
      expect(DemoAccount.password, isNot(isEmpty));
      expect(AuthValidation.newPassword(DemoAccount.password), isNull);
    });

    test('the repository refuses weak input too', () async {
      final failure = await auth.signUp(
        email: 'x@maxx.app',
        password: 'weak',
        fullName: 'Recruit',
        phone: '',
        dob: '',
      );
      expect(failure?.code, AuthErrorCode.weakPassword);
    });

    test('the controller rejects bad input before calling a backend', () async {
      final container = ProviderContainer(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      final controller = container.read(authControllerProvider.notifier);
      expect(
        (await controller.signIn('', ''))?.code,
        AuthErrorCode.missingFields,
      );
      expect(
        (await controller.signIn('not-an-email', 'x'))?.code,
        AuthErrorCode.invalidEmail,
      );
      expect(
        (await controller.sendReset('bad'))?.code,
        AuthErrorCode.invalidEmail,
      );
      expect(
        (await controller.verifyOtp(
          email: 'a@b.co',
          token: '12',
          mode: 'x',
        ))?.code,
        AuthErrorCode.invalidCode,
      );
    });
  });

  group('email verification', () {
    test(
      'an unverified account cannot sign in until it enters the code',
      () async {
        await signUp('verify@maxx.app');
        expect(auth.currentUser(), isNull);
        // Restart before verifying: the code is gone, sign-in sends a new one.
        auth = DemoAuthRepository(db, store);
        final failure = await auth.signIn(
          email: 'verify@maxx.app',
          password: 'Recruit123!',
        );
        expect(failure?.code, AuthErrorCode.emailNotVerified);
        expect(auth.currentUser(), isNull);
        expect(
          await auth.verifyOtp(
            email: 'verify@maxx.app',
            token: DemoAccount.otp,
            mode: 'signup',
          ),
          isNull,
        );
        expect(auth.currentUser()?.email, 'verify@maxx.app');
        await auth.signOut();
        expect(
          await auth.signIn(email: 'Verify@Maxx.app ', password: 'Recruit123!'),
          isNull,
        );
      },
    );

    test('five wrong codes lock the code until a resend', () async {
      await signUp('lock@maxx.app');
      for (var i = 0; i < DemoAuthRepository.maxCodeAttempts - 1; i++) {
        final failure = await auth.verifyOtp(
          email: 'lock@maxx.app',
          token: '000000',
          mode: 'signup',
        );
        expect(failure?.code, AuthErrorCode.invalidCode);
      }
      expect(
        (await auth.verifyOtp(
          email: 'lock@maxx.app',
          token: '000000',
          mode: 'signup',
        ))?.code,
        AuthErrorCode.tooManyAttempts,
      );
      expect(
        (await auth.verifyOtp(
          email: 'lock@maxx.app',
          token: DemoAccount.otp,
          mode: 'signup',
        ))?.code,
        AuthErrorCode.tooManyAttempts,
      );
      await auth.resendOtp(email: 'lock@maxx.app', mode: 'signup');
      expect(
        await auth.verifyOtp(
          email: 'lock@maxx.app',
          token: DemoAccount.otp,
          mode: 'signup',
        ),
        isNull,
      );
    });
  });

  group('password reset and change', () {
    test(
      'forgot password: code, new password, old one stops working',
      () async {
        expect(await auth.resetPasswordForEmail(DemoAccount.email), isNull);
        expect(
          await auth.verifyOtp(
            email: DemoAccount.email,
            token: DemoAccount.otp,
            mode: 'recovery',
          ),
          isNull,
        );
        expect(await auth.updatePassword('NewPass123'), isNull);
        await auth.signOut();
        expect(
          (await auth.signIn(
            email: DemoAccount.email,
            password: DemoAccount.password,
          ))?.code,
          AuthErrorCode.invalidCredentials,
        );
        expect(
          await auth.signIn(email: DemoAccount.email, password: 'NewPass123'),
          isNull,
        );
      },
    );

    test('reset answers the same for unknown emails', () async {
      expect(await auth.resetPasswordForEmail('nobody@maxx.app'), isNull);
      expect(
        (await auth.verifyOtp(
          email: 'nobody@maxx.app',
          token: DemoAccount.otp,
          mode: 'recovery',
        ))?.code,
        AuthErrorCode.invalidCode,
      );
      expect(auth.currentUser(), isNull);
    });

    test('change password checks the current one', () async {
      await auth.signIn(
        email: DemoAccount.email,
        password: DemoAccount.password,
      );
      expect(
        (await auth.updatePassword(
          'NewPass123',
          currentPassword: 'wrong-pass1',
        ))?.code,
        AuthErrorCode.wrongCurrentPassword,
      );
      expect(
        await auth.updatePassword(
          'NewPass123',
          currentPassword: DemoAccount.password,
        ),
        isNull,
      );
    });

    test('updatePassword needs a session', () async {
      expect(
        (await auth.updatePassword('NewPass123'))?.code,
        AuthErrorCode.notSignedIn,
      );
    });
  });

  group('session', () {
    test('restores on restart and clears on sign-out', () async {
      await auth.signIn(
        email: DemoAccount.email,
        password: DemoAccount.password,
      );
      final restarted = DemoAuthRepository(
        LocalDatabase.open(store, seed: demoSeed),
        store,
      );
      expect(restarted.currentUser()?.id, DemoAccount.userId);
      await restarted.signOut();
      expect(store.getString(DemoAuthRepository.sessionKey), isNull);
      expect(
        DemoAuthRepository(db, store).currentUser(),
        isNull,
      );
    });
  });

  group('Google (demo)', () {
    test('first use creates a verified account, then reuses it', () async {
      expect(await auth.signInWithGoogle(), isNull);
      final user = auth.currentUser()!;
      expect(user.email, DemoAccount.googleEmail);
      final profile = await auth.fetchProfile(user.id);
      expect(profile?.fullName, DemoAccount.googleName);
      expect(profile?.onboardingCompleted, isFalse);
      expect(profile?.plan, isNull);
      await auth.signOut();

      expect(await auth.signInWithGoogle(), isNull);
      expect(auth.currentUser()?.id, user.id);
      expect(
        db
            .select('auth_users')
            .where(
              (row) => row['email'] == DemoAccount.googleEmail,
            ),
        hasLength(1),
      );
      // No password was set, so email sign-in is refused.
      await auth.signOut();
      expect(
        (await auth.signIn(
          email: DemoAccount.googleEmail,
          password: 'Anything123',
        ))?.code,
        AuthErrorCode.invalidCredentials,
      );
      // The session survives a restart like any other.
      await auth.signInWithGoogle();
      expect(DemoAuthRepository(db, store).currentUser()?.id, user.id);
    });

    test('cancelling the picker signs nobody in', () async {
      final cancelled = DemoAuthRepository(
        db,
        store,
        google: _CancelledGoogle(),
      );
      expect(
        (await cancelled.signInWithGoogle())?.code,
        AuthErrorCode.cancelled,
      );
      expect(cancelled.currentUser(), isNull);
    });

    test('remote builds without Google set up say so', () async {
      final none = DemoAuthRepository(
        db,
        store,
        google: const UnconfiguredGoogleAuth(),
      );
      expect(
        (await none.signInWithGoogle())?.code,
        AuthErrorCode.googleUnavailable,
      );
    });
  });

  group('demo policy (demo mode only)', () {
    test('123456 is accepted for sign-up and sign-in in demo mode', () async {
      expect(
        await auth.signUp(
          email: 'ziad@gmail.com',
          password: '123456',
          fullName: 'Ziad',
          phone: '',
          dob: '2000-01-01',
        ),
        isNull,
      );
      expect(
        await auth.verifyOtp(
          email: 'ziad@gmail.com',
          token: DemoAccount.otp,
          mode: 'signup',
        ),
        isNull,
      );
      final profile = await auth.fetchProfile(auth.currentUser()!.id);
      expect(profile?.isAdmin, isTrue);
      expect(profile?.plan, isNull);
      await auth.signOut();
      expect(
        await auth.signIn(email: 'ziad@gmail.com', password: '123456'),
        isNull,
      );
    });

    test('the demo still needs 6 characters', () async {
      final failure = await auth.signUp(
        email: 'short@gmail.com',
        password: '12345',
        fullName: 'Short',
        phone: '',
        dob: '',
      );
      expect(failure?.code, AuthErrorCode.weakPassword);
    });

    test('admin on sign-up can be switched off in the policy', () async {
      final strict = DemoAuthRepository(
        db,
        store,
        policy: const DemoPolicy(adminOnSignUp: false),
      );
      await strict.signUp(
        email: 'user@gmail.com',
        password: '123456',
        fullName: 'Plain User',
        phone: '',
        dob: '',
      );
      await strict.verifyOtp(
        email: 'user@gmail.com',
        token: DemoAccount.otp,
        mode: 'signup',
      );
      final profile = await strict.fetchProfile(strict.currentUser()!.id);
      expect(profile?.isAdmin, isFalse);
    });

    test('the Google demo account is an admin too', () async {
      await auth.signInWithGoogle();
      final profile = await auth.fetchProfile(auth.currentUser()!.id);
      expect(profile?.isAdmin, isTrue);
    });

    test('remote mode keeps strict rules and never relaxes them', () async {
      final container = ProviderContainer(
        overrides: [
          keyValueStoreProvider.overrideWithValue(store),
          backendKindProvider.overrideWithValue(BackendKind.supabase),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(activeDemoPolicyProvider), isNull);
      final failure = await container
          .read(authControllerProvider.notifier)
          .signUp(
            email: 'ziad@gmail.com',
            password: '123456',
            fullName: 'Ziad',
            phone: '',
            dob: '2000-01-01',
          );
      expect(failure?.code, AuthErrorCode.weakPassword);
      expect(
        AuthValidation.newPassword('123456')?.code,
        AuthErrorCode.weakPassword,
      );
    });

    test('demo mode validates with the demo policy', () {
      final container = ProviderContainer(
        overrides: [keyValueStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      expect(container.read(activeDemoPolicyProvider), isNotNull);
      expect(
        AuthValidation.newPassword(
          '123456',
          demo: container.read(activeDemoPolicyProvider),
        ),
        isNull,
      );
    });
  });
}
