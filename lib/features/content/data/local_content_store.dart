import 'dart:convert';

import 'package:maxx/core/network/json_read.dart';
import 'package:maxx/core/storage/key_value_store.dart';
import 'package:maxx/features/content/data/demo_catalog.dart';

/// Seeded demo rows plus the edits made on this device.
class LocalContentStore {
  LocalContentStore(this._store) {
    _posts = DemoCatalog.posts(oldest: false);
    _favorites = DemoCatalog.favorites();
    _adminUsers = DemoCatalog.adminUsers();
    _adminLogs = DemoCatalog.adminLogs();
    _tables = {
      for (final table in _previewTables) table: DemoCatalog.preview(table),
    };
    final raw = _store.getString(_key);
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return;
    final map = Map<String, Object?>.from(decoded);
    if (map.containsKey('posts')) _posts = asJsonList(map['posts']);
    if (map.containsKey('favorites')) {
      _favorites = asJsonList(map['favorites']);
    }
    if (map.containsKey('respected')) {
      final respected = map['respected'];
      if (respected is List) {
        _respected.addAll([for (final item in respected) '$item']);
      }
    }
    if (map.containsKey('missions')) _missions = asJsonList(map['missions']);
    _extraWorkouts = readInt(map, 'extra_workouts');
    if (map.containsKey('calculators')) {
      _calculators = asJsonList(map['calculators']);
    }
    if (map.containsKey('stacks')) _stacks = asJsonList(map['stacks']);
    if (map.containsKey('tickets')) _tickets = asJsonList(map['tickets']);
    if (map.containsKey('admin_users')) {
      _adminUsers = asJsonList(map['admin_users']);
    }
    if (map.containsKey('admin_logs')) {
      _adminLogs = asJsonList(map['admin_logs']);
    }
    final tables = asJsonMap(map['tables']);
    if (tables != null) {
      for (final entry in tables.entries) {
        _tables[entry.key] = asJsonList(entry.value);
      }
    }
  }

  static const _key = 'maxx_local_content';
  static const _previewTables = [
    'training_programs',
    'exercises',
    'library_videos',
    'library_books',
    'supplement_catalog',
    'wisdom_cards',
    'looksmaxx_guides',
    'nutrition_guides',
  ];

  final KeyValueStore _store;
  late List<JsonMap> _posts;
  late List<JsonMap> _favorites;
  final _respected = <String>{};
  var _missions = <JsonMap>[];
  var _extraWorkouts = 0;
  var _calculators = <JsonMap>[];
  var _stacks = <JsonMap>[];
  var _tickets = <JsonMap>[];
  late List<JsonMap> _adminUsers;
  late List<JsonMap> _adminLogs;
  late Map<String, List<JsonMap>> _tables;

  List<JsonMap> posts({required bool oldest}) {
    final rows = [..._posts];
    if (oldest) return rows.reversed.toList();
    return rows;
  }

  Future<void> addPost(JsonMap values) async {
    _posts = [
      {...values, 'id': 'local-${_posts.length + 1}'},
      ..._posts,
    ];
    await _save();
  }

  bool alreadyRespected(String userId, String postId) {
    return _respected.contains('$userId|$postId');
  }

  Future<void> respect(String userId, String postId, int nextCount) async {
    _respected.add('$userId|$postId');
    _posts = [
      for (final post in _posts)
        if (post['id'] == postId)
          {...post, 'respect_count': nextCount}
        else
          post,
    ];
    await _save();
  }

  List<JsonMap> favorites() => [..._favorites];

  Future<void> addFavorite(JsonMap values) async {
    _favorites = [
      {...values, 'id': 'fav-local-${_favorites.length + 1}'},
      ..._favorites,
    ];
    await _save();
  }

  Future<void> removeFavorite(String id) async {
    _favorites = [
      for (final row in _favorites)
        if (row['id'] != id) row,
    ];
    await _save();
  }

  JsonMap dailyMissions(String userId, String day) {
    for (final row in _missions) {
      if (readString(row, 'user_id') == userId &&
          readString(row, 'mission_date') == day) {
        return row;
      }
    }
    final created = DemoCatalog.dailyMissions(userId, day);
    _missions = [..._missions, created];
    return created;
  }

  Future<void> saveMissions(String id, JsonMap values) async {
    _missions = [
      for (final row in _missions)
        if (row['id'] == id) {...row, ...values} else row,
    ];
    await _save();
  }

  int workoutCount() => DemoCatalog.workoutCount() + _extraWorkouts;

  Future<void> logWorkout() async {
    _extraWorkouts += 1;
    await _save();
  }

  List<JsonMap> calculatorResults(String userId) {
    return [
      for (final row in _calculators)
        if (readString(row, 'user_id') == userId) row,
    ];
  }

  Future<void> saveCalculator(JsonMap values) async {
    final userId = readString(values, 'user_id');
    final calcType = readString(values, 'calc_type');
    _calculators = [
      for (final row in _calculators)
        if (readString(row, 'user_id') != userId ||
            readString(row, 'calc_type') != calcType)
          row,
      values,
    ];
    await _save();
  }

  Future<void> clearCalculator(String userId) async {
    _calculators = [
      for (final row in _calculators)
        if (readString(row, 'user_id') != userId) row,
    ];
    await _save();
  }

  Future<void> saveStack(JsonMap values) async {
    _stacks = [..._stacks, values];
    await _save();
  }

  Future<void> supportTicket(JsonMap values) async {
    _tickets = [
      {...values, 'id': 'ticket-${_tickets.length + 1}'},
      ..._tickets,
    ];
    await _save();
  }

  List<JsonMap> adminUsers(String query) {
    final needle = query.toLowerCase();
    return [
      for (final row in _adminUsers)
        if (needle.isEmpty ||
            readString(row, 'full_name').toLowerCase().contains(needle) ||
            readString(row, 'username').toLowerCase().contains(needle))
          row,
    ];
  }

  Future<void> adminUpdate(String userId, JsonMap values) async {
    _adminUsers = [
      for (final row in _adminUsers)
        if (row['id'] == userId) {...row, ...values} else row,
    ];
    await _save();
  }

  List<JsonMap> adminLogs() => [..._adminLogs];

  Future<void> adminLog(JsonMap values) async {
    _adminLogs = [
      {...values, 'id': 'log-local-${_adminLogs.length + 1}'},
      ..._adminLogs,
    ];
    await _save();
  }

  List<JsonMap> preview(String table) {
    if (table == 'community_posts') return posts(oldest: false);
    return [...?_tables[table]];
  }

  Future<void> deleteRow(String table, String id) async {
    if (table == 'community_posts') {
      _posts = [
        for (final row in _posts)
          if (row['id'] != id) row,
      ];
    }
    final rows = _tables[table];
    if (rows != null) {
      _tables[table] = [
        for (final row in rows)
          if (row['id'] != id) row,
      ];
    }
    await _save();
  }

  Future<void> _save() async {
    await _store.setString(
      _key,
      jsonEncode({
        'posts': _posts,
        'favorites': _favorites,
        'respected': _respected.toList(),
        'missions': _missions,
        'extra_workouts': _extraWorkouts,
        'calculators': _calculators,
        'stacks': _stacks,
        'tickets': _tickets,
        'admin_users': _adminUsers,
        'admin_logs': _adminLogs,
        'tables': _tables,
      }),
    );
  }
}
