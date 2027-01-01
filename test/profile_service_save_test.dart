import 'package:flutter_test/flutter_test.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  group('ProfileService.saveProfile', () {
    test('stores name, department, and optional studentId with id=1', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService();
      await db.initialize();
      final service = ProfileService(db);

      final ok = await service.saveProfile(
        name: '  Amina Hassan  ',
        department: 'Electrical Engineering',
        studentId: ' EE-1042 ',
      );

      expect(ok, isTrue);
      final stored = await db.getPrimaryProfile();
      expect(stored, isNotNull);
      expect(stored!.id, 1);
      expect(stored.name, 'Amina Hassan');
      expect(stored.department, 'Electrical Engineering');
      expect(stored.studentId, 'EE-1042');
    });

    test('overwrites existing id=1 profile on update without duplicating rows', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      await db.initialize();
      final service = ProfileService(db);

      final ok = await service.saveProfile(
        name: 'Jordan Lee',
        department: 'Mathematics',
        studentId: 'MATH-77',
      );

      expect(ok, isTrue);
      final users = await db.getUsers();
      expect(users.length, 1);
      expect(users.first.name, 'Jordan Lee');
      expect(users.first.department, 'Mathematics');
      expect(users.first.studentId, 'MATH-77');
    });
  });
}
