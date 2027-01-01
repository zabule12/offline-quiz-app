import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../widgets/widgets.dart';
import 'result_screen.dart';

/// Interactive quiz-taking screen supporting all 5 question types, study/test modes,
/// timers, hints, skip/previous/next navigation, and automatic submission.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.controller,
    required this.subject,
    required this.chapter,
    required this.config,
    required this.initialQuestions,
    this.departmentName,
    this.courseName,
    this.selectedQuestionType,
  });

  final AppController controller;
  final Subject subject;
  final Chapter chapter;
  final QuizConfig config;
  final List<QuizQuestionItem> initialQuestions;
  final String? departmentName;
  final String? courseName;
  final QuestionType? selectedQuestionType;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<QuizQuestionItem> _questions;
  final Map<int, StudentDraftAnswer> _answers = {};
  final DateTime _startedAt = DateTime.now();

  int _currentIndex = 0;
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _questions = widget.initialQuestions;
    _initTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initTimer() {
    if (widget.config.timerMode == TimerMode.none) return;
    _remainingSeconds = widget.config.timerSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        if (widget.config.timerMode == TimerMode.totalQuiz) {
          _timer?.cancel();
          _submitQuiz(autoTriggered: true);
        } else {
          // Per-question timer expired: advance or submit on last question.
          if (_currentIndex < _questions.length - 1) {
            setState(() {
              _currentIndex++;
              _remainingSeconds = widget.config.timerSeconds;
            });
          } else {
            _timer?.cancel();
            _submitQuiz(autoTriggered: true);
          }
        }
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  QuizQuestionItem get _currentItem => _questions[_currentIndex];

  int _questionKey(QuizQuestionItem item, int fallbackIdx) =>
      item.question.id ?? -(fallbackIdx + 1);

  StudentDraftAnswer _draftForCurrent() {
    final key = _questionKey(_currentItem, _currentIndex);
    return _answers[key] ?? const StudentDraftAnswer();
  }

  void _updateDraft(StudentDraftAnswer updated) {
    final key = _questionKey(_currentItem, _currentIndex);
    setState(() => _answers[key] = updated);
  }

  int get _answeredCount {
    int count = 0;
    for (int i = 0; i < _questions.length; i++) {
      final key = _questionKey(_questions[i], i);
      if (_answers[key]?.hasAnswer == true) count++;
    }
    return count;
  }

  void _goToQuestion(int index) {
    if (index < 0 || index >= _questions.length) return;
    setState(() {
      _currentIndex = index;
      if (widget.config.timerMode == TimerMode.perQuestion) {
        _remainingSeconds = widget.config.timerSeconds;
      }
    });
  }

  Future<void> _useHint() async {
    final hint = _currentItem.question.hintText;
    if (hint == null || hint.isEmpty) return;
    final draft = _draftForCurrent();
    final maxHints = widget.config.maxHintsPerQuestion;
    if (draft.hintsUsed >= maxHints) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hint limit reached for this question.'),
        ),
      );
      return;
    }
    final nextUsed = draft.hintsUsed + 1;
    _updateDraft(draft.copyWith(hintsUsed: nextUsed));
    await HintDialog.show(
      context,
      hintText: hint,
      remainingHints: (maxHints - nextUsed).clamp(0, maxHints),
    );
  }

  void _checkStudyAnswer() {
    final draft = _draftForCurrent();
    if (!draft.hasAnswer) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or enter an answer first.'),
        ),
      );
      return;
    }
    _updateDraft(draft.copyWith(isCheckedInStudyMode: true));
  }

  Future<void> _confirmAndSubmit() async {
    final unanswered = _questions.length - _answeredCount;
    final message = unanswered > 0
        ? 'You still have $unanswered unanswered question(s). Submit quiz anyway?'
        : 'Submit your quiz and view detailed results?';
    final confirmed = await ConfirmActionDialog.show(
      context,
      title: 'Submit Quiz',
      message: message,
      confirmLabel: 'Submit',
    );
    if (confirmed) {
      await _submitQuiz(autoTriggered: false);
    }
  }

  Future<void> _submitQuiz({required bool autoTriggered}) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    _timer?.cancel();

    final elapsed = DateTime.now().difference(_startedAt);
    final result = await widget.controller.submitQuiz(
      subjectId: widget.subject.id ?? widget.chapter.subjectId,
      chapterId: widget.chapter.id ?? _questions.first.question.chapterId,
      config: widget.config,
      items: _questions,
      answers: _answers,
      timeTaken: elapsed,
    );

    if (!mounted) return;
    if (autoTriggered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Time expired — quiz submitted automatically.'),
        ),
      );
    }

    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen.fromEvaluation(
          controller: widget.controller,
          subject: widget.subject,
          chapter: widget.chapter,
          config: widget.config,
          attempt: result.attempt,
          evaluation: result.evaluation,
          questions: _questions,
        ),
      ),
    );
  }

  Future<bool> _handleBackPress() async {
    if (_submitting) return false;
    return ConfirmActionDialog.show(
      context,
      title: 'Leave Quiz?',
      message: 'Your current answers will not be saved if you exit now.',
      confirmLabel: 'Exit Quiz',
      isDestructive: true,
    );
  }

  void _showQuestionNavigator() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question Navigator',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < _questions.length; i++)
                    Builder(
                      builder: (_) {
                        final key = _questionKey(_questions[i], i);
                        final answered = _answers[key]?.hasAnswer == true;
                        final isCurrent = i == _currentIndex;
                        return ChoiceChip(
                          label: Text('${i + 1}'),
                          selected: isCurrent,
                          avatar: answered
                              ? const Icon(Icons.check_circle, size: 16)
                              : null,
                          onSelected: (_) {
                            Navigator.of(ctx).pop();
                            _goToQuestion(i);
                          },
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.chapter.title)),
        body: const Center(
          child: Text('No questions available for this quiz.'),
        ),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final item = _currentItem;
    final question = item.question;
    final draft = _draftForCurrent();
    final showStudyFeedback =
        widget.config.mode == QuizMode.study && draft.isCheckedInStudyMode;
    final evaluation = showStudyFeedback
        ? widget.controller.evaluateSingle(
            item,
            selectedOptionId: draft.selectedOptionId,
            selectedAnswerText: draft.selectedAnswerText,
          )
        : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _handleBackPress();
        if (leave && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.selectedQuestionType != null
                ? '${widget.selectedQuestionType!.label} Quiz'
                : widget.chapter.title,
          ),
          actions: [
            IconButton(
              tooltip: 'Question Navigator',
              onPressed: _showQuestionNavigator,
              icon: const Icon(Icons.grid_view_rounded),
            ),
          ],
        ),
        body: Column(
          children: [
            SelectionIndicator(
              activeStep: 4,
              departmentName: widget.departmentName ?? widget.subject.departmentName,
              courseName: widget.courseName ?? widget.subject.name,
              chapterTitle: widget.chapter.title,
            ),
            QuizProgressHeader(
              currentIndex: _currentIndex,
              totalQuestions: _questions.length,
              answeredCount: _answeredCount,
              mode: widget.config.mode,
              trailing: widget.config.timerMode != TimerMode.none
                  ? QuizTimerBadge(remainingSeconds: _remainingSeconds)
                  : null,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Chip(
                          label: Text(question.questionType.label),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(question.difficulty.label),
                          visualDensity: VisualDensity.compact,
                        ),
                        for (final tag in question.displayTags)
                          Chip(
                            label: Text('#$tag'),
                            visualDensity: VisualDensity.compact,
                          ),
                        if (question.hintText != null)
                          ActionChip(
                            avatar: const Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 17,
                            ),
                            label: Text(
                              draft.hintsUsed < widget.config.maxHintsPerQuestion
                                  ? 'Hint'
                                  : 'Hint Used',
                            ),
                            onPressed: _useHint,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (question.mediaAssetPath != null)
                      QuestionMediaCard(assetPath: question.mediaAssetPath!),
                    Text(
                      question.questionText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildAnswerWidget(item, draft, showStudyFeedback),
                    if (widget.config.mode == QuizMode.study &&
                        !showStudyFeedback) ...[
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.tonalIcon(
                          onPressed: _checkStudyAnswer,
                          icon: const Icon(Icons.fact_check_outlined),
                          label: const Text('Check Answer'),
                        ),
                      ),
                    ],
                    if (evaluation != null) ...[
                      const SizedBox(height: 16),
                      AnimatedValidationFeedback(
                        isCorrect: evaluation.isCorrect,
                        title: evaluation.isCorrect
                            ? 'Correct!'
                            : 'Incorrect — Correct: ${evaluation.correctAnswerDisplay}',
                        explanation: question.explanation,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant, width: 0.6),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _currentIndex > 0
                          ? () => _goToQuestion(_currentIndex - 1)
                          : null,
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('Prev'),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _currentIndex < _questions.length - 1
                          ? () => _goToQuestion(_currentIndex + 1)
                          : null,
                      child: const Text('Skip'),
                    ),
                    const Spacer(),
                    if (_currentIndex < _questions.length - 1)
                      FilledButton.icon(
                        onPressed: () => _goToQuestion(_currentIndex + 1),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('Next'),
                      )
                    else
                      FilledButton.icon(
                        onPressed: _submitting ? null : _confirmAndSubmit,
                        icon: const Icon(Icons.done_all_rounded, size: 18),
                        label: const Text('Submit Quiz'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerWidget(
    QuizQuestionItem item,
    StudentDraftAnswer draft,
    bool showFeedback,
  ) {
    switch (item.question.questionType) {
      case QuestionType.multipleChoice:
        return MultipleChoiceAnswerView(
          options: item.displayOptions,
          selectedOptionId: draft.selectedOptionId,
          showFeedback: showFeedback,
          onSelect: (opt) {
            _updateDraft(
              draft.copyWith(
                selectedOptionId: opt.id,
                selectedAnswerText: opt.optionText,
              ),
            );
          },
        );
      case QuestionType.trueFalse:
        return TrueFalseAnswerView(
          options: item.displayOptions,
          selectedOptionId: draft.selectedOptionId,
          showFeedback: showFeedback,
          onSelect: (opt) {
            _updateDraft(
              draft.copyWith(
                selectedOptionId: opt.id,
                selectedAnswerText: opt.optionText,
              ),
            );
          },
        );
      case QuestionType.matching:
        return MatchingAnswerView(
          item: item,
          selectedAnswerText: draft.selectedAnswerText,
          showFeedback: showFeedback,
          onChanged: (jsonText) {
            _updateDraft(
              draft.copyWith(
                clearOptionId: true,
                selectedAnswerText: jsonText,
              ),
            );
          },
        );
      case QuestionType.ordering:
        return OrderingAnswerView(
          item: item,
          selectedAnswerText: draft.selectedAnswerText,
          showFeedback: showFeedback,
          onChanged: (jsonText) {
            _updateDraft(
              draft.copyWith(
                clearOptionId: true,
                selectedAnswerText: jsonText,
              ),
            );
          },
        );
      case QuestionType.fillInBlank:
        return FillInBlankAnswerView(
          initialValue: draft.selectedAnswerText,
          showFeedback: showFeedback,
          acceptedAnswers: item.acceptedBlankAnswers,
          onChanged: (text) {
            _updateDraft(
              draft.copyWith(
                clearOptionId: true,
                selectedAnswerText: text,
              ),
            );
          },
        );
      case QuestionType.shortAnswer:
        return ShortAnswerInputView(
          initialValue: draft.selectedAnswerText,
          showFeedback: showFeedback,
          acceptedAnswers: item.acceptedBlankAnswers,
          onChanged: (text) {
            _updateDraft(
              draft.copyWith(
                clearOptionId: true,
                selectedAnswerText: text,
              ),
            );
          },
        );
    }
  }
}
