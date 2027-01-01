import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import 'auth_service.dart';
import 'course_service.dart';
import 'database_service.dart';
import 'department_service.dart';
import 'localization_service.dart';
import 'profile_service.dart';
import 'progress_service.dart';
import 'quiz_engine.dart';
import 'srs_service.dart';
import 'sync_service.dart';

/// Application state coordinator connecting presentation screens to business
/// logic services and local SQLite persistence.
class AppController extends ChangeNotifier {
  AppController({
    required DatabaseService database,
    ProfileService? profileService,
    QuizEngine? quizEngine,
    ProgressService? progressService,
    DepartmentService? departmentService,
    CourseService? courseService,
    AuthService? authService,
    SrsService? srsService,
    SyncService? syncService,
  }) : _database = database,
       _profileService = profileService ?? ProfileService(database),
       _quizEngine = quizEngine ?? QuizEngine(database),
       _progressService = progressService ?? ProgressService(database),
       _departmentService = departmentService ?? DepartmentService(database),
       _courseService = courseService ?? CourseService(database),
       _authService = authService ?? AuthService(database),
       _srsService = srsService ?? SrsService(database),
       _syncService = syncService ?? SyncService(database);

  final DatabaseService _database;
  final ProfileService _profileService;
  final QuizEngine _quizEngine;
  final ProgressService _progressService;
  final DepartmentService _departmentService;
  final CourseService _courseService;
  final AuthService _authService;
  final SrsService _srsService;
  final SyncService _syncService;

  bool _isLoading = false;
  bool _requiresProfileSetup = true;
  String? _errorMessage;
  User? _activeUser;
  AuthAccount? _activeAccount;
  List<Subject> _subjects = const [];
  List<DepartmentModel> _departmentModels = const [];
  List<ScheduledExam> _scheduledExams = const [];
  int _dueSrsCount = 0;
  int _pendingSyncCount = 0;
  DepartmentModel? _selectedDepartment;
  CourseModel? _selectedCourse;
  ProgressSummary? _progressSummary;
  List<QuizAttempt> _history = const [];
  ThemeMode _themeMode = ThemeMode.system;
  QuizMode _defaultMode = QuizMode.study;
  TimerMode _defaultTimerMode = TimerMode.none;
  int _defaultTimerSeconds = 300;
  AppLanguage _language = AppLanguage.en;
  double _textScaleFactor = 1.0;
  bool _highContrast = false;

  bool get isLoading => _isLoading;
  bool get requiresProfileSetup => _requiresProfileSetup;
  String? get errorMessage => _errorMessage;
  User? get activeUser => _activeUser;
  AuthAccount? get activeAccount => _activeAccount;
  AuthService get authService => _authService;
  SrsService get srsService => _srsService;
  SyncService get syncService => _syncService;
  List<ScheduledExam> get scheduledExams => _scheduledExams;
  int get dueSrsCount => _dueSrsCount;
  int get pendingSyncCount => _pendingSyncCount;
  AppLanguage get language => _language;
  double get textScaleFactor => _textScaleFactor;
  bool get highContrast => _highContrast;
  String tr(String key) => LocalizationService.tr(_language, key);
  List<Subject> get subjects => _subjects;
  List<DepartmentModel> get departmentModels => _departmentModels;
  DepartmentModel? get selectedDepartment => _selectedDepartment;
  CourseModel? get selectedCourse => _selectedCourse;
  DepartmentService get departmentService => _departmentService;
  CourseService get courseService => _courseService;

  List<DepartmentCategory> get departments =>
      DepartmentCategory.groupCourses(_subjects);

  Future<List<DepartmentModel>> fetchDepartments({bool forceRefresh = false}) {
    return _departmentService.fetchDepartments(forceRefresh: forceRefresh);
  }

  Future<List<CourseModel>> fetchCourses(
    int departmentId, {
    bool forceRefresh = false,
  }) {
    return _courseService.fetchCourses(
      departmentId,
      forceRefresh: forceRefresh,
    );
  }

  void selectDepartment(DepartmentModel? department) {
    if (_selectedDepartment?.id != department?.id) {
      _selectedCourse = null;
    }
    _selectedDepartment = department;
    notifyListeners();
  }

