import 'package:flutter/material.dart';

import 'package:my_project/features/auth/login_page.dart';
import 'package:my_project/features/auth/register_page.dart';
import 'package:my_project/features/home/home_page.dart';
import 'package:my_project/features/profile/profile_page.dart';

class AppRouter {
  static const login = '/';
  static const register = '/register';
  static const home = '/home';
  static const profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _buildRoute(const LoginPage());
      case register:
        return _buildRoute(const RegisterPage());
      case home:
        return _buildRoute(const HomePage());
      case profile:
        return _buildRoute(const ProfilePage());
      default:
        return _buildRoute(const LoginPage());
    }
  }

  static MaterialPageRoute<dynamic> _buildRoute(Widget child) {
    return MaterialPageRoute<dynamic>(builder: (_) => child);
  }
}
