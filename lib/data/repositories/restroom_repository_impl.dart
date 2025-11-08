import 'package:my_project/data/datasources/restroom_local_data_source.dart';
import 'package:my_project/data/models/restroom_dto.dart';
import 'package:my_project/data/models/restroom_filter_dto.dart';
import 'package:my_project/domain/entities/restroom.dart';
import 'package:my_project/domain/entities/restroom_filter.dart';
import 'package:my_project/domain/repositories/restroom_repository.dart';

class RestroomRepositoryImpl implements RestroomRepository {
  const RestroomRepositoryImpl(this._localDataSource);

  final RestroomLocalDataSource _localDataSource;

  @override
  Future<List<Restroom>> loadRecommended() async {
    final hasStored = await _localDataSource.hasRestrooms();
    if (!hasStored) {
      await _localDataSource.saveRestrooms(_defaultRestrooms());
    }

    final stored = await _localDataSource.readRestrooms();
    return stored.map((restroom) => restroom.toDomain()).toList();
  }

  @override
  Future<void> saveRecommended(List<Restroom> restrooms) {
    final payload = restrooms.map(RestroomDto.fromDomain).toList();
    return _localDataSource.saveRestrooms(payload);
  }

  @override
  Future<RestroomFilter> loadFilter() async {
    final stored = await _localDataSource.readFilter();
    if (stored == null) {
      const fallback = RestroomFilter();
      await _localDataSource.saveFilter(RestroomFilterDto.fromDomain(fallback));
      return fallback;
    }
    return stored.toDomain();
  }

  @override
  Future<void> saveFilter(RestroomFilter filter) {
    final dto = RestroomFilterDto.fromDomain(filter);
    return _localDataSource.saveFilter(dto);
  }

  List<RestroomDto> _defaultRestrooms() {
    return const <RestroomDto>[
      RestroomDto(
        id: 1,
        name: 'Central Park Restroom',
        rating: 4.5,
        status: RestroomStatus.open,
        address: '5th Ave & E 66th St, New York',
        latitude: 40.771133,
        longitude: -73.974187,
        isFavorite: false,
      ),
      RestroomDto(
        id: 2,
        name: 'Union Station Facilities',
        rating: 4.2,
        status: RestroomStatus.closingSoon,
        address: '50 Massachusetts Ave NE, Washington',
        latitude: 38.897331,
        longitude: -77.006439,
        isFavorite: false,
      ),
      RestroomDto(
        id: 3,
        name: 'Mall Plaza Services',
        rating: 4,
        status: RestroomStatus.restricted,
        address: '245 Market St, San Francisco',
        latitude: 37.793423,
        longitude: -122.39628,
        isFavorite: false,
      ),
    ];
  }
}
