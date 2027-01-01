import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/main.dart';
import 'package:offline_quiz_app/screens/category_selection_screen.dart';
import 'package:offline_quiz_app/screens/question_detail_screen.dart';
import 'package:offline_quiz_app/screens/question_type_screen.dart';
import 'package:offline_quiz_app/screens/quiz_screen.dart';
import 'package:offline_quiz_app/services/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_database_service.dart';

void main() {
  testWidgets(
    'Category flow integration: Launch -> Categories -> Select Short Answer -> Question Detail -> Typed Quiz',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = FakeDatabaseService(seedDefaultProfile: true);
      final controller = AppController(database: db);
      await controller.initialize();

      await tester.pumpWidget(OfflineQuizApp(controller: controller));
      await tester.pumpAndSettle();

      // 1. Tap Categories tab
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      expect(find.byType(CategorySelectionScreen), findsOneWidget);

      // 2. Select Short Answer category & continue
      final saCard = find.text('Short Answer');
      await tester.ensureVisible(saCard);
      await tester.pumpAndSettle();
      await tester.tap(saCard);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('category_continue_button')));
      await tester.pumpAndSettle();

      // 3. QuestionTypeScreen displays only Short Answer questions
      expect(find.byType(QuestionTypeScreen), findsOneWidget);
      expect(find.text('Short Answer Quiz'), findsOneWidget);

      // 4. Open QuestionDetailScreen and test navigation
      await tester.tap(find.textContaining('verification'));
      await tester.pumpAndSettle();
      expect(find.byType(QuestionDetailScreen), findsOneWidget);
      expect(find.text('Question 1 of 3'), findsOneWidget);

      // 5. Launch strictly-typed QuizScreen
      await tester.tap(find.text('Full Quiz'));
      await tester.pumpAndSettle();
      expect(find.byType(QuizScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Short Answer Quiz'),
        ),
        findsOneWidget,
      );
      expect(find.text('Question 1 of 3'), findsOneWidget);
    },
  );
}
