import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/screens/profile_setup.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'ProfileSetupScreen renders 3 fields, validates empty name/dept, and saves profile',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService();
      final controller = AppController(database: db);
      await controller.initialize();

      var savedCalled = false;
      await tester.pumpWidget(
        MaterialApp(
          home: ProfileSetupScreen(
            controller: controller,
            onSaved: () => savedCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_name_field')), findsOneWidget);
      expect(find.byKey(const Key('profile_department_field')), findsOneWidget);
      expect(find.byKey(const Key('profile_student_id_field')), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      // Submit empty form -> displays validation errors
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Name required'), findsOneWidget);
      expect(find.text('Department required'), findsOneWidget);
      expect(savedCalled, isFalse);

      // Enter valid Name, Department, and leave Student ID empty
      await tester.enterText(
        find.byKey(const Key('profile_name_field')),
        'Alex Morgan',
      );
      await tester.tap(find.byKey(const Key('profile_department_field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Computer Science').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(savedCalled, isTrue);
      expect(controller.activeUser?.name, 'Alex Morgan');
      expect(controller.activeUser?.department, 'Computer Science');
      expect(controller.activeUser?.studentId, isNull);
    },
  );
}
