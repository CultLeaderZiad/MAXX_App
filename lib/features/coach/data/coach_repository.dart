import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/state/app_providers.dart';
import 'package:maxx/features/auth/presentation/auth_controller.dart';
import 'package:maxx/features/coach/data/demo_coach_repository.dart';
import 'package:maxx/features/coach/data/remote_coach_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'coach_repository.g.dart';

/// Thrown when the coach cannot produce an answer.
class CoachException implements Exception {
  const CoachException(this.message);

  final String message;

  @override
  String toString() => 'CoachException: $message';
}

/// AI coaching features: the conversation lab and the profile audit.
abstract interface class CoachRepository {
  /// Returns the coach's next message in a practice [scenario].
  Future<String> reply({
    required String scenario,
    required List<JsonMap> history,
    required String message,
    String? imageBase64,
    String? model,
  });

  /// Returns a rejection reason, or `null` when [content] may be posted.
  Future<String?> moderate(String content);

  /// Scores a social [bio]. The result has `score`, `strengths`,
  /// `improvements`, `rewritten_bio` and `quick_wins`.
  Future<JsonMap> auditProfile({
    required String platform,
    required String bio,
  });
}

/// Scripted offline coach by default; the HTTP backend in remote mode.
@Riverpod(keepAlive: true)
CoachRepository coachRepository(Ref ref) {
  if (ref.watch(remoteModeProvider)) {
    return RemoteCoachRepository(
      tokenProvider: () =>
          ref.read(authRepositoryProvider).currentUser()?.accessToken,
    );
  }
  return const DemoCoachRepository();
}
