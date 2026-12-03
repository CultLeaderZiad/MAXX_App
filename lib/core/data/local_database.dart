import 'dart:convert';

import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/storage/key_value_store.dart';

/// Thrown when the persisted demo database cannot be decoded.
class LocalDatabaseException implements Exception {
  const LocalDatabaseException(this.message);

  final String message;

  @override
  String toString() => 'LocalDatabaseException: $message';
}

/// A tiny table store that backs every demo repository.
///
/// Tables are lists of JSON rows, seeded on first launch and persisted as one
/// JSON document in the [KeyValueStore] after every write, so demo progress
/// survives restarts.
class LocalDatabase {
  LocalDatabase._(this._store, this._tables);

  /// Loads the persisted database, or seeds a fresh one from [seed].
  factory LocalDatabase.open(
    KeyValueStore store, {
    required Map<String, List<JsonMap>> Function() seed,
  }) {
    final raw = store.getString(storageKey);
    if (raw != null) {
      final tables = _decode(raw);
      if (tables != null) return LocalDatabase._(store, tables);
    }
    return LocalDatabase._(store, {
      for (final entry in seed().entries)
        entry.key: [for (final row in entry.value) Map.of(row)],
    });
  }

  /// Bump when the seed's content changes so demo installs pick it up
  /// (demo data is disposable). v2: verified links, podcasts, Track.
  static const storageKey = 'maxx_demo_db_v2';

  final KeyValueStore _store;
  final Map<String, List<JsonMap>> _tables;
  int _nextId = DateTime.now().microsecondsSinceEpoch;

  /// Returns copies of every row in [table] that matches [where].
  List<JsonMap> select(String table, [bool Function(JsonMap row)? where]) {
    final rows = _tables[table] ?? const <JsonMap>[];
    return [
      for (final row in rows)
        if (where == null || where(row)) Map.of(row),
    ];
  }

  /// Returns the first matching row, or `null`.
  JsonMap? first(String table, bool Function(JsonMap row) where) {
    final rows = select(table, where);
    return rows.isEmpty ? null : rows.first;
  }

  int count(String table, [bool Function(JsonMap row)? where]) =>
      select(table, where).length;

  /// Inserts [values], filling `id` and `created_at` when missing.
  Future<JsonMap> insert(String table, JsonMap values) async {
    final row = <String, Object?>{
      'id': 'local-${_nextId++}',
      'created_at': DateTime.now().toUtc().toIso8601String(),
      ...values,
    };
    (_tables[table] ??= []).add(row);
    await _persist();
    return Map.of(row);
  }

  /// Merges [values] into every row that matches [where].
  Future<int> update(
    String table,
    JsonMap values,
    bool Function(JsonMap row) where,
  ) async {
    var changed = 0;
    for (final row in _tables[table] ?? const <JsonMap>[]) {
      if (where(row)) {
        row.addAll(values);
        changed++;
      }
    }
    if (changed > 0) await _persist();
    return changed;
  }

  Future<int> delete(String table, bool Function(JsonMap row) where) async {
    final rows = _tables[table];
    if (rows == null) return 0;
    final before = rows.length;
    rows.removeWhere(where);
    final removed = before - rows.length;
    if (removed > 0) await _persist();
    return removed;
  }

  /// Drops local changes and reseeds on next open.
  Future<void> reset() => _store.remove(storageKey);

  Future<void> _persist() => _store.setString(storageKey, jsonEncode(_tables));

  static Map<String, List<JsonMap>>? _decode(String raw) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      // A corrupt document is replaced by a fresh seed.
      return null;
    }
    final map = asJsonMap(decoded);
    if (map == null) return null;
    return {
      for (final entry in map.entries) entry.key: [...asJsonList(entry.value)],
    };
  }
}
