import 'dart:convert';

import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/services/services.dart';

/// In-memory [DatabaseService] seeded from [kUniversitySeedSubjects] for tests.
class FakeDatabaseService implements DatabaseService {
  FakeDatabaseService({this.seedDefaultProfile = false});

  final bool seedDefaultProfile;
  final List<User> _users = [];
  final List<DepartmentModel> _departments = [];
  final List<CourseModel> _courses = [];
  final List<Subject> _subjects = [];
  final List<Chapter> _chapters = [];
  final List<Question> _questions = [];
  final List<Option> _options = [];
  final List<QuizAttempt> _attempts = [];
  final List<AttemptAnswer> _answers = [];
  final List<AuthAccount> _accounts = [];
  final List<ScheduledExam> _scheduledExams = [];
  final List<SyncQueueItem> _syncQueue = [];
  final Map<int, QuestionSrs> _srs = {};

  int _nextUserId = 1;
  int _nextAttemptId = 1;
  int _nextAccountId = 1;
  int _nextExamId = 1;
  int _nextSyncId = 1;

  @override
  Future<void> initialize() async {
    if (_subjects.isNotEmpty) return;
    if (seedDefaultProfile) {
      _users.add(
        User(
          id: 1,
          name: 'Alex Morgan',
          department: 'Computer Science',
          studentId: 'CS-2026-001',
          createdAt: DateTime(2026, 12, 1),
        ),
      );
      _nextUserId = 2;
    }

    int subId = 1;
    int chapId = 1;
    int qId = 1;
    int optId = 1;

    for (final s in kUniversitySeedSubjects) {
      final currentSubId = subId++;
      int subQuestionCount = 0;
      for (final c in s.chapters) {
        final currentChapId = chapId++;
        for (final q in c.questions) {
          final currentQId = qId++;
          _questions.add(
            Question(
              id: currentQId,
              chapterId: currentChapId,
              questionText: q.text,
              questionType: QuestionType.fromDb(q.type),
              difficulty: Difficulty.fromDb(q.difficulty),
              explanation: q.explanation,
              hintText: q.hint,
              tags: q.tags,
            ),
          );
          for (final o in q.options) {
            _options.add(
              Option(
                id: optId++,
                questionId: currentQId,
                optionText: o.text,
                isCorrect: o.isCorrect,
              ),
            );
          }
        }
        subQuestionCount += c.questions.length;
        _chapters.add(
          Chapter(
            id: currentChapId,
            subjectId: currentSubId,
            title: c.title,
            description: c.description,
            questionCount: c.questions.length,
          ),
        );
      }
      _subjects.add(
        Subject(
          id: currentSubId,
          name: s.name,
          departmentName: s.departmentName,
          courseCode: s.courseCode,
          credits: s.credits,
          description: s.description,
          chapterCount: s.chapters.length,
          questionCount: subQuestionCount,
        ),
      );
    }

    int deptId = 1;
    int courseId = 1;
    final subjectMap = {for (final s in _subjects) s.name: s};
    for (final d in kSeedDepartments) {
      final currentDeptId = deptId++;
      _departments.add(
        DepartmentModel(
          id: currentDeptId,
          name: d.name,
          iconName: d.iconName,
          courseCount: d.courseNames.length,
          description: d.description,
        ),
      );
      for (final cName in d.courseNames) {
        final subj = subjectMap[cName];
        if (subj == null) continue;
        _courses.add(
          CourseModel(
            id: courseId++,
            name: subj.name,
            code: subj.courseCode,
            description: subj.description,
            departmentId: currentDeptId,
            subjectId: subj.id,
            departmentName: d.name,
            chapterCount: subj.chapterCount,
            questionCount: subj.questionCount,
            credits: subj.credits,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {}

  @override
  Future<String> getDatabasePath() async => '/memory/offline_quiz_app.db';

  @override
  Future<List<User>> getUsers() async => List.unmodifiable(_users);

  @override
  Future<User?> getUserById(int id) async {
    for (final u in _users) {
      if (u.id == id) return u;
    }
    return null;
  }

  @override
  Future<User> createUser(String name) async {
    final err = User.validateName(name);
    if (err != null) throw ArgumentError(err);
    final user = User(
      id: _nextUserId++,
      name: name.trim(),
      createdAt: DateTime.now(),
    );
    _users.add(user);
    return user;
  }

  @override
  Future<void> updateUser(User user) async {
    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx != -1) _users[idx] = user;
  }

  @override
  Future<User?> getPrimaryProfile() async {
    for (final u in _users) {
      if (u.id == 1) return u;
    }
    return _users.isNotEmpty ? _users.first : null;
  }

  @override
  Future<User> savePrimaryProfile({
    required String name,
    required String department,
    String? studentId,
  }) async {
    final nameErr = User.validateName(name);
    if (nameErr != null) throw ArgumentError(nameErr);
    final deptErr = User.validateDepartment(department);
    if (deptErr != null) throw ArgumentError(deptErr);

    final trimmedName = name.trim();
    final trimmedDept = department.trim();
    final normalizedId = User.normalizeStudentId(studentId);

    // Clear duplicate studentId from any non-primary legacy row.
    if (normalizedId != null) {
      for (int i = 0; i < _users.length; i++) {
        if (_users[i].id != 1 && _users[i].studentId == normalizedId) {
          _users[i] = _users[i].copyWith(clearStudentId: true);
        }
      }
    }

    final idx = _users.indexWhere((u) => u.id == 1);
    if (idx == -1) {
      final created = User(
        id: 1,
        name: trimmedName,
        department: trimmedDept,
        studentId: normalizedId,
        createdAt: DateTime.now(),
      );
      _users.add(created);
      return created;
    } else {
      final updated = _users[idx].copyWith(
        id: 1,
        name: trimmedName,
        department: trimmedDept,
        studentId: normalizedId,
        clearStudentId: normalizedId == null,
      );
      _users[idx] = updated;
      return updated;
    }
  }

  @override
  Future<User?> updatePrimaryProfileField(String field, dynamic value) async {
    const allowed = {
      'name',
      'students_name',
      'department',
      'department_name',
      'studentId',
      'student_id',
    };
    if (!allowed.contains(field.trim())) {
      throw ArgumentError('Invalid profile field: $field');
    }
    final existing = await getPrimaryProfile();
    if (existing == null) return null;
    final strVal = value?.toString();
    var nextName = existing.name;
    var nextDept = existing.department;
    var nextId = existing.studentId;
    if (field == 'name' || field == 'students_name') {
      final err = User.validateName(strVal);
      if (err != null) throw ArgumentError(err);
      nextName = strVal!.trim();
    } else if (field == 'department' || field == 'department_name') {
      final err = User.validateDepartment(strVal);
      if (err != null) throw ArgumentError(err);
      nextDept = strVal!.trim();
    } else {
      nextId = User.normalizeStudentId(strVal);
    }
    return savePrimaryProfile(
      name: nextName,
      department: nextDept,
      studentId: nextId,
    );
  }

  @override
  Future<void> clearProfileAndProgress() async {
    _answers.clear();
    _attempts.clear();
    _users.clear();
  }

  @override
  Future<List<DepartmentModel>> getDepartments() async =>
      List.unmodifiable(_departments);

  @override
  Future<List<CourseModel>> getCoursesByDepartment(int departmentId) async =>
      _courses.where((c) => c.departmentId == departmentId).toList();

  @override
  Future<List<Subject>> getSubjects({String? query}) async {
    final q = query?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return List.unmodifiable(_subjects);
    return _subjects
        .where(
          (s) =>
              s.name.toLowerCase().contains(q) ||
              s.description.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Future<Subject?> getSubjectById(int id) async {
    for (final s in _subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<List<Chapter>> getChaptersBySubject(int subjectId) async {
    return _chapters.where((c) => c.subjectId == subjectId).toList();
  }

  @override
  Future<List<Chapter>> getAllChapters() async => List.unmodifiable(_chapters);

  @override
  Future<Chapter?> getChapterById(int id) async {
    for (final c in _chapters) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Future<List<Question>> getQuestionsByChapter(int chapterId) async {
    return _questions.where((q) => q.chapterId == chapterId).toList();
  }

  @override
  Future<List<Question>> getQuestionsBySubject(int subjectId) async {
    final chapterIds = _chapters
        .where((c) => c.subjectId == subjectId)
        .map((c) => c.id)
        .toSet();
    return _questions.where((q) => chapterIds.contains(q.chapterId)).toList();
  }

  @override
  Future<List<Question>> getQuestionsByType(QuestionType type) async {
    return _questions.where((q) => q.questionType == type).toList();
  }

  @override
  Future<Map<QuestionType, int>> getQuestionCountsByType() async {
    final counts = <QuestionType, int>{};
    for (final q in _questions) {
      counts[q.questionType] = (counts[q.questionType] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Future<Map<QuestionType, int>> getQuestionCountsByTypeForChapter(
    int chapterId,
  ) async {
    final counts = <QuestionType, int>{};
    for (final q in _questions) {
      if (q.chapterId == chapterId) {
        counts[q.questionType] = (counts[q.questionType] ?? 0) + 1;
      }
    }
    return counts;
  }

  @override
  Future<List<Option>> getOptionsForQuestion(int questionId) async {
    return _options.where((o) => o.questionId == questionId).toList();
  }

  @override
  Future<Map<int, List<Option>>> getOptionsForQuestions(
    List<int> questionIds,
  ) async {
    final idSet = questionIds.toSet();
    final map = <int, List<Option>>{};
    for (final o in _options) {
      if (idSet.contains(o.questionId)) {
        map.putIfAbsent(o.questionId, () => []).add(o);
      }
    }
    return map;
  }

  @override
  Future<List<String>> getTagsForChapter(int chapterId) async {
    final tags = <String>{};
    for (final q in await getQuestionsByChapter(chapterId)) {
      tags.addAll(q.displayTags);
    }
    return tags.toList()..sort();
  }

  @override
  Future<List<String>> getTagsForSubject(int subjectId) async {
    final tags = <String>{};
    for (final q in await getQuestionsBySubject(subjectId)) {
      tags.addAll(q.displayTags);
    }
    return tags.toList()..sort();
  }

  @override
  Future<int> saveQuizAttempt(
    QuizAttempt attempt,
    List<AttemptAnswer> answers,
  ) async {
    final id = _nextAttemptId++;
    final subject = await getSubjectById(attempt.subjectId);
    final chapter = await getChapterById(attempt.chapterId);
    _attempts.insert(
      0,
      QuizAttempt(
        id: id,
        userId: attempt.userId,
        subjectId: attempt.subjectId,
        chapterId: attempt.chapterId,
        mode: attempt.mode,
        totalQuestions: attempt.totalQuestions,
        correctAnswers: attempt.correctAnswers,
        scorePercentage: attempt.scorePercentage,
        completedAt: attempt.completedAt,
        subjectName: subject?.name,
        chapterTitle: chapter?.title,
      ),
    );
    for (final a in answers) {
      _answers.add(
        AttemptAnswer(
          id: _answers.length + 1,
          attemptId: id,
          questionId: a.questionId,
          selectedOptionId: a.selectedOptionId,
          selectedAnswerText: a.selectedAnswerText,
          isCorrect: a.isCorrect,
        ),
      );
    }
    return id;
  }

  @override
  Future<List<QuizAttempt>> getQuizAttempts({
    int? userId,
    int? subjectId,
  }) async {
    return _attempts.where((a) {
      if (userId != null && a.userId != userId) return false;
      if (subjectId != null && a.subjectId != subjectId) return false;
      return true;
    }).toList();
  }

  @override
  Future<List<AttemptAnswerDetail>> getAttemptAnswerDetails(
    int attemptId,
  ) async {
    final matching = _answers.where((a) => a.attemptId == attemptId).toList();
    final result = <AttemptAnswerDetail>[];
    for (final ans in matching) {
      final q = _questions.firstWhere((e) => e.id == ans.questionId);
      final opts = _options.where((o) => o.questionId == q.id).toList();
      final selectedOpt = ans.selectedOptionId == null
          ? null
          : opts.where((o) => o.id == ans.selectedOptionId).firstOrNull;
      final studentDisplay =
          selectedOpt?.optionText ??
          (ans.selectedAnswerText?.isNotEmpty == true
              ? _prettyAnswer(q.questionType, ans.selectedAnswerText!)
              : 'Skipped');
      final correctDisplay = _prettyCorrect(q.questionType, opts);
      result.add(
        AttemptAnswerDetail(
          question: q,
          options: opts,
          selectedOptionId: ans.selectedOptionId,
          selectedAnswerText: ans.selectedAnswerText,
          isCorrect: ans.isCorrect,
          studentAnswerDisplay: studentDisplay,
          correctAnswerDisplay: correctDisplay,
        ),
      );
    }
    return result;
  }

  String _prettyAnswer(QuestionType type, String raw) {
    if (type == QuestionType.ordering) {
      try {
        final list = jsonDecode(raw) as List;
        return list.join(' → ');
      } catch (_) {}
    } else if (type == QuestionType.matching) {
      try {
        final map = jsonDecode(raw) as Map;
        return map.entries.map((e) => '${e.key} → ${e.value}').join('; ');
      } catch (_) {}
    }
    return raw;
  }

  String _prettyCorrect(QuestionType type, List<Option> opts) {
    if (opts.isEmpty) return 'Unavailable';
    switch (type) {
      case QuestionType.multipleChoice:
      case QuestionType.trueFalse:
      case QuestionType.fillInBlank:
      case QuestionType.shortAnswer:
        return opts.where((o) => o.isCorrect).firstOrNull?.optionText ??
            'Unavailable';
      case QuestionType.matching:
        return opts
            .map((o) => o.matchingPair)
            .whereType<(String, String)>()
            .map((p) => '${p.$1} → ${p.$2}')
            .join('; ');
      case QuestionType.ordering:
        return opts.map((o) => o.optionText).join(' → ');
    }
  }

  @override
  Future<List<AttemptTypeRecord>> getAttemptTypeRecords(int userId) async {
    final attemptIds = _attempts
        .where((a) => a.userId == userId)
        .map((a) => a.id)
        .toSet();
    final recs = <AttemptTypeRecord>[];
    for (final a in _answers) {
      if (!attemptIds.contains(a.attemptId)) continue;
      final q = _questions.firstWhere((e) => e.id == a.questionId);
      recs.add(
        AttemptTypeRecord(
          questionType: q.questionType,
          isCorrect: a.isCorrect,
        ),
      );
    }
    return recs;
  }

  @override
  Future<String> exportDatabaseBackup() async => '/memory/backup.db';

  @override
  Future<List<BackupFileInfo>> listBackupFiles() async => const [];

  @override
  Future<void> restoreDatabaseBackup(String backupFilePath) async {}

  @override
  Future<void> resetToSeedData() async {
    _attempts.clear();
    _answers.clear();
    _scheduledExams.clear();
    _srs.clear();
  }

  @override
  Future<List<AuthAccount>> getAuthAccounts() async =>
      List.unmodifiable(_accounts);

  @override
  Future<AuthAccount?> getAuthAccountByUsername(String username) async {
    final target = username.trim().toLowerCase();
    return _accounts
        .where((a) => a.username.toLowerCase() == target)
        .firstOrNull;
  }

  @override
  Future<AuthAccount> createAuthAccount(AuthAccount account) async {
    final existing = await getAuthAccountByUsername(account.username);
    if (existing != null) {
      throw StateError('Username already exists.');
    }
    final created = account.copyWith(id: _nextAccountId++);
    _accounts.add(created);
    return created;
  }

  @override
  Future<void> updateAuthAccount(AuthAccount account) async {
    final idx = _accounts.indexWhere((a) => a.id == account.id);
    if (idx != -1) _accounts[idx] = account;
  }

  @override
  Future<void> deleteAuthAccount(int id) async {
    _accounts.removeWhere((a) => a.id == id);
  }

  @override
  Future<Subject> createSubject(Subject subject) async {
    final id = _subjects.isEmpty
        ? 1
        : (_subjects.map((s) => s.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    final created = Subject(
      id: id,
      name: subject.name.trim(),
      departmentName: subject.departmentName.trim(),
      courseCode: subject.courseCode.trim(),
      credits: subject.credits,
      description: subject.description.trim(),
    );
    _subjects.add(created);
    var dept = _departments
        .where((d) => d.name.toLowerCase() == created.departmentName.toLowerCase())
        .firstOrNull;
    if (dept == null) {
      final dId = _departments.length + 1;
      dept = DepartmentModel(
        id: dId,
        name: created.departmentName,
        iconName: 'school',
        courseCount: 1,
      );
      _departments.add(dept);
    }
    _courses.add(
      CourseModel(
        id: _courses.length + 1,
        name: created.name,
        code: created.courseCode,
        description: created.description,
        departmentId: dept.id,
        subjectId: id,
        departmentName: dept.name,
        credits: created.credits,
      ),
    );
    return created;
  }

  @override
  Future<void> updateSubject(Subject subject) async {
    final idx = _subjects.indexWhere((s) => s.id == subject.id);
    if (idx != -1) _subjects[idx] = subject;
    final cIdx = _courses.indexWhere((c) => c.subjectId == subject.id);
    if (cIdx != -1) {
      final old = _courses[cIdx];
      _courses[cIdx] = CourseModel(
        id: old.id,
        name: subject.name,
        code: subject.courseCode,
        description: subject.description,
        departmentId: old.departmentId,
        subjectId: subject.id,
        departmentName: subject.departmentName,
        chapterCount: old.chapterCount,
        questionCount: old.questionCount,
        credits: subject.credits,
      );
    }
  }

  @override
  Future<void> deleteSubject(int id) async {
    final chIds = _chapters
        .where((c) => c.subjectId == id)
        .map((c) => c.id)
        .toSet();
    final qIds = _questions
        .where((q) => chIds.contains(q.chapterId))
        .map((q) => q.id)
        .toSet();
    _options.removeWhere((o) => qIds.contains(o.questionId));
    _questions.removeWhere((q) => chIds.contains(q.chapterId));
    _chapters.removeWhere((c) => c.subjectId == id);
    _courses.removeWhere((c) => c.subjectId == id);
    _subjects.removeWhere((s) => s.id == id);
  }

  @override
  Future<Chapter> createChapter(Chapter chapter) async {
    final id = _chapters.isEmpty
        ? 1
        : (_chapters.map((c) => c.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    final created = Chapter(
      id: id,
      subjectId: chapter.subjectId,
      title: chapter.title.trim(),
      description: chapter.description.trim(),
    );
    _chapters.add(created);
    return created;
  }

  @override
  Future<void> updateChapter(Chapter chapter) async {
    final idx = _chapters.indexWhere((c) => c.id == chapter.id);
    if (idx != -1) _chapters[idx] = chapter;
  }

  @override
  Future<void> deleteChapter(int id) async {
    final qIds = _questions
        .where((q) => q.chapterId == id)
        .map((q) => q.id)
        .toSet();
    _options.removeWhere((o) => qIds.contains(o.questionId));
    _questions.removeWhere((q) => q.chapterId == id);
    _chapters.removeWhere((c) => c.id == id);
  }

  @override
  Future<Question> createQuestion(
    Question question,
    List<Option> options,
  ) async {
    final qId = _questions.isEmpty
        ? 1
        : (_questions.map((q) => q.id ?? 0).reduce((a, b) => a > b ? a : b) +
            1);
    final created = Question(
      id: qId,
      chapterId: question.chapterId,
      questionText: question.questionText.trim(),
      questionType: question.questionType,
      difficulty: question.difficulty,
      explanation: question.explanation.trim(),
      hintText: question.hintText?.trim(),
      tags: question.tags,
    );
    _questions.add(created);
    var nextOptId = _options.isEmpty
        ? 1
        : (_options.map((o) => o.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    for (final o in options) {
      _options.add(
        Option(
          id: nextOptId++,
          questionId: qId,
          optionText: o.optionText.trim(),
          isCorrect: o.isCorrect,
        ),
      );
    }
    return created;
  }

  @override
  Future<void> updateQuestion(
    Question question,
    List<Option> options,
  ) async {
    final idx = _questions.indexWhere((q) => q.id == question.id);
    if (idx != -1) _questions[idx] = question;
    _options.removeWhere((o) => o.questionId == question.id);
    var nextOptId = _options.isEmpty
        ? 1
        : (_options.map((o) => o.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    for (final o in options) {
      _options.add(
        Option(
          id: nextOptId++,
          questionId: question.id ?? 0,
          optionText: o.optionText.trim(),
          isCorrect: o.isCorrect,
        ),
      );
    }
  }

  @override
  Future<void> deleteQuestion(int id) async {
    _options.removeWhere((o) => o.questionId == id);
    _questions.removeWhere((q) => q.id == id);
    _srs.remove(id);
  }

  @override
  Future<List<ScheduledExam>> getScheduledExams() async {
    final copy = List<ScheduledExam>.from(_scheduledExams);
    copy.sort((a, b) => a.examDate.compareTo(b.examDate));
    return copy;
  }

  @override
  Future<ScheduledExam> createScheduledExam(ScheduledExam exam) async {
    final created = ScheduledExam(
      id: _nextExamId++,
      subjectId: exam.subjectId,
      chapterId: exam.chapterId,
      title: exam.title,
      questionType: exam.questionType,
      durationSeconds: exam.durationSeconds,
      perQuestionTimer: exam.perQuestionTimer,
      examDate: exam.examDate,
      isCompleted: exam.isCompleted,
      createdAt: exam.createdAt,
    );
    _scheduledExams.add(created);
    return created;
  }

  @override
  Future<void> updateScheduledExam(ScheduledExam exam) async {
    final idx = _scheduledExams.indexWhere((e) => e.id == exam.id);
    if (idx != -1) _scheduledExams[idx] = exam;
  }

  @override
  Future<void> deleteScheduledExam(int id) async {
    _scheduledExams.removeWhere((e) => e.id == id);
  }

  @override
  Future<List<QuestionSrs>> getAllQuestionSrs() async =>
      _srs.values.toList();

  @override
  Future<void> upsertQuestionSrs(QuestionSrs record) async {
    _srs[record.questionId] = record;
  }

  @override
  Future<List<SyncQueueItem>> getSyncQueue({bool pendingOnly = false}) async {
    return _syncQueue
        .where((i) => !pendingOnly || i.isPending)
        .toList()
        .reversed
        .toList();
  }

  @override
  Future<void> enqueueSyncItem(SyncQueueItem item) async {
    _syncQueue.add(
      SyncQueueItem(
        id: _nextSyncId++,
        entityType: item.entityType,
        entityId: item.entityId,
        operation: item.operation,
        payloadJson: item.payloadJson,
        status: item.status,
        createdAt: item.createdAt,
      ),
    );
  }

  @override
  Future<void> markSyncItemsSynced(List<int> ids) async {
    final idSet = ids.toSet();
    for (int i = 0; i < _syncQueue.length; i++) {
      final cur = _syncQueue[i];
      if (idSet.contains(cur.id)) {
        _syncQueue[i] = SyncQueueItem(
          id: cur.id,
          entityType: cur.entityType,
          entityId: cur.entityId,
          operation: cur.operation,
          payloadJson: cur.payloadJson,
          status: 'synced',
          createdAt: cur.createdAt,
        );
      }
    }
  }

  @override
  Future<void> clearSyncedQueueItems() async {
    _syncQueue.removeWhere((i) => !i.isPending);
  }

  @override
  Future<String> checkDatabaseIntegrity() async => 'ok';

  @override
  Future<Map<String, dynamic>> exportJsonSnapshot() async {
    return {
      'schemaVersion': 5,
      'exportedAt': DateTime.now().toIso8601String(),
      'subjects': _subjects.map((s) => s.toMap()).toList(),
      'chapters': _chapters.map((c) => c.toMap()).toList(),
      'questions': _questions.map((q) => q.toMap()).toList(),
      'options': _options.map((o) => o.toMap()).toList(),
      'attempts': _attempts.map((a) => a.toMap()).toList(),
      'scheduledExams': _scheduledExams.map((e) => e.toMap()).toList(),
      'srs': _srs.values.map((s) => s.toMap()).toList(),
    };
  }

  @override
  Future<void> importJsonSnapshot(Map<String, dynamic> snapshot) async {
    if (snapshot['questions'] is! List || snapshot['options'] is! List) {
      throw const FormatException('Invalid JSON snapshot structure.');
    }
  }
}
