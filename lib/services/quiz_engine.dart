import 'dart:convert';
import 'dart:math';

import '../models/models.dart';
import 'database_service.dart';

/// Handles quiz question retrieval, filtering, shuffling, answer evaluation,
/// and score/percentage calculation across all supported question types.
class QuizEngine {
  QuizEngine(this._database);

  final DatabaseService _database;

  /// Loads and prepares questions for a single [chapterId] using [config].
  Future<List<QuizQuestionItem>> loadChapterQuiz(
    int chapterId,
    QuizConfig config, {
    Random? random,
  }) async {
    final questions = await _database.getQuestionsByChapter(chapterId);
    return _hydrateAndPrepare(questions, config, random: random);
  }

  /// Loads and prepares questions across all chapters of a [subjectId].
  Future<List<QuizQuestionItem>> loadSubjectQuiz(
    int subjectId,
    QuizConfig config, {
    Random? random,
  }) async {
    final questions = await _database.getQuestionsBySubject(subjectId);
    return _hydrateAndPrepare(questions, config, random: random);
  }

  /// Loads and prepares questions strictly filtered to [type].
  Future<List<QuizQuestionItem>> loadQuestionsByType(
    QuestionType type,
    QuizConfig config, {
    Random? random,
  }) async {
    final questions = await _database.getQuestionsByType(type);
    final strictConfig = config.copyWith(questionTypeFilter: type);
    return _hydrateAndPrepare(questions, strictConfig, random: random);
  }

  Future<Map<QuestionType, int>> getQuestionCountsByType() {
    return _database.getQuestionCountsByType();
  }

  Future<Map<QuestionType, int>> getQuestionCountsByTypeForChapter(
    int chapterId,
  ) {
    return _database.getQuestionCountsByTypeForChapter(chapterId);
  }

  Future<List<QuizQuestionItem>> _hydrateAndPrepare(
    List<Question> questions,
    QuizConfig config, {
    Random? random,
  }) async {
    if (questions.isEmpty) return const [];
    final ids = questions.map((q) => q.id).whereType<int>().toList();
    final optionsByQuestion = await _database.getOptionsForQuestions(ids);

    final rawItems = questions.map((q) {
      final opts = q.id != null
          ? (optionsByQuestion[q.id!] ?? const <Option>[])
          : const <Option>[];
      return QuizQuestionItem(
        question: q,
        options: opts,
        displayOptions: opts,
      );
    }).toList();

    return prepareQuestions(rawItems, config, random: random);
  }

  /// Filters, orders, and shuffles [rawItems] according to [config].
  ///
  /// Kept pure so unit tests can verify filtering, progressive ordering, and
  /// deterministic shuffling without SQLite I/O.
  List<QuizQuestionItem> prepareQuestions(
    List<QuizQuestionItem> rawItems,
    QuizConfig config, {
    Random? random,
  }) {
    final rng = random ?? Random();
    final keyword = config.keywordSearch.trim().toLowerCase();
    final tagFilter = config.tagFilter?.trim().toLowerCase();

    final filtered = rawItems.where((item) {
      final q = item.question;
      if (config.questionTypeFilter != null &&
          q.questionType != config.questionTypeFilter) {
        return false;
      }
      if (config.difficultyFilter != null &&
          !config.progressiveDifficulty &&
          q.difficulty != config.difficultyFilter) {
        return false;
      }
      if (tagFilter != null && tagFilter.isNotEmpty) {
        final hasTag = q.displayTags.any(
          (t) => t.toLowerCase() == tagFilter,
        );
        if (!hasTag) return false;
      }
      if (keyword.isNotEmpty) {
        final haystack = [
          q.questionText,
          q.explanation,
          ...q.displayTags,
        ].join(' ').toLowerCase();
        if (!haystack.contains(keyword)) return false;
      }
      return true;
    }).toList();

    if (config.shuffleQuestions) {
      filtered.shuffle(rng);
    }

    if (config.progressiveDifficulty) {
      filtered.sort(
        (a, b) =>
            a.question.difficulty.weight.compareTo(b.question.difficulty.weight),
      );
    }

    return filtered.map((item) {
      final displayOpts = List<Option>.from(item.options);
      if (config.shuffleOptions && displayOpts.length > 1) {
        // Keep True before False or shuffle? Shuffling all multi-item options
        // is safe; for true/false we keep True/False order predictable unless shuffled.
        if (item.question.questionType != QuestionType.trueFalse) {
          displayOpts.shuffle(rng);
        }
      }
      return QuizQuestionItem(
        question: item.question,
        options: item.options,
        displayOptions: displayOpts,
      );
    }).toList();
  }

