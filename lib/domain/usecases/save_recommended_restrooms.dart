import 'package:my_project/domain/entities/restroom.dart';
import 'package:my_project/domain/repositories/restroom_repository.dart';

class SaveRecommendedRestrooms {
  const SaveRecommendedRestrooms(this._repository);

  final RestroomRepository _repository;

  Future<void> call(List<Restroom> restrooms) {
    return _repository.saveRecommended(restrooms);
  }
}
