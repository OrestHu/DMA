import 'package:my_project/domain/entities/restroom.dart';

class RestroomDto {
  const RestroomDto({
    required this.id,
    required this.name,
    required this.distanceMeters,
    required this.rating,
    required this.status,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isFavorite,
  });

  final String id;
  final String name;
  final int distanceMeters;
  final double rating;
  final RestroomStatus status;
  final String address;
  final double latitude;
  final double longitude;
  final bool isFavorite;

  factory RestroomDto.fromDomain(Restroom restroom) {
    return RestroomDto(
      id: restroom.id,
      name: restroom.name,
      distanceMeters: restroom.distanceMeters,
      rating: restroom.rating,
      status: restroom.status,
      address: restroom.address,
      latitude: restroom.latitude,
      longitude: restroom.longitude,
      isFavorite: restroom.isFavorite,
    );
  }

  Restroom toDomain() {
    return Restroom(
      id: id,
      name: name,
      distanceMeters: distanceMeters,
      rating: rating,
      status: status,
      address: address,
      latitude: latitude,
      longitude: longitude,
      isFavorite: isFavorite,
    );
  }

  factory RestroomDto.fromMap(Map<String, dynamic> map) {
    final statusIndex = map['status'] as int;
    return RestroomDto(
      id: map['id'] as String,
      name: map['name'] as String,
      distanceMeters: map['distanceMeters'] as int,
      rating: (map['rating'] as num).toDouble(),
      status: RestroomStatus.values[statusIndex],
      address: map['address'] as String,
      latitude: (map['latitude'] as num?)?.toDouble() ?? 49.839683,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 24.029717,
      isFavorite: map['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'distanceMeters': distanceMeters,
      'rating': rating,
      'status': status.index,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'isFavorite': isFavorite,
    };
  }
}