  /// Evaluates a single [item] against the student's selection or text input.
  QuestionEvaluation evaluateSingle(
    QuizQuestionItem item, {
    int? selectedOptionId,
    String? selectedAnswerText,
  }) {
    final question = item.question;
    final hasOption = selectedOptionId != null;
    final hasText =
        selectedAnswerText != null && selectedAnswerText.trim().isNotEmpty;
    final wasSkipped = !hasOption && !hasText;

    switch (question.questionType) {
      case QuestionType.multipleChoice:
      case QuestionType.trueFalse:
        return _evaluateOptionQuestion(
          item,
          selectedOptionId: selectedOptionId,
          selectedAnswerText: selectedAnswerText,
          wasSkipped: wasSkipped,
        );
      case QuestionType.matching:
        return _evaluateMatching(
          item,
          selectedAnswerText: selectedAnswerText,
          wasSkipped: wasSkipped,
        );
      case QuestionType.ordering:
        return _evaluateOrdering(
          item,
          selectedAnswerText: selectedAnswerText,
          wasSkipped: wasSkipped,
        );
      case QuestionType.fillInBlank:
        return _evaluateFillInBlank(
          item,
          selectedAnswerText: selectedAnswerText,
          wasSkipped: wasSkipped,
        );
      case QuestionType.shortAnswer:
        return _evaluateShortAnswer(
          item,
          selectedAnswerText: selectedAnswerText,
          wasSkipped: wasSkipped,
        );
    }
  }

  QuestionEvaluation _evaluateOptionQuestion(
    QuizQuestionItem item, {
    required int? selectedOptionId,
    required String? selectedAnswerText,
    required bool wasSkipped,
  }) {
    final correctOptions = item.options.where((o) => o.isCorrect).toList();
    final correctDisplay = correctOptions.isEmpty
        ? 'Unavailable'
        : correctOptions.map((o) => o.optionText).join(', ');

    Option? chosen;
    if (selectedOptionId != null) {
      final matches =
          item.options.where((o) => o.id == selectedOptionId).toList();
      if (matches.isNotEmpty) chosen = matches.first;
    }

    final isCorrect = chosen != null && chosen.isCorrect;
    final studentDisplay = chosen?.optionText ??
        (selectedAnswerText?.trim().isNotEmpty == true
            ? selectedAnswerText!.trim()
            : 'Skipped');

    return QuestionEvaluation(
      item: item,
      selectedOptionId: selectedOptionId,
      selectedAnswerText: selectedAnswerText,
      isCorrect: isCorrect,
      wasSkipped: wasSkipped,
      studentAnswerDisplay: studentDisplay,
      correctAnswerDisplay: correctDisplay,
    );
  }

  QuestionEvaluation _evaluateMatching(
    QuizQuestionItem item, {
    required String? selectedAnswerText,
    required bool wasSkipped,
  }) {
    final pairs = item.matchingPairs;
    final correctDisplay = pairs.isEmpty
        ? 'Unavailable'
        : pairs.map((p) => '${p.$1} → ${p.$2}').join('; ');

    if (wasSkipped || pairs.isEmpty) {
      return QuestionEvaluation(
        item: item,
        selectedAnswerText: selectedAnswerText,
        isCorrect: false,
        wasSkipped: true,
        studentAnswerDisplay: 'Skipped',
        correctAnswerDisplay: correctDisplay,
      );
    }

    Map<String, String> submitted = {};
    try {
      final decoded = jsonDecode(selectedAnswerText!);
      if (decoded is Map) {
        submitted = decoded.map(
          (k, v) => MapEntry(k.toString().trim(), v.toString().trim()),
        );
      }
    } catch (_) {
      return QuestionEvaluation(
        item: item,
        selectedAnswerText: selectedAnswerText,
        isCorrect: false,
        wasSkipped: false,
        studentAnswerDisplay: selectedAnswerText ?? 'Invalid response',
        correctAnswerDisplay: correctDisplay,
      );
    }

    bool allMatched = submitted.length >= pairs.length;
    if (allMatched) {
      for (final pair in pairs) {
        if ((submitted[pair.$1] ?? '').toLowerCase() !=
            pair.$2.toLowerCase()) {
          allMatched = false;
          break;
        }
      }
    }

    final studentDisplay = submitted.isEmpty
        ? 'Skipped'
        : submitted.entries.map((e) => '${e.key} → ${e.value}').join('; ');

    return QuestionEvaluation(
      item: item,
      selectedAnswerText: selectedAnswerText,
      isCorrect: allMatched,
      wasSkipped: submitted.isEmpty,
      studentAnswerDisplay: studentDisplay,
      correctAnswerDisplay: correctDisplay,
    );
  }

