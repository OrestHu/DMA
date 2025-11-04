import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart' as geo;
import 'package:my_project/domain/entities/restroom.dart';
import 'package:my_project/domain/entities/restroom_filter.dart';
import 'package:my_project/domain/usecases/get_recommended_restrooms.dart';
import 'package:my_project/domain/usecases/get_restroom_filter.dart';
import 'package:my_project/domain/usecases/save_recommended_restrooms.dart';
import 'package:my_project/domain/usecases/save_restroom_filter.dart';

class RestroomController extends ChangeNotifier {
  RestroomController({
    required GetRecommendedRestrooms getRecommendedRestrooms,
    required SaveRecommendedRestrooms saveRecommendedRestrooms,
    required GetRestroomFilter getRestroomFilter,
    required SaveRestroomFilter saveRestroomFilter,
  }) : _getRecommendedRestrooms = getRecommendedRestrooms,
       _saveRecommendedRestrooms = saveRecommendedRestrooms,
       _getRestroomFilter = getRestroomFilter,
       _saveRestroomFilter = saveRestroomFilter;

  final GetRecommendedRestrooms _getRecommendedRestrooms;
  final SaveRecommendedRestrooms _saveRecommendedRestrooms;
  final GetRestroomFilter _getRestroomFilter;
  final SaveRestroomFilter _saveRestroomFilter;

  RestroomState _state = const RestroomState.loading();
  bool _initialized = false;
  bool _isLoading = false;

  RestroomState get state => _state;

  void initialize() {
    if (_initialized) {
      return;
    }
    _initialized = true;
    unawaited(_loadData());
  }

  Future<void> refresh() async {
    await _loadData(forceReload: true);
  }

