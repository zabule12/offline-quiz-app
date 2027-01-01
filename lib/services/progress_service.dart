import '../models/models.dart';
import 'database_service.dart';

/// Computes quiz history, learning analytics, weak areas, and study streaks.
class ProgressService {
  ProgressService(this._database);

  final DatabaseService _database;

  /// Persists a completed attempt and its individual [AttemptAnswer] records.
  Future<QuizAttempt> recordAttempt({
    required int userId,
    required int subjectId,
    required int chapterId,
    required QuizMode mode,
    required QuizEvaluationResult evaluation,
    DateTime? completedAt,
  }) async {
    final timestamp = completedAt ?? DateTime.now();
    final draftAttempt = QuizAttempt(
      userId: userId,
      subjectId: subjectId,
      chapterId: chapterId,
      mode: mode,
      totalQuestions: evaluation.totalQuestions,
      correctAnswers: evaluation.correctAnswers,
      scorePercentage: evaluation.scorePercentage,
      completedAt: timestamp,
    );

    final answers = <AttemptAnswer>[];
    for (final detail in evaluation.details) {
      final qId = detail.item.question.id;
      if (qId == null) continue;
      answers.add(
        AttemptAnswer(
          attemptId: 0,
          questionId: qId,
          selectedOptionId: detail.selectedOptionId,
          selectedAnswerText: detail.selectedAnswerText,
          isCorrect: detail.isCorrect,
        ),
      );
    }

    final attemptId = await _database.saveQuizAttempt(draftAttempt, answers);
    final subject = await _database.getSubjectById(subjectId);
    final chapter = await _database.getChapterById(chapterId);

    return QuizAttempt(
      id: attemptId,
      userId: userId,
      subjectId: subjectId,
      chapterId: chapterId,
      mode: mode,
      totalQuestions: evaluation.totalQuestions,
      correctAnswers: evaluation.correctAnswers,
      scorePercentage: evaluation.scorePercentage,
      completedAt: timestamp,
      subjectName: subject?.name,
      chapterTitle: chapter?.title,
    );
  }

  /// Loads quiz history for [userId], optionally filtered by subject or mode.
  Future<List<QuizAttempt>> getHistory(
    int userId, {
    int? subjectId,
    QuizMode? mode,
  }) async {
    final attempts = await _database.getQuizAttempts(
      userId: userId,
      subjectId: subjectId,
    );
    if (mode == null) return attempts;
    return attempts.where((a) => a.mode == mode).toList();
  }

  /// Loads full per-question review details for a saved attempt.
  Future<List<AttemptAnswerDetail>> getAttemptReview(int attemptId) {
    return _database.getAttemptAnswerDetails(attemptId);
  }

  /// Loads and aggregates analytics for [userId].
  Future<ProgressSummary> getProgressSummary(
    int userId, {
    DateTime? now,
  }) async {
    final attempts = await _database.getQuizAttempts(userId: userId);
    final subjects = await _database.getSubjects();
    final chapters = await _database.getAllChapters();
    final typeRecords = await _database.getAttemptTypeRecords(userId);

    return computeSummary(
      attempts: attempts,
      subjects: subjects,
      chapters: chapters,
      answerRecords: typeRecords,
      now: now,
    );
  }

