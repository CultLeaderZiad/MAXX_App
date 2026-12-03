import 'dart:typed_data';

import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/logging/maxx_log.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/content/data/demo_catalog.dart';
import 'package:maxx/features/content/data/local_content_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'content_repository.g.dart';

@Riverpod(keepAlive: true)
ContentRepository contentRepository(Ref ref) {
  final client = Env.useRemote ? ref.watch(supabaseClientProvider) : null;
  return ContentRepository(
    client,
    local: LocalContentStore(ref.watch(keyValueStoreProvider)),
  );
}

class ContentRepository {
  ContentRepository(this.client, {required this.local});

  final SupabaseClient? client;
  final LocalContentStore local;

  /// True when a remote client exists, or when the app is in local mode.
  bool get isReady => client != null || !Env.useRemote;

  Future<List<JsonMap>> programs(String category) {
    if (client == null) return Future.value(DemoCatalog.programs(category));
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

  Future<List<JsonMap>> exercisesFor(List<String> programIds) {
    if (programIds.isEmpty) return Future.value(const []);
    if (client == null) {
      return Future.value(DemoCatalog.exercisesFor(programIds));
    }
    return _rows(
      () => client!
          .from('exercises')
          .select()
          .inFilter('program_id', programIds)
          .eq('is_active', true)
          .order('exercise_order'),
    );
  }

  Future<List<JsonMap>> guides(String table) {
    if (client == null) return Future.value(DemoCatalog.guides(table));
    return _rows(
      () => client!
          .from(table)
          .select()
          .eq('is_active', true)
          .order('sort_order'),
    );
  }

  Future<JsonMap?> wisdomFor(String day) async {
    if (client == null) return DemoCatalog.wisdomFor(day);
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

  Future<List<JsonMap>> recentWisdom() {
    if (client == null) return Future.value(DemoCatalog.recentWisdom());
    return _rows(
      () => client!
          .from('wisdom_cards')
          .select('id, quote, author, card_date, content')
          .order('card_date', ascending: false)
          .limit(7),
    );
  }

  Future<List<JsonMap>> mentors() {
    if (client == null) return Future.value(DemoCatalog.mentors());
    return _rows(
      () => client!.from('mentors').select().eq('is_active', true),
    );
  }

  Future<JsonMap?> dailyMissions(String userId, String day) {
    if (client == null) {
      return Future.value(local.dailyMissions(userId, day));
    }
    return _maybe(
      () => client!
          .from('daily_missions')
          .select()
          .eq('user_id', userId)
          .eq('mission_date', day)
          .maybeSingle(),
    );
  }

  Future<void> saveMissions(String id, JsonMap values) async {
    if (client == null) {
      await local.saveMissions(id, values);
      return;
    }
    await client?.from('daily_missions').update(values).eq('id', id);
  }

  Future<List<JsonMap>> streaks(String userId) {
    if (client == null) return Future.value(DemoCatalog.streaks());
    return _rows(
      () => client!.from('streaks').select().eq('user_id', userId),
    );
  }

  Future<int> workoutCount(String userId) async {
    if (client == null) return local.workoutCount();
    try {
      final rows = await client!
          .from('workout_completions')
          .select('id')
          .eq('user_id', userId);
      return asJsonList(rows).length;
    } on PostgrestException catch (error, stack) {
      MaxxLog.error('workout count failed', error, stack);
      return 0;
    }
  }

  Future<List<JsonMap>> badges(String userId) {
    if (client == null) return Future.value(DemoCatalog.badges());
    return _rows(
      () => client!.from('badges').select().eq('user_id', userId),
    );
  }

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

  Future<void> logWorkout({
    required String userId,
    required String exerciseId,
    required int xp,
  }) async {
    if (client == null) {
      await local.logWorkout();
      return;
    }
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

  Future<List<JsonMap>> posts({required bool oldest}) {
    if (client == null) return Future.value(local.posts(oldest: oldest));
    return _rows(
      () => client!
          .from('community_posts')
          .select('*, profile:profiles!user_id(full_name, avatar_url, role)')
          .eq('is_flagged', false)
          .order('created_at', ascending: oldest)
          .limit(30),
    );
  }

  Future<void> createPost(JsonMap values) async {
    if (client == null) {
      await local.addPost(values);
      return;
    }
    await client?.from('community_posts').insert(values);
  }

  Future<bool> alreadyRespected(String userId, String postId) async {
    if (client == null) return local.alreadyRespected(userId, postId);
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

  Future<void> respect(String userId, String postId, int nextCount) async {
    if (client == null) {
      await local.respect(userId, postId, nextCount);
      return;
    }
    await client?.from('post_respects').insert({
      'user_id': userId,
      'post_id': postId,
    });
    await client
        ?.from('community_posts')
        .update({'respect_count': nextCount})
        .eq('id', postId);
  }

  Future<List<JsonMap>> catalog() {
    if (client == null) return Future.value(DemoCatalog.catalog());
    return _rows(
      () => client!.from('supplement_catalog').select().order('sort_order'),
    );
  }

  Future<List<JsonMap>> stackForGoals(List<String> goals) {
    if (client == null) return Future.value(DemoCatalog.stackForGoals(goals));
    return _rows(
      () => client!
          .from('supplement_catalog')
          .select()
          .contains('goal_tags', goals)
          .order('sort_order')
          .limit(4),
    );
  }

  Future<void> saveStack({
    required String userId,
    required List<Object?> supplements,
    required List<String> goals,
  }) async {
    if (client == null) {
      await local.saveStack({
        'user_id': userId,
        'stack_name': 'Alpha Bio-Protocol',
        'supplements': supplements,
        'goals': goals,
      });
      return;
    }
    await client?.from('supplement_stacks').insert({
      'user_id': userId,
      'stack_name': 'Alpha Bio-Protocol',
      'supplements': supplements,
      'goals': goals,
    });
  }

  Future<List<JsonMap>> activeBooks() => guides('library_books');

  Future<List<JsonMap>> activeVideos() => guides('library_videos');

  Future<List<JsonMap>> creators() {
    return _rows(() => client!.from('library_creators').select());
  }

  Future<JsonMap?> book(String id) {
    if (client == null) return Future.value(DemoCatalog.book(id));
    return _maybe(
      () => client!.from('library_books').select().eq('id', id).maybeSingle(),
    );
  }

  Future<JsonMap?> video(String id) {
    if (client == null) return Future.value(DemoCatalog.video(id));
    return _maybe(
      () => client!
          .from('library_videos')
          .select('*, library_creators(*)')
          .eq('id', id)
          .maybeSingle(),
    );
  }

  Future<List<JsonMap>> favorites(String userId) {
    if (client == null) return Future.value(local.favorites());
    return _rows(
      () => client!
          .from('favorites')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false),
    );
  }

  Future<void> addFavorite(JsonMap values) async {
    if (client == null) {
      await local.addFavorite(values);
      return;
    }
    await client?.from('favorites').insert(values);
  }

  Future<void> removeFavorite(String id) async {
    if (client == null) {
      await local.removeFavorite(id);
      return;
    }
    await client?.from('favorites').delete().eq('id', id);
  }

  Future<List<JsonMap>> calculatorResults(String userId) {
    if (client == null) return Future.value(local.calculatorResults(userId));
    return _rows(
      () => client!
          .from('calculator_results')
          .select('calc_type, results, inputs')
          .eq('user_id', userId),
    );
  }

  Future<void> saveCalculator({
    required String userId,
    required String calcType,
    required JsonMap inputs,
    required JsonMap results,
    required String unitSystem,
  }) async {
    if (client == null) {
      await local.saveCalculator({
        'user_id': userId,
        'calc_type': calcType,
        'inputs': inputs,
        'results': results,
        'unit_system': unitSystem,
      });
      return;
    }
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

  Future<void> clearCalculator(String userId) async {
    if (client == null) {
      await local.clearCalculator(userId);
      return;
    }
    await client?.from('calculator_results').delete().eq('user_id', userId);
  }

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

  Future<void> saveWisdomFavorite(String userId, String cardId) async {
    await client?.from('wisdom_favorites').insert({
      'user_id': userId,
      'wisdom_card_id': cardId,
    });
  }

  Future<void> supportTicket(JsonMap values) async {
    if (client == null) {
      await local.supportTicket(values);
      return;
    }
    await client?.from('support_tickets').insert(values);
  }

  /// Live postgres changes. Returns null when Supabase is not configured.
  RealtimeChannel? listen({
    required String name,
    required String table,
    required PostgresChangeEvent event,
    required void Function(PostgresChangePayload payload) onChange,
    PostgresChangeFilter? filter,
  }) {
    final current = client;
    if (current == null) return null;
    final channel = current.channel(name);
    channel
        .onPostgresChanges(
          event: event,
          schema: 'public',
          table: table,
          filter: filter,
          callback: onChange,
        )
        .subscribe();
    return channel;
  }

  void stop(RealtimeChannel channel) {
    client?.removeChannel(channel);
  }

  Future<List<JsonMap>> adminUsers(String query) {
    if (client == null) return Future.value(local.adminUsers(query));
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

  Future<void> adminUpdate(String userId, JsonMap values) async {
    if (client == null) {
      await local.adminUpdate(userId, values);
      return;
    }
    await client?.from('profiles').update(values).eq('id', userId);
  }

  Future<void> adminLog(JsonMap values) async {
    if (client == null) {
      await local.adminLog(values);
      return;
    }
    await client?.from('admin_logs').insert(values);
  }

  Future<void> notifyUser(JsonMap values) async {
    await client?.from('notifications').insert(values);
  }

  Future<int> countTable(String table, {String? status}) async {
    if (client == null) {
      if (table == 'community_posts') {
        return local.posts(oldest: false).length;
      }
      return DemoCatalog.count(table);
    }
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
    } on PostgrestException catch (error, stack) {
      MaxxLog.error('count $table failed', error, stack);
      return 0;
    }
  }

  Future<List<JsonMap>> tablePreview(String table) {
    if (client == null) return Future.value(local.preview(table));
    return _rows(
      () => client!
          .from(table)
          .select()
          .order('created_at', ascending: false)
          .limit(50),
    );
  }

  Future<void> deleteRow(String table, String id) async {
    if (client == null) {
      await local.deleteRow(table, id);
      return;
    }
    await client?.from(table).delete().eq('id', id);
  }

  Future<List<JsonMap>> adminLogs() {
    if (client == null) return Future.value(local.adminLogs());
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
    } on PostgrestException catch (error, stack) {
      MaxxLog.error('row query failed', error, stack);
      return const [];
    }
  }

  Future<JsonMap?> _maybe(Future<Object?> Function() query) async {
    if (client == null) return null;
    try {
      return asJsonMap(await query());
    } on PostgrestException catch (error, stack) {
      MaxxLog.error('single-row query failed', error, stack);
      return null;
    }
  }
}
