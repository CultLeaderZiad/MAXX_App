import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/features/exercise/domain/youtube_catalog.dart';
import 'package:maxx/features/home/domain/progress.dart';
import 'package:maxx/features/onboarding/domain/onboarding_rules.dart';

void main() {
  test('home and profile rank scales stay independent', () {
    expect(rankAt(600, homeRankTiers).name, 'Intermediate');
    expect(rankAt(600, profileRankTiers).name, 'Beginner');
    expect(rankAt(6000, profileRankTiers).name, 'World Class');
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

  test('youtube lookup uses the verified table', () {
    expect(youtubeIdForExercise('Mewing Fundamentals'), '3Z_Fp9lGrGY');
    expect(youtubeIdForExercise('Push ups'), 'IODxDxX7oi4');
    expect(youtubeIdForExercise('Wall Angel'), '7DWlRQ6SrRU');
    expect(youtubeIdForExercise('Hard Chewing'), isNull);
  });
}
