import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/screens/home_screen.dart';
import 'package:offline_quiz_app/screens/subject_screen.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:offline_quiz_app/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'Department -> Course -> Quiz selection flow filters courses dynamically and blocks premature quiz entry',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      await tester.pumpWidget(
        MaterialApp(home: HomeScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      // 1. Departments view displays cards with course counts; courses are not directly shown yet.
      expect(find.byType(DepartmentCard), findsWidgets);
      expect(find.text('Electrical Engineering'), findsOneWidget);
      expect(find.text('2 available courses'), findsWidgets);
      expect(find.text('Digital Logic & Circuits'), findsNothing);
      expect(
        find.byKey(const Key('continue_to_quiz_button')),
        findsNothing,
      );

      // 2. Selecting Electrical Engineering displays only Electrical Engineering courses.
      final eeCard = find.text('Electrical Engineering');
      await tester.ensureVisible(eeCard);
      await tester.pumpAndSettle();
      await tester.tap(eeCard);
      await tester.pumpAndSettle();

      final dlcCourse = find.text('Digital Logic & Circuits');
      await tester.ensureVisible(dlcCourse);
      await tester.pumpAndSettle();
      expect(dlcCourse, findsOneWidget);
      expect(find.text('EE-202'), findsOneWidget);
      expect(find.text('Signals & Systems'), findsOneWidget);
      expect(find.text('Software Engineering'), findsNothing);

      // 3. Quiz access button is disabled until a course is selected.
      final continueFinder = find.byKey(const Key('continue_to_quiz_button'));
      expect(continueFinder, findsOneWidget);
      final disabledBtn = tester.widget<FilledButton>(continueFinder);
      expect(disabledBtn.onPressed, isNull);

      // 4. Selecting a course highlights it and enables Continue to Quiz.
      await tester.tap(dlcCourse);
      await tester.pumpAndSettle();

      expect(find.text('Selected'), findsOneWidget);
      final enabledBtn = tester.widget<FilledButton>(continueFinder);
      expect(enabledBtn.onPressed, isNotNull);

      // 5. Navigating back to Departments returns to Department selection.
      await tester.tap(find.byTooltip('Back to Departments'));
      await tester.pumpAndSettle();
      expect(find.text('Academic Departments'), findsOneWidget);

      // 6. Select Department + Course and proceed to SubjectScreen (Chapters & Quiz).
      final eeCardAgain = find.text('Electrical Engineering');
      await tester.ensureVisible(eeCardAgain);
      await tester.pumpAndSettle();
      await tester.tap(eeCardAgain);
      await tester.pumpAndSettle();
      final dlcAgain = find.text('Digital Logic & Circuits');
      await tester.ensureVisible(dlcAgain);
      await tester.pumpAndSettle();
      await tester.tap(dlcAgain);
      await tester.pumpAndSettle();
      await tester.tap(continueFinder);
      await tester.pumpAndSettle();

      expect(find.byType(SubjectScreen), findsOneWidget);
      expect(find.text('Boolean Algebra & Logic Gates'), findsOneWidget);
    },
  );
}
