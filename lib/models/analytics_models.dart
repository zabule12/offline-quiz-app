import 'question.dart';
import 'quiz_attempt.dart';

/// Aggregated subject-level performance metrics.
class SubjectPerformance {
  const SubjectPerformance({
    required this.subjectId,
    required this.subjectName,
    required this.attemptCount,
    required this.averageScore,
    required this.bestScore,
  });

  final int subjectId;
  final String subjectName;
  final int attemptCount;
  final double averageScore;
  final double bestScore;

  bool get isWeak => attemptCount > 0 && averageScore < 60.0;
}

/// Aggregated chapter-level performance metrics.
class ChapterPerformance {
  const ChapterPerformance({
    required this.chapterId,
    required this.chapterTitle,
    required this.subjectName,
    required this.attemptCount,
    required this.averageScore,
  });

  final int chapterId;
  final String chapterTitle;
  final String subjectName;
  final int attemptCount;
  final double averageScore;

  bool get isWeak => attemptCount > 0 && averageScore < 60.0;
}

/// Accuracy metrics grouped by [QuestionType].
class QuestionTypePerformance {
  const QuestionTypePerformance({
    required this.questionType,
    required this.totalAnswered,
    required this.correctCount,
  });

  final QuestionType questionType;
  final int totalAnswered;
  final int correctCount;

  double get accuracyPercentage =>
      totalAnswered == 0 ? 0.0 : (correctCount / totalAnswered) * 100.0;
}

/// Full analytics snapshot rendered on the Progress & Analytics dashboard.
class ProgressSummary {
  const ProgressSummary({
    required this.totalAttempts,
    required this.averageScore,
    required this.bestScore,
    required this.currentStreakDays,
    required this.subjectPerformances,
    required this.weakChapters,
    required this.typePerformances,
    required this.recentTrend,
  });

  final int totalAttempts;
  final double averageScore;
  final double bestScore;
  final int currentStreakDays;
  final List<SubjectPerformance> subjectPerformances;
  final List<ChapterPerformance> weakChapters;
  final List<QuestionTypePerformance> typePerformances;
  final List<QuizAttempt> recentTrend;

  List<SubjectPerformance> get weakSubjects =>
      subjectPerformances.where((s) => s.isWeak).toList();
}
