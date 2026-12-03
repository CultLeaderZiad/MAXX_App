import 'dart:convert';
import 'dart:typed_data';

import 'package:maxx/core/data/demo_seed.dart';
import 'package:maxx/core/data/local_database.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/content/data/content_repository.dart';

/// Offline [ContentRepository] backed by the seeded [LocalDatabase].
///
/// Every write is persisted on the device, so progress, posts, favorites and
/// admin changes survive restarts. Mirrors the filters and ordering of the
/// Supabase queries in `SupabaseContentRepository`.
class DemoContentRepository implements ContentRepository {
  DemoContentRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final LocalDatabase _db;
  final DateTime Function() _clock;

  String get _now => _clock().toUtc().toIso8601String();

  @override
  bool get isReady => true;

  @override
  Future<List<JsonMap>> programs(String category) async {
    return _sorted(
      _db.select(
        'training_programs',
        (row) => row['category'] == category && _active(row),
      ),
      'sort_order',
    );
  }

  @override
  Future<List<JsonMap>> exercisesFor(List<String> programIds) async {
    if (programIds.isEmpty) return const [];
    return _sorted(
      _db.select(
        'exercises',
        (row) => programIds.contains(row['program_id']) && _active(row),
      ),
      'exercise_order',
    );
  }

  @override
  Future<List<JsonMap>> guides(String table) async {
    return _sorted(_db.select(table, _active), 'sort_order');
  }

  @override
  Future<JsonMap?> wisdomFor(String day) async {
    final cards = _db.select('wisdom_cards', _active);
    if (cards.isEmpty) return null;
    final date = DateTime.tryParse(day) ?? _clock();
    final index = date.difference(DateTime(2026)).inDays % cards.length;
    return {...cards[index], 'card_date': day};
  }

  @override
  Future<List<JsonMap>> recentWisdom() async {
    final today = _clock();
    final result = <JsonMap>[];
    for (var i = 0; i < 7; i++) {
      final day = today
          .subtract(Duration(days: i))
          .toIso8601String()
          .split('T')
          .first;
      final card = await wisdomFor(day);
      if (card != null) result.add(card);
    }
    return result;
  }

  @override
  Future<List<JsonMap>> mentors() async => _db.select('mentors', _active);

  @override
  Future<JsonMap?> dailyMissions(String userId, String day) async {
    final existing = _db.first(
      'daily_missions',
      (row) => row['user_id'] == userId && row['mission_date'] == day,
    );
    if (existing != null) return existing;
    return _db.insert('daily_missions', {
      'user_id': userId,
      'mission_date': day,
      'tasks': defaultMissionTasks(),
      'completed_count': 0,
    });
  }

  @override
  Future<void> saveMissions(String id, JsonMap values) async {
    await _db.update('daily_missions', values, (row) => row['id'] == id);
  }

  @override
  Future<List<JsonMap>> streaks(String userId) async =>
      _db.select('streaks', (row) => row['user_id'] == userId);

  @override
  Future<int> workoutCount(String userId) async =>
      _db.count('workout_completions', (row) => row['user_id'] == userId);

  @override
  Future<List<JsonMap>> badges(String userId) async =>
      _db.select('badges', (row) => row['user_id'] == userId);

  @override
  Future<void> logXp({
    required String userId,
    required int amount,
    required String reason,
    String source = 'module',
  }) async {
    await _db.insert('xp_log', {
      'user_id': userId,
      'amount': amount,
      'reason': reason,
      'source': source,
    });
  }

  @override
  Future<void> logWorkout({
    required String userId,
    required String exerciseId,
    required int xp,
  }) async {
    await _db.insert('workout_completions', {
      'user_id': userId,
      'exercise_id': exerciseId,
      'workout_id': exerciseId,
      'xp_earned': xp,
      'completed_at': _now,
    });
    await logXp(
      userId: userId,
      amount: xp,
      reason: 'Mission complete',
      source: 'workout',
    );
  }

  @override
  Future<List<JsonMap>> posts({required bool oldest}) async {
    final rows = _sorted(
      _db.select('community_posts', (row) => !readBool(row, 'is_flagged')),
      'created_at',
    );
    final ordered = oldest ? rows : rows.reversed.toList();
    return ordered.take(30).toList();
  }

  @override
  Future<void> createPost(JsonMap values) async {
    await _db.insert('community_posts', {
      'respect_count': 0,
      'is_flagged': false,
      ...values,
    });
  }

  @override
  Future<bool> alreadyRespected(String userId, String postId) async {
    return _db.first(
          'post_respects',
          (row) => row['user_id'] == userId && row['post_id'] == postId,
        ) !=
        null;
  }

  @override
  Future<void> respect(String userId, String postId, int nextCount) async {
    await _db.insert('post_respects', {'user_id': userId, 'post_id': postId});
    await _db.update('community_posts', {
      'respect_count': nextCount,
    }, (row) => row['id'] == postId);
  }

