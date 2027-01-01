/// Represents an academic department stored in SQLite (`Departments` table).
class DepartmentModel {
  const DepartmentModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.courseCount,
    this.description = '',
  });

  final int id;
  final String name;
  final String iconName;
  final int courseCount;
  final String description;

  String get shortCode {
    final lower = name.toLowerCase();
    if (lower.contains('computer')) return 'CS';
    if (lower.contains('management')) return 'MGT';
    if (lower.contains('accounting')) return 'ACC';
    if (lower.contains('engineering')) return 'ENG';
    if (lower.contains('math')) return 'MATH';
    if (lower.contains('physics')) return 'PHYS';
    if (lower.contains('business')) return 'BUS';
    return 'DEPT';
  }

  factory DepartmentModel.fromMap(Map<String, dynamic> map) {
    return DepartmentModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? (map['name'] as String).trim()
          : 'General',
      iconName: (map['icon_name'] as String?)?.trim() ?? 'school',
      courseCount: (map['course_count'] as num?)?.toInt() ?? 0,
      description: (map['description'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name.trim(),
      'icon_name': iconName.trim(),
      'course_count': courseCount,
    };
  }

  DepartmentModel copyWith({
    int? id,
    String? name,
    String? iconName,
    int? courseCount,
    String? description,
  }) {
    return DepartmentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      courseCount: courseCount ?? this.courseCount,
      description: description ?? this.description,
    );
  }
}
