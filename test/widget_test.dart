import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/app.dart';
import 'package:my_project/core/di/app_dependencies.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Shows login screen when no session is stored', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final dependencies = await AppDependencies.bootstrap();

    await tester.pumpWidget(ToiletTrackerApp(dependencies: dependencies));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Log in'), findsWidgets);
    expect(find.text('Sign up'), findsWidgets);
  });
}
