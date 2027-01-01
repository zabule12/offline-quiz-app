import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/screens/question_detail_screen.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:offline_quiz_app/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'QuestionDetailScreen navigates Next/Previous and shows animated validation feedback',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      final items = await controller.loadQuestionsByType(
        QuestionType.trueFalse,
        const QuizConfig(shuffleQuestions: false),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: QuestionDetailScreen(
            controller: controller,
            questionType: QuestionType.trueFalse,
            questions: items,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Question 1 of ${items.length}'), findsOneWidget);

      // Select 'False' (correct for Q1: sprint backlog modification) and check answer
      await tester.tap(find.text('False'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('check_detail_answer_button')));
      await tester.pumpAndSettle();

      expect(find.byType(AnimatedValidationFeedback), findsOneWidget);
      expect(find.text('Correct!'), findsOneWidget);

      // Navigate Next -> Question 2, then Previous -> Question 1
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Question 2 of ${items.length}'), findsOneWidget);

      await tester.tap(find.text('Previous'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of ${items.length}'), findsOneWidget);
    },
  );
}
