import 'package:my_project/domain/entities/user_profile.dart';
import 'package:my_project/domain/repositories/auth_repository.dart';

class UpdateProfile {
  const UpdateProfile(this._repository);

  final AuthRepository _repository;

  Future<UserProfile> call({
    required String name,
    required String email,
  }) {
    return _repository.updateProfile(name: name, email: email);
  }
}
