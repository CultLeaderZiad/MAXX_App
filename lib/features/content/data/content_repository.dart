import 'dart:typed_data';

import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/content/data/demo_content_repository.dart';
import 'package:maxx/features/content/data/firebase_content_repository.dart';
import 'package:maxx/features/content/data/supabase_content_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'content_repository.g.dart';

/// Picks the implementation for the backend chosen at build time.
@Riverpod(keepAlive: true)
ContentRepository contentRepository(Ref ref) {
  return switch (ref.watch(backendKindProvider)) {
    BackendKind.demo => DemoContentRepository(ref.watch(localDatabaseProvider)),
    BackendKind.supabase => SupabaseContentRepository(
      ref.watch(supabaseClientProvider),
    ),
    BackendKind.firebase => const FirebaseContentRepository(),
  };
}

/// Content, progress and admin data. Implemented by `DemoContentRepository`
/// (offline seeded data, default), `SupabaseContentRepository`
/// (`BACKEND=supabase`) and the `FirebaseContentRepository` skeleton
/// (`BACKEND=firebase`).
abstract interface class ContentRepository {
  bool get isReady;

  Future<List<JsonMap>> programs(String category);

  Future<List<JsonMap>> exercisesFor(List<String> programIds);

  Future<List<JsonMap>> guides(String table);

  Future<JsonMap?> wisdomFor(String day);

  Future<List<JsonMap>> recentWisdom();

  Future<List<JsonMap>> mentors();

  Future<JsonMap?> dailyMissions(String userId, String day);

  Future<void> saveMissions(String id, JsonMap values);

  Future<List<JsonMap>> streaks(String userId);

  /// The streak row of [type] (`daily`, `nofap`) for [userId], if any.
  Future<JsonMap?> streak(String userId, String type);

  /// Creates or updates the streak row of [type] for [userId].
  Future<void> saveStreak(String userId, String type, JsonMap values);

  Future<int> workoutCount(String userId);

  Future<List<JsonMap>> badges(String userId);

  Future<void> logXp({
    required String userId,
    required int amount,
    required String reason,
    String source = 'module',
  });

  Future<void> logWorkout({
    required String userId,
    required String exerciseId,
    required int xp,
  });

  Future<List<JsonMap>> catalog();

  Future<List<JsonMap>> stackForGoals(List<String> goals);

  Future<void> saveStack({
    required String userId,
    required List<Object?> supplements,
    required List<String> goals,
  });

  Future<List<JsonMap>> activeBooks();

  Future<List<JsonMap>> activeVideos();

  Future<List<JsonMap>> creators();

  Future<JsonMap?> book(String id);

  Future<JsonMap?> video(String id);

  Future<List<JsonMap>> favorites(String userId);

  Future<void> addFavorite(JsonMap values);

  Future<void> removeFavorite(String id);

  Future<List<JsonMap>> calculatorResults(String userId);

  Future<void> saveCalculator({
    required String userId,
    required String calcType,
    required JsonMap inputs,
    required JsonMap results,
    required String unitSystem,
  });

  Future<void> clearCalculator(String userId);

  /// Stores an avatar and returns its URL (remote) or data URI (demo).
  Future<String?> uploadAvatar({
    required String userId,
    required Uint8List bytes,
  });

  Future<void> saveWisdomFavorite(String userId, String cardId);

  Future<void> supportTicket(JsonMap values);

  Future<List<JsonMap>> adminUsers(String query);

  Future<void> adminUpdate(String userId, JsonMap values);

  Future<void> adminLog(JsonMap values);

  Future<void> notifyUser(JsonMap values);

  Future<int> countTable(String table, {String? status});

  Future<List<JsonMap>> tablePreview(String table);

  Future<void> deleteRow(String table, String id);

  Future<List<JsonMap>> adminLogs();
}
