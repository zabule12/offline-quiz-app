import 'subject.dart';

/// Represents an academic course stored in SQLite (`Courses` table)
/// belonging to a [DepartmentModel] and linked to a [Subject] for chapters/quizzes.
class CourseModel {
  const CourseModel({
    required this.id,
    required this.name,
    required this.code,
    this.description = '',
    required this.departmentId,
    this.subjectId,
    this.departmentName = '',
    this.chapterCount = 0,
    this.questionCount = 0,
    this.credits = 3,
  });

  final int id;
  final String name;
  final String code;
  final String description;
  final int departmentId;
  final int? subjectId;
  final String departmentName;
  final int chapterCount;
  final int questionCount;
  final int credits;

  /// Adapts this course into a [Subject] instance for chapter & quiz screens.
  Subject toSubject() {
    return Subject(
      id: subjectId ?? id,
      name: name,
      departmentName:
          departmentName.isNotEmpty ? departmentName : 'Academic Department',
      courseCode: code,
      credits: credits,
      description: description,
      chapterCount: chapterCount,
      questionCount: questionCount,
    );
  }

  factory CourseModel.fromMap(Map<String, dynamic> map) {
    return CourseModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? (map['name'] as String).trim()
          : 'Untitled Course',
      code: (map['code'] as String?)?.trim() ?? '',
      description: (map['description'] as String?)?.trim() ?? '',
      departmentId: (map['department_id'] as num?)?.toInt() ?? 0,
      subjectId: (map['subject_id'] as num?)?.toInt(),
      departmentName: (map['department_name'] as String?)?.trim() ?? '',
      chapterCount: (map['chapter_count'] as num?)?.toInt() ?? 0,
      questionCount: (map['question_count'] as num?)?.toInt() ?? 0,
      credits: (map['credits'] as num?)?.toInt() ?? 3,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'code': code.trim(),
      'description': description.trim(),
      'department_id': departmentId,
      if (subjectId != null) 'subject_id': subjectId,
    };
  }
}
