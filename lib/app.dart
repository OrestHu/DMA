import 'package:flutter/material.dart';
import 'package:my_project/core/connectivity_controller.dart';
import 'package:my_project/core/di/app_dependencies.dart';
import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/core/theme/app_theme.dart';
import 'package:my_project/features/auth/state/auth_controller.dart';
import 'package:my_project/features/home/state/restroom_controller.dart';
import 'package:provider/provider.dart';

class ToiletTrackerApp extends StatelessWidget {
  const ToiletTrackerApp({
    required this.dependencies,
    super.key,
  });

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ConnectivityController>(
          create: (_) => ConnectivityController(
            connectivity: dependencies.connectivity,
          )..initialize(),
        ),
        ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(
            authenticateUser: dependencies.authenticateUser,
            registerUser: dependencies.registerUser,
            getCurrentUser: dependencies.getCurrentUser,
            logoutUser: dependencies.logoutUser,
            updateProfile: dependencies.updateProfile,
          )..restoreSession(),
        ),
        ChangeNotifierProvider<RestroomController>(
          create: (_) => RestroomController(
            getRecommendedRestrooms: dependencies.getRecommendedRestrooms,
            saveRecommendedRestrooms: dependencies.saveRecommendedRestrooms,
            getRestroomFilter: dependencies.getRestroomFilter,
            saveRestroomFilter: dependencies.saveRestroomFilter,
          )..initialize(),
        ),
      ],
      child: MaterialApp(
        title: 'Toilet Tracker',
        theme: buildAppTheme(),
        initialRoute: dependencies.initialRoute,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
