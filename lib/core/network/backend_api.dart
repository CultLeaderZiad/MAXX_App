import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/logging/maxx_log.dart';
import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/result/result.dart';

class BackendException implements Exception {
  const BackendException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Authenticated client for the FastAPI service in `backend/server.py`.
class BackendApi {
  BackendApi({required this.token, String? baseUrl})
    : baseUrl = baseUrl ?? Env.backendUrl;

  final String baseUrl;
  final String? token;

  Future<Result<JsonMap>> post(String path, JsonMap body) async {
    if (baseUrl.isEmpty) {
      MaxxLog.info('POST $path skipped: remote API is off');
      return const Err(Failure('Remote API is off'));
    }
    final uri = Uri.parse('$baseUrl$path');
    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      final decoded = _decode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = readString(
          decoded,
          'detail',
          fallback: readString(
            decoded,
            'error',
            fallback: 'HTTP ${response.statusCode}',
          ),
        );
        MaxxLog.error(
          'POST $path',
          BackendException(message),
          StackTrace.current,
        );
        return Err(Failure(message));
      }
      return Ok(decoded);
    } on Object catch (error, stack) {
      MaxxLog.error('POST $path', error, stack);
      return Err(Failure(error.toString(), cause: error));
    }
  }

  JsonMap _decode(String raw) {
    if (raw.isEmpty) return {};
    final value = jsonDecode(raw);
    return asJsonMap(value) ?? {};
  }
}
