import 'dart:async';

import 'package:my_project/data/storage/key_value_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesStorage implements KeyValueStorage {
  SharedPreferencesStorage(this._preferences);

  final SharedPreferences _preferences;

  static Future<SharedPreferencesStorage> create() async {
    final preferences = await SharedPreferences.getInstance();
    return SharedPreferencesStorage(preferences);
  }

  @override
  Future<bool> writeString(String key, String value) async {
    return _preferences.setString(key, value);
  }

  @override
  Future<String?> readString(String key) async {
    return _preferences.getString(key);
  }

  @override
  Future<bool> writeStringList(String key, List<String> values) async {
    return _preferences.setStringList(key, values);
  }

  @override
  Future<List<String>?> readStringList(String key) async {
    return _preferences.getStringList(key);
  }

  @override
  Future<bool> writeBool(String key, bool value) async {
    return _preferences.setBool(key, value);
  }

  @override
  Future<bool?> readBool(String key) async {
    return _preferences.getBool(key);
  }

  @override
  Future<bool> remove(String key) async {
    return _preferences.remove(key);
  }
}
