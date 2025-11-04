import 'package:flutter/material.dart';

import 'package:my_project/app.dart';
import 'package:my_project/core/di/app_dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.bootstrap();
  runApp(ToiletTrackerApp(dependencies: dependencies));
}
