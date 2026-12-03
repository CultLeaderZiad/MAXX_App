import 'package:maxx/core/storage/key_value_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsStore implements KeyValueStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> remove(String key) => _prefs.remove(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);
}
