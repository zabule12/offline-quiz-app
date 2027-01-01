import '../models/models.dart';
import 'database_service.dart';

/// Provides offline access to academic departments with local caching.
class DepartmentService {
  DepartmentService(this._database);

  final DatabaseService _database;
  List<DepartmentModel>? _cachedDepartments;

  /// Fetches all departments from local SQLite, returning cached data when available.
  Future<List<DepartmentModel>> fetchDepartments({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedDepartments != null) {
      return _cachedDepartments!;
    }
    final list = await _database.getDepartments();
    _cachedDepartments = List.unmodifiable(list);
    return _cachedDepartments!;
  }

  void invalidateCache() {
    _cachedDepartments = null;
  }
}
