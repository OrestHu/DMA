import 'package:my_project/domain/repositories/auth_repository.dart';

class LogoutUser {
  const LogoutUser(this._repository);

  final AuthRepository _repository;

  Future<void> call() {
    return _repository.logOut();
  }
}
