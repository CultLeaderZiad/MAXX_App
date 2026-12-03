import 'dart:typed_data';

import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/content/data/content_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase-backed [ContentRepository], used with `USE_REMOTE=true`.
class SupabaseContentRepository implements ContentRepository {
  SupabaseContentRepository(this.client);

  final SupabaseClient? client;

  @override
  bool get isReady => client != null;

  @override
  Future<List<JsonMap>> programs(String category) {
    return _rows(
      () => client!
          .from('training_programs')
          .select(
            'id, title, subtitle, description, difficulty, unlock_level, required_plan, duration_weeks, sort_order, category',
          )
          .eq('category', category)
          .eq('is_active', true)
          .order('sort_order'),
    );
  }

  @override
  Future<List<JsonMap>> exercisesFor(List<String> programIds) {
    if (programIds.isEmpty) return Future.value(const []);
    return _rows(
      () => client!
          .from('exercises')
          .select()
          .inFilter('program_id', programIds)
          .eq('is_active', true)
          .order('exercise_order'),
    );
  }

  @override
  Future<List<JsonMap>> guides(String table) {
    return _rows(
      () => client!
          .from(table)
          .select()
          .eq('is_active', true)
          .order('sort_order'),
    );
  }

  @override
  Future<JsonMap?> wisdomFor(String day) async {
    final today = await _maybe(
      () => client!
          .from('wisdom_cards')
          .select()
          .eq('card_date', day)
          .eq('is_active', true)
          .maybeSingle(),
    );
    if (today != null) return today;
    return _maybe(
      () => client!
          .from('wisdom_cards')
          .select()
          .lte('card_date', day)
          .order('card_date', ascending: false)
          .limit(1)
          .maybeSingle(),
    );
  }

  @override
  Future<List<JsonMap>> recentWisdom() {
    return _rows(
      () => client!
          .from('wisdom_cards')
          .select('id, quote, author, card_date, content')
          .order('card_date', ascending: false)
          .limit(7),
    );
  }

  @override
  Future<List<JsonMap>> mentors() {
    return _rows(
      () => client!.from('mentors').select().eq('is_active', true),
    );
  }

  @override
  Future<JsonMap?> dailyMissions(String userId, String day) {
    return _maybe(
      () => client!
          .from('daily_missions')
          .select()
          .eq('user_id', userId)
          .eq('mission_date', day)
          .maybeSingle(),
    );
  }

  @override
  Future<void> saveMissions(String id, JsonMap values) async {
    await client?.from('daily_missions').update(values).eq('id', id);
  }

  @override
  Future<List<JsonMap>> streaks(String userId) {
    return _rows(
      () => client!.from('streaks').select().eq('user_id', userId),
    );
  }

  @override
  Future<int> workoutCount(String userId) async {
    if (client == null) return 0;
    try {
      final rows = await client!
          .from('workout_completions')
          .select('id')
          .eq('user_id', userId);
      return asJsonList(rows).length;
    } on PostgrestException {
      return 0;
    }
  }

  @override
  Future<List<JsonMap>> badges(String userId) {
    return _rows(
      () => client!.from('badges').select().eq('user_id', userId),
    );
  }

