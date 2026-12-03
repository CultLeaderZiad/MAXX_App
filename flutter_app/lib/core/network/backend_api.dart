import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:maxx/core/config/env.dart';
import 'package:maxx/core/network/json_read.dart';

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

  Future<JsonMap> post(String path, JsonMap body) async {
    final uri = Uri.parse('$baseUrl$path');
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
      throw BackendException(
        readString(
          decoded,
          'detail',
          fallback: readString(
            decoded,
            'error',
            fallback: 'HTTP ${response.statusCode}',
          ),
        ),
      );
    }
    return decoded;
  }

  JsonMap _decode(String raw) {
    if (raw.isEmpty) return {};
    final value = jsonDecode(raw);
    return asJsonMap(value) ?? {};
  }
}
