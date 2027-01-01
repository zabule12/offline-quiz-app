import 'package:flutter_test/flutter_test.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  group('ProfileService.resetProfile', () {
    test('clears profile and quiz history so app behaves as first launch', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      await db.initialize();
      final service = ProfileService(db);

      await db.saveQuizAttempt(
        QuizAttempt(
          userId: 1,
          subjectId: 1,
          chapterId: 1,
          mode: QuizMode.study,
          totalQuestions: 5,
          correctAnswers: 4,
          scorePercentage: 80.0,
          completedAt: DateTime.now(),
        ),
        const [],
      );

      expect(await service.getProfile(), isNotNull);
      expect((await db.getQuizAttempts(userId: 1)).length, 1);

      await service.resetProfile();

      expect(await service.getProfile(), isNull);
      expect(await db.getQuizAttempts(userId: 1), isEmpty);
      final init = await service.initializeProfile();
      expect(init['isNew'], isTrue);
      expect(init['showSetup'], isTrue);
    });
  });
}
