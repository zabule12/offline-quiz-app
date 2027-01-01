import '../models/models.dart';
import 'database_service.dart';

/// Spaced repetition scheduler (1 -> 3 -> 7 -> 14 -> 30 days) persisted locally.
class SrsService {
  SrsService(this._database);

  final DatabaseService _database;

  QuestionSrs computeNext({
    required int questionId,
    QuestionSrs? existing,
    required bool isCorrect,
    DateTime? now,
  }) {
    final stamp = now ?? DateTime.now();
    if (!isCorrect) {
      return QuestionSrs(
        questionId: questionId,
        intervalIndex: 0,
        streak: 0,
        lapses: (existing?.lapses ?? 0) + 1,
        lastCorrect: false,
        dueAt: stamp.add(const Duration(days: 1)),
        lastReviewedAt: stamp,
      );
    }

    final nextIdx = (existing != null && existing.lastCorrect)
        ? (existing.intervalIndex + 1)
            .clamp(0, QuestionSrs.intervalDays.length - 1)
        : 0;
    final days = QuestionSrs.intervalDays[nextIdx];
    return QuestionSrs(
      questionId: questionId,
      intervalIndex: nextIdx,
      streak: (existing?.streak ?? 0) + 1,
      lapses: existing?.lapses ?? 0,
      lastCorrect: true,
      dueAt: stamp.add(Duration(days: days)),
      lastReviewedAt: stamp,
    );
  }

  Future<void> recordEvaluation(QuizEvaluationResult evaluation) async {
    final existingList = await _database.getAllQuestionSrs();
    final existingMap = {for (final r in existingList) r.questionId: r};
    for (final item in evaluation.details) {
      final qId = item.item.question.id;
      if (qId == null) continue;
      final next = computeNext(
        questionId: qId,
        existing: existingMap[qId],
        isCorrect: item.isCorrect,
      );
      await _database.upsertQuestionSrs(next);
    }
  }

  Future<List<QuestionSrs>> getDueItems({DateTime? now}) async {
    final stamp = now ?? DateTime.now();
    final all = await _database.getAllQuestionSrs();
    return all.where((r) => r.isDueAt(stamp)).toList();
  }
}
