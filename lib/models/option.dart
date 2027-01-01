/// Represents an option or canonical answer entry for a [Question].
///
/// For `multiple_choice` and `true_false`, `isCorrect` indicates the right option.
/// For `matching`, `optionText` uses `"Left => Right"` with `isCorrect = true`.
/// For `ordering`, rows sorted by `id` represent the canonical step sequence.
/// For `fill_in_blank`, rows with `isCorrect = true` represent accepted answers.
class Option {
  const Option({
    this.id,
    required this.questionId,
    required this.optionText,
    required this.isCorrect,
  });

  final int? id;
  final int questionId;
  final String optionText;
  final bool isCorrect;

  /// Parses a matching pair `"Left => Right"` into a `(left, right)` record.
  (String left, String right)? get matchingPair {
    final idx = optionText.indexOf('=>');
    if (idx <= 0) return null;
    final left = optionText.substring(0, idx).trim();
    final right = optionText.substring(idx + 2).trim();
    if (left.isEmpty || right.isEmpty) return null;
    return (left, right);
  }

  factory Option.fromMap(Map<String, dynamic> map) {
    return Option(
      id: (map['id'] as num?)?.toInt(),
      questionId: (map['question_id'] as num?)?.toInt() ?? 0,
      optionText: (map['option_text'] as String?)?.trim() ?? '',
      isCorrect: ((map['is_correct'] as num?)?.toInt() ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'question_id': questionId,
      'option_text': optionText.trim(),
      'is_correct': isCorrect ? 1 : 0,
    };
  }
}
