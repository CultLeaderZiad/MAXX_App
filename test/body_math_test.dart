import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/features/calculator/domain/body_math.dart';

void main() {
  test('Mifflin-St Jeor male moderate recomp matches the Expo formula', () {
    final result = BodyMath.calories(
      weightKg: 75,
      heightCm: 178,
      age: 25,
      male: true,
      activity: 'moderate',
      goal: 'recomp',
    );
    // 10*75 + 6.25*178 - 5*25 + 5 = 750 + 1112.5 - 125 + 5 = 1742.5
    expect(result.bmr, closeTo(1742.5, 0.01));
    expect(result.tdee, closeTo(1742.5 * 1.55, 0.01));
    expect(result.calories, (1742.5 * 1.55).round());
    expect(result.proteinG, 165);
  });

  test('female cut subtracts 500 kcal from TDEE', () {
    final result = BodyMath.calories(
      weightKg: 60,
      heightCm: 165,
      age: 30,
      male: false,
      activity: 'sedentary',
      goal: 'cut',
    );
    const bmr = 10 * 60 + 6.25 * 165 - 5 * 30 - 161;
    expect(result.calories, (bmr * 1.2 - 500).round());
  });

  test('hydration adds heat and training on top of 35 ml per kg', () {
    final result = BodyMath.hydration(
      weightKg: 80,
      activity: 'athlete',
      climate: 'Hot',
    );
    expect(result.totalMl, 80 * 35 + 500 + 300);
    expect(result.morning, 500);
    expect(result.preWorkout, 400);
  });

  test('sleep recovery uses six 90-minute cycles', () {
    final result = BodyMath.sleep(
      wakeHour: 7,
      wakeMinute: 0,
      wakeIsPm: false,
      sleepGoal: 'recovery',
    );
    expect(result.totalHours, '9.0');
    expect(result.windows.first.cycles, 6);
    expect(result.note, 'T peaks during hours 1-3 of sleep');
  });

  test('FFMI rating bands and Navy body-fat clamp', () {
    final ffmi = BodyMath.ffmi(
      weightKg: 80,
      heightCm: 180,
      bodyFatPercent: 12,
    );
    expect(ffmi.normalized, greaterThan(18));
    final bmi = BodyMath.bmi(
      weightKg: 80,
      heightCm: 180,
      waistCm: 80,
      neckCm: 38,
    );
    expect(bmi.category, 'Normal');
    expect(bmi.bodyFat, inInclusiveRange(3, 60));
  });

  test('imperial conversion uses the Expo factors', () {
    expect(BodyMath.toKg(100, imperial: true), closeTo(45.36, 0.001));
    expect(BodyMath.toCm(70, imperial: true), closeTo(177.8, 0.001));
  });
}
