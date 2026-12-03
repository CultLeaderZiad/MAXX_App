import 'dart:math' as math;

class CalorieResult {
  const CalorieResult({
    required this.bmr,
    required this.tdee,
    required this.calories,
    required this.proteinG,
    required this.fatG,
    required this.carbG,
  });

  final double bmr;
  final double tdee;
  final int calories;
  final int proteinG;
  final int fatG;
  final int carbG;
}

class HydrationResult {
  const HydrationResult({
    required this.totalMl,
    required this.liters,
    required this.morning,
    required this.preWorkout,
    required this.postWorkout,
    required this.evening,
  });

  final int totalMl;
  final String liters;
  final int morning;
  final int preWorkout;
  final int postWorkout;
  final int evening;
}

class SleepWindow {
  const SleepWindow({required this.cycles, required this.bedtime});

  final int cycles;
  final String bedtime;
}

class SleepResult {
  const SleepResult({
    required this.totalHours,
    required this.windows,
    required this.note,
  });

  final String totalHours;
  final List<SleepWindow> windows;
  final String note;
}

class FfmiResult {
  const FfmiResult({
    required this.ffmi,
    required this.normalized,
    required this.rating,
    required this.bar,
  });

  final double ffmi;
  final double normalized;
  final String rating;
  final double bar;
}

class BmiResult {
  const BmiResult({
    required this.bmi,
    required this.category,
    required this.bodyFat,
    required this.jawNote,
  });

  final double bmi;
  final String category;
  final double? bodyFat;
  final String jawNote;
}

class MacroResult {
  const MacroResult({
    required this.proteinG,
    required this.fatG,
    required this.carbG,
  });

  final int proteinG;
  final int fatG;
  final int carbG;
}

/// Formulas copied from `frontend/app/calculator.tsx`.
abstract final class BodyMath {
  static const activityMultipliers = <String, double>{
    'sedentary': 1.2,
    'light': 1.375,
    'moderate': 1.55,
    'very_active': 1.725,
    'athlete': 1.9,
  };

  static const goalAdjustments = <String, int>{
    'cut': -500,
    'recomp': 0,
    'bulk': 300,
  };

  static double toKg(double weight, {required bool imperial}) =>
      imperial ? weight * 0.4536 : weight;

  static double toCm(double height, {required bool imperial}) =>
      imperial ? height * 2.54 : height;

  static CalorieResult calories({
    required double weightKg,
    required double heightCm,
    required int age,
    required bool male,
    required String activity,
    required String goal,
  }) {
    final bmr = male
        ? 10 * weightKg + 6.25 * heightCm - 5 * age + 5
        : 10 * weightKg + 6.25 * heightCm - 5 * age - 161;
    final multiplier = activityMultipliers[activity] ?? 1.2;
    final tdee = bmr * multiplier;
    final adjustment = goalAdjustments[goal] ?? 0;
    final finalCal = (tdee + adjustment).round();
    final protein = (weightKg * 2.2).round();
    final fat = ((finalCal * 0.25) / 9).round();
    final carbs = ((finalCal - protein * 4 - fat * 9) / 4).round();
    return CalorieResult(
      bmr: bmr,
      tdee: tdee,
      calories: finalCal,
      proteinG: protein,
      fatG: fat,
      carbG: carbs,
    );
  }

  static HydrationResult hydration({
    required double weightKg,
    required String activity,
    required String climate,
  }) {
    var base = weightKg * 35;
    if (activity == 'very_active' || activity == 'athlete') base += 500;
    if (climate == 'Hot') base += 300;
    final remainder = math.max(0, base - 1400);
    return HydrationResult(
      totalMl: base.round(),
      liters: (base / 1000).toStringAsFixed(1),
      morning: 500,
      preWorkout: 400,
      postWorkout: 500,
      evening: remainder.round(),
    );
  }

  static SleepResult sleep({
    required int wakeHour,
    required int wakeMinute,
    required bool wakeIsPm,
    required String sleepGoal,
  }) {
    var hour = wakeHour;
    if (wakeIsPm && hour < 12) hour += 12;
    if (!wakeIsPm && hour == 12) hour = 0;
    final wakeMin = hour * 60 + wakeMinute;
    final cycles = sleepGoal == 'recovery' ? 6 : 5;
    final windows = <SleepWindow>[];
    final floor = math.max(cycles - 2, 3);
    for (var count = cycles; count >= floor; count--) {
      var bedMin = wakeMin - count * 90;
      if (bedMin < 0) bedMin += 1440;
      windows.add(SleepWindow(cycles: count, bedtime: _format12(bedMin)));
    }
    return SleepResult(
      totalHours: ((cycles * 90) / 60).toStringAsFixed(1),
      windows: windows,
      note: 'T peaks during hours 1-3 of sleep',
    );
  }

  static FfmiResult ffmi({
    required double weightKg,
    required double heightCm,
    required double bodyFatPercent,
  }) {
    final meters = heightCm / 100;
    final lean = weightKg * (1 - bodyFatPercent / 100);
    final ffmi = lean / (meters * meters);
    final normalized = ffmi + 6.1 * (1.8 - meters);
    final rating = switch (normalized) {
      >= 26 => 'Suspected enhanced',
      >= 23 => 'Upper natural limit',
      >= 22 => 'Excellent',
      >= 20 => 'Above average',
      >= 18 => 'Average natural',
      _ => 'Below average',
    };
    var bar = (normalized / 30) * 100;
    if (bar < 0) bar = 0;
    if (bar > 100) bar = 100;
    return FfmiResult(
      ffmi: ffmi,
      normalized: normalized,
      rating: rating,
      bar: bar,
    );
  }

  static BmiResult bmi({
    required double weightKg,
    required double heightCm,
    double? waistCm,
    double? neckCm,
  }) {
    final meters = heightCm / 100;
    final bmi = weightKg / (meters * meters);
    final category = switch (bmi) {
      < 18.5 => 'Underweight',
      < 25 => 'Normal',
      < 30 => 'Overweight',
      _ => 'Obese',
    };
    double? bodyFat;
    if (waistCm != null && neckCm != null && waistCm > neckCm && heightCm > 0) {
      final raw =
          495 /
              (1.0324 -
                  0.19077 * math.log(waistCm - neckCm) / math.ln10 +
                  0.15456 * math.log(heightCm) / math.ln10) -
          450;
      bodyFat = raw.clamp(3, 60).toDouble();
    }
    final jaw = switch (bodyFat) {
      == null => 'Add waist and neck for a jaw note',
      > 20 => 'Jaw barely visible',
      > 15 => 'Jaw starting to show',
      > 12 => 'Good jaw visibility',
      _ => 'Maximum jaw visibility',
    };
    return BmiResult(
      bmi: bmi,
      category: category,
      bodyFat: bodyFat,
      jawNote: jaw,
    );
  }

  static MacroResult macros({
    required double weightKg,
    required int calories,
  }) {
    final protein = (weightKg * 2.2).round();
    final fat = ((calories * 0.25) / 9).round();
    final carbs = math.max(
      0,
      ((calories - protein * 4 - fat * 9) / 4).round(),
    );
    return MacroResult(proteinG: protein, fatG: fat, carbG: carbs);
  }

  static String _format12(int minutes) {
    final normalized = minutes % 1440;
    final hour24 = normalized ~/ 60;
    final minute = normalized % 60;
    final isPm = hour24 >= 12;
    var hour = hour24 % 12;
    if (hour == 0) hour = 12;
    final mm = minute.toString().padLeft(2, '0');
    return '$hour:$mm ${isPm ? 'PM' : 'AM'}';
  }
}
