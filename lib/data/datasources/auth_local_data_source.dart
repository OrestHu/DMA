import 'dart:convert';

import 'package:my_project/data/models/user_credentials_dto.dart';
import 'package:my_project/data/models/user_profile_dto.dart';
import 'package:my_project/data/storage/key_value_storage.dart';

abstract class AuthLocalDataSource {
  Future<void> saveCredentials(UserCredentialsDto credentials);
  Future<UserCredentialsDto?> readCredentials();
  Future<void> saveProfile(UserProfileDto profile);
  Future<UserProfileDto?> readProfile();
  Future<void> setSessionActive(bool isActive);
  Future<bool> isSessionActive();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  final KeyValueStorage _storage;

  static const _credentialsKey = 'auth_credentials';
  static const _profileKey = 'auth_profile';
  static const _sessionKey = 'auth_session_active';

  @override
  Future<void> saveCredentials(UserCredentialsDto credentials) async {
    final encoded = jsonEncode(credentials.toMap());
    await _storage.writeString(_credentialsKey, encoded);
  }

  @override
  Future<UserCredentialsDto?> readCredentials() async {
    final raw = await _storage.readString(_credentialsKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return UserCredentialsDto.fromMap(decoded);
  }

  @override
  Future<void> saveProfile(UserProfileDto profile) async {
    final encoded = jsonEncode(profile.toMap());
    await _storage.writeString(_profileKey, encoded);
  }

  @override
  Future<UserProfileDto?> readProfile() async {
    final raw = await _storage.readString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return UserProfileDto.fromMap(decoded);
  }

  @override
  Future<void> setSessionActive(bool isActive) async {
    await _storage.writeBool(_sessionKey, isActive);
  }

  @override
  Future<bool> isSessionActive() async {
    final active = await _storage.readBool(_sessionKey);
    return active ?? false;
  }
}
