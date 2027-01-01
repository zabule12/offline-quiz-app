/// Represents an academic course/subject (e.g., CS-301 Software Engineering).
class Subject {
  const Subject({
    this.id,
    required this.name,
    this.departmentName = 'Computer Science',
    this.courseCode = '',
    this.credits = 3,
    this.description = '',
    this.chapterCount = 0,
    this.questionCount = 0,
  });

  final int? id;
  final String name;
  final String departmentName;
  final String courseCode;
  final int credits;
  final String description;

  /// Optional aggregated counts loaded for overview screens.
  final int chapterCount;
  final int questionCount;

  String get displayCode =>
      courseCode.trim().isNotEmpty ? courseCode.trim() : 'CRS-${id ?? 100}';

  factory Subject.fromMap(Map<String, dynamic> map) {
    final rawDept = (map['department_name'] as String?)?.trim() ?? '';
    final rawCode = (map['course_code'] as String?)?.trim() ?? '';
    return Subject(
      id: (map['id'] as num?)?.toInt(),
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? (map['name'] as String).trim()
          : 'Untitled Course',
      departmentName: rawDept.isNotEmpty ? rawDept : 'Computer Science',
      courseCode: rawCode,
      credits: (map['credits'] as num?)?.toInt() ?? 3,
      description: (map['description'] as String?)?.trim() ?? '',
      chapterCount: (map['chapter_count'] as num?)?.toInt() ?? 0,
      questionCount: (map['question_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name.trim(),
      'department_name': departmentName.trim(),
      'course_code': courseCode.trim(),
      'credits': credits,
      'description': description.trim(),
    };
  }

  Subject copyWith({
    int? id,
    String? name,
    String? departmentName,
    String? courseCode,
    int? credits,
    String? description,
    int? chapterCount,
    int? questionCount,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      departmentName: departmentName ?? this.departmentName,
      courseCode: courseCode ?? this.courseCode,
      credits: credits ?? this.credits,
      description: description ?? this.description,
      chapterCount: chapterCount ?? this.chapterCount,
      questionCount: questionCount ?? this.questionCount,
    );
  }
}