  @override
  Future<List<JsonMap>> catalog() async =>
      _sorted(_db.select('supplement_catalog'), 'sort_order');

  @override
  Future<List<JsonMap>> stackForGoals(List<String> goals) async {
    final rows = _db.select('supplement_catalog', (row) {
      final tags = readStringList(row, 'goal_tags');
      return goals.any(tags.contains);
    });
    return _sorted(rows, 'sort_order').take(4).toList();
  }

  @override
  Future<void> saveStack({
    required String userId,
    required List<Object?> supplements,
    required List<String> goals,
  }) async {
    await _db.insert('supplement_stacks', {
      'user_id': userId,
      'stack_name': 'Alpha Bio-Protocol',
      'supplements': supplements,
      'goals': goals,
    });
  }

  @override
  Future<List<JsonMap>> activeBooks() => guides('library_books');

  @override
  Future<List<JsonMap>> activeVideos() => guides('library_videos');

  @override
  Future<List<JsonMap>> creators() async => _db.select('library_creators');

  @override
  Future<JsonMap?> book(String id) async =>
      _db.first('library_books', (row) => row['id'] == id);

  @override
  Future<JsonMap?> video(String id) async =>
      _db.first('library_videos', (row) => row['id'] == id);

  @override
  Future<List<JsonMap>> favorites(String userId) async {
    return _sorted(
      _db.select('favorites', (row) => row['user_id'] == userId),
      'created_at',
    ).reversed.toList();
  }

  @override
  Future<void> addFavorite(JsonMap values) async {
    await _db.insert('favorites', values);
  }

  @override
  Future<void> removeFavorite(String id) async {
    await _db.delete('favorites', (row) => row['id'] == id);
  }

  @override
  Future<List<JsonMap>> calculatorResults(String userId) async =>
      _db.select('calculator_results', (row) => row['user_id'] == userId);

  @override
  Future<void> saveCalculator({
    required String userId,
    required String calcType,
    required JsonMap inputs,
    required JsonMap results,
    required String unitSystem,
  }) async {
    await _db.delete(
      'calculator_results',
      (row) => row['user_id'] == userId && row['calc_type'] == calcType,
    );
    await _db.insert('calculator_results', {
      'user_id': userId,
      'calc_type': calcType,
      'inputs': inputs,
      'results': results,
      'unit_system': unitSystem,
    });
  }

  @override
  Future<void> clearCalculator(String userId) async {
    await _db.delete('calculator_results', (row) => row['user_id'] == userId);
  }

  @override
  Future<String?> uploadAvatar({
    required String userId,
    required Uint8List bytes,
  }) async {
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  @override
  Future<void> saveWisdomFavorite(String userId, String cardId) async {
    await _db.insert('wisdom_favorites', {
      'user_id': userId,
      'wisdom_card_id': cardId,
    });
  }

  @override
  Future<void> supportTicket(JsonMap values) async {
    await _db.insert('support_tickets', {'status': 'open', ...values});
  }

  @override
  Future<List<JsonMap>> adminUsers(String query) async {
    final needle = query.trim().toLowerCase();
    final rows = _db.select('profiles', (row) {
      if (needle.isEmpty) return true;
      return readString(row, 'full_name').toLowerCase().contains(needle) ||
          readString(row, 'username').toLowerCase().contains(needle);
    });
    return _sorted(rows, 'created_at').reversed.take(50).toList();
  }

  @override
  Future<void> adminUpdate(String userId, JsonMap values) async {
    await _db.update('profiles', values, (row) => row['id'] == userId);
  }

  @override
  Future<void> adminLog(JsonMap values) async {
    await _db.insert('admin_logs', values);
  }

  @override
  Future<void> notifyUser(JsonMap values) async {
    await _db.insert('notifications', values);
  }

  @override
  Future<int> countTable(String table, {String? status}) async {
    if (status == null) return _db.count(table);
    return _db.count(table, (row) => row['subscription_status'] == status);
  }

  @override
  Future<List<JsonMap>> tablePreview(String table) async {
    return _sorted(_db.select(table), 'created_at').reversed.take(50).toList();
  }

  @override
  Future<void> deleteRow(String table, String id) async {
    await _db.delete(table, (row) => row['id'] == id);
  }

  @override
  Future<List<JsonMap>> adminLogs() async {
    return _sorted(
      _db.select('admin_logs'),
      'created_at',
    ).reversed.take(50).toList();
  }

  static bool _active(JsonMap row) =>
      readBool(row, 'is_active', fallback: true);

  static List<JsonMap> _sorted(List<JsonMap> rows, String key) {
    int compare(JsonMap a, JsonMap b) {
      final left = a[key];
      final right = b[key];
      if (left is num && right is num) return left.compareTo(right);
      return '${left ?? ''}'.compareTo('${right ?? ''}');
    }

    return [...rows]..sort(compare);
  }
}
