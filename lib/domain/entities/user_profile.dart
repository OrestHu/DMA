class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.memberSince,
  });

  final String id;
  final String name;
  final String email;
  final DateTime memberSince;

  UserProfile copyWith({
    String? name,
    String? email,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      memberSince: memberSince,
    );
  }
}
