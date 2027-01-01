/// Supported question formats stored in SQLite.
enum QuestionType {
  multipleChoice('multiple_choice', 'Multiple Choice'),
  trueFalse('true_false', 'True / False'),
  matching('matching', 'Matching'),
  ordering('ordering', 'Ordering'),
  fillInBlank('fill_in_blank', 'Fill in the Blank'),
  shortAnswer('short_answer', 'Short Answer');

  const QuestionType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static QuestionType fromDb(String? value) {
    return QuestionType.values.firstWhere(
      (t) => t.dbValue == value,
      orElse: () => QuestionType.multipleChoice,
    );
  }
}

/// Supported difficulty tiers for questions.
enum Difficulty {
  easy('easy', 'Easy', 1),
  medium('medium', 'Medium', 2),
  hard('hard', 'Hard', 3);

  const Difficulty(this.dbValue, this.label, this.weight);

  final String dbValue;
  final String label;
  final int weight;

  static Difficulty fromDb(String? value) {
    return Difficulty.values.firstWhere(
      (d) => d.dbValue == value,
      orElse: () => Difficulty.medium,
    );
  }
}

/// Represents a quiz question belonging to a [Chapter].
///
/// Optional local media references may be embedded using a `[media:assets/...]`
/// marker in [explanation] or [tags], or parsed via [mediaAssetPath] if present
/// in [hintText] or [questionText] without altering the SQLite schema.
class Question {
  const Question({
    this.id,
    required this.chapterId,
    required this.questionText,
    required this.questionType,
    required this.difficulty,
    this.explanation = '',
    this.hintText,
    this.tags = const [],
  });

  final int? id;
  final int chapterId;
  final String questionText;
  final QuestionType questionType;
  final Difficulty difficulty;
  final String explanation;
  final String? hintText;
  final List<String> tags;

  /// Comma-separated tag representation stored in SQLite.
  String get tagsCsv => tags.join(', ');

  /// Extracts an optional local image asset path from tags like `media:assets/images/...`.
  String? get mediaAssetPath {
    for (final tag in tags) {
      if (tag.startsWith('media:')) {
        final path = tag.substring('media:'.length).trim();
        if (path.isNotEmpty) return path;
      }
    }
    return null;
  }

  /// Displayable topic tags excluding internal media markers.
  List<String> get displayTags =>
      tags.where((t) => !t.startsWith('media:')).toList();

  static List<String> parseTags(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    return raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: (map['id'] as num?)?.toInt(),
      chapterId: (map['chapter_id'] as num?)?.toInt() ?? 0,
      questionText: (map['question_text'] as String?)?.trim() ?? '',
      questionType: QuestionType.fromDb(map['question_type'] as String?),
      difficulty: Difficulty.fromDb(map['difficulty'] as String?),
      explanation: (map['explanation'] as String?)?.trim() ?? '',
      hintText: (map['hint_text'] as String?)?.trim().isNotEmpty == true
          ? (map['hint_text'] as String).trim()
          : null,
      tags: parseTags(map['tags'] as String?),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'chapter_id': chapterId,
      'question_text': questionText.trim(),
      'question_type': questionType.dbValue,
      'difficulty': difficulty.dbValue,
      'explanation': explanation.trim(),
      'hint_text': hintText?.trim(),
      'tags': tagsCsv,
    };
  }
}
