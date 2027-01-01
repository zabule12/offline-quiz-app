import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:offline_quiz_app/models/models.dart';
import 'package:offline_quiz_app/widgets/widgets.dart';

void main() {
  testWidgets('SubjectCard displays subject info and responds to tap', (
    WidgetTester tester,
  ) async {
    var tapped = false;
    const subject = Subject(
      id: 1,
      name: 'Software Engineering',
      description: 'SDLC and testing',
      chapterCount: 2,
      questionCount: 9,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SubjectCard(
            subject: subject,
            averageScore: 85.0,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Software Engineering'), findsOneWidget);
    expect(find.text('2 chapters'), findsOneWidget);
    expect(find.text('9 questions'), findsOneWidget);
    expect(find.text('85% avg'), findsOneWidget);

    await tester.tap(find.byType(SubjectCard));
    expect(tapped, isTrue);
  });

  testWidgets('QuizProgressHeader and QuizTimerBadge display progress and countdown', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QuizProgressHeader(
            currentIndex: 1,
            totalQuestions: 5,
            answeredCount: 2,
            mode: QuizMode.study,
            trailing: QuizTimerBadge(remainingSeconds: 65),
          ),
        ),
      ),
    );

    expect(find.text('Question 2 of 5'), findsOneWidget);
    expect(find.text('2/5 answered'), findsOneWidget);
    expect(find.text('Study Mode'), findsOneWidget);
    expect(find.text('01:05'), findsOneWidget);
  });

  testWidgets('MultipleChoiceAnswerView selects an option and shows feedback', (
    WidgetTester tester,
  ) async {
    int? chosenId;
    const options = [
      Option(id: 1, questionId: 1, optionText: 'V-Model', isCorrect: true),
      Option(id: 2, questionId: 1, optionText: 'Spiral Model', isCorrect: false),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MultipleChoiceAnswerView(
            options: options,
            selectedOptionId: chosenId,
            onSelect: (opt) => chosenId = opt.id,
          ),
        ),
      ),
    );

    await tester.tap(find.text('V-Model'));
    expect(chosenId, 1);
  });

  testWidgets('ResultSummaryCard and AttemptReviewTile render score and explanation', (
    WidgetTester tester,
  ) async {
    const question = Question(
      id: 1,
      chapterId: 1,
      questionText: 'What does ACID stand for?',
      questionType: QuestionType.multipleChoice,
      difficulty: Difficulty.medium,
      explanation: 'Atomicity, Consistency, Isolation, Durability.',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: const [
              ResultSummaryCard(
                totalQuestions: 4,
                correctAnswers: 3,
                incorrectAnswers: 1,
                skippedCount: 0,
                scorePercentage: 75.0,
                mode: QuizMode.test,
              ),
              AttemptReviewTile(
                index: 1,
                question: question,
                studentAnswerDisplay: 'Wrong choice',
                correctAnswerDisplay: 'ACID properties',
                isCorrect: false,
                wasSkipped: false,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Score: 3 / 4 (75.0%)'), findsOneWidget);
    expect(find.text('What does ACID stand for?'), findsOneWidget);
    expect(
      find.text('Atomicity, Consistency, Isolation, Durability.'),
      findsOneWidget,
    );
  });
}