  void selectCourse(CourseModel? course) {
    _selectedCourse = course;
    notifyListeners();
  }

  List<Subject> coursesForDepartment(String departmentName) {
    return _subjects
        .where((s) => s.departmentName == departmentName)
        .toList();
  }

  ProgressSummary? get progressSummary => _progressSummary;
  List<QuizAttempt> get history => _history;
  ThemeMode get themeMode => _themeMode;
  QuizMode get defaultMode => _defaultMode;
  TimerMode get defaultTimerMode => _defaultTimerMode;
  int get defaultTimerSeconds => _defaultTimerSeconds;
  ProfileService get profileService => _profileService;

  /// Initializes SQLite, checks local student profile, loads preferences & subjects.
  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _database.initialize();
      _themeMode = await _profileService.getThemeMode();
      _defaultMode = await _profileService.getDefaultQuizMode();
      _defaultTimerMode = await _profileService.getDefaultTimerMode();
      _defaultTimerSeconds = await _profileService.getDefaultTimerSeconds();
      _language = await _profileService.getLanguage();
      _textScaleFactor = await _profileService.getTextScaleFactor();
      _highContrast = await _profileService.getHighContrast();
      final initState = await _profileService.initializeProfile();
      _requiresProfileSetup = initState['isNew'] == true;
      await refreshAll();
    } catch (e) {
      _errorMessage = 'Failed to initialize offline storage: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reloads active profile, departments, subjects, progress analytics, and history (`user_id = 1`).
  Future<void> refreshAll() async {
    _activeUser = await _profileService.getActiveProfileUser();
    _activeAccount = await _authService.getActiveAccount();
    _requiresProfileSetup = _activeUser == null;
    _departmentService.invalidateCache();
    _courseService.invalidateCache();
    _departmentModels = await _departmentService.fetchDepartments(
      forceRefresh: true,
    );
    _subjects = await _database.getSubjects();
    _scheduledExams = await _database.getScheduledExams();
    _dueSrsCount = (await _srsService.getDueItems()).length;
    _pendingSyncCount = await _syncService.getPendingCount();
    const profileUserId = 1;
    _progressSummary = await _progressService.getProgressSummary(profileUserId);
    _history = await _progressService.getHistory(profileUserId);
    notifyListeners();
  }

  Future<List<Chapter>> getChaptersForSubject(int subjectId) {
    return _database.getChaptersBySubject(subjectId);
  }

  Future<List<String>> getTagsForChapter(int chapterId) {
    return _database.getTagsForChapter(chapterId);
  }

  Future<List<QuizQuestionItem>> loadChapterQuiz(
    int chapterId,
    QuizConfig config, {
    Random? random,
  }) {
    return _quizEngine.loadChapterQuiz(chapterId, config, random: random);
  }

  Future<List<QuizQuestionItem>> loadSubjectQuiz(
    int subjectId,
    QuizConfig config, {
    Random? random,
  }) {
    return _quizEngine.loadSubjectQuiz(subjectId, config, random: random);
  }

  Future<List<QuizQuestionItem>> loadQuestionsByType(
    QuestionType type,
    QuizConfig config, {
    Random? random,
  }) {
    return _quizEngine.loadQuestionsByType(type, config, random: random);
  }

  Future<Map<QuestionType, int>> getQuestionCountsByType() {
    return _quizEngine.getQuestionCountsByType();
  }

  Future<Map<QuestionType, int>> getQuestionCountsByTypeForChapter(
    int chapterId,
  ) {
    return _quizEngine.getQuestionCountsByTypeForChapter(chapterId);
  }

  QuestionEvaluation evaluateSingle(
    QuizQuestionItem item, {
    int? selectedOptionId,
    String? selectedAnswerText,
  }) {
    return _quizEngine.evaluateSingle(
      item,
      selectedOptionId: selectedOptionId,
      selectedAnswerText: selectedAnswerText,
    );
  }

  /// Evaluates all answers, saves the attempt with `user_id = 1`, and refreshes stats.
  Future<({QuizAttempt attempt, QuizEvaluationResult evaluation})> submitQuiz({
    required int subjectId,
    required int chapterId,
    required QuizConfig config,
    required List<QuizQuestionItem> items,
    required Map<int, StudentDraftAnswer> answers,
    required Duration timeTaken,
  }) async {
    const userId = 1;

    final evaluation = _quizEngine.evaluateAttempt(
      items: items,
      answers: answers,
      timeTaken: timeTaken,
    );

    final attempt = await _progressService.recordAttempt(
      userId: userId,
      subjectId: subjectId,
      chapterId: chapterId,
      mode: config.mode,
      evaluation: evaluation,
    );

    await _srsService.recordEvaluation(evaluation);
    await _syncService.queueChange(
      entityType: 'attempt',
      entityId: '${attempt.id ?? DateTime.now().millisecondsSinceEpoch}',
      operation: 'create',
      payload: attempt.toMap(),
    );

    await refreshAll();
    return (attempt: attempt, evaluation: evaluation);
  }

  Future<List<AttemptAnswerDetail>> getAttemptReview(int attemptId) {
    return _progressService.getAttemptReview(attemptId);
  }

  /// Saves the single-device student profile and activates HomeScreen.
  Future<bool> saveProfile({
    required String name,
    required String department,
    String? studentId,
  }) async {
    final ok = await _profileService.saveProfile(
      name: name,
      department: department,
      studentId: studentId,
    );
    if (ok) {
      _requiresProfileSetup = false;
      await refreshAll();
    }
    return ok;
  }

  /// Resets the student profile and all quiz progress, returning to first-launch state.
  Future<void> resetProfile() async {
    await _profileService.resetProfile();
    _activeUser = null;
    _requiresProfileSetup = true;
    await refreshAll();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _profileService.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setDefaultPreferences({
    QuizMode? mode,
    TimerMode? timerMode,
    int? timerSeconds,
  }) async {
    if (mode != null) {
      _defaultMode = mode;
      await _profileService.setDefaultQuizMode(mode);
    }
    if (timerMode != null) {
      _defaultTimerMode = timerMode;
      await _profileService.setDefaultTimerMode(timerMode);
    }
    if (timerSeconds != null) {
      _defaultTimerSeconds = timerSeconds;
      await _profileService.setDefaultTimerSeconds(timerSeconds);
    }
    notifyListeners();
  }

  Future<String> exportBackup() => _database.exportDatabaseBackup();

  Future<List<BackupFileInfo>> listBackups() => _database.listBackupFiles();

  Future<void> restoreBackup(String path) async {
    await _database.restoreDatabaseBackup(path);
    await refreshAll();
  }

  Future<void> resetSeedData() async {
    await _database.resetToSeedData();
    await refreshAll();
  }

  // --- Accounts & Role-Based Access ---

  Future<void> syncAccountChanged() => refreshAll();

  // --- Content Authoring CRUD (Subjects, Chapters, Questions) ---

  Future<List<Question>> getQuestionsForChapter(int chapterId) =>
      _database.getQuestionsByChapter(chapterId);

  Future<List<Option>> getOptionsForQuestion(int questionId) =>
      _database.getOptionsForQuestion(questionId);

  Future<Subject> createSubject(Subject subject) async {
    final created = await _database.createSubject(subject);
    await _syncService.queueChange(
      entityType: 'subject',
      entityId: '${created.id}',
      operation: 'create',
      payload: created.toMap(),
    );
    await refreshAll();
    return created;
  }

  Future<void> updateSubject(Subject subject) async {
    await _database.updateSubject(subject);
    await _syncService.queueChange(
      entityType: 'subject',
      entityId: '${subject.id}',
      operation: 'update',
      payload: subject.toMap(),
    );
    await refreshAll();
  }

  Future<void> deleteSubject(int id) async {
    await _database.deleteSubject(id);
    await _syncService.queueChange(
      entityType: 'subject',
      entityId: '$id',
      operation: 'delete',
      payload: {'id': id},
    );
    await refreshAll();
  }

  Future<Chapter> createChapter(Chapter chapter) async {
    final created = await _database.createChapter(chapter);
    await _syncService.queueChange(
      entityType: 'chapter',
      entityId: '${created.id}',
      operation: 'create',
      payload: created.toMap(),
    );
    await refreshAll();
    return created;
  }

  Future<void> updateChapter(Chapter chapter) async {
    await _database.updateChapter(chapter);
    await _syncService.queueChange(
      entityType: 'chapter',
      entityId: '${chapter.id}',
      operation: 'update',
      payload: chapter.toMap(),
    );
    await refreshAll();
  }

  Future<void> deleteChapter(int id) async {
    await _database.deleteChapter(id);
    await _syncService.queueChange(
      entityType: 'chapter',
      entityId: '$id',
      operation: 'delete',
      payload: {'id': id},
    );
    await refreshAll();
  }

  Future<Question> createQuestion(
    Question question,
    List<Option> options,
  ) async {
    final created = await _database.createQuestion(question, options);
    await _syncService.queueChange(
      entityType: 'question',
      entityId: '${created.id}',
      operation: 'create',
      payload: created.toMap(),
    );
    await refreshAll();
    return created;
  }

  Future<void> updateQuestion(
    Question question,
    List<Option> options,
  ) async {
    await _database.updateQuestion(question, options);
    await _syncService.queueChange(
      entityType: 'question',
      entityId: '${question.id}',
      operation: 'update',
      payload: question.toMap(),
    );
    await refreshAll();
  }

  Future<void> deleteQuestion(int id) async {
    await _database.deleteQuestion(id);
    await _syncService.queueChange(
      entityType: 'question',
      entityId: '$id',
      operation: 'delete',
      payload: {'id': id},
    );
    await refreshAll();
  }

  // --- Scheduled Timed Exams ---

  Future<ScheduledExam> addScheduledExam(ScheduledExam exam) async {
    final created = await _database.createScheduledExam(exam);
    await _syncService.queueChange(
      entityType: 'exam',
      entityId: '${created.id}',
      operation: 'create',
      payload: created.toMap(),
    );
    await refreshAll();
    return created;
  }

  Future<void> toggleExamCompleted(ScheduledExam exam) async {
    await _database.updateScheduledExam(
      exam.copyWith(isCompleted: !exam.isCompleted),
    );
    await refreshAll();
  }

  Future<void> deleteScheduledExam(int id) async {
    await _database.deleteScheduledExam(id);
    await refreshAll();
  }

  // --- SRS Weak-Spot Loader ---

  Future<List<QuizQuestionItem>> loadDueSrsQuestions({
    QuestionType? typeFilter,
  }) async {
    final dueRecords = await _srsService.getDueItems();
    if (dueRecords.isEmpty) return const [];
    final dueIds = dueRecords.map((r) => r.questionId).toSet();
    final chapters = await _database.getAllChapters();
    final items = <QuizQuestionItem>[];
    for (final ch in chapters) {
      if (ch.id == null) continue;
      final qs = await _database.getQuestionsByChapter(ch.id!);
      for (final q in qs) {
        if (!dueIds.contains(q.id)) continue;
        if (typeFilter != null && q.questionType != typeFilter) continue;
        final opts = await _database.getOptionsForQuestion(q.id!);
        items.add(
          QuizQuestionItem(
            question: q,
            options: opts,
            displayOptions: opts,
          ),
        );
      }
    }
    return items;
  }

  // --- Accessibility & Localization ---

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    await _profileService.setLanguage(lang);
    notifyListeners();
  }

  Future<void> setTextScaleFactor(double scale) async {
    _textScaleFactor = scale.clamp(0.85, 1.4);
    await _profileService.setTextScaleFactor(_textScaleFactor);
    notifyListeners();
  }

  Future<void> setHighContrast(bool enabled) async {
    _highContrast = enabled;
    await _profileService.setHighContrast(enabled);
    notifyListeners();
  }

  // --- Sync, Integrity & Reports ---

  Future<String> checkDatabaseIntegrity() => _database.checkDatabaseIntegrity();

  Future<String> exportChecksummedJsonBackup() =>
      _syncService.exportChecksummedJsonBackup();

  Future<void> importChecksummedJsonBackup(String path) async {
    await _syncService.importChecksummedJsonBackup(path);
    await refreshAll();
  }

  Future<String> exportProgressReportCsv() =>
      _syncService.exportProgressReportCsv(
        user: _activeUser,
        summary: _progressSummary,
        history: _history,
      );

  Future<int> simulateCloudSync() async {
    final count = await _syncService.simulateCloudSync();
    await refreshAll();
    return count;
  }
}
