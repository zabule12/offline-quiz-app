/// Represents a student's recorded answer for one question in a [QuizAttempt].
class AttemptAnswer {
  const AttemptAnswer({
    this.id,
    required this.attemptId,
    required this.questionId,
    this.selectedOptionId,
    this.selectedAnswerText,
    required this.isCorrect,
  });

  final int? id;
  final int attemptId;
  final int questionId;
  final int? selectedOptionId;
  final String? selectedAnswerText;
  final bool isCorrect;

  factory AttemptAnswer.fromMap(Map<String, dynamic> map) {
    return AttemptAnswer(
      id: (map['id'] as num?)?.toInt(),
      attemptId: (map['attempt_id'] as num?)?.toInt() ?? 0,
      questionId: (map['question_id'] as num?)?.toInt() ?? 0,
      selectedOptionId: (map['selected_option_id'] as num?)?.toInt(),
      selectedAnswerText: map['selected_answer_text'] as String?,
      isCorrect: ((map['is_correct'] as num?)?.toInt() ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'attempt_id': attemptId,
      'question_id': questionId,
      'selected_option_id': selectedOptionId,
      'selected_answer_text': selectedAnswerText,
      'is_correct': isCorrect ? 1 : 0,
    };
  }
}
