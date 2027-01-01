
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  // Creates one shared database instance for the whole app.
  AppDatabase._privateConstructor();

  static final AppDatabase instance =
      AppDatabase._privateConstructor();

  static Database? _database;

  // Opens the database or returns the existing connection.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Creates the local database file.
  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = '$databasesPath/offline_quiz_app.db';

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDatabase,
    );
  }

  // Creates all tables when the database is first opened.
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE chapters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        FOREIGN KEY (subject_id) REFERENCES subjects(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chapter_id INTEGER NOT NULL,
        question_text TEXT NOT NULL,
        explanation TEXT,
        FOREIGN KEY (chapter_id) REFERENCES chapters(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE options (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question_id INTEGER NOT NULL,
        option_text TEXT NOT NULL,
        is_correct INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (question_id) REFERENCES questions(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE quiz_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject_id INTEGER,
        chapter_id INTEGER,
        score INTEGER NOT NULL DEFAULT 0,
        total_questions INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT NOT NULL,
        FOREIGN KEY (subject_id) REFERENCES subjects(id)
          ON DELETE SET NULL,
        FOREIGN KEY (chapter_id) REFERENCES chapters(id)
          ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE attempt_answers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        attempt_id INTEGER NOT NULL,
        question_id INTEGER NOT NULL,
        selected_option_id INTEGER,
        is_correct INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (attempt_id) REFERENCES quiz_attempts(id)
          ON DELETE CASCADE,
        FOREIGN KEY (question_id) REFERENCES questions(id),
        FOREIGN KEY (selected_option_id) REFERENCES options(id)
          ON DELETE SET NULL
      )
    ''');
  }
}
