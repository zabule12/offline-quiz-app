import 'package:flutter_test/flutter_test.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  group('ProfileService.initializeProfile', () {
    test('returns isNew=true and showSetup=true when no profile exists', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: false);
      await db.initialize();
      final service = ProfileService(db);

      final result = await service.initializeProfile();

      expect(result['isNew'], isTrue);
      expect(result['showSetup'], isTrue);
      expect(result.containsKey('userData'), isFalse);
    });

    test('returns isNew=false, showSetup=false, and userData when profile exists', () async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      await db.initialize();
      final service = ProfileService(db);

      final result = await service.initializeProfile();

      expect(result['isNew'], isFalse);
      expect(result['showSetup'], isFalse);
      final userData = result['userData'] as Map<String, dynamic>;
      expect(userData['name'], 'Alex Morgan');
      expect(userData['department'], 'Computer Science');
      expect(userData['studentId'], 'CS-2026-001');
    });
  });
}
