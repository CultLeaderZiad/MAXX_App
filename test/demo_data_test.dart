import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/data/local_database.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/features/auth/data/demo_auth_repository.dart';
import 'package:maxx/features/auth/domain/auth_user.dart';
import 'package:maxx/features/coach/data/demo_coach_repository.dart';
import 'package:maxx/features/content/data/demo_content_repository.dart';

void main() {
  late MemoryStore store;
  late LocalDatabase db;

  setUp(() {
    store = MemoryStore();
    db = LocalDatabase.open(store, seed: demoSeed);
  });

  group('LocalDatabase', () {
    test('persists writes and reloads them', () async {
      await db.insert('favorites', {'user_id': 'u1', 'item_title': 'Book'});
      final reopened = LocalDatabase.open(store, seed: demoSeed);
      expect(reopened.count('favorites'), 1);
      expect(reopened.first('favorites', (_) => true)?['item_title'], 'Book');
    });

    test('reseeds when the stored document is corrupt', () async {
      await store.setString(LocalDatabase.storageKey, '{not json');
      final reopened = LocalDatabase.open(store, seed: demoSeed);
      expect(reopened.count('training_programs'), greaterThan(0));
    });
  });

  group('DemoAuthRepository', () {
    test('signs in with the seeded demo account', () async {
      final auth = DemoAuthRepository(db, store);
      final events = <AuthUser?>[];
      auth.authChanges().listen(events.add);
      final error = await auth.signIn(
        email: DemoAccount.email,
        password: DemoAccount.password,
      );
      expect(error, isNull);
      expect(auth.currentUser()?.id, DemoAccount.userId);
      final profile = await auth.fetchProfile(DemoAccount.userId);
      expect(profile?.fullName, 'Ziad Sabry');
      await Future<void>.delayed(Duration.zero);
      expect(events.single?.id, DemoAccount.userId);
    });

    test('rejects a wrong password', () async {
      final auth = DemoAuthRepository(db, store);
      final error = await auth.signIn(
        email: DemoAccount.email,
        password: 'wrong',
      );
      expect(error, 'Invalid login credentials');
      expect(auth.currentUser(), isNull);
    });

    test('restores the session after a restart', () async {
      await DemoAuthRepository(
        db,
        store,
      ).signIn(email: DemoAccount.email, password: DemoAccount.password);
      final restarted = DemoAuthRepository(
        LocalDatabase.open(store, seed: demoSeed),
        store,
      );
      expect(restarted.currentUser()?.email, DemoAccount.email);
    });

    test('sign-up needs the demo OTP, then signs the user in', () async {
      final auth = DemoAuthRepository(db, store);
      final signUp = await auth.signUp(
        email: 'New@Example.com',
        password: 'Secret123!',
        fullName: 'New Brother',
        phone: '',
        dob: '2000-01-01',
      );
      expect(signUp, isNull);
      expect(
        await auth.verifyOtp(
          email: 'new@example.com',
          token: '000000',
          mode: 'signup',
        ),
        isNotNull,
      );
      expect(
        await auth.verifyOtp(
          email: 'new@example.com',
          token: DemoAccount.otp,
          mode: 'signup',
        ),
        isNull,
      );
      final profile = await auth.fetchProfile(auth.currentUser()!.id);
      expect(profile?.onboardingCompleted, isFalse);
      expect(profile?.plan, 'trial');
    });

    test('duplicate sign-up is refused', () async {
      final auth = DemoAuthRepository(db, store);
      final error = await auth.signUp(
        email: DemoAccount.email,
        password: 'x',
        fullName: 'x',
        phone: '',
        dob: '',
      );
      expect(error, contains('already registered'));
    });

    test('banned members cannot sign in', () async {
      final auth = DemoAuthRepository(db, store);
      await auth.signUp(
        email: 'ban@example.com',
        password: 'Secret123!',
        fullName: 'Banned',
        phone: '',
        dob: '',
      );
      final id =
          db.first('auth_users', (r) => r['email'] == 'ban@example.com')!['id']!
              as String;
      await auth.updateProfile(id, {'banned': true});
      final error = await auth.signIn(
        email: 'ban@example.com',
        password: 'Secret123!',
      );
      expect(error, contains('banned'));
    });

    test('never stores the plain password', () {
      final row = db.first(
        'auth_users',
        (r) => r['email'] == DemoAccount.email,
      );
      expect(row?.values, isNot(contains(DemoAccount.password)));
    });
  });

  group('DemoContentRepository', () {
    test('returns active programs with their exercises in order', () async {
      final repo = DemoContentRepository(db);
      final programs = await repo.programs('body');
      expect(programs, isNotEmpty);
      final exercises = await repo.exercisesFor([
        for (final p in programs) p['id']! as String,
      ]);
      expect(exercises.first['name'], 'Squat');
    });

    test('creates today’s missions once and saves progress', () async {
      final repo = DemoContentRepository(db);
      final first = await repo.dailyMissions('demo-user', '2026-12-03');
      final again = await repo.dailyMissions('demo-user', '2026-12-03');
      expect(again?['id'], first?['id']);
      await repo.saveMissions(first!['id']! as String, {'completed_count': 2});
      final saved = await repo.dailyMissions('demo-user', '2026-12-03');
      expect(saved?['completed_count'], 2);
    });

    test('wisdom card changes by day but is stable within a day', () async {
      final repo = DemoContentRepository(db);
      final a = await repo.wisdomFor('2026-12-03');
      final b = await repo.wisdomFor('2026-12-03');
      final c = await repo.wisdomFor('2026-12-04');
      expect(a?['id'], b?['id']);
      expect(a?['id'], isNot(c?['id']));
    });

    test('community feed: newest first, respect is counted', () async {
      final repo = DemoContentRepository(db);
      final posts = await repo.posts(oldest: false);
      expect(posts.first['id'], 'post-1');
      await repo.respect('demo-user', 'post-1', 19);
      expect(await repo.alreadyRespected('demo-user', 'post-1'), isTrue);
      final updated = await repo.posts(oldest: false);
      expect(updated.first['respect_count'], 19);
    });

    test('stack builder matches goal tags', () async {
      final repo = DemoContentRepository(db);
      final stack = await repo.stackForGoals(['Sleep']);
      expect(stack.map((s) => s['name']), contains('Magnesium Glycinate'));
    });

    test('admin search and subscription counts', () async {
      final repo = DemoContentRepository(db);
      final found = await repo.adminUsers('karim');
      expect(found.single['full_name'], 'Karim Mansour');
      expect(await repo.countTable('profiles', status: 'trialing'), 2);
    });
  });

  group('DemoCoachRepository', () {
    test('scores a richer bio higher than an empty one', () async {
      const coach = DemoCoachRepository();
      final empty = await coach.auditProfile(platform: 'Instagram', bio: '');
      final rich = await coach.auditProfile(
        platform: 'Instagram',
        bio:
            'Engineer in Cairo, lifting 4x a week and learning Japanese. '
            'Best koshary spot?',
      );
      expect(rich['score']! as double, greaterThan(empty['score']! as double));
    });

    test('replies follow the scenario script', () async {
      const coach = DemoCoachRepository();
      final reply = await coach.reply(
        scenario: 'maxx_mentor',
        history: const [],
        message: 'I want to get stronger this month?',
      );
      expect(reply, contains('goal'));
    });
  });
}
