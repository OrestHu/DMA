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
  static const geo.Distance _distanceCalculator = geo.Distance();

  RestroomState _state = const RestroomState.loading();
  bool _initialized = false;
  bool _isLoading = false;
  geo.LatLng? _userLocation;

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

  void updateUserLocation(geo.LatLng? location) {
    final hasChanged = !_locationsEqual(_userLocation, location);
    if (!hasChanged) {
      return;
    }
    _userLocation = location;

    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final restroomsWithDistances = _applyUserLocation(current.restrooms);
    final filtered = _applyFilter(restroomsWithDistances, current.filter);
    _emit(
      RestroomState.loaded(
        restrooms: restroomsWithDistances,
        filteredRestrooms: filtered,
        filter: current.filter,
      ),
    );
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

  Future<void> toggleFavorite(int restroomId) async {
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
    required RestroomStatus status,
    required double latitude,
    required double longitude,
    bool isFavorite = false,
  }) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final sanitizedLatitude = latitude.clamp(-90.0, 90.0).toDouble();
    final sanitizedLongitude = longitude.clamp(-180.0, 180.0).toDouble();
    final sanitizedDistance = _computeDistanceMeters(
      sanitizedLatitude,
      sanitizedLongitude,
    );

    final restroom = Restroom(
      id: _generateRestroomId(),
      name: name.trim(),
      distanceMeters: sanitizedDistance,
      rating: 0,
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
    required int id,
    required String name,
    required String address,
    required RestroomStatus status,
    required double latitude,
    required double longitude,
    bool? isFavorite,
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

    final sanitizedLatitude = latitude.clamp(-90.0, 90.0).toDouble();
    final sanitizedLongitude = longitude.clamp(-180.0, 180.0).toDouble();
    final sanitizedDistance = _computeDistanceMeters(
      sanitizedLatitude,
      sanitizedLongitude,
    );

    final updatedRestrooms = current.restrooms
        .map(
          (restroom) => restroom.id == id
              ? restroom.copyWith(
                  name: name.trim(),
                  address: address.trim(),
                  distanceMeters: sanitizedDistance,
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

  Future<void> deleteRestroom(int id) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final updatedRestrooms = current.restrooms
        .where((restroom) => restroom.id != id)
        .toList(growable: false);

    await _persistRestrooms(updatedRestrooms, current.filter);
  }

  Future<void> rateRestroom({
    required int restroomId,
    required double value,
  }) async {
    final current = _ensureLoaded();
    if (current == null) {
      return;
    }

    final clampedValue = value.clamp(1, 5).toDouble();
    final updatedRestrooms = current.restrooms
        .map(
          (restroom) => restroom.id == restroomId
              ? restroom.copyWith(rating: clampedValue)
              : restroom,
        )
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
      final restroomsWithDistances = _applyUserLocation(restrooms);
      final filter = await _getRestroomFilter();
      final filtered = _applyFilter(restroomsWithDistances, filter);

      _emit(
        RestroomState.loaded(
          restrooms: restroomsWithDistances,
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

  List<Restroom> _applyUserLocation(List<Restroom> restrooms) {
    if (restrooms.isEmpty) {
      return restrooms;
    }
    final location = _userLocation;
    var hasChanges = false;
    final updated = <Restroom>[];

    if (location == null) {
      for (final restroom in restrooms) {
        if (restroom.distanceMeters != 0) {
          hasChanges = true;
          updated.add(restroom.copyWith(distanceMeters: 0));
        } else {
          updated.add(restroom);
        }
      }
      return hasChanges ? updated : restrooms;
    }

    for (final restroom in restrooms) {
      final distanceMeters = _distanceToLocation(
        restroom.latitude,
        restroom.longitude,
        location,
      );
      if (restroom.distanceMeters != distanceMeters) {
        hasChanges = true;
        updated.add(restroom.copyWith(distanceMeters: distanceMeters));
      } else {
        updated.add(restroom);
      }
    }
    return hasChanges ? updated : restrooms;
  }

  int _computeDistanceMeters(double latitude, double longitude) {
    final location = _userLocation;
    if (location == null) {
      return 0;
    }
    return _distanceToLocation(latitude, longitude, location);
  }

  int _distanceToLocation(
    double latitude,
    double longitude,
    geo.LatLng target,
  ) {
    final value = _distanceCalculator.as(
      geo.LengthUnit.Meter,
      geo.LatLng(latitude, longitude),
      target,
    );
    if (!value.isFinite) {
      return 0;
    }
    return value.clamp(0, 100000).round();
  }

  bool _locationsEqual(geo.LatLng? a, geo.LatLng? b) {
    if (identical(a, b)) {
      return true;
    }
    if (a == null || b == null) {
      return a == null && b == null;
    }
    return (a.latitude - b.latitude).abs() < 1e-6 &&
        (a.longitude - b.longitude).abs() < 1e-6;
  }

  Future<void> _persistRestrooms(
    List<Restroom> restrooms,
    RestroomFilter filter,
  ) async {
    final restroomsWithDistances = _applyUserLocation(restrooms);
    await _saveRecommendedRestrooms(restroomsWithDistances);
    final filtered = _applyFilter(restroomsWithDistances, filter);
    _emit(
      RestroomState.loaded(
        restrooms: restroomsWithDistances,
        filteredRestrooms: filtered,
        filter: filter,
      ),
    );
  }

  int _generateRestroomId() {
    return DateTime.now().microsecondsSinceEpoch;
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
