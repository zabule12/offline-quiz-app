import '../models/models.dart';
import 'database_service.dart';

/// Provides offline access to department-filtered courses with local caching.
class CourseService {
  CourseService(this._database);

  final DatabaseService _database;
  final Map<int, List<CourseModel>> _cachedByDepartment = {};

  /// Fetches courses belonging to [departmentId] from local SQLite.
  Future<List<CourseModel>> fetchCourses(
    int departmentId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedByDepartment.containsKey(departmentId)) {
      return _cachedByDepartment[departmentId]!;
    }
    final list = await _database.getCoursesByDepartment(departmentId);
    _cachedByDepartment[departmentId] = List.unmodifiable(list);
    return _cachedByDepartment[departmentId]!;
  }

  void invalidateCache() {
    _cachedByDepartment.clear();
  }
}
