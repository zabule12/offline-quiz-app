import 'option.dart';
import 'question.dart';

/// Holds a [Question] together with its canonical [options] and display-ordered [displayOptions].
class QuizQuestionItem {
  const QuizQuestionItem({
    required this.question,
    required this.options,
    required this.displayOptions,
  });

  final Question question;

  /// Canonical options as stored in SQLite (sorted by ID ascending).
  final List<Option> options;

  /// Presentation options (shuffled when configured, or canonical).
  final List<Option> displayOptions;

  /// Extracts matching pairs `"Left => Right"` from canonical options.
  List<(String left, String right)> get matchingPairs {
    final pairs = <(String, String)>[];
    for (final opt in options) {
      final pair = opt.matchingPair;
      if (pair != null) pairs.add(pair);
    }
    return pairs;
  }

  /// Extracts canonical ordered sequence items for `ordering` questions.
  List<String> get canonicalSequence =>
      options.map((o) => o.optionText).toList();

  /// Extracts accepted fill-in-the-blank answers (lowercase-comparable).
  List<String> get acceptedBlankAnswers => options
      .where((o) => o.isCorrect && o.optionText.trim().isNotEmpty)
      .map((o) => o.optionText.trim())
      .toList();
}

/// Captures a student's in-progress answer before submission.
class StudentDraftAnswer {
  const StudentDraftAnswer({
    this.selectedOptionId,
    this.selectedAnswerText,
    this.hintsUsed = 0,
    this.isCheckedInStudyMode = false,
  });

  final int? selectedOptionId;
  final String? selectedAnswerText;
  final int hintsUsed;
  final bool isCheckedInStudyMode;

  bool get hasAnswer =>
      selectedOptionId != null ||
      (selectedAnswerText != null && selectedAnswerText!.trim().isNotEmpty);

  StudentDraftAnswer copyWith({
    int? selectedOptionId,
    bool clearOptionId = false,
    String? selectedAnswerText,
    bool clearAnswerText = false,
    int? hintsUsed,
    bool? isCheckedInStudyMode,
  }) {
    return StudentDraftAnswer(
      selectedOptionId: clearOptionId
          ? null
          : (selectedOptionId ?? this.selectedOptionId),
      selectedAnswerText: clearAnswerText
          ? null
          : (selectedAnswerText ?? this.selectedAnswerText),
      hintsUsed: hintsUsed ?? this.hintsUsed,
      isCheckedInStudyMode:
          isCheckedInStudyMode ?? this.isCheckedInStudyMode,
    );
  }
}

/// Evaluation result for a single question.
class QuestionEvaluation {
  const QuestionEvaluation({
    required this.item,
    this.selectedOptionId,
    this.selectedAnswerText,
    required this.isCorrect,
    required this.wasSkipped,
    required this.studentAnswerDisplay,
    required this.correctAnswerDisplay,
  });

  final QuizQuestionItem item;
  final int? selectedOptionId;
  final String? selectedAnswerText;
  final bool isCorrect;
  final bool wasSkipped;
  final String studentAnswerDisplay;
  final String correctAnswerDisplay;
}

/// Aggregate evaluation result for an entire quiz attempt.
class QuizEvaluationResult {
  const QuizEvaluationResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.skippedCount,
    required this.scorePercentage,
    required this.timeTaken,
    required this.details,
  });

  final int totalQuestions;
  final int correctAnswers;
  final int incorrectAnswers;
  final int skippedCount;
  final double scorePercentage;
  final Duration timeTaken;
  final List<QuestionEvaluation> details;
}

/// Detailed review record loaded from `AttemptAnswers` joined with `Questions`.
class AttemptAnswerDetail {
  const AttemptAnswerDetail({
    required this.question,
    required this.options,
    this.selectedOptionId,
    this.selectedAnswerText,
    required this.isCorrect,
    required this.studentAnswerDisplay,
    required this.correctAnswerDisplay,
  });

  final Question question;
  final List<Option> options;
  final int? selectedOptionId;
  final String? selectedAnswerText;
  final bool isCorrect;
  final String studentAnswerDisplay;
  final String correctAnswerDisplay;

  bool get wasSkipped =>
      selectedOptionId == null &&
      (selectedAnswerText == null || selectedAnswerText!.trim().isEmpty);
}

/// Lightweight record linking an attempt answer to its [QuestionType] for analytics.
class AttemptTypeRecord {
  const AttemptTypeRecord({
    required this.questionType,
    required this.isCorrect,
  });

  final QuestionType questionType;
  final bool isCorrect;
}

/// Metadata for an exported local SQLite backup file.
class BackupFileInfo {
  const BackupFileInfo({
    required this.path,
    required this.fileName,
    required this.createdAt,
    required this.sizeBytes,
  });

  final String path;
  final String fileName;
  final DateTime createdAt;
  final int sizeBytes;
}
