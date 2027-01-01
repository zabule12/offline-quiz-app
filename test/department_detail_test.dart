import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/screens/course_detail_screen.dart';
import 'package:offline_quiz_app/screens/department_detail_screen.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:offline_quiz_app/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'DepartmentDetailScreen renders filtered courses, requires selection, and navigates to CourseDetailScreen',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      final accountingDept = controller.departmentModels.firstWhere(
        (d) => d.name == 'Accounting',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DepartmentDetailScreen(
            controller: controller,
            department: accountingDept,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CourseCard), findsNWidgets(2));
      expect(find.text('Financial Accounting'), findsOneWidget);
      expect(find.text('Cost & Managerial Accounting'), findsOneWidget);
      expect(find.text('Software Engineering'), findsNothing);

      // Continue button disabled until a course is picked
      final continueBtnFinder = find.byKey(
        const Key('department_detail_continue_button'),
      );
      expect(
        tester.widget<FilledButton>(continueBtnFinder).onPressed,
        isNull,
      );

      // Select Financial Accounting
      await tester.tap(find.text('Financial Accounting'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<FilledButton>(continueBtnFinder).onPressed,
        isNotNull,
      );

      // Navigate to CourseDetailScreen
      await tester.tap(continueBtnFinder);
      await tester.pumpAndSettle();

      expect(find.byType(CourseDetailScreen), findsOneWidget);
      expect(find.text('Double-Entry & Accrual Accounting'), findsOneWidget);

      // Back navigation returns to DepartmentDetailScreen with selection preserved
      await tester.tap(find.byTooltip('Back to Courses'));
      await tester.pumpAndSettle();
      expect(find.byType(DepartmentDetailScreen), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    },
  );
}
