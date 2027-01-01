import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/services/services.dart';

import 'fake_database_service.dart';

void main() {
  group('QuizEngine percentage and evaluation', () {
    late FakeDatabaseService db;
    late QuizEngine engine;

    setUp(() async {
      db = FakeDatabaseService();
      await db.initialize();
      engine = QuizEngine(db);
    });

    test('calculatePercentage handles normal and zero totals', () {
      expect(QuizEngine.calculatePercentage(0, 0), 0.0);
      expect(QuizEngine.calculatePercentage(3, 4), 75.0);
      expect(QuizEngine.calculatePercentage(5, 5), 100.0);
      expect(QuizEngine.calculatePercentage(10, 4), 100.0);
    });

    test('evaluates multiple_choice and true_false correctly', () {
      const mcq = QuizQuestionItem(
        question: Question(
          id: 1,
          chapterId: 1,
          questionText: 'What is 2+2?',
          questionType: QuestionType.multipleChoice,
          difficulty: Difficulty.easy,
        ),
        options: [
          Option(id: 10, questionId: 1, optionText: '3', isCorrect: false),
          Option(id: 11, questionId: 1, optionText: '4', isCorrect: true),
        ],
        displayOptions: [
          Option(id: 10, questionId: 1, optionText: '3', isCorrect: false),
          Option(id: 11, questionId: 1, optionText: '4', isCorrect: true),
        ],
      );

      final right = engine.evaluateSingle(mcq, selectedOptionId: 11);
      expect(right.isCorrect, isTrue);
      expect(right.wasSkipped, isFalse);

      final wrong = engine.evaluateSingle(mcq, selectedOptionId: 10);
      expect(wrong.isCorrect, isFalse);
      expect(wrong.correctAnswerDisplay, '4');

      final skipped = engine.evaluateSingle(mcq);
      expect(skipped.isCorrect, isFalse);
      expect(skipped.wasSkipped, isTrue);
    });

    test('evaluates matching questions across all pairs', () {
      const matchingItem = QuizQuestionItem(
        question: Question(
          id: 2,
          chapterId: 1,
          questionText: 'Match protocols',
          questionType: QuestionType.matching,
          difficulty: Difficulty.medium,
        ),
        options: [
          Option(
            id: 20,
            questionId: 2,
            optionText: 'HTTP => 80',
            isCorrect: true,
          ),
          Option(
            id: 21,
            questionId: 2,
            optionText: 'SSH => 22',
            isCorrect: true,
          ),
        ],
        displayOptions: [],
      );

      final correct = engine.evaluateSingle(
        matchingItem,
        selectedAnswerText: jsonEncode({'HTTP': '80', 'SSH': '22'}),
      );
      expect(correct.isCorrect, isTrue);

      final partialWrong = engine.evaluateSingle(
        matchingItem,
        selectedAnswerText: jsonEncode({'HTTP': '22', 'SSH': '80'}),
      );
      expect(partialWrong.isCorrect, isFalse);
    });

    test('evaluates ordering questions by exact sequence', () {
      const orderingItem = QuizQuestionItem(
        question: Question(
          id: 3,
          chapterId: 1,
          questionText: 'Order TCP handshake',
          questionType: QuestionType.ordering,
          difficulty: Difficulty.medium,
        ),
        options: [
          Option(id: 30, questionId: 3, optionText: 'SYN', isCorrect: true),
          Option(id: 31, questionId: 3, optionText: 'SYN-ACK', isCorrect: true),
          Option(id: 32, questionId: 3, optionText: 'ACK', isCorrect: true),
        ],
        displayOptions: [],
      );

      final right = engine.evaluateSingle(
        orderingItem,
        selectedAnswerText: jsonEncode(['SYN', 'SYN-ACK', 'ACK']),
      );
      expect(right.isCorrect, isTrue);

      final wrong = engine.evaluateSingle(
        orderingItem,
        selectedAnswerText: jsonEncode(['SYN', 'ACK', 'SYN-ACK']),
      );
      expect(wrong.isCorrect, isFalse);
    });

    test('evaluates fill_in_blank case-insensitively with whitespace normalization', () {
      const fibItem = QuizQuestionItem(
        question: Question(
          id: 4,
          chapterId: 1,
          questionText: 'Bundling data and methods is called ____.',
          questionType: QuestionType.fillInBlank,
          difficulty: Difficulty.easy,
        ),
        options: [
          Option(
            id: 40,
            questionId: 4,
            optionText: 'data encapsulation',
            isCorrect: true,
          ),
        ],
        displayOptions: [],
      );

      final right = engine.evaluateSingle(
        fibItem,
        selectedAnswerText: '  Data   Encapsulation ',
      );
      expect(right.isCorrect, isTrue);

      final wrong = engine.evaluateSingle(
        fibItem,
        selectedAnswerText: 'polymorphism',
      );
      expect(wrong.isCorrect, isFalse);
    });

    test('handles missing options safely without throwing', () {
      const brokenItem = QuizQuestionItem(
        question: Question(
          id: 99,
          chapterId: 1,
          questionText: 'Broken question',
          questionType: QuestionType.multipleChoice,
          difficulty: Difficulty.easy,
        ),
        options: [],
        displayOptions: [],
      );
      final eval = engine.evaluateSingle(brokenItem, selectedOptionId: 1);
      expect(eval.isCorrect, isFalse);
      expect(eval.correctAnswerDisplay, 'Unavailable');
    });

    test('filters by difficulty, tag, keyword, and orders progressively', () async {
      final filteredEasy = await engine.loadChapterQuiz(
        1,
        const QuizConfig(
          difficultyFilter: Difficulty.easy,
          shuffleQuestions: false,
        ),
      );
      expect(filteredEasy, isNotEmpty);
      expect(
        filteredEasy.every((i) => i.question.difficulty == Difficulty.easy),
        isTrue,
      );

      final byTag = await engine.loadChapterQuiz(
        1,
        const QuizConfig(tagFilter: 'scrum', shuffleQuestions: false),
      );
      expect(byTag.length, 1);

      final progressive = await engine.loadSubjectQuiz(
        1,
        const QuizConfig(
          progressiveDifficulty: true,
          shuffleQuestions: false,
          shuffleOptions: false,
        ),
        random: Random(42),
      );
      expect(progressive.length, greaterThan(4));
      for (int i = 1; i < progressive.length; i++) {
        expect(
          progressive[i].question.difficulty.weight >=
              progressive[i - 1].question.difficulty.weight,
          isTrue,
        );
      }
    });

    test('evaluateAttempt computes totals, skipped, and percentage accurately', () {
      const items = [
        QuizQuestionItem(
          question: Question(
            id: 1,
            chapterId: 1,
            questionText: 'Q1',
            questionType: QuestionType.trueFalse,
            difficulty: Difficulty.easy,
          ),
          options: [
            Option(id: 1, questionId: 1, optionText: 'True', isCorrect: true),
            Option(id: 2, questionId: 1, optionText: 'False', isCorrect: false),
          ],
          displayOptions: [],
        ),
        QuizQuestionItem(
          question: Question(
            id: 2,
            chapterId: 1,
            questionText: 'Q2',
            questionType: QuestionType.trueFalse,
            difficulty: Difficulty.easy,
          ),
          options: [
            Option(id: 3, questionId: 2, optionText: 'True', isCorrect: true),
            Option(id: 4, questionId: 2, optionText: 'False', isCorrect: false),
          ],
          displayOptions: [],
        ),
        QuizQuestionItem(
          question: Question(
            id: 3,
            chapterId: 1,
            questionText: 'Q3',
            questionType: QuestionType.fillInBlank,
            difficulty: Difficulty.easy,
          ),
          options: [
            Option(id: 5, questionId: 3, optionText: 'acid', isCorrect: true),
          ],
          displayOptions: [],
        ),
      ];

      final result = engine.evaluateAttempt(
        items: items,
        answers: {
          1: const StudentDraftAnswer(selectedOptionId: 1),
          2: const StudentDraftAnswer(selectedOptionId: 4),
          // 3 skipped
        },
        timeTaken: const Duration(seconds: 45),
      );

      expect(result.totalQuestions, 3);
      expect(result.correctAnswers, 1);
      expect(result.incorrectAnswers, 2);
      expect(result.skippedCount, 1);
      expect(result.scorePercentage, closeTo(33.33, 0.1));
    });
  });
}
