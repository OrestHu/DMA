import 'package:my_project/domain/entities/user_profile.dart';

abstract class AuthRepository {
  Future<UserProfile?> currentUser();
  Future<UserProfile> register({
    required String name,
    required String email,
    required String password,
  });
  Future<UserProfile> logIn({
    required String email,
    required String password,
  });
  Future<void> logOut();
  Future<UserProfile> updateProfile({
    required String name,
    required String email,
  });
}
