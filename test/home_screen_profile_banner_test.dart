import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/screens/home_screen.dart';
import 'package:offline_quiz_app/screens/profile_setup.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'HomeScreen displays profile banner and navigates to ProfileSetupScreen on Edit Profile',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome, Alex Morgan - Computer Science'), findsOneWidget);
      expect(find.text('Student ID: CS-2026-001'), findsOneWidget);
      expect(find.text('Edit Profile'), findsOneWidget);

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();

      expect(find.byType(ProfileSetupScreen), findsOneWidget);
      expect(find.text('Alex Morgan'), findsOneWidget);
    },
  );
}
