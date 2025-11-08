import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/data/storage/key_value_storage.dart';

class SecureKeyValueStorage implements KeyValueStorage {
  SecureKeyValueStorage(this._storage);

  final FlutterSecureStorage _storage;

  static Future<SecureKeyValueStorage> create() async {
    const storage = FlutterSecureStorage();
    return SecureKeyValueStorage(storage);
  }

  @override
  Future<bool> writeString(String key, String value) async {
    await _storage.write(key: key, value: value);
    return true;
  }

  @override
  Future<String?> readString(String key) {
    return _storage.read(key: key);
  }

  @override
  Future<bool> writeStringList(String key, List<String> values) async {
    final payload = jsonEncode(values);
    await _storage.write(key: key, value: payload);
    return true;
  }

  @override
  Future<List<String>?> readStringList(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final data = jsonDecode(raw);
    if (data is List<dynamic>) {
      return data.map((entry) => entry.toString()).toList(growable: false);
    }
    return null;
  }

  @override
  Future<bool> writeBool(String key, bool value) async {
    await _storage.write(key: key, value: value ? 'true' : 'false');
    return true;
  }

  @override
  Future<bool?> readBool(String key) async {
    final raw = await _storage.read(key: key);
    if (raw == null) {
      return null;
    }
    return raw.toLowerCase() == 'true';
  }

  @override
  Future<bool> remove(String key) async {
    await _storage.delete(key: key);
    return true;
  }
}
