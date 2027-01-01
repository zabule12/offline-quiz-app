import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'localization_service.dart';
import 'database_service.dart';

/// Manages the single local student profile (`id = 1`) in SQLite and user
/// preferences in SharedPreferences with zero network dependency.
class ProfileService {
  ProfileService(this._database, {SharedPreferences? preferences})
      : _prefs = preferences;

  final DatabaseService _database;
  SharedPreferences? _prefs;

  static const _keyActiveUserId = 'active_user_id';
  static const _keyThemeMode = 'theme_mode';
  static const _keyDefaultQuizMode = 'default_quiz_mode';
  static const _keyDefaultTimerMode = 'default_timer_mode';
  static const _keyDefaultTimerSeconds = 'default_timer_seconds';
  static const _keyLanguage = 'app_language';
  static const _keyTextScale = 'text_scale_factor';
  static const _keyHighContrast = 'high_contrast_mode';

  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static bool _isPlaceholderProfile(User user) {
    return user.name == User.defaultName &&
        user.department == User.defaultDepartment &&
        user.studentId == null;
  }

  /// Checks whether a local student profile exists in SQLite.
  ///
  /// Returns:
  /// - `{'isNew': true, 'showSetup': true}` when no profile is configured.
  /// - `{'isNew': false, 'userData': {'name', 'department', 'studentId', 'createdAt'}, 'showSetup': false}`
  ///   when a profile exists.
  Future<Map<String, dynamic>> initializeProfile() async {
    try {
      final profile = await getProfile();
      if (profile == null) {
        return {'isNew': true, 'showSetup': true};
      }
      return {
        'isNew': false,
        'userData': profile,
        'showSetup': false,
      };
    } catch (_) {
      // Fall back safely to setup/defaults if profile data was corrupted.
      return {'isNew': true, 'showSetup': true};
    }
  }

  /// Persists the single-device student profile (`id = 1`) in SQLite.
  ///
  /// Validates [name] and [department]; returns `false` if validation fails
  /// without mutating stored data.
  Future<bool> saveProfile({
    required String name,
    required String department,
    String? studentId,
  }) async {
    if (User.validateName(name) != null ||
        User.validateDepartment(department) != null) {
      return false;
    }

    try {
      final saved = await _database.savePrimaryProfile(
        name: name,
        department: department,
        studentId: studentId,
      );
      final prefs = await _preferences;
      await prefs.setInt(_keyActiveUserId, saved.id ?? 1);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Retrieves the stored student profile map (`name`, `department`, `studentId`, `createdAt`)
  /// or `null` if no profile exists yet.
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final user = await _database.getPrimaryProfile();
      if (user == null || _isPlaceholderProfile(user)) {
        return null;
      }
      return user.toProfileMap();
    } catch (_) {
      return null;
    }
  }

  /// Updates a single validated profile field (`name`, `department`, `studentId`).
  Future<Map<String, dynamic>?> updateProfileField(
    String field,
    dynamic value,
  ) async {
    final updated = await _database.updatePrimaryProfileField(field, value);
    return updated?.toProfileMap();
  }

  /// Clears profile data and all tied quiz history/progress, restoring first-launch state.
  Future<void> resetProfile() async {
    await _database.clearProfileAndProgress();
    final prefs = await _preferences;
    await prefs.remove(_keyActiveUserId);
  }

  /// Returns the active [User] model for UI presentation (or `null` if unconfigured).
  Future<User?> getActiveProfileUser() async {
    try {
      final user = await _database.getPrimaryProfile();
      if (user == null || _isPlaceholderProfile(user)) {
        return null;
      }
      return user;
    } catch (_) {
      return null;
    }
  }

  /// Returns the active [User] for quiz attempts (`user_id = 1`).
  Future<User> getActiveUser() async {
    final user = await _database.getPrimaryProfile();
    if (user != null) return user;
    return User(
      id: 1,
      name: User.defaultName,
      department: User.defaultDepartment,
      createdAt: DateTime.now(),
    );
  }

  Future<ThemeMode> getThemeMode() async {
    final prefs = await _preferences;
    final raw = prefs.getString(_keyThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await _preferences;
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_keyThemeMode, value);
  }

  Future<QuizMode> getDefaultQuizMode() async {
    final prefs = await _preferences;
    return QuizMode.fromDb(prefs.getString(_keyDefaultQuizMode));
  }

  Future<void> setDefaultQuizMode(QuizMode mode) async {
    final prefs = await _preferences;
    await prefs.setString(_keyDefaultQuizMode, mode.dbValue);
  }

  Future<TimerMode> getDefaultTimerMode() async {
    final prefs = await _preferences;
    final idx = prefs.getInt(_keyDefaultTimerMode) ?? 0;
    if (idx >= 0 && idx < TimerMode.values.length) {
      return TimerMode.values[idx];
    }
    return TimerMode.none;
  }

  Future<void> setDefaultTimerMode(TimerMode mode) async {
    final prefs = await _preferences;
    await prefs.setInt(_keyDefaultTimerMode, mode.index);
  }

  Future<int> getDefaultTimerSeconds() async {
    final prefs = await _preferences;
    return prefs.getInt(_keyDefaultTimerSeconds) ?? 300;
  }

  Future<void> setDefaultTimerSeconds(int seconds) async {
    final prefs = await _preferences;
    await prefs.setInt(_keyDefaultTimerSeconds, seconds);
  }

  Future<AppLanguage> getLanguage() async {
    final prefs = await _preferences;
    return AppLanguage.fromCode(prefs.getString(_keyLanguage));
  }

  Future<void> setLanguage(AppLanguage language) async {
    final prefs = await _preferences;
    await prefs.setString(_keyLanguage, language.code);
  }

  Future<double> getTextScaleFactor() async {
    final prefs = await _preferences;
    return prefs.getDouble(_keyTextScale) ?? 1.0;
  }

  Future<void> setTextScaleFactor(double scale) async {
    final prefs = await _preferences;
    await prefs.setDouble(_keyTextScale, scale.clamp(0.85, 1.4));
  }

  Future<bool> getHighContrast() async {
    final prefs = await _preferences;
    return prefs.getBool(_keyHighContrast) ?? false;
  }

  Future<void> setHighContrast(bool enabled) async {
    final prefs = await _preferences;
    await prefs.setBool(_keyHighContrast, enabled);
  }
}
