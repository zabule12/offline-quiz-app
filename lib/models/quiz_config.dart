import 'question.dart';
import 'quiz_attempt.dart';

/// Timer strategy for a quiz session.
enum TimerMode {
  none('No Timer'),
  totalQuiz('Total Quiz Timer'),
  perQuestion('Per-Question Timer');

  const TimerMode(this.label);
  final String label;
}

/// Configuration parameters chosen by the student before starting a quiz.
class QuizConfig {
  const QuizConfig({
    this.mode = QuizMode.study,
    this.difficultyFilter,
    this.progressiveDifficulty = false,
    this.questionTypeFilter,
    this.tagFilter,
    this.keywordSearch = '',
    this.shuffleQuestions = true,
    this.shuffleOptions = true,
    this.timerMode = TimerMode.none,
    this.timerSeconds = 300,
    this.maxHintsPerQuestion = 1,
  });

  final QuizMode mode;
  final Difficulty? difficultyFilter;
  final bool progressiveDifficulty;
  final QuestionType? questionTypeFilter;
  final String? tagFilter;
  final String keywordSearch;
  final bool shuffleQuestions;
  final bool shuffleOptions;
  final TimerMode timerMode;
  final int timerSeconds;
  final int maxHintsPerQuestion;

  QuizConfig copyWith({
    QuizMode? mode,
    Difficulty? difficultyFilter,
    bool clearDifficulty = false,
    bool? progressiveDifficulty,
    QuestionType? questionTypeFilter,
    bool clearQuestionType = false,
    String? tagFilter,
    bool clearTag = false,
    String? keywordSearch,
    bool? shuffleQuestions,
    bool? shuffleOptions,
    TimerMode? timerMode,
    int? timerSeconds,
    int? maxHintsPerQuestion,
  }) {
    return QuizConfig(
      mode: mode ?? this.mode,
      difficultyFilter: clearDifficulty
          ? null
          : (difficultyFilter ?? this.difficultyFilter),
      progressiveDifficulty:
          progressiveDifficulty ?? this.progressiveDifficulty,
      questionTypeFilter: clearQuestionType
          ? null
          : (questionTypeFilter ?? this.questionTypeFilter),
      tagFilter: clearTag ? null : (tagFilter ?? this.tagFilter),
      keywordSearch: keywordSearch ?? this.keywordSearch,
      shuffleQuestions: shuffleQuestions ?? this.shuffleQuestions,
      shuffleOptions: shuffleOptions ?? this.shuffleOptions,
      timerMode: timerMode ?? this.timerMode,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      maxHintsPerQuestion: maxHintsPerQuestion ?? this.maxHintsPerQuestion,
    );
  }
}
