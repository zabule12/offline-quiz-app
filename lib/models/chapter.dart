/// Represents a chapter or topic belonging to a [Subject].
class Chapter {
  const Chapter({
    this.id,
    required this.subjectId,
    required this.title,
    this.description = '',
    this.questionCount = 0,
  });

  final int? id;
  final int subjectId;
  final String title;
  final String description;

  /// Optional aggregated question count for chapter cards.
  final int questionCount;

  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      id: (map['id'] as num?)?.toInt(),
      subjectId: (map['subject_id'] as num?)?.toInt() ?? 0,
      title: (map['title'] as String?)?.trim().isNotEmpty == true
          ? (map['title'] as String).trim()
          : 'Untitled Chapter',
      description: (map['description'] as String?)?.trim() ?? '',
      questionCount: (map['question_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'subject_id': subjectId,
      'title': title.trim(),
      'description': description.trim(),
    };
  }

  Chapter copyWith({
    int? id,
    int? subjectId,
    String? title,
    String? description,
    int? questionCount,
  }) {
    return Chapter(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      description: description ?? this.description,
      questionCount: questionCount ?? this.questionCount,
    );
  }
}
