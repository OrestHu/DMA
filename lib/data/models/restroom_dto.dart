import 'package:my_project/domain/entities/restroom.dart';

class RestroomDto {
  const RestroomDto({
    required this.id,
    required this.name,
    required this.rating,
    required this.status,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.isFavorite,
  });

  final int id;
  final String name;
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
      rating: restroom.rating,
      status: restroom.status,
      address: restroom.address,
      latitude: restroom.latitude,
      longitude: restroom.longitude,
      isFavorite: restroom.isFavorite,
    );
  }

  Restroom toDomain({int distanceMeters = 0}) {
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
    final rawStatusIndex = map['status'] as int? ?? 0;
    final statusIndex = rawStatusIndex
        .clamp(0, RestroomStatus.values.length - 1)
        .toInt();
    return RestroomDto(
      id: _parseId(map['id']),
      name: map['name'] as String? ?? 'Unknown restroom',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      status: RestroomStatus.values[statusIndex],
      address: map['address'] as String? ?? 'Unknown address',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 49.839683,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 24.029717,
      isFavorite: map['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'rating': rating,
      'status': status.index,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'isFavorite': isFavorite,
    };
  }

  static int _parseId(Object? raw) {
    if (raw is int) {
      return raw;
    }
    if (raw is num) {
      return raw.toInt();
    }
    if (raw is String) {
      final parsed = int.tryParse(raw);
      if (parsed != null) {
        return parsed;
      }
      return raw.codeUnits.fold<int>(
        0,
        (acc, unit) => (acc * 31 + unit) & 0x7fffffff,
      );
    }
    if (raw == null) {
      return DateTime.now().microsecondsSinceEpoch;
    }
    throw ArgumentError.value(raw, 'id', 'Unsupported id value');
  }
}
