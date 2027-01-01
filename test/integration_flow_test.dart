import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/main.dart';
import 'package:offline_quiz_app/screens/academic_dashboard_screen.dart';
import 'package:offline_quiz_app/screens/course_detail_screen.dart';
import 'package:offline_quiz_app/screens/modern_home_screen.dart';
import 'package:offline_quiz_app/screens/profile_setup.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'End-to-end offline flow: Profile Setup -> Academic Dashboard -> Department -> Course -> Chapter -> Quiz -> Result -> Restart Persistence',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: false);
      final controller = AppController(database: db);
      await controller.initialize();

      await tester.pumpWidget(OfflineQuizApp(controller: controller));
      await tester.pumpAndSettle();

      // 1. First launch shows ProfileSetupScreen
      expect(find.byType(ProfileSetupScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('profile_name_field')),
        'Maya Patel',
      );
      await tester.tap(find.byKey(const Key('profile_department_field')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Computer Science').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('profile_student_id_field')),
        'CS-9001',
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // 2. ModernHomeScreen + AcademicDashboardScreen show welcome banner & departments
      expect(find.byType(ModernHomeScreen), findsOneWidget);
      expect(find.byType(AcademicDashboardScreen), findsOneWidget);
      expect(find.text('Academic Quiz App'), findsOneWidget);
      expect(find.text('Welcome, Maya Patel - Computer Science'), findsOneWidget);
      expect(find.text('Student ID: CS-9001'), findsOneWidget);

      // 3. Selecting Computer Science loads its courses dynamically below
      final dashScroll = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      final csDept = find.text('Computer Science');
      await tester.scrollUntilVisible(csDept, 150, scrollable: dashScroll);
      await tester.tap(csDept);
      await tester.pumpAndSettle();

      final seCourse = find.text('Software Engineering');
      await tester.scrollUntilVisible(seCourse, 200, scrollable: dashScroll);
      await tester.tap(seCourse);
      await tester.pumpAndSettle();

      expect(find.byType(CourseDetailScreen), findsOneWidget);
      expect(find.text('Introduction to Software Engineering'), findsOneWidget);

      // 4. Selecting a chapter opens ChapterScreen configurator
      await tester.tap(find.text('Introduction to Software Engineering'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Start Quiz'), findsOneWidget);

      final verticalScroll = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      final shuffleSwitch = find.byType(SwitchListTile);
      await tester.scrollUntilVisible(
        shuffleSwitch,
        200,
        scrollable: verticalScroll,
      );
      await tester.tap(shuffleSwitch);
      await tester.pumpAndSettle();

      // 5. Start quiz and verify department/course context in SelectionIndicator
      await tester.tap(find.textContaining('Start Quiz'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 5'), findsOneWidget);
      expect(find.text('Computer Science'), findsOneWidget);

      // Answer Q1 (Multiple Choice: V-Model)
      final vModelOption = find.text('V-Model');
      await tester.ensureVisible(vModelOption);
      await tester.pumpAndSettle();
      await tester.tap(vModelOption);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Answer Q2 (True/False: False)
      expect(find.text('Question 2 of 5'), findsOneWidget);
      final falseOption = find.text('False');
      await tester.ensureVisible(falseOption);
      await tester.pumpAndSettle();
      await tester.tap(falseOption);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Skip Q3 & Q4
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // Answer Q5 (Fill in the blank: encapsulation)
      await tester.enterText(find.byType(TextField), 'encapsulation');
      await tester.pumpAndSettle();

      // Submit quiz
      await tester.tap(find.text('Submit Quiz'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // 6. Result screen shows profile name, department, and score (3/5 = 60%)
      expect(find.text('Quiz Results'), findsOneWidget);
      expect(
        find.text('Maya Patel, Computer Science - Score: 60%'),
        findsOneWidget,
      );
      expect(find.text('Score: 3 / 5 (60.0%)'), findsOneWidget);

      // 7. Return Dashboard and verify Progress & History
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();

      final progressScroll = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        find.text('3/5'),
        200,
        scrollable: progressScroll,
      );
      expect(find.text('3/5'), findsOneWidget);

      // 8. Simulate app restart with fresh AppController reading persisted DB
      final restartedController = AppController(database: db);
      await restartedController.initialize();
      await tester.pumpWidget(
        OfflineQuizApp(
          key: const ValueKey('restarted_app'),
          controller: restartedController,
        ),
      );
      await tester.pumpAndSettle();

      expect(restartedController.requiresProfileSetup, isFalse);
      expect(find.byType(ModernHomeScreen), findsOneWidget);
      expect(find.text('Welcome, Maya Patel - Computer Science'), findsOneWidget);
    },
  );
}
