import 'package:my_project/domain/entities/restroom_filter.dart';
import 'package:my_project/domain/repositories/restroom_repository.dart';

class GetRestroomFilter {
  const GetRestroomFilter(this._repository);

  final RestroomRepository _repository;

  Future<RestroomFilter> call() {
    return _repository.loadFilter();
  }
}
