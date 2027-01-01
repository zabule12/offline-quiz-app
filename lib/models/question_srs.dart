/// Per-question spaced repetition scheduling state stored locally in SQLite.
class QuestionSrs {
  const QuestionSrs({
    required this.questionId,
    this.intervalIndex = 0,
    this.streak = 0,
    this.lapses = 0,
    this.lastCorrect = false,
    required this.dueAt,
    required this.lastReviewedAt,
  });

  static const List<int> intervalDays = [1, 3, 7, 14, 30];

  final int questionId;
  final int intervalIndex;
  final int streak;
  final int lapses;
  final bool lastCorrect;
  final DateTime dueAt;
  final DateTime lastReviewedAt;

  bool isDueAt(DateTime now) => !lastCorrect || !dueAt.isAfter(now);

  factory QuestionSrs.fromMap(Map<String, dynamic> map) {
    return QuestionSrs(
      questionId: (map['question_id'] as num?)?.toInt() ?? 0,
      intervalIndex: (map['interval_index'] as num?)?.toInt() ?? 0,
      streak: (map['streak'] as num?)?.toInt() ?? 0,
      lapses: (map['lapses'] as num?)?.toInt() ?? 0,
      lastCorrect: (map['last_correct'] as num?)?.toInt() == 1,
      dueAt:
          DateTime.tryParse(map['due_at'] as String? ?? '') ?? DateTime.now(),
      lastReviewedAt:
          DateTime.tryParse(map['last_reviewed_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'question_id': questionId,
      'interval_index': intervalIndex,
      'streak': streak,
      'lapses': lapses,
      'last_correct': lastCorrect ? 1 : 0,
      'due_at': dueAt.toIso8601String(),
      'last_reviewed_at': lastReviewedAt.toIso8601String(),
    };
  }
}
