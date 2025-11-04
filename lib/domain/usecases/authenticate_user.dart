import 'package:my_project/domain/entities/user_profile.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';

class AuthenticateUser {
  const AuthenticateUser(this._repository);

  final AuthRepository _repository;

  Future<UserProfile> call({
    required String email,
    required String password,
  }) {
    return _repository.logIn(email: email, password: password);
  }
}
