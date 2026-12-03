typedef JsonMap = Map<String, Object?>;

JsonMap? asJsonMap(Object? value) {
  if (value is Map) {
    final out = <String, Object?>{};
    for (final entry in value.entries) {
      out['${entry.key}'] = entry.value as Object?;
    }
    return out;
  }
  return null;
}

List<JsonMap> asJsonList(Object? value) {
  if (value is! List) return const [];
  return [for (final item in value) ?asJsonMap(item)];
}

String readString(JsonMap json, String key, {String fallback = ''}) {
  final value = json[key];
  if (value == null) return fallback;
  return '$value';
}

int readInt(JsonMap json, String key, {int fallback = 0}) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

double readDouble(JsonMap json, String key, {double fallback = 0}) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

bool readBool(JsonMap json, String key, {bool fallback = false}) {
  final value = json[key];
  if (value is bool) return value;
  return fallback;
}

List<String> readStringList(JsonMap json, String key) {
  final value = json[key];
  if (value is! List) return const [];
  return [for (final item in value) '$item'];
}