  Future<void> updateSearch(String query) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final updatedFilter = current.filter.copyWith(query: query.trim());
    await _persistFilter(updatedFilter, current.restrooms);
  }

  Future<void> selectStatus(RestroomStatus? status) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final updatedFilter = current.filter.copyWith(
      status: status,
      resetStatus: status == null,
    );
    await _persistFilter(updatedFilter, current.restrooms);
  }

  Future<void> toggleFavoritesOnly() async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final updatedFilter = current.filter.copyWith(
      favoritesOnly: !current.filter.favoritesOnly,
    );
    await _persistFilter(updatedFilter, current.restrooms);
  }

  Future<void> updateMinRating(double rating) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final clamped = rating.clamp(0, 5).toDouble();
    final updatedFilter = current.filter.copyWith(minRating: clamped);
    await _persistFilter(updatedFilter, current.restrooms);
  }

  Future<void> clearFilters() async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    const freshFilter = RestroomFilter();
    await _persistFilter(freshFilter, current.restrooms);
  }

  Future<void> toggleFavorite(String restroomId) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final updatedRestrooms = current.restrooms
        .map(
          (restroom) => restroom.id == restroomId
              ? restroom.copyWith(isFavorite: !restroom.isFavorite)
              : restroom,
        )
        .toList(growable: false);

    await _persistRestrooms(updatedRestrooms, current.filter);
  }

  Future<void> addRestroom({
    required String name,
    required String address,
    required double rating,
    required RestroomStatus status,
    required double latitude,
    required double longitude,
    bool isFavorite = false,
    int? distanceMeters,
  }) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final sanitizedRating = rating.clamp(0, 5).toDouble();
    final sanitizedLatitude = latitude.clamp(-90.0, 90.0).toDouble();
    final sanitizedLongitude = longitude.clamp(-180.0, 180.0).toDouble();
    final sanitizedDistance =
        (distanceMeters ??
                _estimateDistanceMeters(
                  current.restrooms,
                  sanitizedLatitude,
                  sanitizedLongitude,
                ))
            .clamp(0, 100000)
            .toInt();

    final restroom = Restroom(
      id: _generateRestroomId(name),
      name: name.trim(),
      distanceMeters: sanitizedDistance,
      rating: sanitizedRating,
      status: status,
      address: address.trim(),
      latitude: sanitizedLatitude,
      longitude: sanitizedLongitude,
      isFavorite: isFavorite,
    );

    final updatedRestrooms = <Restroom>[...current.restrooms, restroom];

    await _persistRestrooms(updatedRestrooms, current.filter);
  }

  Future<void> updateRestroom({
    required String id,
    required String name,
    required String address,
    required double rating,
    required RestroomStatus status,
    required double latitude,
    required double longitude,
    bool? isFavorite,
    int? distanceMeters,
  }) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    Restroom? existing;
    for (final restroom in current.restrooms) {
      if (restroom.id == id) {
        existing = restroom;
        break;
      }
    }
    if (existing == null) {
      return;
    }

    final sanitizedRating = rating.clamp(0, 5).toDouble();
    final sanitizedLatitude = latitude.clamp(-90.0, 90.0).toDouble();
    final sanitizedLongitude = longitude.clamp(-180.0, 180.0).toDouble();
    final sanitizedDistance =
        (distanceMeters ??
                _estimateDistanceMeters(
                  current.restrooms.where((restroom) => restroom.id != id),
                  sanitizedLatitude,
                  sanitizedLongitude,
                ))
            .clamp(0, 100000)
            .toInt();

    final updatedRestrooms = current.restrooms
        .map(
          (restroom) => restroom.id == id
              ? restroom.copyWith(
                  name: name.trim(),
                  address: address.trim(),
                  distanceMeters: sanitizedDistance,
                  rating: sanitizedRating,
                  status: status,
                  latitude: sanitizedLatitude,
                  longitude: sanitizedLongitude,
                  isFavorite: isFavorite,
                )
              : restroom,
        )
        .toList(growable: false);

    await _persistRestrooms(updatedRestrooms, current.filter);
  }

  Future<void> deleteRestroom(String id) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final updatedRestrooms = current.restrooms
        .where((restroom) => restroom.id != id)
        .toList(growable: false);

    await _persistRestrooms(updatedRestrooms, current.filter);
  }

  Future<void> _persistFilter(
    RestroomFilter filter,
    List<Restroom> restrooms,
  ) async {
    await _saveRestroomFilter(filter);
    final filtered = _applyFilter(restrooms, filter);
    _emit(
      RestroomState.loaded(
        restrooms: restrooms,
        filteredRestrooms: filtered,
        filter: filter,
      ),
    );
  }

  Future<void> _loadData({bool forceReload = false}) async {
    if (_isLoading && !forceReload) {
      return;
    }
    _isLoading = true;
    _emit(const RestroomState.loading());

    try {
      final restrooms = await _getRecommendedRestrooms();
      final filter = await _getRestroomFilter();
      final filtered = _applyFilter(restrooms, filter);

      _emit(
        RestroomState.loaded(
          restrooms: restrooms,
          filteredRestrooms: filtered,
          filter: filter,
        ),
      );
    } catch (error) {
      _emit(RestroomState.failure(error.toString()));
    } finally {
      _isLoading = false;
    }
  }

  RestroomState? _ensureLoaded() {
    if (_state.status != RestroomViewStatus.loaded) {
      return null;
    }
    return _state;
  }

  List<Restroom> _applyFilter(List<Restroom> restrooms, RestroomFilter filter) {
    return restrooms.where(filter.matches).toList(growable: false);
  }

  void _emit(RestroomState state) {
    _state = state;
    notifyListeners();
  }

  int _estimateDistanceMeters(
    Iterable<Restroom> restrooms,
    double latitude,
    double longitude,
  ) {
    if (restrooms.isEmpty) {
      return 500;
    }

    const distance = geo.Distance();
    final target = geo.LatLng(latitude, longitude);
    double? nearest;

    for (final restroom in restrooms) {
      final value = distance.as(
        geo.LengthUnit.Meter,
        geo.LatLng(restroom.latitude, restroom.longitude),
        target,
      );
      if (!value.isFinite) {
        continue;
      }
      if (nearest == null || value < nearest) {
        nearest = value;
      }
    }

    if (nearest == null) {
      return 500;
    }

    final clamped = nearest.clamp(0, 100000).toDouble();
    return clamped.round();
  }

  Future<void> _persistRestrooms(
    List<Restroom> restrooms,
    RestroomFilter filter,
  ) async {
    await _saveRecommendedRestrooms(restrooms);
    final filtered = _applyFilter(restrooms, filter);
    _emit(
      RestroomState.loaded(
        restrooms: restrooms,
        filteredRestrooms: filtered,
        filter: filter,
      ),
    );
  }

  String _generateRestroomId(String name) {
    final sanitized = name.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '-',
    );
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    return '$sanitized-$timestamp';
  }
}

enum RestroomViewStatus { loading, loaded, failure }

class RestroomState {
  const RestroomState._({
    required this.status,
    required this.restrooms,
    required this.filteredRestrooms,
    required this.filter,
    this.errorMessage,
  });

  const RestroomState.loading()
    : this._(
        status: RestroomViewStatus.loading,
        restrooms: const <Restroom>[],
        filteredRestrooms: const <Restroom>[],
        filter: const RestroomFilter(),
      );

  const RestroomState.loaded({
    required List<Restroom> restrooms,
    required List<Restroom> filteredRestrooms,
    required RestroomFilter filter,
  }) : this._(
         status: RestroomViewStatus.loaded,
         restrooms: restrooms,
         filteredRestrooms: filteredRestrooms,
         filter: filter,
       );

  const RestroomState.failure(String message)
    : this._(
        status: RestroomViewStatus.failure,
        restrooms: const <Restroom>[],
        filteredRestrooms: const <Restroom>[],
        filter: const RestroomFilter(),
        errorMessage: message,
      );

  final RestroomViewStatus status;
  final List<Restroom> restrooms;
  final List<Restroom> filteredRestrooms;
  final RestroomFilter filter;
  final String? errorMessage;

  bool get hasResults => filteredRestrooms.isNotEmpty;

  int get favoritesCount =>
      restrooms.where((restroom) => restroom.isFavorite).length;
}
