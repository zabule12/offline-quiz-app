import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/screens/result_screen.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'ResultScreen displays student name, department, and score percentage',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      final attempt = QuizAttempt(
        id: 1,
        userId: 1,
        subjectId: 1,
        chapterId: 1,
        mode: QuizMode.study,
        totalQuestions: 10,
        correctAnswers: 8,
        scorePercentage: 80.0,
        completedAt: DateTime(2026, 12, 18),
        subjectName: 'Software Engineering',
        chapterTitle: 'Introduction to Software Engineering',
      );
      const evaluation = QuizEvaluationResult(
        totalQuestions: 10,
        correctAnswers: 8,
        incorrectAnswers: 2,
        skippedCount: 0,
        scorePercentage: 80.0,
        timeTaken: Duration(minutes: 2),
        details: [],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ResultScreen.fromEvaluation(
            controller: controller,
            subject: const Subject(id: 1, name: 'Software Engineering'),
            chapter: const Chapter(
              id: 1,
              subjectId: 1,
              title: 'Introduction to Software Engineering',
            ),
            config: const QuizConfig(),
            attempt: attempt,
            evaluation: evaluation,
            questions: const [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Alex Morgan, Computer Science - Score: 80%'),
        findsOneWidget,
      );
      expect(find.text('Score: 8 / 10 (80.0%)'), findsOneWidget);
    },
  );
}
