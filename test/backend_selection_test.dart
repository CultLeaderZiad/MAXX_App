import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/errors/backend_not_connected.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/auth/data/demo_auth_repository.dart';
import 'package:maxx/features/auth/data/firebase_auth_repository.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/content/data/demo_content_repository.dart';
import 'package:maxx/features/content/data/firebase_content_repository.dart';

ProviderContainer _container(BackendKind kind) {
  final container = ProviderContainer(
    overrides: [backendKindProvider.overrideWithValue(kind)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('BackendKind.parse', () {
    test('defaults to the offline demo', () {
      expect(BackendKind.parse(''), BackendKind.demo);
      expect(BackendKind.parse('nonsense'), BackendKind.demo);
    });

    test('reads names case-insensitively', () {
      expect(BackendKind.parse('Firebase'), BackendKind.firebase);
      expect(BackendKind.parse(' supabase '), BackendKind.supabase);
    });

    test('USE_REMOTE=true still selects Supabase', () {
      expect(BackendKind.parse('', useRemote: true), BackendKind.supabase);
    });
  });

  test('demo is the default wiring', () {
    final container = _container(BackendKind.demo);
    expect(container.read(authRepositoryProvider), isA<DemoAuthRepository>());
    expect(
      container.read(contentRepositoryProvider),
      isA<DemoContentRepository>(),
    );
    expect(container.read(remoteModeProvider), isFalse);
  });

  test(
    'firebase selects the skeletons, which say they are not connected',
    () async {
      final container = _container(BackendKind.firebase);
      expect(
        container.read(authRepositoryProvider),
        isA<FirebaseAuthRepository>(),
      );
      final content = container.read(contentRepositoryProvider);
      expect(content, isA<FirebaseContentRepository>());
      expect(content.isReady, isFalse);
      expect(await content.activeBooks(), isEmpty);
      await expectLater(
        content.saveStreak('u', 'nofap', const {}),
        throwsA(isA<BackendNotConnected>()),
      );

      final error = await container
          .read(authControllerProvider.notifier)
          .signIn('a@b.co', 'secret123');
      expect(error?.code, AuthErrorCode.notConfigured);
      expect(error?.message, contains('Firebase backend is not connected'));
    },
  );
}
