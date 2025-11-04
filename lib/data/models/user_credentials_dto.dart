import 'package:my_project/domain/entities/user_credentials.dart';

class UserCredentialsDto {
  const UserCredentialsDto({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  factory UserCredentialsDto.fromDomain(UserCredentials credentials) {
    return UserCredentialsDto(
      email: credentials.email,
      password: credentials.password,
    );
  }

  UserCredentials toDomain() {
    return UserCredentials(
      email: email,
      password: password,
    );
  }

  factory UserCredentialsDto.fromMap(Map<String, dynamic> map) {
    return UserCredentialsDto(
      email: map['email'] as String,
      password: map['password'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'email': email,
      'password': password,
    };
  }
}