  /// Pure analytics computation for testability and separation of concerns.
  static ProgressSummary computeSummary({
    required List<QuizAttempt> attempts,
    required List<Subject> subjects,
    required List<Chapter> chapters,
    required List<AttemptTypeRecord> answerRecords,
    DateTime? now,
  }) {
    final totalAttempts = attempts.length;
    final avgScore = totalAttempts == 0
        ? 0.0
        : attempts.map((a) => a.scorePercentage).reduce((a, b) => a + b) /
            totalAttempts;
    final bestScore = totalAttempts == 0
        ? 0.0
        : attempts
            .map((a) => a.scorePercentage)
            .reduce((a, b) => a > b ? a : b);

    final streak = calculateStreakDays(
      attempts.map((a) => a.completedAt).toList(),
      now: now,
    );

    final subjectNames = {
      for (final s in subjects)
        if (s.id != null) s.id!: s.name,
    };
    final chapterMap = {
      for (final c in chapters)
        if (c.id != null) c.id!: c,
    };

    // Group attempts by subject
    final bySubject = <int, List<QuizAttempt>>{};
    for (final attempt in attempts) {
      bySubject.putIfAbsent(attempt.subjectId, () => []).add(attempt);
    }

    final subjectPerformances = <SubjectPerformance>[];
    for (final entry in bySubject.entries) {
      final list = entry.value;
      final subAvg =
          list.map((a) => a.scorePercentage).reduce((a, b) => a + b) /
              list.length;
      final subBest = list
          .map((a) => a.scorePercentage)
          .reduce((a, b) => a > b ? a : b);
      subjectPerformances.add(
        SubjectPerformance(
          subjectId: entry.key,
          subjectName:
              subjectNames[entry.key] ??
              list.first.subjectName ??
              'Subject #${entry.key}',
          attemptCount: list.length,
          averageScore: subAvg,
          bestScore: subBest,
        ),
      );
    }
    subjectPerformances.sort((a, b) => a.averageScore.compareTo(b.averageScore));

    // Group attempts by chapter to find weak chapters (< 60%)
    final byChapter = <int, List<QuizAttempt>>{};
    for (final attempt in attempts) {
      byChapter.putIfAbsent(attempt.chapterId, () => []).add(attempt);
    }

    final weakChapters = <ChapterPerformance>[];
    for (final entry in byChapter.entries) {
      final list = entry.value;
      final chAvg =
          list.map((a) => a.scorePercentage).reduce((a, b) => a + b) /
              list.length;
      if (chAvg < 60.0) {
        final ch = chapterMap[entry.key];
        final subName = subjectNames[list.first.subjectId] ??
            list.first.subjectName ??
            'Subject';
        weakChapters.add(
          ChapterPerformance(
            chapterId: entry.key,
            chapterTitle:
                ch?.title ??
                list.first.chapterTitle ??
                'Chapter #${entry.key}',
            subjectName: subName,
            attemptCount: list.length,
            averageScore: chAvg,
          ),
        );
      }
    }
    weakChapters.sort((a, b) => a.averageScore.compareTo(b.averageScore));

    // Group answer accuracy by question type
    final typeTotals = <QuestionType, int>{};
    final typeCorrects = <QuestionType, int>{};
    for (final rec in answerRecords) {
      typeTotals[rec.questionType] = (typeTotals[rec.questionType] ?? 0) + 1;
      if (rec.isCorrect) {
        typeCorrects[rec.questionType] =
            (typeCorrects[rec.questionType] ?? 0) + 1;
      }
    }
    final typePerformances = typeTotals.entries
        .map(
          (e) => QuestionTypePerformance(
            questionType: e.key,
            totalAnswered: e.value,
            correctCount: typeCorrects[e.key] ?? 0,
          ),
        )
        .toList();

    final recentTrend = attempts.take(12).toList();

    return ProgressSummary(
      totalAttempts: totalAttempts,
      averageScore: avgScore,
      bestScore: bestScore,
      currentStreakDays: streak,
      subjectPerformances: subjectPerformances,
      weakChapters: weakChapters,
      typePerformances: typePerformances,
      recentTrend: recentTrend,
    );
  }

  /// Calculates consecutive calendar days ending today or yesterday with >= 1 attempt.
  static int calculateStreakDays(
    List<DateTime> completionDates, {
    DateTime? now,
  }) {
    if (completionDates.isEmpty) return 0;

    final daySet = <DateTime>{
      for (final dt in completionDates) DateTime(dt.year, dt.month, dt.day),
    };

    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final yesterday = today.subtract(const Duration(days: 1));

    DateTime cursor;
    if (daySet.contains(today)) {
      cursor = today;
    } else if (daySet.contains(yesterday)) {
      cursor = yesterday;
    } else {
      return 0;
    }

    int streak = 0;
    while (daySet.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
