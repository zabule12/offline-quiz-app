import 'package:flutter_test/flutter_test.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  group('ProfileService edge cases', () {
    test('rejects empty name and prevents saving', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService();
      await db.initialize();
      final service = ProfileService(db);

      final ok = await service.saveProfile(
        name: '   ',
        department: 'Computer Science',
      );

      expect(ok, isFalse);
      expect(await service.getProfile(), isNull);
    });

    test('handles null or blank student ID gracefully', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService();
      await db.initialize();
      final service = ProfileService(db);

      final ok = await service.saveProfile(
        name: 'Nadia Omar',
        department: 'Chemistry',
        studentId: '   ',
      );

      expect(ok, isTrue);
      final profile = await service.getProfile();
      expect(profile?['studentId'], isNull);

      final activeUser = await service.getActiveProfileUser();
      expect(activeUser?.displayStudentId, 'Not provided');
    });

    test('handles duplicate student ID across legacy rows without crashing', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: false);
      await db.initialize();
      // Create legacy rows (id=1 and id=2) where id=2 holds the studentId.
      final first = await db.createUser('Legacy One');
      final second = await db.createUser('Legacy Two');
      await db.updateUser(
        second.copyWith(department: 'Physics', studentId: 'DUP-2026'),
      );
      expect(first.id, 1);

      final service = ProfileService(db);
      final ok = await service.saveProfile(
        name: 'Updated Student',
        department: 'Computer Science',
        studentId: 'DUP-2026',
      );

      expect(ok, isTrue);
      final profile = await service.getProfile();
      expect(profile?['name'], 'Updated Student');
      expect(profile?['studentId'], 'DUP-2026');
    });
  });
}
