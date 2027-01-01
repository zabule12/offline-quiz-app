import 'subject.dart';

/// Represents an academic department grouping related courses ([Subject]s).
class DepartmentCategory {
  const DepartmentCategory({
    required this.name,
    required this.shortCode,
    required this.description,
    required this.courses,
  });

  final String name;
  final String shortCode;
  final String description;
  final List<Subject> courses;

  int get courseCount => courses.length;

  int get totalQuestions =>
      courses.fold<int>(0, (sum, c) => sum + c.questionCount);

  static String shortCodeFor(String departmentName) {
    final lower = departmentName.toLowerCase();
    if (lower.contains('computer')) return 'CS';
    if (lower.contains('electrical')) return 'EE';
    if (lower.contains('math')) return 'MATH';
    if (lower.contains('physics')) return 'PHYS';
    if (lower.contains('chem')) return 'CHEM';
    if (lower.contains('business')) return 'BUS';
    return 'DEPT';
  }

  static String descriptionFor(String departmentName) {
    final lower = departmentName.toLowerCase();
    if (lower.contains('computer')) {
      return 'Software systems, algorithms, databases, and networks.';
    }
    if (lower.contains('electrical')) {
      return 'Digital circuits, signals, and embedded hardware systems.';
    }
    if (lower.contains('math')) {
      return 'Linear algebra, discrete structures, and formal reasoning.';
    }
    if (lower.contains('physics')) {
      return 'Classical mechanics, thermodynamics, and physical principles.';
    }
    if (lower.contains('business')) {
      return 'Management strategy, finance, and organizational operations.';
    }
    return 'Academic university courses and practice quizzes.';
  }

  /// Groups a flat list of courses ([Subject]s) into sorted [DepartmentCategory] items.
  static List<DepartmentCategory> groupCourses(List<Subject> courses) {
    final grouped = <String, List<Subject>>{};
    for (final course in courses) {
      grouped.putIfAbsent(course.departmentName, () => []).add(course);
    }
    return grouped.entries
        .map(
          (entry) => DepartmentCategory(
            name: entry.key,
            shortCode: shortCodeFor(entry.key),
            description: descriptionFor(entry.key),
            courses: entry.value,
          ),
        )
        .toList();
  }
}
