import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/models/department_model.dart';
import 'package:offline_quiz_app/widgets/department_card.dart';

void main() {
  testWidgets('DepartmentCard renders name, course count, tap callback, and selected state', (
    WidgetTester tester,
  ) async {
    var tapped = false;
    const dept = DepartmentModel(
      id: 1,
      name: 'Computer Science',
      iconName: 'code',
      courseCount: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DepartmentCard(
            department: dept,
            isSelected: false,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Computer Science'), findsOneWidget);
    expect(find.text('5 available courses'), findsOneWidget);
    expect(find.byIcon(Icons.code_rounded), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    await tester.tap(find.byType(DepartmentCard));
    expect(tapped, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DepartmentCard(
            department: dept,
            isSelected: true,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });
}
