import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/core/config/demo_policy.dart';
import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/data/local_database.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/core/time/clock.dart';
import 'package:maxx/features/auth/data/demo_auth_repository.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:maxx/features/plans/data/subscription_repository.dart';
import 'package:maxx/features/plans/domain/entitlements.dart';
import 'package:maxx/features/plans/domain/plan_config.dart';

Profile profile({
  String? plan,
  String? status,
  DateTime? trialEnd,
  String? trialStart,
  String role = 'user',
}) => Profile(
  id: 'u',
  fullName: 'Brother',
  plan: plan,
  subscriptionStatus: status,
  trialEnd: trialEnd?.toIso8601String(),
  trialStart: trialStart,
  role: role,
);

void main() {
  final start = DateTime.utc(2026, 12, 3, 9);

  group('feature map', () {
    test('the top plan unlocks every feature', () {
      expect(Feature.includedIn(PlanTier.top), Feature.values);
      expect(Feature.missingFrom(PlanTier.top), isEmpty);
    });

    test('each tier includes everything from the tiers below it', () {
      for (final tier in PlanTier.values) {
        for (final lower in PlanTier.values.take(tier.index)) {
          expect(
            Feature.includedIn(tier),
            containsAll(Feature.includedIn(lower)),
          );
        }
      }
    });

    test('every tier gets something the tier below does not', () {
      for (final tier in PlanTier.values.skip(1)) {
        final below = PlanTier.values[tier.index - 1];
        expect(
          Feature.includedIn(tier).length,
          greaterThan(Feature.includedIn(below).length),
        );
      }
    });

    test('plan offers cover every tier once', () {
      expect(PlanConfig.offers.map((offer) => offer.tier), PlanTier.values);
    });

    test('prices come from the central config, SIGMA is the top plan', () {
      expect(PlanConfig.offerFor(PlanTier.grind).price, r'$9.99');
      expect(PlanConfig.offerFor(PlanTier.alpha).price, r'$19.99');
      expect(PlanConfig.offerFor(PlanTier.sigma).price, r'$35');
      expect(
        PlanConfig.offerFor(PlanTier.sigma).pricePerPeriod,
        r'$35 / month',
      );
      expect(PlanTier.top, PlanTier.sigma);
      final cents = PlanConfig.offers.map((offer) => offer.priceCents).toList();
      expect(cents, [...cents]..sort());
      expect(Feature.includedIn(PlanTier.sigma), Feature.values);
      expect(trialLength, const Duration(days: PlanConfig.trialDays));
    });

    test('formatPrice keeps cents only when needed', () {
      expect(formatPrice(3500), r'$35');
      expect(formatPrice(1999), r'$19.99');
      expect(formatPrice(1905), r'$19.05');
    });

    test('legacy required_plan values map to tiers', () {
      expect(PlanTier.required('trial'), PlanTier.grind);
      expect(PlanTier.required('free'), PlanTier.grind);
      expect(PlanTier.required(null), PlanTier.grind);
      expect(PlanTier.required('sigma'), PlanTier.sigma);
    });
  });

  group('entitlement', () {
    test('no plan picked yet: nothing unlocked', () {
      final access = Entitlement.of(profile(status: 'none'), start);
      expect(access.state, AccessState.none);
      expect(access.needsPlan, isTrue);
      expect(access.can(Feature.homeWorkouts), isFalse);
    });

    test('trial gives the chosen tier only', () {
      final access = Entitlement.of(
        profile(plan: 'grind', trialEnd: start.add(trialLength)),
        start,
      );
      expect(access.state, AccessState.trialing);
      expect(access.can(Feature.calculators), isTrue);
      expect(access.can(Feature.fullLibrary), isFalse);
      expect(access.canOpen('sigma'), isFalse);
      expect(access.trialRemaining, trialLength);
    });

    test('an active plan shows no countdown (ALPHA 0d bug)', () {
      final access = Entitlement.of(
        profile(
          plan: 'alpha',
          status: 'active',
          trialEnd: start.subtract(const Duration(days: 33)),
        ),
        start,
      );
      expect(access.state, AccessState.active);
      expect(access.isTrialing, isFalse);
      expect(access.trialRemaining, isNull);
      expect(access.can(Feature.fullLibrary), isTrue);
      expect(access.can(Feature.stackBuilder), isFalse);
    });

    test('expired status wins over a future trial end', () {
      final access = Entitlement.of(
        profile(
          plan: 'sigma',
          status: 'expired',
          trialEnd: start.add(const Duration(days: 2)),
        ),
        start,
      );
      expect(access.needsPlan, isTrue);
    });

    test('admins get everything', () {
      final access = Entitlement.of(profile(role: 'admin'), start);
      expect(Feature.values.every(access.can), isTrue);
    });

    test('countdown label', () {
      expect(countdownLabel(const Duration(days: 6, hours: 23)), '6d 23h');
      expect(countdownLabel(const Duration(hours: 5, minutes: 7)), '5h 07m');
    });
  });

  group('trial expiry with a fast-forwarded clock', () {
    test('trial runs exactly 7 days, then expires', () async {
      final store = MemoryStore();
      final db = LocalDatabase.open(store, seed: demoSeed);
      final auth = DemoAuthRepository(
        db,
        store,
        policy: const DemoPolicy(adminOnSignUp: false),
      );
      final clock = FakeClock(start);
      final repo = ProfileSubscriptionRepository(auth, demo: true);

      await auth.signUp(
        email: 'new@maxx.app',
        password: 'Recruit123!',
        fullName: 'New',
        phone: '',
        dob: '2000-01-01',
      );
      await auth.verifyOtp(
        email: 'new@maxx.app',
        token: '123456',
        mode: 'signup',
      );
      final userId = auth.currentUser()!.id;
      Future<Entitlement> access() async =>
          Entitlement.of(await auth.fetchProfile(userId), clock.now());

      expect((await access()).state, AccessState.none);

      final error = await repo.startTrial(
        userId: userId,
        tier: PlanTier.alpha,
        now: clock.now(),
        trialUsed: false,
      );
      expect(error, isNull);
      expect((await access()).state, AccessState.trialing);
      expect((await access()).can(Feature.fullLibrary), isTrue);

      clock.advance(const Duration(days: 6, hours: 23, minutes: 59));
      expect((await access()).isTrialing, isTrue);
      expect(countdownLabel((await access()).trialRemaining!), '0h 01m');

      clock.advance(const Duration(minutes: 1));
      final after = await access();
      expect(after.state, AccessState.expired);
      expect(after.needsPlan, isTrue);
      expect(after.chosenTier, PlanTier.alpha);
      expect(after.can(Feature.homeWorkouts), isFalse);

      // One trial per account.
      expect(
        await repo.startTrial(
          userId: userId,
          tier: PlanTier.grind,
          now: clock.now(),
          trialUsed: true,
        ),
        isNotNull,
      );

      // Demo activation of the top plan unlocks everything again.
      expect(
        await repo.activateDemoPlan(
          userId: userId,
          tier: PlanTier.top,
          now: clock.now(),
        ),
        isNull,
      );
      final paid = await access();
      expect(paid.state, AccessState.active);
      expect(Feature.values.every(paid.can), isTrue);
    });

    test('remote builds cannot activate a plan from the app', () async {
      final store = MemoryStore();
      final db = LocalDatabase.open(store, seed: demoSeed);
      final repo = ProfileSubscriptionRepository(
        DemoAuthRepository(db, store),
        demo: false,
      );
      expect(
        await repo.activateDemoPlan(
          userId: 'demo-user',
          tier: PlanTier.top,
          now: start,
        ),
        isNotNull,
      );
    });
  });
}
