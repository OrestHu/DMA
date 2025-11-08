import 'package:my_project/domain/entities/restroom.dart';
import 'package:my_project/domain/entities/restroom_filter.dart';

class RestroomFilterDto {
  const RestroomFilterDto({
    required this.query,
    required this.statusIndex,
    required this.favoritesOnly,
    required this.minRating,
  });

  final String query;
  final int? statusIndex;
  final bool favoritesOnly;
  final double minRating;

  factory RestroomFilterDto.fromDomain(RestroomFilter filter) {
    return RestroomFilterDto(
      query: filter.query,
      statusIndex: filter.status?.index,
      favoritesOnly: filter.favoritesOnly,
      minRating: filter.minRating,
    );
  }

  RestroomFilter toDomain() {
    return RestroomFilter(
      query: query,
      status: statusIndex == null
          ? null
          : RestroomStatus.values[statusIndex!.clamp(
              0,
              RestroomStatus.values.length - 1,
            )],
      favoritesOnly: favoritesOnly,
      minRating: minRating,
    );
  }

  factory RestroomFilterDto.fromMap(Map<String, dynamic> map) {
    return RestroomFilterDto(
      query: map['query'] as String? ?? '',
      statusIndex: map['statusIndex'] as int?,
      favoritesOnly: map['favoritesOnly'] as bool? ?? false,
      minRating: (map['minRating'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'query': query,
      'statusIndex': statusIndex,
      'favoritesOnly': favoritesOnly,
      'minRating': minRating,
    };
  }
}
