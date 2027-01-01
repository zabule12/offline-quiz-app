import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  group('SecurityService', () {
    const security = SecurityService();

    test('hashes secrets with salt and verifies cleanly', () {
      final salt = security.generateSalt();
      final hash = security.hashSecret('pass1234', salt);
      expect(security.verifySecret('pass1234', salt, hash), isTrue);
      expect(security.verifySecret('wrong', salt, hash), isFalse);
    });

    test('wraps and verifies JSON backup checksum envelope', () {
      final envelope = security.wrapWithIntegrity({
        'questions': [
          {'id': 1, 'prompt': 'Sample'},
        ],
      });
      final unwrapped = security.unwrapAndVerify(envelope);
      expect(unwrapped['questions'], isA<List<dynamic>>());

      expect(
        () => security.unwrapAndVerify(envelope.replaceAll('Sample', 'Tamper')),
        throwsFormatException,
      );
    });
  });

  group('AuthService (Offline Multi-Account & PIN Lock)', () {
    test('registers, signs in, resets password via recovery code, and checks PIN', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService();
      await db.initialize();
      final auth = AuthService(db);

      final reg = await auth.register(
        username: 'ada_lovelace',
        displayName: 'Ada Lovelace',
        department: 'Computer Science',
        studentId: 'CS-1843',
        password: 'secret',
        role: AccountRole.instructor,
      );
      expect(reg.account.isInstructor, isTrue);
      expect(reg.recoveryCode.contains('-'), isTrue);

      await auth.signOut();
      expect(await auth.getActiveAccount(), isNull);

      await auth.resetPasswordWithRecoveryCode(
        username: 'ada_lovelace',
        recoveryCode: reg.recoveryCode,
        newPassword: 'newpass',
      );
      final signed = await auth.signIn(
        username: 'ada_lovelace',
        password: 'newpass',
      );
      expect(signed.username, 'ada_lovelace');

      await auth.setAppLockPin('4321');
      expect(await auth.hasAppLockPin(), isTrue);
      expect(await auth.verifyAppLockPin('4321'), isTrue);
      expect(await auth.verifyAppLockPin('0000'), isFalse);
    });
  });

  group('SrsService', () {
    test('progresses intervals 1->3->7->14->30 and resets on miss', () async {
      final db = FakeDatabaseService();
      await db.initialize();
      final srs = SrsService(db);
      final t0 = DateTime(2026, 12, 1);

      final miss = srs.computeNext(questionId: 1, isCorrect: false, now: t0);
      expect(miss.dueAt.difference(t0).inDays, 1);
      final r1 = srs.computeNext(questionId: 1, existing: miss, isCorrect: true, now: t0);
      expect(r1.dueAt.difference(t0).inDays, 1);
      final r2 = srs.computeNext(questionId: 1, existing: r1, isCorrect: true, now: t0);
      expect(r2.dueAt.difference(t0).inDays, 3);
      final r3 = srs.computeNext(questionId: 1, existing: r2, isCorrect: true, now: t0);
      expect(r3.dueAt.difference(t0).inDays, 7);
      final r4 = srs.computeNext(questionId: 1, existing: r3, isCorrect: true, now: t0);
      expect(r4.dueAt.difference(t0).inDays, 14);
      final r5 = srs.computeNext(questionId: 1, existing: r4, isCorrect: true, now: t0);
      expect(r5.dueAt.difference(t0).inDays, 30);
    });
  });

  group('AppController CRUD, Scheduled Exams, Sync Queue & Localization', () {
    test('creates content, schedules exams, queues sync items, and switches RTL language', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final ctrl = AppController(database: db);
      await ctrl.initialize();

      final newSubj = await ctrl.createSubject(
        const Subject(
          name: 'Networks',
          departmentName: 'Computer Science',
          courseCode: 'CS-401',
        ),
      );
      final newChap = await ctrl.createChapter(
        Chapter(subjectId: newSubj.id!, title: 'TCP/IP'),
      );
      final newQ = await ctrl.createQuestion(
        Question(
          chapterId: newChap.id!,
          questionText: 'Which protocol is connection-oriented?',
          questionType: QuestionType.multipleChoice,
          difficulty: Difficulty.easy,
          explanation: 'TCP uses a three-way handshake.',
        ),
        const [
          Option(questionId: 0, optionText: 'TCP', isCorrect: true),
          Option(questionId: 0, optionText: 'UDP', isCorrect: false),
        ],
      );
      expect(newQ.id, isNotNull);

      await ctrl.addScheduledExam(
        ScheduledExam(
          subjectId: newSubj.id!,
          chapterId: newChap.id!,
          title: 'Midterm Networks',
          durationSeconds: 600,
          examDate: DateTime.now().add(const Duration(days: 5)),
          createdAt: DateTime.now(),
        ),
      );
      expect(ctrl.scheduledExams.length, 1);
      expect(ctrl.pendingSyncCount, greaterThanOrEqualTo(4));
      final synced = await ctrl.simulateCloudSync();
      expect(synced, greaterThanOrEqualTo(4));
      expect(ctrl.pendingSyncCount, 0);

      await ctrl.setLanguage(AppLanguage.ar);
      expect(ctrl.language.direction, TextDirection.rtl);
      expect(ctrl.tr('tab_dashboard'), 'الرئيسية');

      await ctrl.setTextScaleFactor(1.2);
      expect(ctrl.textScaleFactor, closeTo(1.2, 0.001));
      await ctrl.setHighContrast(true);
      expect(ctrl.highContrast, isTrue);

      expect(await ctrl.checkDatabaseIntegrity(), 'ok');
    });
  });
}
