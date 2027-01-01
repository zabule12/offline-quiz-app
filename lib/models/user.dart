/// Represents the local student profile stored in the offline SQLite database.
class User {
  const User({
    this.id,
    required this.name,
    this.department = defaultDepartment,
    this.studentId,
    required this.createdAt,
  });

  static const String defaultName = 'Unnamed Student';
  static const String defaultDepartment = 'Undeclared';

  static const List<String> availableDepartments = [
    'Computer Science',
    'Electrical Engineering',
    'Mathematics',
    'Physics',
    'Chemistry',
    'Business',
    'Other',
  ];

  final int? id;
  final String name;
  final String department;
  final String? studentId;
  final DateTime createdAt;

  /// Display-safe student ID label.
  String get displayStudentId {
    final trimmed = studentId?.trim() ?? '';
    return trimmed.isEmpty ? 'Not provided' : trimmed;
  }

  /// Generates a deterministic fallback identifier when needed.
  String get profileIdentifier {
    final custom = studentId?.trim() ?? '';
    if (custom.isNotEmpty) return custom;
    final numericId = id ?? 1;
    return 'STU-${numericId.toString().padLeft(4, '0')}';
  }

  /// Validates a student display name and returns an error message, or null if valid.
  static String? validateName(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Name required';
    }
    if (trimmed.length < 2) {
      return 'Student name must be at least 2 characters.';
    }
    if (trimmed.length > 50) {
      return 'Student name must be 50 characters or fewer.';
    }
    return null;
  }

  /// Validates department selection.
  static String? validateDepartment(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty || trimmed == defaultDepartment) {
      return 'Department required';
    }
    return null;
  }

  /// Normalizes an optional student ID string (`null` when empty/blank).
  static String? normalizeStudentId(String? raw) {
    final trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  factory User.fromMap(Map<String, dynamic> map) {
    final rawStudentsName = (map['students_name'] as String?)?.trim() ?? '';
    final rawLegacyName = (map['name'] as String?)?.trim() ?? '';
    final resolvedName = rawStudentsName.isNotEmpty &&
            rawStudentsName != defaultName
        ? rawStudentsName
        : (rawLegacyName.isNotEmpty ? rawLegacyName : defaultName);

    final rawDept = (map['department_name'] as String?)?.trim() ?? '';
    final resolvedDept = rawDept.isNotEmpty ? rawDept : defaultDepartment;

    final rawStudentId = (map['student_id'] as String?)?.trim();
    final resolvedStudentId =
        (rawStudentId != null && rawStudentId.isNotEmpty) ? rawStudentId : null;

    return User(
      id: (map['id'] as num?)?.toInt(),
      name: resolvedName,
      department: resolvedDept,
      studentId: resolvedStudentId,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    final trimmedName = name.trim().isEmpty ? defaultName : name.trim();
    final trimmedDept =
        department.trim().isEmpty ? defaultDepartment : department.trim();
    return {
      if (id != null) 'id': id,
      'name': trimmedName,
      'students_name': trimmedName,
      'department_name': trimmedDept,
      'student_id': normalizeStudentId(studentId),
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Converts to the map format expected by `ProfileService.getProfile()`.
  Map<String, dynamic> toProfileMap() {
    return {
      'name': name,
      'department': department,
      'studentId': studentId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? name,
    String? department,
    String? studentId,
    bool clearStudentId = false,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      studentId: clearStudentId ? null : (studentId ?? this.studentId),
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
