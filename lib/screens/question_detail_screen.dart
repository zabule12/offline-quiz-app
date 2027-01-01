import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'quiz_screen.dart';

/// Focused interactive single-question viewer & practice screen strictly scoped
/// to [questionType], with Prev/Next navigation, progress indicator, and animated feedback.
class QuestionDetailScreen extends StatefulWidget {
  const QuestionDetailScreen({
    super.key,
    required this.controller,
    required this.questionType,
    required this.questions,
    this.initialIndex = 0,
  });

  final AppController controller;
  final QuestionType questionType;
  final List<QuizQuestionItem> questions;
  final int initialIndex;

  @override
  State<QuestionDetailScreen> createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  late int _currentIndex;
  final Map<int, StudentDraftAnswer> _drafts = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.questions.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.questions.length - 1);
  }

  QuizQuestionItem get _currentItem => widget.questions[_currentIndex];

  int _keyFor(int idx) => widget.questions[idx].question.id ?? -(idx + 1);

  StudentDraftAnswer get _currentDraft =>
      _drafts[_keyFor(_currentIndex)] ?? const StudentDraftAnswer();

  void _updateDraft(StudentDraftAnswer next) {
    setState(() {
      _drafts[_keyFor(_currentIndex)] = next;
    });
  }

  void _checkAnswer() {
    if (!_currentDraft.hasAnswer) return;
    _updateDraft(_currentDraft.copyWith(isCheckedInStudyMode: true));
  }

  void _startQuizFromHere() {
    if (widget.questions.isEmpty) return;
    final subjects = widget.controller.subjects;
    final firstSubject = subjects.isNotEmpty
        ? subjects.first
        : const Subject(id: 1, name: 'Academic Practice');
    final firstChapterId = widget.questions.first.question.chapterId;

    Navigator.of(context).push(
      buildSmoothRoute<void>(
        QuizScreen(
          controller: widget.controller,
          subject: firstSubject,
          chapter: Chapter(
            id: firstChapterId,
            subjectId: firstSubject.id ?? 1,
            title: '${widget.questionType.label} Quiz',
          ),
          config: QuizConfig(
            mode: widget.controller.defaultMode,
            questionTypeFilter: widget.questionType,
            shuffleQuestions: false,
            shuffleOptions: true,
          ),
          initialQuestions: widget.questions,
          departmentName: widget.questionType.label,
          courseName: '${widget.questions.length} Questions',
          selectedQuestionType: widget.questionType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final style = CategoryStyle.of(widget.questionType);

    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('${widget.questionType.label} Quiz')),
        body: const Center(child: Text('No questions available.')),
      );
    }

    final item = _currentItem;
    final q = item.question;
    final draft = _currentDraft;
    final showFeedback = draft.isCheckedInStudyMode;
    final evaluation = showFeedback
        ? widget.controller.evaluateSingle(
            item,
            selectedOptionId: draft.selectedOptionId,
            selectedAnswerText: draft.selectedAnswerText,
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Question List',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('${widget.questionType.label} Practice'),
        actions: [
          TextButton.icon(
            onPressed: _startQuizFromHere,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Full Quiz'),
          ),
        ],
      ),
      body: Column(
        children: [
          const CategoryFlowStepBar(
            currentStep: 3,
            steps: ['Dashboard', 'Category', 'Questions', 'Quiz', 'Results'],
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            color: colorScheme.surface,
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Question ${_currentIndex + 1} of ${widget.questions.length}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: style.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.questionType.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: style.accentColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / widget.questions.length,
                    minHeight: 6,
                    color: style.accentColor,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Chip(
                            label: Text(q.difficulty.label),
                            visualDensity: VisualDensity.compact,
                          ),
                          for (final tag in q.displayTags)
                            Chip(
                              label: Text('#$tag'),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (q.mediaAssetPath != null)
                        QuestionMediaCard(assetPath: q.mediaAssetPath!),
                      Text(
                        q.questionText,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTypedAnswerInput(item, draft, showFeedback),
                      if (!showFeedback) ...[
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.tonalIcon(
                            key: const Key('check_detail_answer_button'),
                            onPressed: draft.hasAnswer ? _checkAnswer : null,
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
                              : 'Incorrect — Expected: ${evaluation.correctAnswerDisplay}',
                          explanation: q.explanation,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant, width: 0.7),
                ),
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _currentIndex > 0
                        ? () => setState(() => _currentIndex--)
                        : null,
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Previous'),
                  ),
                  const Spacer(),
                  if (_currentIndex < widget.questions.length - 1)
                    FilledButton.icon(
                      onPressed: () => setState(() => _currentIndex++),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: const Text('Next'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: _startQuizFromHere,
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: const Text('Take Full Quiz'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypedAnswerInput(
    QuizQuestionItem item,
    StudentDraftAnswer draft,
    bool showFeedback,
  ) {
    switch (widget.questionType) {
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
