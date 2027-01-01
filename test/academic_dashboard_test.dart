import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/screens/academic_dashboard_screen.dart';
import 'package:offline_quiz_app/screens/course_detail_screen.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:offline_quiz_app/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'AcademicDashboardScreen renders department grid, dynamically loads courses, and navigates on course tap',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      await tester.pumpWidget(
        MaterialApp(home: AcademicDashboardScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Academic Quiz App'), findsOneWidget);
      expect(find.text('Select your academic department'), findsOneWidget);
      expect(find.byType(DepartmentCard), findsWidgets);
      expect(find.text('Computer Science'), findsOneWidget);
      expect(find.text('Management'), findsOneWidget);
      expect(find.text('Accounting'), findsOneWidget);

      // Before choosing a department, dynamic course list shows prompt.
      final dashboardScroll = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('Select a Course'),
        200,
        scrollable: dashboardScroll,
      );
      expect(find.text('Select a Course'), findsOneWidget);
      expect(find.text('Software Engineering'), findsNothing);

      // Scroll back to Computer Science department card and tap it -> dynamic courses appear below
      final csCard = find.widgetWithText(DepartmentCard, 'Computer Science');
      await tester.scrollUntilVisible(
        csCard,
        -200,
        scrollable: dashboardScroll,
      );
      await tester.ensureVisible(csCard);
      await tester.pumpAndSettle();
      await tester.tap(csCard);
      await tester.pumpAndSettle();

      final seCourse = find.text('Software Engineering');
      await tester.scrollUntilVisible(
        seCourse,
        200,
        scrollable: dashboardScroll,
      );
      await tester.ensureVisible(seCourse);
      await tester.pumpAndSettle();
      expect(seCourse, findsOneWidget);
      expect(find.text('Data Structures & Algorithms'), findsOneWidget);

      // Tap Software Engineering course -> navigates to CourseDetailScreen
      await tester.tap(seCourse);
      await tester.pumpAndSettle();
      expect(find.byType(CourseDetailScreen), findsOneWidget);
      expect(find.text('Introduction to Software Engineering'), findsOneWidget);
    },
  );

  testWidgets('AcademicDashboardScreen adapts cleanly to phone and tablet widths', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = FakeDatabaseService(seedDefaultProfile: true);
    final controller = AppController(database: db);
    await controller.initialize();

    // Phone width (390x844)
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: AcademicDashboardScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DepartmentCard), findsWidgets);

    // Tablet width (1024x768)
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();
    expect(find.byType(DepartmentCard), findsWidgets);
  });
}
