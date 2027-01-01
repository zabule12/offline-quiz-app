import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import 'seed_data.dart';

/// Data-access contract for local offline persistence.
abstract class DatabaseService {
  Future<void> initialize();
  Future<void> close();
  Future<String> getDatabasePath();

  // Users & Offline Profile (single-profile id=1 pattern)
  Future<List<User>> getUsers();
  Future<User?> getUserById(int id);
  Future<User> createUser(String name);
  Future<void> updateUser(User user);
  Future<User?> getPrimaryProfile();
  Future<User> savePrimaryProfile({
    required String name,
    required String department,
    String? studentId,
  });
  Future<User?> updatePrimaryProfileField(String field, dynamic value);
  Future<void> clearProfileAndProgress();

  // Curriculum
  Future<List<DepartmentModel>> getDepartments();
  Future<List<CourseModel>> getCoursesByDepartment(int departmentId);
  Future<List<Subject>> getSubjects({String? query});
  Future<Subject?> getSubjectById(int id);
  Future<List<Chapter>> getChaptersBySubject(int subjectId);
  Future<List<Chapter>> getAllChapters();
  Future<Chapter?> getChapterById(int id);
  Future<List<Question>> getQuestionsByChapter(int chapterId);
  Future<List<Question>> getQuestionsBySubject(int subjectId);
  Future<List<Question>> getQuestionsByType(QuestionType type);
  Future<Map<QuestionType, int>> getQuestionCountsByType();
  Future<Map<QuestionType, int>> getQuestionCountsByTypeForChapter(
    int chapterId,
  );
  Future<List<Option>> getOptionsForQuestion(int questionId);
  Future<Map<int, List<Option>>> getOptionsForQuestions(List<int> questionIds);
  Future<List<String>> getTagsForChapter(int chapterId);
  Future<List<String>> getTagsForSubject(int subjectId);

  // Quiz attempts & answers
  Future<int> saveQuizAttempt(QuizAttempt attempt, List<AttemptAnswer> answers);
  Future<List<QuizAttempt>> getQuizAttempts({int? userId, int? subjectId});
  Future<List<AttemptAnswerDetail>> getAttemptAnswerDetails(int attemptId);
  Future<List<AttemptTypeRecord>> getAttemptTypeRecords(int userId);

  // Backup & restore
  Future<String> exportDatabaseBackup();
  Future<List<BackupFileInfo>> listBackupFiles();
  Future<void> restoreDatabaseBackup(String backupFilePath);
  Future<void> resetToSeedData();

  // Accounts & role-based authentication (local offline)
  Future<List<AuthAccount>> getAuthAccounts();
  Future<AuthAccount?> getAuthAccountByUsername(String username);
  Future<AuthAccount> createAuthAccount(AuthAccount account);
  Future<void> updateAuthAccount(AuthAccount account);
  Future<void> deleteAuthAccount(int id);

  // Content authoring CRUD (Departments/Courses/Chapters/Questions)
  Future<Subject> createSubject(Subject subject);
  Future<void> updateSubject(Subject subject);
  Future<void> deleteSubject(int id);
  Future<Chapter> createChapter(Chapter chapter);
  Future<void> updateChapter(Chapter chapter);
  Future<void> deleteChapter(int id);
  Future<Question> createQuestion(Question question, List<Option> options);
  Future<void> updateQuestion(Question question, List<Option> options);
  Future<void> deleteQuestion(int id);

  // Scheduled timed exams
  Future<List<ScheduledExam>> getScheduledExams();
  Future<ScheduledExam> createScheduledExam(ScheduledExam exam);
  Future<void> updateScheduledExam(ScheduledExam exam);
  Future<void> deleteScheduledExam(int id);

  // Spaced repetition (SRS)
  Future<List<QuestionSrs>> getAllQuestionSrs();
  Future<void> upsertQuestionSrs(QuestionSrs record);

  // Offline-first cloud sync outbox queue
  Future<List<SyncQueueItem>> getSyncQueue({bool pendingOnly = false});
  Future<void> enqueueSyncItem(SyncQueueItem item);
  Future<void> markSyncItemsSynced(List<int> ids);
  Future<void> clearSyncedQueueItems();

  // Integrity check & portable JSON snapshots
  Future<String> checkDatabaseIntegrity();
  Future<Map<String, dynamic>> exportJsonSnapshot();
  Future<void> importJsonSnapshot(Map<String, dynamic> snapshot);
}

/// SQLite-backed implementation of [DatabaseService] using `sqflite`.
class SqliteDatabaseService implements DatabaseService {
  SqliteDatabaseService({
    this.dbFileName = 'offline_quiz_app.db',
    this.seedAssetPath = 'assets/offline_quiz_seed.db',
  });

  final String dbFileName;
  final String seedAssetPath;
  Database? _db;

  static const int _dbVersion = 5;

  Future<Database> get _database async {
    if (_db != null && _db!.isOpen) return _db!;
    await initialize();
    return _db!;
  }

  @override
  Future<String> getDatabasePath() async {
    final dir = await getDatabasesPath();
    final sep = Platform.pathSeparator;
    return dir.endsWith(sep) ? '$dir$dbFileName' : '$dir$sep$dbFileName';
  }

