/// Quiz execution mode: immediate feedback in [study], end-only review in [test].
enum QuizMode {
  study('study', 'Study Mode'),
  test('test', 'Test Mode');

  const QuizMode(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static QuizMode fromDb(String? value) {
    return QuizMode.values.firstWhere(
      (m) => m.dbValue == value,
      orElse: () => QuizMode.study,
    );
  }
}

/// Represents a completed quiz session stored in `QuizAttempts`.
class QuizAttempt {
  const QuizAttempt({
    this.id,
    required this.userId,
    required this.subjectId,
    required this.chapterId,
    required this.mode,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.scorePercentage,
    required this.completedAt,
    this.subjectName,
    this.chapterTitle,
  });

  final int? id;
  final int userId;
  final int subjectId;
  final int chapterId;
  final QuizMode mode;
  final int totalQuestions;
  final int correctAnswers;
  final double scorePercentage;
  final DateTime completedAt;

  /// Optional joined metadata for display in history screens.
  final String? subjectName;
  final String? chapterTitle;

  int get incorrectAnswers =>
      (totalQuestions - correctAnswers).clamp(0, totalQuestions);

  factory QuizAttempt.fromMap(Map<String, dynamic> map) {
    return QuizAttempt(
      id: (map['id'] as num?)?.toInt(),
      userId: (map['user_id'] as num?)?.toInt() ?? 0,
      subjectId: (map['subject_id'] as num?)?.toInt() ?? 0,
      chapterId: (map['chapter_id'] as num?)?.toInt() ?? 0,
      mode: QuizMode.fromDb(map['mode'] as String?),
      totalQuestions: (map['total_questions'] as num?)?.toInt() ?? 0,
      correctAnswers: (map['correct_answers'] as num?)?.toInt() ?? 0,
      scorePercentage: (map['score_percentage'] as num?)?.toDouble() ?? 0.0,
      completedAt:
          DateTime.tryParse(map['completed_at'] as String? ?? '') ??
          DateTime.now(),
      subjectName: map['subject_name'] as String?,
      chapterTitle: map['chapter_title'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'subject_id': subjectId,
      'chapter_id': chapterId,
      'mode': mode.dbValue,
      'total_questions': totalQuestions,
      'correct_answers': correctAnswers,
      'score_percentage': scorePercentage,
      'completed_at': completedAt.toIso8601String(),
    };
  }
}
