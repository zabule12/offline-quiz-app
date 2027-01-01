import 'question.dart';

/// Represents a locally scheduled timed exam session for a course chapter.
class ScheduledExam {
  const ScheduledExam({
    this.id,
    required this.subjectId,
    required this.chapterId,
    required this.title,
    this.questionType,
    required this.durationSeconds,
    this.perQuestionTimer = false,
    required this.examDate,
    this.isCompleted = false,
    required this.createdAt,
  });

  final int? id;
  final int subjectId;
  final int chapterId;
  final String title;
  final QuestionType? questionType;
  final int durationSeconds;
  final bool perQuestionTimer;
  final DateTime examDate;
  final bool isCompleted;
  final DateTime createdAt;

  /// Number of calendar days remaining until [examDate].
  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(examDate.year, examDate.month, examDate.day);
    final diff = target.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  factory ScheduledExam.fromMap(Map<String, dynamic> map) {
    final rawType = map['question_type'] as String?;
    return ScheduledExam(
      id: (map['id'] as num?)?.toInt(),
      subjectId: (map['subject_id'] as num?)?.toInt() ?? 0,
      chapterId: (map['chapter_id'] as num?)?.toInt() ?? 0,
      title: (map['title'] as String?)?.trim() ?? 'Scheduled Exam',
      questionType: (rawType != null && rawType.isNotEmpty)
          ? QuestionType.fromDb(rawType)
          : null,
      durationSeconds: (map['duration_seconds'] as num?)?.toInt() ?? 600,
      perQuestionTimer: (map['per_question_timer'] as num?)?.toInt() == 1,
      examDate:
          DateTime.tryParse(map['exam_date'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 7)),
      isCompleted: (map['is_completed'] as num?)?.toInt() == 1,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'subject_id': subjectId,
      'chapter_id': chapterId,
      'title': title.trim(),
      'question_type': questionType?.dbValue,
      'duration_seconds': durationSeconds,
      'per_question_timer': perQuestionTimer ? 1 : 0,
      'exam_date': examDate.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ScheduledExam copyWith({bool? isCompleted}) {
    return ScheduledExam(
      id: id,
      subjectId: subjectId,
      chapterId: chapterId,
      title: title,
      questionType: questionType,
      durationSeconds: durationSeconds,
      perQuestionTimer: perQuestionTimer,
      examDate: examDate,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }
}
