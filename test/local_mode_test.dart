import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/app.dart';
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/network/backend_api.dart';
import 'package:maxx/core/result/result.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/features/auth/data/local_auth_repository.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:maxx/features/content/data/local_content_store.dart';
import 'package:maxx/features/social/presentation/social_screen.dart';

void main() {
  test('remote mode is off and the API has no host', () {
    expect(Env.useRemote, isFalse);
    expect(Env.backendUrl, isEmpty);
    expect(Env.hasBackend, isFalse);
    expect(Env.hasSupabase, isFalse);
  });

  test('the demo account signs in and stays on the device', () async {
    final store = MemoryStore();
    final repo = LocalAuthRepository(store);
    expect(
      await repo.signIn(email: 'demo@maxx.app', password: 'nope'),
      isNotNull,
    );
    expect(
      await repo.signIn(
        email: LocalAuthRepository.demoEmail,
        password: LocalAuthRepository.demoPassword,
      ),
      isNull,
    );
    expect(repo.currentUserId(), 'demo-user');
    final restored = LocalAuthRepository(store);
    expect(restored.currentUserId(), 'demo-user');
    expect(
      await restored.verifyOtp(
        email: 'demo@maxx.app',
        token: '123456',
        mode: 'recovery',
      ),
      isNull,
    );
    expect(await restored.updatePassword('new-password-1'), isNull);
    await restored.signOut();
    expect(
      await restored.signIn(email: 'demo@maxx.app', password: 'demo'),
      isNotNull,
    );
    expect(
      await restored.signIn(
        email: 'demo@maxx.app',
        password: 'new-password-1',
      ),
      isNull,
    );
  });

  test('posts and favorites stay on the device', () async {
    final memory = MemoryStore();
    final content = ContentRepository(
      null,
      local: LocalContentStore(memory),
    );
    final before = await content.posts(oldest: false);
    await content.createPost({
      'content': 'Kept a promise',
      'respect_count': 0,
    });
    final after = await content.posts(oldest: false);
    expect(after.length, before.length + 1);
    expect(after.first['content'], 'Kept a promise');
    final reloaded = ContentRepository(
      null,
      local: LocalContentStore(memory),
    );
    final saved = await reloaded.posts(oldest: false);
    expect(saved.first['content'], 'Kept a promise');
    await reloaded.addFavorite({'item_title': 'Chin tuck'});
    final favorites = await reloaded.favorites('demo-user');
    expect(favorites.first['item_title'], 'Chin tuck');
  });

  test('an empty backend URL does not open a request', () async {
    final result = await BackendApi(token: null).post('/api/conversation', {});
    expect(result, isA<Err<Map<String, Object?>>>());
    expect(
      (result as Err<Map<String, Object?>>).failure.message,
      'Remote API is off',
    );
  });

  testWidgets('demo sign-in opens home without a server', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(child: MaxxApp()));
    await tester.pump();
    await tester.tap(find.text('I ALREADY HAVE AN ACCOUNT'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(EditableText).at(0), 'demo@maxx.app');
    await tester.enterText(find.byType(EditableText).at(1), 'demo');
    await tester.tap(find.text('SIGN IN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('MISSION CONTROL'), findsOneWidget);
  });

  test('profile audit works without a server', () {
    final card = localProfileAudit(
      'Instagram',
      'I train 4 days and read 10 pages.',
    );
    expect(card['score'], greaterThan(4));
  });
}
