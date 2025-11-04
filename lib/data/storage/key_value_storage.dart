import 'dart:async';

/// Contract for a key-value storage that supports primitive persistence.
abstract class KeyValueStorage {
  Future<bool> writeString(String key, String value);
  Future<String?> readString(String key);

  Future<bool> writeStringList(String key, List<String> values);
  Future<List<String>?> readStringList(String key);

  Future<bool> writeBool(String key, bool value);
  Future<bool?> readBool(String key);

  Future<bool> remove(String key);
}
