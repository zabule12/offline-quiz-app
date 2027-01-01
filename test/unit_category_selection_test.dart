import 'package:flutter_test/flutter_test.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/services/services.dart';

import 'fake_database_service.dart';

void main() {
  group('Question category filtering and short_answer evaluation', () {
    late FakeDatabaseService db;
    late QuizEngine engine;

    setUp(() async {
      db = FakeDatabaseService(seedDefaultProfile: true);
      await db.initialize();
      engine = QuizEngine(db);
    });

    test('getQuestionCountsByType returns counts for every seeded type', () async {
      final counts = await engine.getQuestionCountsByType();
      expect(counts[QuestionType.multipleChoice], greaterThan(0));
      expect(counts[QuestionType.trueFalse], greaterThan(0));
      expect(counts[QuestionType.matching], greaterThan(0));
      expect(counts[QuestionType.fillInBlank], greaterThan(0));
      expect(counts[QuestionType.shortAnswer], greaterThan(0));
    });

    test('loadQuestionsByType strictly returns only the requested type', () async {
      for (final type in const [
        QuestionType.multipleChoice,
        QuestionType.trueFalse,
        QuestionType.matching,
        QuestionType.fillInBlank,
        QuestionType.shortAnswer,
      ]) {
        final items = await engine.loadQuestionsByType(
          type,
          const QuizConfig(shuffleQuestions: false),
        );
        expect(items, isNotEmpty);
        expect(
          items.every((item) => item.question.questionType == type),
          isTrue,
        );
      }
    });

    test('evaluates short_answer responses by expected key phrases', () {
      const saItem = QuizQuestionItem(
        question: Question(
          id: 500,
          chapterId: 1,
          questionText: 'What is a context switch?',
          questionType: QuestionType.shortAnswer,
          difficulty: Difficulty.medium,
        ),
        options: [
          Option(
            id: 5001,
            questionId: 500,
            optionText: 'saving and restoring',
            isCorrect: true,
          ),
          Option(
            id: 5002,
            questionId: 500,
            optionText: 'process state',
            isCorrect: true,
          ),
        ],
        displayOptions: [],
      );

      final right = engine.evaluateSingle(
        saItem,
        selectedAnswerText:
            'It involves saving and restoring CPU registers between threads.',
      );
      expect(right.isCorrect, isTrue);

      final wrong = engine.evaluateSingle(
        saItem,
        selectedAnswerText: 'Allocating disk blocks on boot.',
      );
      expect(wrong.isCorrect, isFalse);
    });
  });
}
