import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../widgets/widgets.dart';
import 'quiz_screen.dart';

enum _ReviewFilter { all, incorrect, correct }

/// Displays quiz score summary, per-question review with explanations, and offline sharing.
class ResultScreen extends StatefulWidget {
  const ResultScreen._({
    required this.controller,
    required this.attempt,
    this.subject,
    this.chapter,
    this.config,
    this.evaluation,
    this.questions,
  });

  factory ResultScreen.fromEvaluation({
    required AppController controller,
    required Subject subject,
    required Chapter chapter,
    required QuizConfig config,
    required QuizAttempt attempt,
    required QuizEvaluationResult evaluation,
    required List<QuizQuestionItem> questions,
  }) {
    return ResultScreen._(
      controller: controller,
      attempt: attempt,
      subject: subject,
      chapter: chapter,
      config: config,
      evaluation: evaluation,
      questions: questions,
    );
  }

  factory ResultScreen.fromHistory({
    required AppController controller,
    required QuizAttempt attempt,
  }) {
    return ResultScreen._(
      controller: controller,
      attempt: attempt,
    );
  }

  final AppController controller;
  final QuizAttempt attempt;
  final Subject? subject;
  final Chapter? chapter;
  final QuizConfig? config;
  final QuizEvaluationResult? evaluation;
  final List<QuizQuestionItem>? questions;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  _ReviewFilter _filter = _ReviewFilter.all;
  Future<List<AttemptAnswerDetail>>? _historyDetailsFuture;

  @override
  void initState() {
    super.initState();
    if (widget.evaluation == null && widget.attempt.id != null) {
      _historyDetailsFuture = widget.controller.getAttemptReview(
        widget.attempt.id!,
      );
    }
  }

  String _buildTextReport(List<_ReviewRow> rows) {
    final user = widget.controller.activeUser;
    final buffer = StringBuffer();
    buffer.writeln('Offline Quiz Report');
    if (user != null) {
      buffer.writeln(
        'Student: ${user.name} (${user.department}) • ID: ${user.displayStudentId}',
      );
    }
    buffer.writeln(
      'Subject: ${widget.subject?.name ?? widget.attempt.subjectName ?? 'Subject'}',
    );
    buffer.writeln(
      'Chapter: ${widget.chapter?.title ?? widget.attempt.chapterTitle ?? 'Chapter'}',
    );
    buffer.writeln('Mode: ${widget.attempt.mode.label}');
    buffer.writeln(
      'Score: ${widget.attempt.correctAnswers}/${widget.attempt.totalQuestions} (${widget.attempt.scorePercentage.toStringAsFixed(1)}%)',
    );
    buffer.writeln('');
    for (int i = 0; i < rows.length; i++) {
      final r = rows[i];
      buffer.writeln(
        'Q${i + 1}: [${r.isCorrect ? 'CORRECT' : (r.wasSkipped ? 'SKIPPED' : 'INCORRECT')}] ${r.question.questionText}',
      );
      buffer.writeln('  Your answer: ${r.studentAnswerDisplay}');
      if (!r.isCorrect) {
        buffer.writeln('  Correct answer: ${r.correctAnswerDisplay}');
      }
      if (r.question.explanation.isNotEmpty) {
        buffer.writeln('  Explanation: ${r.question.explanation}');
      }
      buffer.writeln('');
    }
    return buffer.toString();
  }

