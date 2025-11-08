import 'package:my_project/domain/entities/user_profile.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';

class GetCurrentUser {
  const GetCurrentUser(this._repository);

  final AuthRepository _repository;

  Future<UserProfile?> call() {
    return _repository.currentUser();
  }
}
