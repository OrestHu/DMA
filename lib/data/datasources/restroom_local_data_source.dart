import 'dart:convert';

import 'package:my_project/data/models/restroom_dto.dart';
import 'package:my_project/data/models/restroom_filter_dto.dart';
import 'package:my_project/data/storage/key_value_storage.dart';

abstract class RestroomLocalDataSource {
  Future<void> saveRestrooms(List<RestroomDto> restrooms);
  Future<List<RestroomDto>> readRestrooms();
  Future<bool> hasRestrooms();
  Future<void> saveFilter(RestroomFilterDto filter);
  Future<RestroomFilterDto?> readFilter();
}

class RestroomLocalDataSourceImpl implements RestroomLocalDataSource {
  const RestroomLocalDataSourceImpl(this._storage);

  final KeyValueStorage _storage;

  static const _restroomsKey = 'restroom_recommendations';
  static const _filterKey = 'restroom_filter';

  @override
  Future<void> saveRestrooms(List<RestroomDto> restrooms) async {
    final payload = restrooms.map((restroom) => restroom.toMap()).toList();
    await _storage.writeString(_restroomsKey, jsonEncode(payload));
  }

  @override
  Future<List<RestroomDto>> readRestrooms() async {
    final raw = await _storage.readString(_restroomsKey);
    if (raw == null || raw.isEmpty) {
      return <RestroomDto>[];
    }

    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => RestroomDto.fromMap(entry as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<bool> hasRestrooms() async {
    final raw = await _storage.readString(_restroomsKey);
    return raw != null && raw.isNotEmpty;
  }

  @override
  Future<void> saveFilter(RestroomFilterDto filter) async {
    await _storage.writeString(_filterKey, jsonEncode(filter.toMap()));
  }

  @override
  Future<RestroomFilterDto?> readFilter() async {
    final raw = await _storage.readString(_filterKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return RestroomFilterDto.fromMap(decoded);
  }
}
