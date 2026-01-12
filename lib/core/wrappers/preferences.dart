import 'package:shared_preferences/shared_preferences.dart';

class FKPreference {
  static const String firstPrivicyLoad = 'FK_first_privicy_load_key';
  static const String searchHistory = 'FK_search_history_key';
  static const String listDataSort = 'FK_list_sort_key';
  static const String threadDetailSort = 'FK_thread_detail_sort_key';

  static SharedPreferences? _pre;

  static Future<bool> setIntForKey(String key, int value) async {
    final pre = await _getPreference();
    final res = await pre.setInt(key, value);
    return res;
  }

  static Future<int?> intForKey(String key) async {
    final pre = await _getPreference();
    return pre.getInt(key);
  }

  static Future<bool> setStringForKey(String key, String value) async {
    final pre = await _getPreference();
    final res = await pre.setString(key, value);
    return res;
  }

  static Future<String?> stringForKey(String key) async {
    final pre = await _getPreference();
    return pre.getString(key);
  }

  static Future<bool> setStringListForKey(
      String key, List<String> value) async {
    final pre = await _getPreference();
    final res = await pre.setStringList(key, value);
    return res;
  }

  static Future<List<String>?> stringListForKey(String key) async {
    final pre = await _getPreference();
    return pre.getStringList(key);
  }

  static Future<bool> removeObjectForKey(String key) async {
    final pre = await _getPreference();
    return await pre.remove(key);
  }

  static Future<SharedPreferences> _getPreference() async {
    var instance = _pre;
    if (instance != null) {
      return instance;
    }
    instance = await SharedPreferences.getInstance();
    _pre = instance;
    return instance;
  }
}