  QuestionEvaluation _evaluateOrdering(
    QuizQuestionItem item, {
    required String? selectedAnswerText,
    required bool wasSkipped,
  }) {
    final canonical = item.canonicalSequence;
    final correctDisplay =
        canonical.isEmpty ? 'Unavailable' : canonical.join(' → ');

    if (wasSkipped || canonical.isEmpty) {
      return QuestionEvaluation(
        item: item,
        selectedAnswerText: selectedAnswerText,
        isCorrect: false,
        wasSkipped: true,
        studentAnswerDisplay: 'Skipped',
        correctAnswerDisplay: correctDisplay,
      );
    }

    List<String> submitted = [];
    try {
      final decoded = jsonDecode(selectedAnswerText!);
      if (decoded is List) {
        submitted = decoded.map((e) => e.toString().trim()).toList();
      }
    } catch (_) {
      return QuestionEvaluation(
        item: item,
        selectedAnswerText: selectedAnswerText,
        isCorrect: false,
        wasSkipped: false,
        studentAnswerDisplay: selectedAnswerText ?? 'Invalid response',
        correctAnswerDisplay: correctDisplay,
      );
    }

    bool exactOrder = submitted.length == canonical.length;
    if (exactOrder) {
      for (int i = 0; i < canonical.length; i++) {
        if (submitted[i].toLowerCase() != canonical[i].trim().toLowerCase()) {
          exactOrder = false;
          break;
        }
      }
    }

    return QuestionEvaluation(
      item: item,
      selectedAnswerText: selectedAnswerText,
      isCorrect: exactOrder,
      wasSkipped: submitted.isEmpty,
      studentAnswerDisplay:
          submitted.isEmpty ? 'Skipped' : submitted.join(' → '),
      correctAnswerDisplay: correctDisplay,
    );
  }

  QuestionEvaluation _evaluateFillInBlank(
    QuizQuestionItem item, {
    required String? selectedAnswerText,
    required bool wasSkipped,
  }) {
    final accepted = item.acceptedBlankAnswers;
    final correctDisplay =
        accepted.isEmpty ? 'Unavailable' : accepted.first;

    if (wasSkipped) {
      return QuestionEvaluation(
        item: item,
        selectedAnswerText: selectedAnswerText,
        isCorrect: false,
        wasSkipped: true,
        studentAnswerDisplay: 'Skipped',
        correctAnswerDisplay: correctDisplay,
      );
    }

    final normalizedStudent = _normalizeText(selectedAnswerText!);
    final isCorrect = accepted.any(
      (ans) => _normalizeText(ans) == normalizedStudent,
    );

    return QuestionEvaluation(
      item: item,
      selectedAnswerText: selectedAnswerText.trim(),
      isCorrect: isCorrect,
      wasSkipped: false,
      studentAnswerDisplay: selectedAnswerText.trim(),
      correctAnswerDisplay: correctDisplay,
    );
  }

  QuestionEvaluation _evaluateShortAnswer(
    QuizQuestionItem item, {
    required String? selectedAnswerText,
    required bool wasSkipped,
  }) {
    final accepted = item.acceptedBlankAnswers;
    final correctDisplay =
        accepted.isEmpty ? 'Unavailable' : accepted.first;

    if (wasSkipped || accepted.isEmpty) {
      return QuestionEvaluation(
        item: item,
        selectedAnswerText: selectedAnswerText,
        isCorrect: false,
        wasSkipped: true,
        studentAnswerDisplay: 'Skipped',
        correctAnswerDisplay: correctDisplay,
      );
    }

    final normalizedStudent = _normalizeText(selectedAnswerText!);
    final isCorrect = accepted.any((ans) {
      final normAns = _normalizeText(ans);
      if (normAns.isEmpty) return false;
      return normalizedStudent == normAns || normalizedStudent.contains(normAns);
    });

    return QuestionEvaluation(
      item: item,
      selectedAnswerText: selectedAnswerText.trim(),
      isCorrect: isCorrect,
      wasSkipped: false,
      studentAnswerDisplay: selectedAnswerText.trim(),
      correctAnswerDisplay: correctDisplay,
    );
  }

  static String _normalizeText(String input) {
    return input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Evaluates all [items] against [answers] and computes total, correct,
  /// incorrect, skipped counts, and score percentage.
  QuizEvaluationResult evaluateAttempt({
    required List<QuizQuestionItem> items,
    required Map<int, StudentDraftAnswer> answers,
    required Duration timeTaken,
  }) {
    final details = <QuestionEvaluation>[];
    int correctCount = 0;
    int skippedCount = 0;

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final key = item.question.id ?? -(i + 1);
      final draft = answers[key];
      final eval = evaluateSingle(
        item,
        selectedOptionId: draft?.selectedOptionId,
        selectedAnswerText: draft?.selectedAnswerText,
      );
      if (eval.isCorrect) {
        correctCount++;
      } else if (eval.wasSkipped) {
        skippedCount++;
      }
      details.add(eval);
    }

    final total = items.length;
    final incorrect = (total - correctCount).clamp(0, total);
    final pct = calculatePercentage(correctCount, total);

    return QuizEvaluationResult(
      totalQuestions: total,
      correctAnswers: correctCount,
      incorrectAnswers: incorrect,
      skippedCount: skippedCount,
      scorePercentage: pct,
      timeTaken: timeTaken,
      details: details,
    );
  }

  /// Computes `(correct / total) * 100` safely for `total == 0`.
  static double calculatePercentage(int correct, int total) {
    if (total <= 0) return 0.0;
    final safeCorrect = correct.clamp(0, total);
    return (safeCorrect / total) * 100.0;
  }
}
