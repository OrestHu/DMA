import 'package:flutter/material.dart';
import 'package:my_project/core/navigation/app_router.dart';
import 'package:my_project/core/theme/app_theme.dart';

class ToiletTrackerApp extends StatelessWidget {
  const ToiletTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toilet Tracker',
      theme: buildAppTheme(),
      initialRoute: AppRouter.login,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
