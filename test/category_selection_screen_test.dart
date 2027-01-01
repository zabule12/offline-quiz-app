import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/screens/category_selection_screen.dart';
import 'package:offline_quiz_app/screens/question_type_screen.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:offline_quiz_app/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'CategorySelectionScreen displays 5 categories, highlights selection, blocks empty continue, and navigates',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      await tester.pumpWidget(
        MaterialApp(home: CategorySelectionScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Question Categories'), findsOneWidget);
      expect(find.byType(CategoryCard), findsNWidgets(5));
      expect(find.text('Multiple Choice'), findsOneWidget);
      expect(find.text('True / False'), findsOneWidget);
      expect(find.text('Matching'), findsOneWidget);
      expect(find.text('Fill in the Blank'), findsOneWidget);
      expect(find.text('Short Answer'), findsOneWidget);

      // Continue button disabled until a category is chosen
      final continueFinder = find.byKey(const Key('category_continue_button'));
      expect(tester.widget<FilledButton>(continueFinder).onPressed, isNull);

      // Select True / False
      final tfCard = find.text('True / False');
      await tester.ensureVisible(tfCard);
      await tester.pumpAndSettle();
      await tester.tap(tfCard);
      await tester.pumpAndSettle();

      expect(find.text('True / False Selected'), findsOneWidget);
      expect(find.text('Selected'), findsOneWidget);
      expect(tester.widget<FilledButton>(continueFinder).onPressed, isNotNull);

      // Navigate to QuestionTypeScreen
      await tester.tap(continueFinder);
      await tester.pumpAndSettle();
      expect(find.byType(QuestionTypeScreen), findsOneWidget);
      expect(find.text('True / False Quiz'), findsOneWidget);
    },
  );
}
