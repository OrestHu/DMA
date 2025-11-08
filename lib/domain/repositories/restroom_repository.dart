import 'package:my_project/domain/entities/restroom.dart';
import 'package:my_project/domain/entities/restroom_filter.dart';

abstract class RestroomRepository {
  Future<List<Restroom>> loadRecommended();
  Future<void> saveRecommended(List<Restroom> restrooms);
  Future<RestroomFilter> loadFilter();
  Future<void> saveFilter(RestroomFilter filter);
}
