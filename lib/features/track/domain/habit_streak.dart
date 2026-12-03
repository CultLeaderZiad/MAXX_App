import 'dart:math';

import 'package:maxx/core/network/json_read.dart';

/// Day counts a streak celebrates on the way up.
const streakMilestones = [1, 3, 7, 14, 30, 60, 90, 180, 365];

/// A habit streak (for example NoFap) counted in whole days since
/// [startedAt]. Pure, so the counting rules are unit-tested.
class HabitStreak {
  const HabitStreak({this.startedAt, this.longestDays = 0});

  factory HabitStreak.fromRow(JsonMap? row) {
    if (row == null) return const HabitStreak();
    return HabitStreak(
      startedAt: DateTime.tryParse(readString(row, 'started_at')),
      longestDays: readInt(row, 'longest_streak'),
    );
  }

  final DateTime? startedAt;
  final int longestDays;

  bool get isActive => startedAt != null;

  /// Whole calendar days since the start; 0 on the first day.
  int daysAt(DateTime now) {
    final start = startedAt;
    if (start == null) return 0;
    final days = _day(now).difference(_day(start)).inDays;
    return max(0, days);
  }

  /// The best run so far, including the current one.
  int bestAt(DateTime now) => max(longestDays, daysAt(now));

  /// The next milestone above the current count, or `null` past the last.
  int? nextMilestone(DateTime now) {
    final days = daysAt(now);
    for (final milestone in streakMilestones) {
      if (milestone > days) return milestone;
    }
    return null;
  }

  /// Progress from 0 to 1 towards [nextMilestone].
  double progressAt(DateTime now) {
    final next = nextMilestone(now);
    if (next == null) return 1;
    return daysAt(now) / next;
  }

  /// The row to save when starting (or starting over) on [now]. The best run
  /// is kept.
  JsonMap restartRow(DateTime now) => {
    'started_at': _day(now).toIso8601String(),
    'longest_streak': bestAt(now),
  };

  static DateTime _day(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
