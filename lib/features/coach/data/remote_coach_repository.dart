import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/network/backend_api.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/features/coach/data/coach_repository.dart';

/// [CoachRepository] over the FastAPI endpoints `/api/conversation` and
/// `/api/profile-audit`. Requires `--dart-define=BACKEND_URL=...`.
class RemoteCoachRepository implements CoachRepository {
  RemoteCoachRepository({required this.tokenProvider, String? baseUrl})
    : baseUrl = baseUrl ?? Env.backendUrl;

  final String? Function() tokenProvider;
  final String baseUrl;

  BackendApi _api() {
    if (baseUrl.isEmpty) {
      throw const CoachException(
        'The AI coach is not configured. Set BACKEND_URL.',
      );
    }
    return BackendApi(token: tokenProvider(), baseUrl: baseUrl);
  }

  @override
  Future<String> reply({
    required String scenario,
    required List<JsonMap> history,
    required String message,
    String? imageBase64,
    String? model,
  }) async {
    try {
      final data = await _api().post('/api/conversation', {
        'scenario': scenario,
        'messages': history,
        'user_message': message,
        'image_base64': ?imageBase64,
        'model': ?model,
      });
      return readString(
        data,
        'reply',
        fallback: readString(data, 'message', fallback: '…'),
      );
    } on BackendException catch (error) {
      throw CoachException(error.message);
    }
  }

  @override
  Future<String?> moderate(String content) async {
    try {
      final verdict = await _api().post('/api/moderate-post', {
        'content': content,
      });
      final approved = verdict['approved'];
      if (approved is bool && !approved) {
        return readString(verdict, 'reason', fallback: 'Guidelines.');
      }
      return null;
    } on BackendException catch (error) {
      throw CoachException(error.message);
    }
  }

  @override
  Future<JsonMap> auditProfile({
    required String platform,
    required String bio,
  }) async {
    try {
      return await _api().post('/api/profile-audit', {
        'platform': platform,
        'bio': bio,
      });
    } on BackendException catch (error) {
      throw CoachException(error.message);
    }
  }
}
