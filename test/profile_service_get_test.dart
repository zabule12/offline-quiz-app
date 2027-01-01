import 'package:flutter_test/flutter_test.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  group('ProfileService.getProfile and updateProfileField', () {
    test('returns null when no profile exists', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService();
      await db.initialize();
      final service = ProfileService(db);

      expect(await service.getProfile(), isNull);
    });

    test('returns map with name, department, studentId, createdAt after save', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService();
      await db.initialize();
      final service = ProfileService(db);

      await service.saveProfile(
        name: 'Sara Ali',
        department: 'Physics',
        studentId: 'PHY-310',
      );

      final profile = await service.getProfile();
      expect(profile, isNotNull);
      expect(profile!['name'], 'Sara Ali');
      expect(profile['department'], 'Physics');
      expect(profile['studentId'], 'PHY-310');
      expect(DateTime.tryParse(profile['createdAt'] as String), isNotNull);
    });

    test('updateProfileField validates field name and updates individual field', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      await db.initialize();
      final service = ProfileService(db);

      final updated = await service.updateProfileField('department', 'Business');
      expect(updated?['department'], 'Business');
      expect(updated?['name'], 'Alex Morgan');

      expect(
        () => service.updateProfileField('unknown_field', 'val'),
        throwsArgumentError,
      );
    });
  });
}