  @override
  Future<void> initialize() async {
    if (_db != null && _db!.isOpen) return;

    final dbPath = await getDatabasePath();
    final dbFile = File(dbPath);
    if (!await dbFile.parent.exists()) {
      await dbFile.parent.create(recursive: true);
    }

    // Attempt to copy the pre-built offline seed SQLite database on first launch.
    if (!await dbFile.exists()) {
      await _tryCopySeedAsset(dbFile);
    }

    _db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _migrateUsersTable(db);
        await _migrateSubjectsTable(db);
        await seedDatabase(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createSchema(db);
        await _migrateUsersTable(db);
        await _migrateSubjectsTable(db);
        await seedDatabase(db);
      },
      onOpen: (db) async {
        // Ensure schema, migration, and curriculum seed exist even if copied asset was older.
        await _createSchema(db);
        await _migrateUsersTable(db);
        await _migrateSubjectsTable(db);
        await seedDatabase(db);
      },
    );
  }

  Future<void> _tryCopySeedAsset(File target) async {
    try {
      final data = await rootBundle.load(seedAssetPath);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      if (bytes.isNotEmpty) {
        await target.writeAsBytes(bytes, flush: true);
      }
    } catch (_) {
      // Fallback safely to programmatic creation + seeding in onCreate/onOpen.
    }
  }

  Future<void> _createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS Users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        students_name TEXT NOT NULL DEFAULT 'Unnamed Student',
        department_name TEXT NOT NULL DEFAULT 'Undeclared',
        student_id TEXT UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS Departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        icon_name TEXT NOT NULL DEFAULT 'school',
        course_count INTEGER NOT NULL DEFAULT 0,
        description TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS Courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        code TEXT NOT NULL DEFAULT '',
        description TEXT NOT NULL DEFAULT '',
        department_id INTEGER NOT NULL,
        subject_id INTEGER,
        credits INTEGER NOT NULL DEFAULT 3,
        FOREIGN KEY (department_id) REFERENCES Departments(id) ON DELETE CASCADE,
        FOREIGN KEY (subject_id) REFERENCES Subjects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS Subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        department_name TEXT NOT NULL DEFAULT 'Computer Science',
        course_code TEXT NOT NULL DEFAULT '',
        credits INTEGER NOT NULL DEFAULT 3,
        description TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS Chapters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (subject_id) REFERENCES Subjects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS Questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chapter_id INTEGER NOT NULL,
        question_text TEXT NOT NULL,
        question_type TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        explanation TEXT NOT NULL DEFAULT '',
        hint_text TEXT,
        tags TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (chapter_id) REFERENCES Chapters(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS Options (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question_id INTEGER NOT NULL,
        option_text TEXT NOT NULL,
        is_correct INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (question_id) REFERENCES Questions(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS QuizAttempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        subject_id INTEGER NOT NULL,
        chapter_id INTEGER NOT NULL,
        mode TEXT NOT NULL,
        total_questions INTEGER NOT NULL,
        correct_answers INTEGER NOT NULL,
        score_percentage REAL NOT NULL,
        completed_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE,
        FOREIGN KEY (subject_id) REFERENCES Subjects(id) ON DELETE CASCADE,
        FOREIGN KEY (chapter_id) REFERENCES Chapters(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS AttemptAnswers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        attempt_id INTEGER NOT NULL,
        question_id INTEGER NOT NULL,
        selected_option_id INTEGER,
        selected_answer_text TEXT,
        is_correct INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (attempt_id) REFERENCES QuizAttempts(id) ON DELETE CASCADE,
        FOREIGN KEY (question_id) REFERENCES Questions(id) ON DELETE CASCADE,
        FOREIGN KEY (selected_option_id) REFERENCES Options(id) ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_chapters_subject ON Chapters(subject_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_questions_chapter ON Questions(chapter_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_options_question ON Options(question_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_attempts_user ON QuizAttempts(user_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_answers_attempt ON AttemptAnswers(attempt_id)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS AuthAccounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        display_name TEXT NOT NULL,
        department_name TEXT NOT NULL DEFAULT 'Undeclared',
        student_id TEXT,
        role TEXT NOT NULL DEFAULT 'student',
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        recovery_hash TEXT NOT NULL,
        created_at TEXT NOT NULL,
        last_login_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ScheduledExams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER NOT NULL,
        chapter_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        question_type TEXT,
        duration_seconds INTEGER NOT NULL DEFAULT 600,
        per_question_timer INTEGER NOT NULL DEFAULT 0,
        exam_date TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (subject_id) REFERENCES Subjects(id) ON DELETE CASCADE,
        FOREIGN KEY (chapter_id) REFERENCES Chapters(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS SyncQueue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        operation TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS QuestionSrs (
        question_id INTEGER PRIMARY KEY,
        interval_index INTEGER NOT NULL DEFAULT 0,
        streak INTEGER NOT NULL DEFAULT 0,
        lapses INTEGER NOT NULL DEFAULT 0,
        last_correct INTEGER NOT NULL DEFAULT 0,
        due_at TEXT NOT NULL,
        last_reviewed_at TEXT NOT NULL,
        FOREIGN KEY (question_id) REFERENCES Questions(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sync_status ON SyncQueue(status)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_exams_date ON ScheduledExams(exam_date)',
    );
  }

  /// Migrates an existing `Users` table in place by adding any missing
  /// offline-profile columns (`students_name`, `department_name`, `student_id`).
  Future<void> _migrateUsersTable(DatabaseExecutor db) async {
    final columns = await db.rawQuery('PRAGMA table_info(Users)');
    final colNames = columns
        .map((c) => (c['name'] as String?)?.toLowerCase() ?? '')
        .toSet();

    if (!colNames.contains('students_name')) {
      await db.execute(
        "ALTER TABLE Users ADD COLUMN students_name TEXT NOT NULL DEFAULT 'Unnamed Student'",
      );
      await db.execute(
        "UPDATE Users SET students_name = name WHERE name IS NOT NULL AND TRIM(name) != '' AND name != 'University Student'",
      );
    }
    if (!colNames.contains('department_name')) {
      await db.execute(
        "ALTER TABLE Users ADD COLUMN department_name TEXT NOT NULL DEFAULT 'Undeclared'",
      );
    }
    if (!colNames.contains('student_id')) {
      await db.execute('ALTER TABLE Users ADD COLUMN student_id TEXT');
    }
    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_users_student_id ON Users(student_id) WHERE student_id IS NOT NULL',
    );
  }

  /// Migrates an existing `Subjects` table in place to support department & course metadata.
  Future<void> _migrateSubjectsTable(DatabaseExecutor db) async {
    final columns = await db.rawQuery('PRAGMA table_info(Subjects)');
    final colNames = columns
        .map((c) => (c['name'] as String?)?.toLowerCase() ?? '')
        .toSet();

    if (!colNames.contains('department_name')) {
      await db.execute(
        "ALTER TABLE Subjects ADD COLUMN department_name TEXT NOT NULL DEFAULT 'Computer Science'",
      );
    }
    if (!colNames.contains('course_code')) {
      await db.execute(
        "ALTER TABLE Subjects ADD COLUMN course_code TEXT NOT NULL DEFAULT ''",
      );
    }
    if (!colNames.contains('credits')) {
      await db.execute(
        'ALTER TABLE Subjects ADD COLUMN credits INTEGER NOT NULL DEFAULT 3',
      );
    }
  }

  @override
  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }

  @override
  Future<List<User>> getUsers() async {
    final db = await _database;
    final rows = await db.query('Users', orderBy: 'id ASC');
    return rows.map(User.fromMap).toList();
  }

  @override
  Future<User?> getUserById(int id) async {
    final db = await _database;
    final rows = await db.query('Users', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  @override
  Future<User> createUser(String name) async {
    final validation = User.validateName(name);
    if (validation != null) {
      throw ArgumentError(validation);
    }
    final db = await _database;
    final now = DateTime.now();
    final id = await db.insert('Users', {
      'name': name.trim(),
      'created_at': now.toIso8601String(),
    });
    return User(id: id, name: name.trim(), createdAt: now);
  }

  @override
  Future<void> updateUser(User user) async {
    final validation = User.validateName(user.name);
    if (validation != null) {
      throw ArgumentError(validation);
    }
    if (user.id == null) return;
    final db = await _database;
    await db.update(
      'Users',
      {
        'name': user.name.trim(),
        'students_name': user.name.trim(),
        'department_name': user.department.trim(),
        'student_id': User.normalizeStudentId(user.studentId),
      },
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  @override
  Future<User?> getPrimaryProfile() async {
    final db = await _database;
    var rows = await db.query('Users', where: 'id = ?', whereArgs: [1]);
    if (rows.isEmpty) {
      rows = await db.query('Users', orderBy: 'id ASC', limit: 1);
    }
    if (rows.isEmpty) return null;
    try {
      return User.fromMap(rows.first);
    } catch (_) {
      return User(
        id: 1,
        name: User.defaultName,
        department: User.defaultDepartment,
        createdAt: DateTime.now(),
      );
    }
  }

  @override
  Future<User> savePrimaryProfile({
    required String name,
    required String department,
    String? studentId,
  }) async {
    final nameErr = User.validateName(name);
    if (nameErr != null) {
      throw ArgumentError(nameErr);
    }
    final deptErr = User.validateDepartment(department);
    if (deptErr != null) {
      throw ArgumentError(deptErr);
    }

    final trimmedName = name.trim();
    final trimmedDept = department.trim();
    final normalizedId = User.normalizeStudentId(studentId);
    final db = await _database;

    return db.transaction<User>((txn) async {
      // Handle potential duplicate student_id on legacy rows gracefully.
      if (normalizedId != null) {
        await txn.update(
          'Users',
          {'student_id': null},
          where: 'student_id = ? AND id != ?',
          whereArgs: [normalizedId, 1],
        );
      }

      final existing = await txn.query('Users', where: 'id = ?', whereArgs: [1]);
      if (existing.isEmpty) {
        final createdAt = DateTime.now();
        await txn.rawInsert(
          '''
          INSERT OR REPLACE INTO Users
            (id, name, students_name, department_name, student_id, created_at)
          VALUES (?, ?, ?, ?, ?, ?)
          ''',
          [
            1,
            trimmedName,
            trimmedName,
            trimmedDept,
            normalizedId,
            createdAt.toIso8601String(),
          ],
        );
        return User(
          id: 1,
          name: trimmedName,
          department: trimmedDept,
          studentId: normalizedId,
          createdAt: createdAt,
        );
      } else {
        final existingUser = User.fromMap(existing.first);
        await txn.update(
          'Users',
          {
            'name': trimmedName,
            'students_name': trimmedName,
            'department_name': trimmedDept,
            'student_id': normalizedId,
          },
          where: 'id = ?',
          whereArgs: [1],
        );
        return existingUser.copyWith(
          id: 1,
          name: trimmedName,
          department: trimmedDept,
          studentId: normalizedId,
          clearStudentId: normalizedId == null,
        );
      }
    });
  }

  @override
  Future<User?> updatePrimaryProfileField(String field, dynamic value) async {
    final normalizedField = field.trim();
    const allowed = {
      'name',
      'students_name',
      'department',
      'department_name',
      'studentId',
      'student_id',
    };
    if (!allowed.contains(normalizedField)) {
      throw ArgumentError('Invalid profile field: $field');
    }

    final existing = await getPrimaryProfile();
    if (existing == null) return null;

    final strValue = value?.toString();
    String nextName = existing.name;
    String nextDept = existing.department;
    String? nextId = existing.studentId;

    if (normalizedField == 'name' || normalizedField == 'students_name') {
      final err = User.validateName(strValue);
      if (err != null) throw ArgumentError(err);
      nextName = strValue!.trim();
    } else if (normalizedField == 'department' ||
        normalizedField == 'department_name') {
      final err = User.validateDepartment(strValue);
      if (err != null) throw ArgumentError(err);
      nextDept = strValue!.trim();
    } else {
      nextId = User.normalizeStudentId(strValue);
    }

    return savePrimaryProfile(
      name: nextName,
      department: nextDept,
      studentId: nextId,
    );
  }

  @override
  Future<void> clearProfileAndProgress() async {
    final db = await _database;
    await db.transaction<void>((txn) async {
      await txn.delete('AttemptAnswers');
      await txn.delete('QuizAttempts');
      await txn.delete('Users');
    });
  }

  @override
  Future<List<DepartmentModel>> getDepartments() async {
    final db = await _database;
    final rows = await db.rawQuery('''
      SELECT d.id, d.name, d.icon_name, d.description,
        (SELECT COUNT(*) FROM Courses c WHERE c.department_id = d.id) AS course_count
      FROM Departments d
      ORDER BY d.id ASC
    ''');
    return rows.map(DepartmentModel.fromMap).toList();
  }

  @override
  Future<List<CourseModel>> getCoursesByDepartment(int departmentId) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT c.id, c.name, c.code, c.description, c.department_id,
             c.subject_id, c.credits,
             d.name AS department_name,
             (SELECT COUNT(*) FROM Chapters ch WHERE ch.subject_id = c.subject_id) AS chapter_count,
             (SELECT COUNT(*) FROM Questions q
                INNER JOIN Chapters ch2 ON q.chapter_id = ch2.id
                WHERE ch2.subject_id = c.subject_id) AS question_count
      FROM Courses c
      INNER JOIN Departments d ON c.department_id = d.id
      WHERE c.department_id = ?
      ORDER BY c.id ASC
      ''',
      [departmentId],
    );
    return rows.map(CourseModel.fromMap).toList();
  }

  @override
  Future<List<Subject>> getSubjects({String? query}) async {
    final db = await _database;
    final trimmed = query?.trim() ?? '';
    final sql = '''
      SELECT s.id, s.name, s.department_name, s.course_code, s.credits, s.description,
        (SELECT COUNT(*) FROM Chapters c WHERE c.subject_id = s.id) AS chapter_count,
        (SELECT COUNT(*) FROM Questions q
           INNER JOIN Chapters c2 ON q.chapter_id = c2.id
           WHERE c2.subject_id = s.id) AS question_count
      FROM Subjects s
      ${trimmed.isNotEmpty ? 'WHERE LOWER(s.name) LIKE ? OR LOWER(s.description) LIKE ? OR LOWER(s.course_code) LIKE ? OR LOWER(s.department_name) LIKE ?' : ''}
      ORDER BY s.id ASC
    ''';
    final args = trimmed.isNotEmpty
        ? [
            '%${trimmed.toLowerCase()}%',
            '%${trimmed.toLowerCase()}%',
            '%${trimmed.toLowerCase()}%',
            '%${trimmed.toLowerCase()}%',
          ]
        : null;
    final rows = await db.rawQuery(sql, args);
    return rows.map(Subject.fromMap).toList();
  }

  @override
  Future<Subject?> getSubjectById(int id) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT s.id, s.name, s.department_name, s.course_code, s.credits, s.description,
        (SELECT COUNT(*) FROM Chapters c WHERE c.subject_id = s.id) AS chapter_count,
        (SELECT COUNT(*) FROM Questions q
           INNER JOIN Chapters c2 ON q.chapter_id = c2.id
           WHERE c2.subject_id = s.id) AS question_count
      FROM Subjects s
      WHERE s.id = ?
      ''',
      [id],
    );
    if (rows.isEmpty) return null;
    return Subject.fromMap(rows.first);
  }

  @override
  Future<List<Chapter>> getChaptersBySubject(int subjectId) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT c.id, c.subject_id, c.title, c.description,
        (SELECT COUNT(*) FROM Questions q WHERE q.chapter_id = c.id) AS question_count
      FROM Chapters c
      WHERE c.subject_id = ?
      ORDER BY c.id ASC
      ''',
      [subjectId],
    );
    return rows.map(Chapter.fromMap).toList();
  }

  @override
  Future<List<Chapter>> getAllChapters() async {
    final db = await _database;
    final rows = await db.query('Chapters', orderBy: 'id ASC');
    return rows.map(Chapter.fromMap).toList();
  }

  @override
  Future<Chapter?> getChapterById(int id) async {
    final db = await _database;
    final rows = await db.query('Chapters', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Chapter.fromMap(rows.first);
  }

  @override
  Future<List<Question>> getQuestionsByChapter(int chapterId) async {
    final db = await _database;
    final rows = await db.query(
      'Questions',
      where: 'chapter_id = ?',
      whereArgs: [chapterId],
      orderBy: 'id ASC',
    );
    return rows.map(Question.fromMap).toList();
  }

  @override
  Future<List<Question>> getQuestionsBySubject(int subjectId) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT q.*
      FROM Questions q
      INNER JOIN Chapters c ON q.chapter_id = c.id
      WHERE c.subject_id = ?
      ORDER BY c.id ASC, q.id ASC
      ''',
      [subjectId],
    );
    return rows.map(Question.fromMap).toList();
  }

  @override
  Future<List<Question>> getQuestionsByType(QuestionType type) async {
    final db = await _database;
    final rows = await db.query(
      'Questions',
      where: 'question_type = ?',
      whereArgs: [type.dbValue],
      orderBy: 'id ASC',
    );
    return rows.map(Question.fromMap).toList();
  }

  @override
  Future<Map<QuestionType, int>> getQuestionCountsByType() async {
    final db = await _database;
    final rows = await db.rawQuery('''
      SELECT question_type, COUNT(*) AS total
      FROM Questions
      GROUP BY question_type
    ''');
    final map = <QuestionType, int>{};
    for (final r in rows) {
      final type = QuestionType.fromDb(r['question_type'] as String?);
      map[type] = (r['total'] as num?)?.toInt() ?? 0;
    }
    return map;
  }

  @override
  Future<Map<QuestionType, int>> getQuestionCountsByTypeForChapter(
    int chapterId,
  ) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT question_type, COUNT(*) AS total
      FROM Questions
      WHERE chapter_id = ?
      GROUP BY question_type
      ''',
      [chapterId],
    );
    final map = <QuestionType, int>{};
    for (final r in rows) {
      final type = QuestionType.fromDb(r['question_type'] as String?);
      map[type] = (r['total'] as num?)?.toInt() ?? 0;
    }
    return map;
  }

  @override
  Future<List<Option>> getOptionsForQuestion(int questionId) async {
    final db = await _database;
    final rows = await db.query(
      'Options',
      where: 'question_id = ?',
      whereArgs: [questionId],
      orderBy: 'id ASC',
    );
    return rows.map(Option.fromMap).toList();
  }

  @override
  Future<Map<int, List<Option>>> getOptionsForQuestions(
    List<int> questionIds,
  ) async {
    if (questionIds.isEmpty) return {};
    final db = await _database;
    final placeholders = List.filled(questionIds.length, '?').join(',');
    final rows = await db.rawQuery(
      'SELECT * FROM Options WHERE question_id IN ($placeholders) ORDER BY id ASC',
      questionIds,
    );
    final grouped = <int, List<Option>>{};
    for (final row in rows) {
      final opt = Option.fromMap(row);
      grouped.putIfAbsent(opt.questionId, () => []).add(opt);
    }
    return grouped;
  }

  @override
  Future<List<String>> getTagsForChapter(int chapterId) async {
    final questions = await getQuestionsByChapter(chapterId);
    final tags = <String>{};
    for (final q in questions) {
      tags.addAll(q.displayTags);
    }
    final sorted = tags.toList()..sort();
    return sorted;
  }

  @override
  Future<List<String>> getTagsForSubject(int subjectId) async {
    final questions = await getQuestionsBySubject(subjectId);
    final tags = <String>{};
    for (final q in questions) {
      tags.addAll(q.displayTags);
    }
    final sorted = tags.toList()..sort();
    return sorted;
  }

  @override
  Future<int> saveQuizAttempt(
    QuizAttempt attempt,
    List<AttemptAnswer> answers,
  ) async {
    final db = await _database;
    return db.transaction<int>((txn) async {
      // Ensure the single-device profile row exists before inserting an attempt
      // so quizzes taken prior to profile setup never violate the FK constraint.
      final existingUser = await txn.query(
        'Users',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [attempt.userId],
      );
      if (existingUser.isEmpty) {
        await txn.insert('Users', {
          'id': attempt.userId,
          'name': User.defaultName,
          'students_name': User.defaultName,
          'department_name': User.defaultDepartment,
          'student_id': null,
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      final attemptId = await txn.insert('QuizAttempts', attempt.toMap());
      for (final ans in answers) {
        await txn.insert('AttemptAnswers', {
          'attempt_id': attemptId,
          'question_id': ans.questionId,
          'selected_option_id': ans.selectedOptionId,
          'selected_answer_text': ans.selectedAnswerText,
          'is_correct': ans.isCorrect ? 1 : 0,
        });
      }
      return attemptId;
    });
  }

  @override
  Future<List<QuizAttempt>> getQuizAttempts({
    int? userId,
    int? subjectId,
  }) async {
    final db = await _database;
    final whereParts = <String>[];
    final args = <Object?>[];
    if (userId != null) {
      whereParts.add('qa.user_id = ?');
      args.add(userId);
    }
    if (subjectId != null) {
      whereParts.add('qa.subject_id = ?');
      args.add(subjectId);
    }
    final whereClause = whereParts.isEmpty
        ? ''
        : 'WHERE ${whereParts.join(' AND ')}';

    final rows = await db.rawQuery(
      '''
      SELECT qa.*, s.name AS subject_name, c.title AS chapter_title
      FROM QuizAttempts qa
      LEFT JOIN Subjects s ON qa.subject_id = s.id
      LEFT JOIN Chapters c ON qa.chapter_id = c.id
      $whereClause
      ORDER BY qa.completed_at DESC, qa.id DESC
      ''',
      args,
    );
    return rows.map(QuizAttempt.fromMap).toList();
  }

  @override
  Future<List<AttemptAnswerDetail>> getAttemptAnswerDetails(
    int attemptId,
  ) async {
    final db = await _database;
    final answerRows = await db.rawQuery(
      '''
      SELECT aa.*, q.chapter_id, q.question_text, q.question_type, q.difficulty,
             q.explanation, q.hint_text, q.tags
      FROM AttemptAnswers aa
      INNER JOIN Questions q ON aa.question_id = q.id
      WHERE aa.attempt_id = ?
      ORDER BY aa.id ASC
      ''',
      [attemptId],
    );

    if (answerRows.isEmpty) return const [];

    final questionIds = answerRows
        .map((r) => (r['question_id'] as num?)?.toInt())
        .whereType<int>()
        .toList();
    final optionsMap = await getOptionsForQuestions(questionIds);

    return answerRows.map((row) {
      final qId = (row['question_id'] as num?)?.toInt() ?? 0;
      final question = Question.fromMap({
        'id': qId,
        'chapter_id': row['chapter_id'],
        'question_text': row['question_text'],
        'question_type': row['question_type'],
        'difficulty': row['difficulty'],
        'explanation': row['explanation'],
        'hint_text': row['hint_text'],
        'tags': row['tags'],
      });
      final options = optionsMap[qId] ?? const <Option>[];
      final selectedOptionId = (row['selected_option_id'] as num?)?.toInt();
      final selectedAnswerText = row['selected_answer_text'] as String?;
      final isCorrect = ((row['is_correct'] as num?)?.toInt() ?? 0) == 1;

      final studentDisplay = _formatStudentDisplay(
        question: question,
        options: options,
        selectedOptionId: selectedOptionId,
        selectedAnswerText: selectedAnswerText,
      );
      final correctDisplay = _formatCorrectDisplay(question, options);

      return AttemptAnswerDetail(
        question: question,
        options: options,
        selectedOptionId: selectedOptionId,
        selectedAnswerText: selectedAnswerText,
        isCorrect: isCorrect,
        studentAnswerDisplay: studentDisplay,
        correctAnswerDisplay: correctDisplay,
      );
    }).toList();
  }

  @override
  Future<List<AttemptTypeRecord>> getAttemptTypeRecords(int userId) async {
    final db = await _database;
    final rows = await db.rawQuery(
      '''
      SELECT q.question_type, aa.is_correct
      FROM AttemptAnswers aa
      INNER JOIN QuizAttempts qa ON aa.attempt_id = qa.id
      INNER JOIN Questions q ON aa.question_id = q.id
      WHERE qa.user_id = ?
      ''',
      [userId],
    );
    return rows
        .map(
          (r) => AttemptTypeRecord(
            questionType: QuestionType.fromDb(r['question_type'] as String?),
            isCorrect: ((r['is_correct'] as num?)?.toInt() ?? 0) == 1,
          ),
        )
        .toList();
  }

  String _formatStudentDisplay({
    required Question question,
    required List<Option> options,
    int? selectedOptionId,
    String? selectedAnswerText,
  }) {
    if (selectedOptionId != null) {
      final match = options.where((o) => o.id == selectedOptionId).toList();
      if (match.isNotEmpty) return match.first.optionText;
    }
    if (selectedAnswerText == null || selectedAnswerText.trim().isEmpty) {
      return 'Skipped';
    }
    if (question.questionType == QuestionType.matching) {
      try {
        final map = jsonDecode(selectedAnswerText);
        if (map is Map) {
          return map.entries.map((e) => '${e.key} → ${e.value}').join('; ');
        }
      } catch (_) {}
    } else if (question.questionType == QuestionType.ordering) {
      try {
        final list = jsonDecode(selectedAnswerText);
        if (list is List) {
          return list.join(' → ');
        }
      } catch (_) {}
    }
    return selectedAnswerText;
  }

  String _formatCorrectDisplay(Question question, List<Option> options) {
    if (options.isEmpty) return 'Unavailable';
    switch (question.questionType) {
      case QuestionType.multipleChoice:
      case QuestionType.trueFalse:
        final correct = options.where((o) => o.isCorrect).toList();
        return correct.isEmpty ? 'Unavailable' : correct.first.optionText;
      case QuestionType.matching:
        return options
            .map((o) => o.matchingPair)
            .whereType<(String, String)>()
            .map((p) => '${p.$1} → ${p.$2}')
            .join('; ');
      case QuestionType.ordering:
        return options.map((o) => o.optionText).join(' → ');
      case QuestionType.fillInBlank:
      case QuestionType.shortAnswer:
        final correct = options.where((o) => o.isCorrect).toList();
        return correct.isEmpty ? 'Unavailable' : correct.first.optionText;
    }
  }

  Future<Directory> _backupsDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final sep = Platform.pathSeparator;
    final dir = Directory('${docs.path}${sep}backups');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<String> exportDatabaseBackup() async {
    await _database;
    final dbPath = await getDatabasePath();
    final source = File(dbPath);
    if (!await source.exists()) {
      throw StateError('Database file does not exist yet.');
    }

    final backupsDir = await _backupsDir();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final sep = Platform.pathSeparator;
    final targetPath = '${backupsDir.path}${sep}quiz_backup_$stamp.db';
    await source.copy(targetPath);
    return targetPath;
  }

  @override
  Future<List<BackupFileInfo>> listBackupFiles() async {
    final backupsDir = await _backupsDir();
    if (!await backupsDir.exists()) return const [];
    final entities = await backupsDir.list().toList();
    final results = <BackupFileInfo>[];
    for (final entity in entities) {
      if (entity is File && entity.path.endsWith('.db')) {
        final stat = await entity.stat();
        final name = entity.uri.pathSegments.isNotEmpty
            ? entity.uri.pathSegments.last
            : entity.path;
        results.add(
          BackupFileInfo(
            path: entity.path,
            fileName: name,
            createdAt: stat.modified,
            sizeBytes: stat.size,
          ),
        );
      }
    }
    results.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return results;
  }

  @override
  Future<void> restoreDatabaseBackup(String backupFilePath) async {
    final backupFile = File(backupFilePath);
    if (!await backupFile.exists()) {
      throw ArgumentError('Backup file not found.');
    }

    // Validate SQLite file header before replacing the active database.
    final bytes = await backupFile.openRead(0, 16).fold<List<int>>(
      <int>[],
      (acc, chunk) => acc..addAll(chunk),
    );
    final header = String.fromCharCodes(bytes);
    if (!header.startsWith('SQLite format 3')) {
      throw const FormatException('Selected file is not a valid SQLite database.');
    }

    // Verify required tables exist inside the backup.
    final probeDb = await openDatabase(backupFilePath, readOnly: true);
    try {
      final tables = await probeDb.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final tableNames = tables
          .map((r) => (r['name'] as String?) ?? '')
          .toSet();
      for (final requiredTable in const [
        'Users',
        'Subjects',
        'Chapters',
        'Questions',
        'Options',
        'QuizAttempts',
        'AttemptAnswers',
      ]) {
        if (!tableNames.contains(requiredTable)) {
          throw FormatException(
            'Backup database is missing required table: $requiredTable',
          );
        }
      }
    } finally {
      await probeDb.close();
    }

    await close();
    final dbPath = await getDatabasePath();
    await backupFile.copy(dbPath);
    await initialize();
  }

  @override
  Future<void> resetToSeedData() async {
    await close();
    final dbPath = await getDatabasePath();
    final file = File(dbPath);
    if (await file.exists()) {
      await file.delete();
    }
    await initialize();
  }

  // --- Accounts & Role-Based Access ---

  @override
  Future<List<AuthAccount>> getAuthAccounts() async {
    final db = await _database;
    final rows = await db.query('AuthAccounts', orderBy: 'id ASC');
    return rows.map(AuthAccount.fromMap).toList();
  }

  @override
  Future<AuthAccount?> getAuthAccountByUsername(String username) async {
    final db = await _database;
    final rows = await db.query(
      'AuthAccounts',
      where: 'LOWER(username) = ?',
      whereArgs: [username.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AuthAccount.fromMap(rows.first);
  }

  @override
  Future<AuthAccount> createAuthAccount(AuthAccount account) async {
    final db = await _database;
    final id = await db.insert('AuthAccounts', account.toMap());
    return account.copyWith(id: id);
  }

  @override
  Future<void> updateAuthAccount(AuthAccount account) async {
    if (account.id == null) return;
    final db = await _database;
    await db.update(
      'AuthAccounts',
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  @override
  Future<void> deleteAuthAccount(int id) async {
    final db = await _database;
    await db.delete('AuthAccounts', where: 'id = ?', whereArgs: [id]);
  }

  // --- Content Authoring CRUD ---

  Future<int> _ensureDepartmentRow(DatabaseExecutor db, String deptName) async {
    final trimmed = deptName.trim().isEmpty ? 'General' : deptName.trim();
    final existing = await db.query(
      'Departments',
      where: 'LOWER(name) = ?',
      whereArgs: [trimmed.toLowerCase()],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return (existing.first['id'] as num).toInt();
    }
    return db.insert('Departments', {
      'name': trimmed,
      'icon_name': 'school',
      'course_count': 0,
      'description': 'Custom academic department',
    });
  }

  Future<void> _recountDepartmentCourses(DatabaseExecutor db) async {
    await db.execute('''
      UPDATE Departments
      SET course_count = (
        SELECT COUNT(*) FROM Courses WHERE Courses.department_id = Departments.id
      )
    ''');
  }

  @override
  Future<Subject> createSubject(Subject subject) async {
    final db = await _database;
    return db.transaction((txn) async {
      final subjId = await txn.insert('Subjects', {
        'name': subject.name.trim(),
        'department_name': subject.departmentName.trim(),
        'course_code': subject.courseCode.trim(),
        'credits': subject.credits,
        'description': subject.description.trim(),
      });
      final deptId = await _ensureDepartmentRow(txn, subject.departmentName);
      await txn.insert('Courses', {
        'name': subject.name.trim(),
        'code': subject.courseCode.trim(),
        'description': subject.description.trim(),
        'department_id': deptId,
        'subject_id': subjId,
        'credits': subject.credits,
      });
      await _recountDepartmentCourses(txn);
      return Subject(
        id: subjId,
        name: subject.name.trim(),
        departmentName: subject.departmentName.trim(),
        courseCode: subject.courseCode.trim(),
        credits: subject.credits,
        description: subject.description.trim(),
      );
    });
  }

  @override
  Future<void> updateSubject(Subject subject) async {
    if (subject.id == null) return;
    final db = await _database;
    await db.transaction((txn) async {
      await txn.update(
        'Subjects',
        {
          'name': subject.name.trim(),
          'department_name': subject.departmentName.trim(),
          'course_code': subject.courseCode.trim(),
          'credits': subject.credits,
          'description': subject.description.trim(),
        },
        where: 'id = ?',
        whereArgs: [subject.id],
      );
      final deptId = await _ensureDepartmentRow(txn, subject.departmentName);
      await txn.update(
        'Courses',
        {
          'name': subject.name.trim(),
          'code': subject.courseCode.trim(),
          'description': subject.description.trim(),
          'department_id': deptId,
          'credits': subject.credits,
        },
        where: 'subject_id = ?',
        whereArgs: [subject.id],
      );
      await _recountDepartmentCourses(txn);
    });
  }

  @override
  Future<void> deleteSubject(int id) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('Courses', where: 'subject_id = ?', whereArgs: [id]);
      await txn.delete('Subjects', where: 'id = ?', whereArgs: [id]);
      await _recountDepartmentCourses(txn);
    });
  }

  @override
  Future<Chapter> createChapter(Chapter chapter) async {
    final db = await _database;
    final id = await db.insert('Chapters', {
      'subject_id': chapter.subjectId,
      'title': chapter.title.trim(),
      'description': chapter.description.trim(),
    });
    return Chapter(
      id: id,
      subjectId: chapter.subjectId,
      title: chapter.title.trim(),
      description: chapter.description.trim(),
    );
  }

  @override
  Future<void> updateChapter(Chapter chapter) async {
    if (chapter.id == null) return;
    final db = await _database;
    await db.update(
      'Chapters',
      {
        'subject_id': chapter.subjectId,
        'title': chapter.title.trim(),
        'description': chapter.description.trim(),
      },
      where: 'id = ?',
      whereArgs: [chapter.id],
    );
  }

  @override
  Future<void> deleteChapter(int id) async {
    final db = await _database;
    await db.delete('Chapters', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<Question> createQuestion(
    Question question,
    List<Option> options,
  ) async {
    final db = await _database;
    return db.transaction((txn) async {
      final qId = await txn.insert('Questions', question.toMap());
      for (final opt in options) {
        await txn.insert('Options', {
          'question_id': qId,
          'option_text': opt.optionText.trim(),
          'is_correct': opt.isCorrect ? 1 : 0,
        });
      }
      return Question(
        id: qId,
        chapterId: question.chapterId,
        questionText: question.questionText.trim(),
        questionType: question.questionType,
        difficulty: question.difficulty,
        explanation: question.explanation.trim(),
        hintText: question.hintText?.trim(),
        tags: question.tags,
      );
    });
  }

  @override
  Future<void> updateQuestion(
    Question question,
    List<Option> options,
  ) async {
    if (question.id == null) return;
    final db = await _database;
    await db.transaction((txn) async {
      await txn.update(
        'Questions',
        question.toMap(),
        where: 'id = ?',
        whereArgs: [question.id],
      );
      await txn.delete(
        'Options',
        where: 'question_id = ?',
        whereArgs: [question.id],
      );
      for (final opt in options) {
        await txn.insert('Options', {
          'question_id': question.id,
          'option_text': opt.optionText.trim(),
          'is_correct': opt.isCorrect ? 1 : 0,
        });
      }
    });
  }

  @override
  Future<void> deleteQuestion(int id) async {
    final db = await _database;
    await db.delete('Questions', where: 'id = ?', whereArgs: [id]);
  }

  // --- Scheduled Timed Exams ---

  @override
  Future<List<ScheduledExam>> getScheduledExams() async {
    final db = await _database;
    final rows = await db.query(
      'ScheduledExams',
      orderBy: 'is_completed ASC, exam_date ASC',
    );
    return rows.map(ScheduledExam.fromMap).toList();
  }

  @override
  Future<ScheduledExam> createScheduledExam(ScheduledExam exam) async {
    final db = await _database;
    final id = await db.insert('ScheduledExams', exam.toMap());
    return ScheduledExam(
      id: id,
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
  }

  @override
  Future<void> updateScheduledExam(ScheduledExam exam) async {
    if (exam.id == null) return;
    final db = await _database;
    await db.update(
      'ScheduledExams',
      exam.toMap(),
      where: 'id = ?',
      whereArgs: [exam.id],
    );
  }

  @override
  Future<void> deleteScheduledExam(int id) async {
    final db = await _database;
    await db.delete('ScheduledExams', where: 'id = ?', whereArgs: [id]);
  }

  // --- Spaced Repetition (SRS) ---

  @override
  Future<List<QuestionSrs>> getAllQuestionSrs() async {
    final db = await _database;
    final rows = await db.query('QuestionSrs', orderBy: 'due_at ASC');
    return rows.map(QuestionSrs.fromMap).toList();
  }

  @override
  Future<void> upsertQuestionSrs(QuestionSrs record) async {
    final db = await _database;
    await db.insert(
      'QuestionSrs',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Offline-First Sync Queue ---

  @override
  Future<List<SyncQueueItem>> getSyncQueue({bool pendingOnly = false}) async {
    final db = await _database;
    final rows = await db.query(
      'SyncQueue',
      where: pendingOnly ? "status = 'pending'" : null,
      orderBy: 'id DESC',
    );
    return rows.map(SyncQueueItem.fromMap).toList();
  }

  @override
  Future<void> enqueueSyncItem(SyncQueueItem item) async {
    final db = await _database;
    await db.insert('SyncQueue', item.toMap());
  }

  @override
  Future<void> markSyncItemsSynced(List<int> ids) async {
    if (ids.isEmpty) return;
    final db = await _database;
    final placeholders = List.filled(ids.length, '?').join(',');
    await db.rawUpdate(
      "UPDATE SyncQueue SET status = 'synced' WHERE id IN ($placeholders)",
      ids,
    );
  }

  @override
  Future<void> clearSyncedQueueItems() async {
    final db = await _database;
    await db.delete('SyncQueue', where: "status = 'synced'");
  }

  // --- Integrity & Portable JSON Snapshots ---

  @override
  Future<String> checkDatabaseIntegrity() async {
    final db = await _database;
    final rows = await db.rawQuery('PRAGMA integrity_check');
    if (rows.isEmpty) return 'unknown';
    return (rows.first.values.first ?? 'unknown').toString();
  }

  @override
  Future<Map<String, dynamic>> exportJsonSnapshot() async {
    final db = await _database;
    final subjects = await db.query('Subjects', orderBy: 'id ASC');
    final chapters = await db.query('Chapters', orderBy: 'id ASC');
    final questions = await db.query('Questions', orderBy: 'id ASC');
    final options = await db.query('Options', orderBy: 'id ASC');
    final attempts = await db.query('QuizAttempts', orderBy: 'id ASC');
    final exams = await db.query('ScheduledExams', orderBy: 'id ASC');
    final srs = await db.query('QuestionSrs', orderBy: 'question_id ASC');
    return {
      'schemaVersion': _dbVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'subjects': subjects,
      'chapters': chapters,
      'questions': questions,
      'options': options,
      'attempts': attempts,
      'scheduledExams': exams,
      'srs': srs,
    };
  }

  @override
  Future<void> importJsonSnapshot(Map<String, dynamic> snapshot) async {
    final subjects = snapshot['subjects'];
    final chapters = snapshot['chapters'];
    final questions = snapshot['questions'];
    final options = snapshot['options'];
    if (subjects is! List || chapters is! List || questions is! List || options is! List) {
      throw const FormatException('Invalid JSON snapshot structure.');
    }

    final db = await _database;
    await db.transaction((txn) async {
      for (final rawSub in subjects) {
        final s = Map<String, dynamic>.from(rawSub as Map);
        final subjId = await txn.insert(
          'Subjects',
          {
            'name': (s['name'] as String?) ?? 'Course',
            'department_name':
                (s['department_name'] as String?) ?? 'General',
            'course_code': (s['course_code'] as String?) ?? '',
            'credits': (s['credits'] as num?)?.toInt() ?? 3,
            'description': (s['description'] as String?) ?? '',
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        final deptId = await _ensureDepartmentRow(
          txn,
          (s['department_name'] as String?) ?? 'General',
        );
        final existingCourse = await txn.query(
          'Courses',
          where: 'subject_id = ?',
          whereArgs: [subjId],
          limit: 1,
        );
        if (existingCourse.isEmpty) {
          await txn.insert('Courses', {
            'name': (s['name'] as String?) ?? 'Course',
            'code': (s['course_code'] as String?) ?? '',
            'description': (s['description'] as String?) ?? '',
            'department_id': deptId,
            'subject_id': subjId,
            'credits': (s['credits'] as num?)?.toInt() ?? 3,
          });
        }
      }
      for (final rawCh in chapters) {
        final ch = Map<String, dynamic>.from(rawCh as Map);
        await txn.insert(
          'Chapters',
          {
            'subject_id': (ch['subject_id'] as num?)?.toInt() ?? 1,
            'title': (ch['title'] as String?) ?? 'Chapter',
            'description': (ch['description'] as String?) ?? '',
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      for (final rawQ in questions) {
        final q = Map<String, dynamic>.from(rawQ as Map);
        final newQId = await txn.insert('Questions', {
          'chapter_id': (q['chapter_id'] as num?)?.toInt() ?? 1,
          'question_text': (q['question_text'] as String?) ?? '',
          'question_type': (q['question_type'] as String?) ?? 'multiple_choice',
          'difficulty': (q['difficulty'] as String?) ?? 'medium',
          'explanation': (q['explanation'] as String?) ?? '',
          'hint_text': q['hint_text'],
          'tags': (q['tags'] as String?) ?? '',
        });
        final origQId = q['id'];
        for (final rawO in options) {
          final o = Map<String, dynamic>.from(rawO as Map);
          if (o['question_id'] == origQId) {
            await txn.insert('Options', {
              'question_id': newQId,
              'option_text': (o['option_text'] as String?) ?? '',
              'is_correct': (o['is_correct'] as num?)?.toInt() ?? 0,
            });
          }
        }
      }
      await _recountDepartmentCourses(txn);
    });
  }
}
