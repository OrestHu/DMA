import 'package:my_project/domain/entities/user_profile.dart';

class UserProfileDto {
  const UserProfileDto({
    required this.id,
    required this.name,
    required this.email,
    required this.memberSince,
  });

  final String id;
  final String name;
  final String email;
  final DateTime memberSince;

  factory UserProfileDto.fromDomain(UserProfile profile) {
    return UserProfileDto(
      id: profile.id,
      name: profile.name,
      email: profile.email,
      memberSince: profile.memberSince,
    );
  }

  UserProfile toDomain() {
    return UserProfile(
      id: id,
      name: name,
      email: email,
      memberSince: memberSince,
    );
  }

  factory UserProfileDto.fromMap(Map<String, dynamic> map) {
    return UserProfileDto(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      memberSince: DateTime.parse(map['memberSince'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'memberSince': memberSince.toIso8601String(),
    };
  }
}
