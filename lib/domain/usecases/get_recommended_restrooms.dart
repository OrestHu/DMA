import 'package:my_project/domain/entities/restroom.dart';
import 'package:my_project/domain/repositories/restroom_repository.dart';

class GetRecommendedRestrooms {
  const GetRecommendedRestrooms(this._repository);

  final RestroomRepository _repository;

  Future<List<Restroom>> call() {
    return _repository.loadRecommended();
  }
}
