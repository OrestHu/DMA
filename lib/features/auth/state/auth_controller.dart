import 'package:flutter/foundation.dart';
import 'package:my_project/domain/entities/user_profile.dart';
import 'package:my_project/domain/exceptions/auth_exception.dart';
import 'package:my_project/domain/usecases/authenticate_user.dart';
import 'package:my_project/domain/usecases/get_current_user.dart';
import 'package:my_project/domain/usecases/logout_user.dart';
import 'package:my_project/domain/usecases/register_user.dart';
import 'package:my_project/domain/usecases/update_profile.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required AuthenticateUser authenticateUser,
    required RegisterUser registerUser,
    required GetCurrentUser getCurrentUser,
    required LogoutUser logoutUser,
    required UpdateProfile updateProfile,
  })  : _authenticateUser = authenticateUser,
        _registerUser = registerUser,
        _getCurrentUser = getCurrentUser,
        _logoutUser = logoutUser,
        _updateProfile = updateProfile;

  final AuthenticateUser _authenticateUser;
  final RegisterUser _registerUser;
  final GetCurrentUser _getCurrentUser;
  final LogoutUser _logoutUser;
  final UpdateProfile _updateProfile;

  AuthState _state = const AuthState(status: AuthStatus.unknown);

  AuthState get state => _state;

  Future<void> restoreSession() async {
    _emit(const AuthState(status: AuthStatus.processing));
    final profile = await _getCurrentUser();
    if (profile == null) {
      _emit(const AuthState(status: AuthStatus.unauthenticated));
    } else {
      _emit(AuthState(
        status: AuthStatus.authenticated,
        profile: profile,
      ));
    }
  }

  Future<AuthResult> logIn({
    required String email,
    required String password,
  }) async {
    _emit(AuthState(status: AuthStatus.processing, profile: _state.profile));
    try {
      final profile = await _authenticateUser(
        email: email,
        password: password,
      );
      _emit(AuthState(status: AuthStatus.authenticated, profile: profile));
      return const AuthResult.success();
    } on AuthException catch (error) {
      _emit(AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: error.message,
      ));
      return AuthResult.failure(error.message);
    }
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final validation = _validateRegistration(
      name: name,
      email: email,
      password: password,
    );
    if (!validation.isValid) {
      return AuthResult.failure(validation.message ?? 'Invalid input.');
    }

    _emit(AuthState(status: AuthStatus.processing, profile: _state.profile));
    try {
      final profile = await _registerUser(
        name: name,
        email: email,
        password: password,
      );
      _emit(AuthState(status: AuthStatus.authenticated, profile: profile));
      return const AuthResult.success();
    } on AuthException catch (error) {
      _emit(AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: error.message,
      ));
      return AuthResult.failure(error.message);
    }
  }

  Future<AuthResult> updateUser({
    required String name,
    required String email,
  }) async {
    final validation = _validateProfile(
      name: name,
      email: email,
    );
    if (!validation.isValid) {
      return AuthResult.failure(validation.message ?? 'Invalid input.');
    }

    _emit(AuthState(status: AuthStatus.processing, profile: _state.profile));
    try {
      final profile = await _updateProfile(
        name: name,
        email: email,
      );
      _emit(AuthState(status: AuthStatus.authenticated, profile: profile));
      return const AuthResult.success();
    } on AuthException catch (error) {
      _emit(AuthState(
        status: AuthStatus.authenticated,
        profile: _state.profile,
        errorMessage: error.message,
      ));
      return AuthResult.failure(error.message);
    }
  }

  Future<void> logOut() async {
    await _logoutUser();
    _emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  ValidationResult _validateRegistration({
    required String name,
    required String email,
    required String password,
  }) {
    final profileValidation = _validateProfile(name: name, email: email);
    if (!profileValidation.isValid) {
      return profileValidation;
    }

    if (password.trim().length < 6) {
      return const ValidationResult(
        isValid: false,
        message: 'Password must be at least 6 characters long.',
      );
    }

    final hasDigits = RegExp(r'\d').hasMatch(password);
    final hasLetters = RegExp(r'[A-Za-z]').hasMatch(password);
    if (!hasDigits || !hasLetters) {
      return const ValidationResult(
        isValid: false,
        message: 'Password must contain letters and numbers.',
      );
    }

    return const ValidationResult(isValid: true);
  }

  ValidationResult _validateProfile({
    required String name,
    required String email,
  }) {
    if (name.trim().isEmpty) {
      return const ValidationResult(
        isValid: false,
        message: 'Name is required.',
      );
    }

    if (RegExp(r'[0-9]').hasMatch(name)) {
      return const ValidationResult(
        isValid: false,
        message: 'Name cannot contain digits.',
      );
    }

    final emailPattern =
        RegExp(r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$');
    if (!emailPattern.hasMatch(email.trim().toLowerCase())) {
      return const ValidationResult(
        isValid: false,
        message: 'Enter a valid email address.',
      );
    }

    return const ValidationResult(isValid: true);
  }

  void _emit(AuthState state) {
    _state = state;
    notifyListeners();
  }
}

enum AuthStatus {
  unknown,
  unauthenticated,
  authenticated,
  processing,
}

class AuthState {
  const AuthState({
    required this.status,
    this.profile,
    this.errorMessage,
  });

  final AuthStatus status;
  final UserProfile? profile;
  final String? errorMessage;
}

class AuthResult {
  const AuthResult._(this.isSuccess, this.message);

  const AuthResult.success() : this._(true, null);
  const AuthResult.failure(String message) : this._(false, message);

  final bool isSuccess;
  final String? message;
}

class ValidationResult {
  const ValidationResult({required this.isValid, this.message});

  final bool isValid;
  final String? message;
}
