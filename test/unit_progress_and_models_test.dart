import 'package:flutter_test/flutter_test.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/services/services.dart';

void main() {
  group('ProgressService analytics and streaks', () {
    test('calculateStreakDays handles consecutive days ending today or yesterday', () {
      final ref = DateTime(2026, 12, 17, 14, 0);

      expect(ProgressService.calculateStreakDays([], now: ref), 0);

      expect(
        ProgressService.calculateStreakDays([
          DateTime(2026, 12, 17, 9, 0),
          DateTime(2026, 12, 16, 18, 0),
          DateTime(2026, 12, 15, 11, 0),
          DateTime(2026, 12, 13, 11, 0), // gap on Dec 14
        ], now: ref),
        3,
      );

      // Still active if last quiz was yesterday
      expect(
        ProgressService.calculateStreakDays([
          DateTime(2026, 12, 16, 20, 0),
          DateTime(2026, 12, 15, 10, 0),
        ], now: ref),
        2,
      );

      // Broken if last quiz was 2 days ago
      expect(
        ProgressService.calculateStreakDays([
          DateTime(2026, 12, 15, 20, 0),
        ], now: ref),
        0,
      );
    });

    test('computeSummary aggregates averages, weak chapters, and type accuracy', () {
      final subjects = [
        const Subject(id: 1, name: 'Software Engineering'),
        const Subject(id: 2, name: 'Databases'),
      ];
      final chapters = [
        const Chapter(id: 1, subjectId: 1, title: 'SDLC'),
        const Chapter(id: 2, subjectId: 2, title: 'Normalization'),
      ];
      final attempts = [
        QuizAttempt(
          id: 1,
          userId: 1,
          subjectId: 1,
          chapterId: 1,
          mode: QuizMode.study,
          totalQuestions: 5,
          correctAnswers: 4,
          scorePercentage: 80.0,
          completedAt: DateTime(2026, 12, 17, 10, 0),
        ),
        QuizAttempt(
          id: 2,
          userId: 1,
          subjectId: 2,
          chapterId: 2,
          mode: QuizMode.test,
          totalQuestions: 5,
          correctAnswers: 2,
          scorePercentage: 40.0,
          completedAt: DateTime(2026, 12, 16, 10, 0),
        ),
      ];
      const records = [
        AttemptTypeRecord(
          questionType: QuestionType.multipleChoice,
          isCorrect: true,
        ),
        AttemptTypeRecord(
          questionType: QuestionType.multipleChoice,
          isCorrect: false,
        ),
        AttemptTypeRecord(
          questionType: QuestionType.trueFalse,
          isCorrect: true,
        ),
      ];

      final summary = ProgressService.computeSummary(
        attempts: attempts,
        subjects: subjects,
        chapters: chapters,
        answerRecords: records,
        now: DateTime(2026, 12, 17, 12, 0),
      );

      expect(summary.totalAttempts, 2);
      expect(summary.averageScore, 60.0);
      expect(summary.bestScore, 80.0);
      expect(summary.currentStreakDays, 2);
      expect(summary.weakSubjects.length, 1);
      expect(summary.weakSubjects.first.subjectName, 'Databases');
      expect(summary.weakChapters.length, 1);
      expect(summary.weakChapters.first.chapterTitle, 'Normalization');
      expect(summary.typePerformances.length, 2);
    });
  });

  group('Model validation and serialization', () {
    test('User.validateName enforces non-empty length bounds', () {
      expect(User.validateName(''), isNotNull);
      expect(User.validateName('A'), isNotNull);
      expect(User.validateName('Amina Hassan'), isNull);
      expect(User.validateName('X' * 51), isNotNull);
    });

    test('Option.matchingPair parses valid pairs and rejects invalid', () {
      const valid = Option(
        questionId: 1,
        optionText: 'HTTP => Port 80',
        isCorrect: true,
      );
      expect(valid.matchingPair, ('HTTP', 'Port 80'));

      const invalid = Option(
        questionId: 1,
        optionText: 'Malformed',
        isCorrect: false,
      );
      expect(invalid.matchingPair, isNull);
    });
  });
}
