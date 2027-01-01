import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/models/course_model.dart';
import 'package:offline_quiz_app/widgets/course_card.dart';

void main() {
  testWidgets('CourseCard renders name, code, tap callback, and active state', (
    WidgetTester tester,
  ) async {
    var tapped = false;
    const course = CourseModel(
      id: 1,
      name: 'Data Structures & Algorithms',
      code: 'CS-201',
      departmentId: 1,
      chapterCount: 2,
      questionCount: 7,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseCard(
            course: course,
            isSelected: false,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Data Structures & Algorithms'), findsOneWidget);
    expect(find.text('CS-201'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

    await tester.tap(find.byType(CourseCard));
    expect(tapped, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseCard(
            course: course,
            isSelected: true,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });
}