  @override
  Future<void> logXp({
    required String userId,
    required int amount,
    required String reason,
    String source = 'module',
  }) async {
    await client?.from('xp_log').insert({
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
    await client?.from('workout_completions').insert({
      'user_id': userId,
      'exercise_id': exerciseId,
      'workout_id': exerciseId,
      'xp_earned': xp,
      'completed_at': DateTime.now().toIso8601String(),
    });
    await logXp(
      userId: userId,
      amount: xp,
      reason: 'Mission complete',
      source: 'workout',
    );
  }

  @override
  Future<List<JsonMap>> posts({required bool oldest}) {
    return _rows(
      () => client!
          .from('community_posts')
          .select('*, profile:profiles!user_id(full_name, avatar_url, role)')
          .eq('is_flagged', false)
          .order('created_at', ascending: oldest)
          .limit(30),
    );
  }

  @override
  Future<void> createPost(JsonMap values) async {
    await client?.from('community_posts').insert(values);
  }

  @override
  Future<bool> alreadyRespected(String userId, String postId) async {
    final row = await _maybe(
      () => client!
          .from('post_respects')
          .select('id')
          .eq('user_id', userId)
          .eq('post_id', postId)
          .maybeSingle(),
    );
    return row != null;
  }

  @override
  Future<void> respect(String userId, String postId, int nextCount) async {
    await client?.from('post_respects').insert({
      'user_id': userId,
      'post_id': postId,
    });
    await client
        ?.from('community_posts')
        .update({'respect_count': nextCount})
        .eq('id', postId);
  }

  @override
  Future<List<JsonMap>> catalog() {
    return _rows(
      () => client!.from('supplement_catalog').select().order('sort_order'),
    );
  }

  @override
  Future<List<JsonMap>> stackForGoals(List<String> goals) {
    return _rows(
      () => client!
          .from('supplement_catalog')
          .select()
          .contains('goal_tags', goals)
          .order('sort_order')
          .limit(4),
    );
  }

  @override
  Future<void> saveStack({
    required String userId,
    required List<Object?> supplements,
    required List<String> goals,
  }) async {
    await client?.from('supplement_stacks').insert({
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
  Future<List<JsonMap>> creators() {
    return _rows(() => client!.from('library_creators').select());
  }

  @override
  Future<JsonMap?> book(String id) {
    return _maybe(
      () => client!.from('library_books').select().eq('id', id).maybeSingle(),
    );
  }

  @override
  Future<JsonMap?> video(String id) {
    return _maybe(
      () => client!
          .from('library_videos')
          .select('*, library_creators(*)')
          .eq('id', id)
          .maybeSingle(),
    );
  }

  @override
  Future<List<JsonMap>> favorites(String userId) {
    return _rows(
      () => client!
          .from('favorites')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false),
    );
  }

  @override
  Future<void> addFavorite(JsonMap values) async {
    await client?.from('favorites').insert(values);
  }

  @override
  Future<void> removeFavorite(String id) async {
    await client?.from('favorites').delete().eq('id', id);
  }

  @override
  Future<List<JsonMap>> calculatorResults(String userId) {
    return _rows(
      () => client!
          .from('calculator_results')
          .select('calc_type, results, inputs')
          .eq('user_id', userId),
    );
  }

  @override
  Future<void> saveCalculator({
    required String userId,
    required String calcType,
    required JsonMap inputs,
    required JsonMap results,
    required String unitSystem,
  }) async {
    await client
        ?.from('calculator_results')
        .delete()
        .eq('user_id', userId)
        .eq('calc_type', calcType);
    await client?.from('calculator_results').insert({
      'user_id': userId,
      'calc_type': calcType,
      'inputs': inputs,
      'results': results,
      'unit_system': unitSystem,
    });
  }

  @override
  Future<void> clearCalculator(String userId) async {
    await client?.from('calculator_results').delete().eq('user_id', userId);
  }

  @override
  Future<String?> uploadAvatar({
    required String userId,
    required Uint8List bytes,
  }) async {
    final current = client;
    if (current == null) return null;
    final path = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await current.storage
        .from('avatars')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/jpeg',
          ),
        );
    return current.storage.from('avatars').getPublicUrl(path);
  }

  @override
  Future<void> saveWisdomFavorite(String userId, String cardId) async {
    await client?.from('wisdom_favorites').insert({
      'user_id': userId,
      'wisdom_card_id': cardId,
    });
  }

  @override
  Future<void> supportTicket(JsonMap values) async {
    await client?.from('support_tickets').insert(values);
  }

  @override
  Future<List<JsonMap>> adminUsers(String query) {
    const columns =
        'id, full_name, username, email, plan, subscription_status, role, banned, last_active, created_at, xp, power_level';
    if (query.isEmpty) {
      return _rows(
        () => client!
            .from('profiles')
            .select(columns)
            .order('created_at', ascending: false)
            .limit(50),
      );
    }
    final safe = query.replaceAll(',', ' ');
    return _rows(
      () => client!
          .from('profiles')
          .select(columns)
          .or('full_name.ilike.%$safe%,username.ilike.%$safe%')
          .order('created_at', ascending: false)
          .limit(50),
    );
  }

  @override
  Future<void> adminUpdate(String userId, JsonMap values) async {
    await client?.from('profiles').update(values).eq('id', userId);
  }

  @override
  Future<void> adminLog(JsonMap values) async {
    await client?.from('admin_logs').insert(values);
  }

  @override
  Future<void> notifyUser(JsonMap values) async {
    await client?.from('notifications').insert(values);
  }

  @override
  Future<int> countTable(String table, {String? status}) async {
    if (client == null) return 0;
    try {
      if (status == null) {
        final rows = await client!.from(table).select('id');
        return asJsonList(rows).length;
      }
      final rows = await client!
          .from(table)
          .select('id')
          .eq('subscription_status', status);
      return asJsonList(rows).length;
    } on PostgrestException {
      return 0;
    }
  }

  @override
  Future<List<JsonMap>> tablePreview(String table) {
    return _rows(
      () => client!
          .from(table)
          .select()
          .order('created_at', ascending: false)
          .limit(50),
    );
  }

  @override
  Future<void> deleteRow(String table, String id) async {
    await client?.from(table).delete().eq('id', id);
  }

  @override
  Future<List<JsonMap>> adminLogs() {
    return _rows(
      () => client!
          .from('admin_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(50),
    );
  }

  Future<List<JsonMap>> _rows(Future<Object?> Function() query) async {
    if (client == null) return const [];
    try {
      return asJsonList(await query());
    } on PostgrestException {
      return const [];
    }
  }

  Future<JsonMap?> _maybe(Future<Object?> Function() query) async {
    if (client == null) return null;
    try {
      return asJsonMap(await query());
    } on PostgrestException {
      return null;
    }
  }
}
