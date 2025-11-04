import 'package:my_project/domain/entities/restroom_filter.dart';
import 'package:my_project/domain/repositories/restroom_repository.dart';

class SaveRestroomFilter {
  const SaveRestroomFilter(this._repository);

  final RestroomRepository _repository;

  Future<void> call(RestroomFilter filter) {
    return _repository.saveFilter(filter);
  }
}
