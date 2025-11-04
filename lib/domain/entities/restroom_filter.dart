import 'package:my_project/domain/entities/restroom.dart';

class RestroomFilter {
  const RestroomFilter({
    this.query = '',
    this.status,
    this.favoritesOnly = false,
    this.minRating = 0,
  });

  final String query;
  final RestroomStatus? status;
  final bool favoritesOnly;
  final double minRating;

  RestroomFilter copyWith({
    String? query,
    RestroomStatus? status,
    bool? favoritesOnly,
    double? minRating,
    bool resetStatus = false,
  }) {
    return RestroomFilter(
      query: query ?? this.query,
      status: resetStatus ? null : status ?? this.status,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      minRating: minRating ?? this.minRating,
    );
  }

  bool matches(Restroom restroom) {
    if (favoritesOnly && !restroom.isFavorite) {
      return false;
    }
    if (status != null && restroom.status != status) {
      return false;
    }
    if (restroom.rating < minRating) {
      return false;
    }

    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return true;
    }

    final haystack = '${restroom.name} ${restroom.address}'.toLowerCase();
    return haystack.contains(normalizedQuery);
  }
}
