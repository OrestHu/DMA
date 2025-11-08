import 'package:my_project/data/datasources/auth_local_data_source.dart';
import 'package:my_project/data/models/user_credentials_dto.dart';
import 'package:my_project/data/models/user_profile_dto.dart';
import 'package:my_project/domain/entities/user_profile.dart';
import 'package:my_project/domain/exceptions/auth_exception.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._localDataSource);

  final AuthLocalDataSource _localDataSource;

  @override
  Future<UserProfile?> currentUser() async {
    final isActive = await _localDataSource.isSessionActive();
    if (!isActive) {
      return null;
    }

    final profile = await _localDataSource.readProfile();
    return profile?.toDomain();
  }

  @override
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final sanitizedEmail = _sanitizeEmail(email);
    final existing = await _localDataSource.readCredentials();
    if (existing != null && existing.email == sanitizedEmail) {
      throw const AuthException('Account already exists. Please log in.');
    }

    final credentials = UserCredentialsDto(
      email: sanitizedEmail,
      password: password,
    );

    final profile = UserProfileDto(
      id: _generateId(),
      name: name.trim(),
      email: sanitizedEmail,
      memberSince: DateTime.now(),
    );

    await _localDataSource.saveCredentials(credentials);
    await _localDataSource.saveProfile(profile);
    await _localDataSource.setSessionActive(true);

    return profile.toDomain();
  }

  @override
  Future<UserProfile> logIn({
    required String email,
    required String password,
  }) async {
    final sanitizedEmail = _sanitizeEmail(email);
    final storedCredentials = await _localDataSource.readCredentials();
    if (storedCredentials == null) {
      throw const AuthException('Account not found. Please register first.');
    }

    final isMatch = storedCredentials.email == sanitizedEmail &&
        storedCredentials.password == password;
    if (!isMatch) {
      throw const AuthException('Invalid email or password.');
    }

    final profile = await _localDataSource.readProfile();
    if (profile == null) {
      throw const AuthException('Profile data is missing. Please register.');
    }

    await _localDataSource.setSessionActive(true);
    return profile.toDomain();
  }

  @override
  Future<void> logOut() {
    return _localDataSource.setSessionActive(false);
  }

  @override
  Future<UserProfile> updateProfile({
    required String name,
    required String email,
  }) async {
    final storedProfile = await _localDataSource.readProfile();
    if (storedProfile == null) {
      throw const AuthException('No profile to update.');
    }

    final sanitizedEmail = _sanitizeEmail(email);
    final updatedProfile = UserProfileDto(
      id: storedProfile.id,
      name: name.trim(),
      email: sanitizedEmail,
      memberSince: storedProfile.memberSince,
    );

    final credentials = UserCredentialsDto(
      email: sanitizedEmail,
      password: (await _localDataSource.readCredentials())?.password ?? '',
    );

    await _localDataSource.saveProfile(updatedProfile);
    await _localDataSource.saveCredentials(credentials);
    return updatedProfile.toDomain();
  }

  String _sanitizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  String _generateId() {
    return 'user_${DateTime.now().microsecondsSinceEpoch}';
  }
}
