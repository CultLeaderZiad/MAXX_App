import 'package:flutter_test/flutter_test.dart';
import 'package:maxx/features/track/domain/habit_streak.dart';

void main() {
  final now = DateTime(2026, 12, 3, 21);

  test('an empty row is an inactive streak at 0 days', () {
    const streak = HabitStreak();
    expect(streak.isActive, isFalse);
    expect(streak.daysAt(now), 0);
  });

  test('counts calendar days, not 24-hour blocks', () {
    final streak = HabitStreak(startedAt: DateTime(2026, 11, 24, 23, 30));
    expect(streak.daysAt(now), 9);
  });

  test('best run includes the current run', () {
    final streak = HabitStreak(
      startedAt: DateTime(2026, 11, 2),
      longestDays: 21,
    );
    expect(streak.bestAt(now), 31);
  });

  test('next milestone and progress', () {
    final streak = HabitStreak(startedAt: DateTime(2026, 11, 24));
    expect(streak.nextMilestone(now), 14);
    expect(streak.progressAt(now), closeTo(9 / 14, 0.001));
  });

  test('restarting keeps the best run and starts today', () {
    final streak = HabitStreak(
      startedAt: DateTime(2026, 11, 24),
      longestDays: 5,
    );
    final row = streak.restartRow(now);
    expect(row['longest_streak'], 9);
    expect(row['started_at'], DateTime(2026, 12, 3).toIso8601String());
    expect(HabitStreak.fromRow(row).daysAt(now), 0);
  });
}