  Future<void> _copyReport(List<_ReviewRow> rows) async {
    final report = _buildTextReport(rows);
    await Clipboard.setData(ClipboardData(text: report));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Quiz result summary copied to clipboard for sharing.'),
      ),
    );
  }

  Future<void> _retakeQuiz() async {
    final subject = widget.subject;
    final chapter = widget.chapter;
    final config = widget.config;
    if (subject == null || chapter == null || config == null) return;
    final chapterId = chapter.id;
    if (chapterId == null) return;
    final reloaded = await widget.controller.loadChapterQuiz(chapterId, config);
    if (!mounted || reloaded.isEmpty) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          controller: widget.controller,
          subject: subject,
          chapter: chapter,
          config: config,
          initialQuestions: reloaded,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subjectName =
        widget.subject?.name ?? widget.attempt.subjectName ?? 'Subject';
    final chapterTitle =
        widget.chapter?.title ?? widget.attempt.chapterTitle ?? 'Chapter';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
      ),
      body: Column(
        children: [
          BreadcrumbBar(
            items: [
              BreadcrumbItem(
                label: 'Home',
                onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
              BreadcrumbItem(label: subjectName),
              BreadcrumbItem(label: chapterTitle),
              const BreadcrumbItem(label: 'Results'),
            ],
          ),
          Expanded(
            child: widget.evaluation != null
                ? _buildContent(
                    theme,
                    widget.evaluation!.details
                        .map(
                          (d) => _ReviewRow(
                            question: d.item.question,
                            studentAnswerDisplay: d.studentAnswerDisplay,
                            correctAnswerDisplay: d.correctAnswerDisplay,
                            isCorrect: d.isCorrect,
                            wasSkipped: d.wasSkipped,
                          ),
                        )
                        .toList(),
                    skippedCount: widget.evaluation!.skippedCount,
                    timeTaken: widget.evaluation!.timeTaken,
                  )
                : FutureBuilder<List<AttemptAnswerDetail>>(
                    future: _historyDetailsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      final details = snapshot.data ?? const [];
                      final skipped = details.where((d) => d.wasSkipped).length;
                      return _buildContent(
                        theme,
                        details
                            .map(
                              (d) => _ReviewRow(
                                question: d.question,
                                studentAnswerDisplay: d.studentAnswerDisplay,
                                correctAnswerDisplay: d.correctAnswerDisplay,
                                isCorrect: d.isCorrect,
                                wasSkipped: d.wasSkipped,
                              ),
                            )
                            .toList(),
                        skippedCount: skipped,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    ThemeData theme,
    List<_ReviewRow> allRows, {
    required int skippedCount,
    Duration? timeTaken,
  }) {
    final filtered = switch (_filter) {
      _ReviewFilter.all => allRows,
      _ReviewFilter.incorrect => allRows.where((r) => !r.isCorrect).toList(),
      _ReviewFilter.correct => allRows.where((r) => r.isCorrect).toList(),
    };

    final user = widget.controller.activeUser;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ResultSummaryCard(
          totalQuestions: widget.attempt.totalQuestions,
          correctAnswers: widget.attempt.correctAnswers,
          incorrectAnswers: widget.attempt.incorrectAnswers,
          skippedCount: skippedCount,
          scorePercentage: widget.attempt.scorePercentage,
          mode: widget.attempt.mode,
          timeTaken: timeTaken,
          streakDays: widget.controller.progressSummary?.currentStreakDays,
          studentName: user?.name,
          departmentName: user?.department,
          studentId: user?.studentId,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: allRows.isEmpty ? null : () => _copyReport(allRows),
              icon: const Icon(Icons.share_outlined, size: 18),
              label: const Text('Copy Result Summary'),
            ),
            if (widget.chapter != null && widget.config != null)
              FilledButton.tonalIcon(
                onPressed: _retakeQuiz,
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: const Text('Retake Quiz'),
              ),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              icon: const Icon(Icons.home_outlined, size: 18),
              label: const Text('Done'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              'Question Review',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
          ],
        ),
        const SizedBox(height: 10),
        SegmentedButton<_ReviewFilter>(
          segments: [
            ButtonSegment(
              value: _ReviewFilter.all,
              label: Text('All (${allRows.length})'),
            ),
            ButtonSegment(
              value: _ReviewFilter.incorrect,
              label: Text(
                'Incorrect (${allRows.where((r) => !r.isCorrect).length})',
              ),
            ),
            ButtonSegment(
              value: _ReviewFilter.correct,
              label: Text(
                'Correct (${allRows.where((r) => r.isCorrect).length})',
              ),
            ),
          ],
          selected: {_filter},
          onSelectionChanged: (set) => setState(() => _filter = set.first),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                allRows.isEmpty
                    ? 'No detailed answer records were found for this attempt.'
                    : 'No questions in this filter.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          for (int i = 0; i < filtered.length; i++)
            AttemptReviewTile(
              index: i + 1,
              question: filtered[i].question,
              studentAnswerDisplay: filtered[i].studentAnswerDisplay,
              correctAnswerDisplay: filtered[i].correctAnswerDisplay,
              isCorrect: filtered[i].isCorrect,
              wasSkipped: filtered[i].wasSkipped,
            ),
      ],
    );
  }
}

class _ReviewRow {
  const _ReviewRow({
    required this.question,
    required this.studentAnswerDisplay,
    required this.correctAnswerDisplay,
    required this.isCorrect,
    required this.wasSkipped,
  });

  final Question question;
  final String studentAnswerDisplay;
  final String correctAnswerDisplay;
  final bool isCorrect;
  final bool wasSkipped;
}
