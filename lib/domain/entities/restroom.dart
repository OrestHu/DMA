enum RestroomStatus { open, closingSoon, restricted, closed }

extension RestroomStatusLabel on RestroomStatus {
  String get label {
    switch (this) {
      case RestroomStatus.open:
        return 'Open now';
      case RestroomStatus.closingSoon:
        return 'Closes soon';
      case RestroomStatus.restricted:
        return 'Restricted access';
      case RestroomStatus.closed:
        return 'Temporarily closed';
    }
  }
}

class Restroom {
  const Restroom({
    required this.id,
    required this.name,
    required this.distanceMeters,
    required this.rating,
    required this.status,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.isFavorite = false,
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

  String get distanceLabel {
    if (distanceMeters <= 0) {
      return 'Unknown distance';
    }
    if (distanceMeters >= 1000) {
      final kilometers = distanceMeters / 1000;
      return '${kilometers.toStringAsFixed(1)} km';
    }
    return '$distanceMeters m';
  }

  Restroom copyWith({
    String? id,
    String? name,
    int? distanceMeters,
    double? rating,
    RestroomStatus? status,
    String? address,
    double? latitude,
    double? longitude,
    bool? isFavorite,
  }) {
    return Restroom(
      id: id ?? this.id,
      name: name ?? this.name,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      rating: rating ?? this.rating,
      status: status ?? this.status,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
