import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/features/auth/domain/profile.dart';
import 'package:maxx/features/exercise/domain/youtube_catalog.dart';
import 'package:maxx/features/home/domain/progress.dart';
import 'package:maxx/features/onboarding/domain/onboarding_rules.dart';
import 'package:maxx/features/plans/domain/plan_gate.dart';

void main() {
  Profile profile({
    String? plan,
    String? status,
    String? trialEnd,
    String role = 'user',
  }) {
    return Profile(
      id: 'u',
      fullName: 'Brother',
      plan: plan,
      subscriptionStatus: status,
      trialEnd: trialEnd,
      role: role,
    );
  }

  test('admin bypasses the plan hierarchy', () {
    final gate = PlanGate(profile(role: 'admin'));
    expect(gate.canAccess('sigma'), isTrue);
  });

  test('active trial uses the selected plan level', () {
    final end = DateTime.now().add(const Duration(days: 3)).toIso8601String();
    final gate = PlanGate(profile(plan: 'grind', trialEnd: end));
    expect(gate.isInTrial, isTrue);
    expect(gate.canAccess('grind'), isTrue);
    expect(gate.canAccess('sigma'), isFalse);
    expect(
      gate.gateMessage('sigma'),
      'This is a premium feature. Upgrade to unlock.',
    );
  });

  test('expired trial only keeps level-0 features', () {
    final end = DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String();
    final gate = PlanGate(profile(plan: 'sigma', trialEnd: end));
    expect(gate.trialExpired, isTrue);
    expect(gate.canAccess('trial'), isTrue);
    expect(gate.canAccess('grind'), isFalse);
    expect(
      gate.gateMessage('grind'),
      'Your free trial has ended. Upgrade to continue.',
    );
  });

  test('unknown feature keys are level 0, matching the Expo hook', () {
    final end = DateTime.now().add(const Duration(days: 2)).toIso8601String();
    final gate = PlanGate(profile(plan: 'trial', trialEnd: end));
    expect(gate.canAccess('convo_lab'), isTrue);
  });

  test('home and profile rank scales stay independent', () {
    expect(rankAt(600, homeRankTiers).name, 'Intermediate');
    expect(rankAt(600, profileRankTiers).name, 'Beginner');
    expect(rankAt(6000, profileRankTiers).name, 'World Class');
  });

  test('trial clock uses created_at plus 7 days when trial_end is absent', () {
    final created = DateTime.utc(2026, 1, 1, 12);
    final clock = TrialClock.remaining(
      createdAt: created,
      now: created.add(
        const Duration(days: 6, hours: 3, minutes: 4, seconds: 5),
      ),
    );
    expect(clock.days, 0);
    expect(clock.hours, 20);
    expect(clock.minutes, 55);
    expect(clock.seconds, 55);
  });

  test('onboarding rejects under-18 and out-of-range body stats', () {
    expect(
      OnboardingRules.ageError(
        DateTime(2010),
        now: DateTime(2026, 11, 30),
      ),
      isNotNull,
    );
    expect(OnboardingRules.heightError(90), isNotNull);
    expect(OnboardingRules.weightError(20), isNotNull);
    expect(OnboardingRules.sleepError(1), isNotNull);
    expect(OnboardingRules.emailError('ziad@maxx.app'), isNull);
  });

  test('stats unit toggle converts for display without double-scaling', () {
    expect(OnboardingRules.kgToLb(75), closeTo(165.375, 0.01));
    expect(
      OnboardingRules.lbToKg(OnboardingRules.kgToLb(75)),
      closeTo(75, 0.01),
    );
  });

  test('youtube lookup and keyword filter follow the Expo tables', () {
    expect(youtubeIdForExercise('Mewing Fundamentals'), 'zbZwLFBsOiM');
    expect(youtubeIdForExercise('Push ups'), 'IODxDxX7oi4');
    expect(containsBlockedKeyword('this is spam'), isTrue);
    expect(containsBlockedKeyword('jaw training log'), isFalse);
  });
}
