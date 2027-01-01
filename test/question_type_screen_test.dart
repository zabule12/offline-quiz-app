import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/screens/question_detail_screen.dart';
import 'package:offline_quiz_app/screens/question_type_screen.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'QuestionTypeScreen lists only questions of selected type and opens QuestionDetailScreen',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      await tester.pumpWidget(
        MaterialApp(
          home: QuestionTypeScreen(
            controller: controller,
            questionType: QuestionType.shortAnswer,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Short Answer Quiz'), findsOneWidget);
      expect(
        find.text('3 questions of this type • No mixed formats'),
        findsOneWidget,
      );
      expect(
        find.textContaining('verification and software validation'),
        findsOneWidget,
      );

      // Open first Short Answer question detail
      await tester.tap(
        find.textContaining('verification and software validation'),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QuestionDetailScreen), findsOneWidget);
      expect(find.text('Question 1 of 3'), findsOneWidget);
    },
  );
}
