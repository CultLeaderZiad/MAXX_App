import 'dart:typed_data';

import 'package:maxx/core/errors/backend_not_connected.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/content/data/content_repository.dart';

/// Skeleton for Cloud Firestore (`BACKEND=firebase`).
///
/// Compiles without any Firebase package. Reads return empty results and
/// writes throw [BackendNotConnected], so screens show their empty states.
/// Each method names the Firestore collection that replaces it; see
/// `docs/BACKEND_ADAPTERS.md` for the full data model and rollout steps.
class FirebaseContentRepository implements ContentRepository {
  const FirebaseContentRepository();

  static const _notConnected = BackendNotConnected('Firebase');

  @override
  bool get isReady => false;

  /// `programs` where `category == category`, ordered by `sort_order`.
  @override
  Future<List<JsonMap>> programs(String category) async => const [];

  /// `exercises` where `program_id` is in [programIds] (`whereIn`, max 30 ids per query).
  @override
  Future<List<JsonMap>> exercisesFor(List<String> programIds) async => const [];

  /// The `guides` collection filtered by `type == table`.
  @override
  Future<List<JsonMap>> guides(String table) async => const [];

  /// `wisdom_cards`, picked by day like the demo repository.
  @override
  Future<JsonMap?> wisdomFor(String day) async => null;

  /// `wisdom_cards` ordered by `created_at`, limit 5.
  @override
  Future<List<JsonMap>> recentWisdom() async => const [];

  /// `mentors` collection.
  @override
  Future<List<JsonMap>> mentors() async => const [];

  /// `users/{userId}/daily_missions/{day}`.
  @override
  Future<JsonMap?> dailyMissions(String userId, String day) async => null;

  /// `set(values, SetOptions(merge: true))` on the mission document.
  @override
  Future<void> saveMissions(String id, JsonMap values) async =>
      throw _notConnected;

  /// `users/{userId}/streaks`.
  @override
  Future<List<JsonMap>> streaks(String userId) async => const [];

  /// `users/{userId}/streaks/{type}`.
  @override
  Future<JsonMap?> streak(String userId, String type) async => null;

  /// `users/{userId}/streaks/{type}` with `SetOptions(merge: true)`.
  @override
  Future<void> saveStreak(String userId, String type, JsonMap values) async =>
      throw _notConnected;

  /// `users/{userId}/workouts` with `count()` aggregation.
  @override
  Future<int> workoutCount(String userId) async => 0;

  /// `users/{userId}/badges`.
  @override
  Future<List<JsonMap>> badges(String userId) async => const [];

  /// Add to `users/{userId}/xp_log` and `FieldValue.increment(amount)` on `users/{userId}.xp`, in one batch.
  @override
  Future<void> logXp({
    required String userId,
    required int amount,
    required String reason,
    String source = 'module',
  }) async => throw _notConnected;

  /// Add to `users/{userId}/workouts`, then [logXp].
  @override
  Future<void> logWorkout({
    required String userId,
    required String exerciseId,
    required int xp,
  }) async => throw _notConnected;

  /// `supplements` collection ordered by `sort_order`.
  @override
  Future<List<JsonMap>> catalog() async => const [];

  /// `supplements` where `goal_tags` `arrayContainsAny` [goals].
  @override
  Future<List<JsonMap>> stackForGoals(List<String> goals) async => const [];

  /// Add to `users/{userId}/stacks`.
  @override
  Future<void> saveStack({
    required String userId,
    required List<Object?> supplements,
    required List<String> goals,
  }) async => throw _notConnected;

  /// `books` where `is_active == true`.
  @override
  Future<List<JsonMap>> activeBooks() async => const [];

  /// `videos` where `is_active == true`.
  @override
  Future<List<JsonMap>> activeVideos() async => const [];

  /// `creators` collection.
  @override
  Future<List<JsonMap>> creators() async => const [];

  /// `books/{id}`.
  @override
  Future<JsonMap?> book(String id) async => null;

  /// `videos/{id}`.
  @override
  Future<JsonMap?> video(String id) async => null;

  /// `users/{userId}/favorites`.
  @override
  Future<List<JsonMap>> favorites(String userId) async => const [];

  /// Add to `users/{userId}/favorites`.
  @override
  Future<void> addFavorite(JsonMap values) async => throw _notConnected;

  /// Delete `users/{userId}/favorites/{id}`.
  @override
  Future<void> removeFavorite(String id) async => throw _notConnected;

  /// `users/{userId}/calculator_results`.
  @override
  Future<List<JsonMap>> calculatorResults(String userId) async => const [];

  /// Add to `users/{userId}/calculator_results`.
  @override
  Future<void> saveCalculator({
    required String userId,
    required String calcType,
    required JsonMap inputs,
    required JsonMap results,
    required String unitSystem,
  }) async => throw _notConnected;

  /// Batch-delete `users/{userId}/calculator_results`.
  @override
  Future<void> clearCalculator(String userId) async => throw _notConnected;

  /// Firebase Storage `avatars/{userId}.jpg` `putData(bytes)`, return `getDownloadURL()`.
  @override
  Future<String?> uploadAvatar({
    required String userId,
    required Uint8List bytes,
  }) async => throw _notConnected;

  /// Add to `users/{userId}/wisdom_favorites`.
  @override
  Future<void> saveWisdomFavorite(String userId, String cardId) async =>
      throw _notConnected;

  /// Add to `support_tickets` (write-only for users in security rules).
  @override
  Future<void> supportTicket(JsonMap values) async => throw _notConnected;

  /// `users` ordered by `full_name`; admin-only in security rules.
  @override
  Future<List<JsonMap>> adminUsers(String query) async => const [];

  /// Update `users/{userId}`; admin-only. Prefer a callable Cloud Function for role and ban changes.
  @override
  Future<void> adminUpdate(String userId, JsonMap values) async =>
      throw _notConnected;

  /// Add to `admin_logs`.
  @override
  Future<void> adminLog(JsonMap values) async => throw _notConnected;

  /// Add to `users/{user_id}/notifications`.
  @override
  Future<void> notifyUser(JsonMap values) async => throw _notConnected;

  /// `count()` aggregation on the collection, optionally `where('status', isEqualTo: status)`.
  @override
  Future<int> countTable(String table, {String? status}) async => 0;

  /// First 20 documents of the collection.
  @override
  Future<List<JsonMap>> tablePreview(String table) async => const [];

  /// Delete `{table}/{id}`; admin-only.
  @override
  Future<void> deleteRow(String table, String id) async => throw _notConnected;

  /// `admin_logs` ordered by `created_at` descending.
  @override
  Future<List<JsonMap>> adminLogs() async => const [];
}
