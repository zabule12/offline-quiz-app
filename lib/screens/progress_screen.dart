import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../widgets/widgets.dart';
import 'quiz_screen.dart';
import 'result_screen.dart';

/// Displays learning analytics, weak areas, streaks, and quiz attempt history.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({
    super.key,
    required this.controller,
    this.onSelectTab,
  });

  final AppController controller;
  final ValueChanged<int>? onSelectTab;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int? _filterSubjectId;
  QuizMode? _filterMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final summary = widget.controller.progressSummary;
    final allHistory = widget.controller.history;
    final activeUser = widget.controller.activeUser;

    final filteredHistory = allHistory.where((a) {
      if (_filterSubjectId != null && a.subjectId != _filterSubjectId) {
        return false;
      }
      if (_filterMode != null && a.mode != _filterMode) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress & Analytics'),
        actions: [
          IconButton(
            tooltip: 'Export Performance Report (CSV)',
            icon: const Icon(Icons.download_rounded),
            onPressed: () async {
              try {
                final path = await widget.controller.exportProgressReportCsv();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Report saved to:\n$path')),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Export failed: $e')),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          BreadcrumbBar(
            items: [
              BreadcrumbItem(
                label: 'Home',
                onTap: () => widget.onSelectTab?.call(0),
              ),
              const BreadcrumbItem(label: 'Progress & History'),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: widget.controller.refreshAll,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (activeUser != null) ...[
                    Card(
                      elevation: 0,
                      color: colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: colorScheme.outlineVariant),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.primaryContainer,
                          foregroundColor: colorScheme.onPrimaryContainer,
                          child: Text(
                            activeUser.name.isNotEmpty
                                ? activeUser.name[0].toUpperCase()
                                : 'S',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        title: Text(
                          '${activeUser.name} • ${activeUser.department}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          'Student ID: ${activeUser.displayStudentId}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _MetricsGrid(summary: summary),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    color: colorScheme.secondaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.psychology_rounded),
                      title: Text(
                        'Spaced Repetition Review (${widget.controller.dueSrsCount} due)',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Revisit missed and scheduled questions (1 → 3 → 7 → 14 → 30 days).',
                      ),
                      trailing: FilledButton.tonal(
                        onPressed: widget.controller.dueSrsCount == 0
                            ? null
                            : () async {
                                final items = await widget.controller
                                    .loadDueSrsQuestions();
                                if (!context.mounted || items.isEmpty) return;
                                final subj = widget.controller.subjects.first;
                                await Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => QuizScreen(
                                      controller: widget.controller,
                                      subject: subj,
                                      chapter: Chapter(
                                        id: items.first.question.chapterId,
                                        subjectId: subj.id ?? 1,
                                        title: 'Spaced Repetition Review',
                                      ),
                                      config: const QuizConfig(
                                        mode: QuizMode.study,
                                        shuffleQuestions: true,
                                      ),
                                      initialQuestions: items,
                                    ),
                                  ),
                                );
                              },
                        child: const Text('Practice'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Score Trend Over Time',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ScoreTrendChart(
                    attempts: summary?.recentTrend ?? const [],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Performance by Subject',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (summary == null || summary.subjectPerformances.isEmpty)
                    _EmptyNotice(
                      message:
                          'Take a quiz in any subject to track subject-level scores.',
                    )
                  else
                    for (final sp in summary.subjectPerformances)
                      SubjectPerformanceTile(performance: sp),
                  const SizedBox(height: 16),
                  if (summary != null && summary.weakChapters.isNotEmpty) ...[
                    Text(
                      'Weak Chapters to Review (< 60%)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final wc in summary.weakChapters)
                      Card(
                        elevation: 0,
                        color: Colors.red.withValues(alpha: 0.06),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Colors.red.withValues(alpha: 0.25),
                          ),
                        ),
                        child: ListTile(
                          leading: Icon(
                            Icons.priority_high_rounded,
                            color: Colors.red.shade700,
                          ),
                          title: Text(
                            wc.chapterTitle,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${wc.subjectName} • ${wc.attemptCount} attempts',
                          ),
                          trailing: Text(
                            '${wc.averageScore.toStringAsFixed(1)}%',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.red.shade800,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                  ],
                  if (summary != null &&
                      summary.typePerformances.isNotEmpty) ...[
                    Text(
                      'Accuracy by Question Type',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tp in summary.typePerformances)
                          Chip(
                            label: Text(
                              '${tp.questionType.label}: ${tp.accuracyPercentage.toStringAsFixed(0)}% (${tp.correctCount}/${tp.totalAnswered})',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                  Row(
                    children: [
                      Text(
                        'Quiz History',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${filteredHistory.length} attempts',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int?>(
                          initialValue: _filterSubjectId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Subject',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('All Subjects'),
                            ),
                            for (final s in widget.controller.subjects)
                              DropdownMenuItem<int?>(
                                value: s.id,
                                child: Text(
                                  s.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) =>
                              setState(() => _filterSubjectId = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<QuizMode?>(
                          initialValue: _filterMode,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Mode',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: [
                            const DropdownMenuItem<QuizMode?>(
                              value: null,
                              child: Text('All Modes'),
                            ),
                            for (final m in QuizMode.values)
                              DropdownMenuItem<QuizMode?>(
                                value: m,
                                child: Text(m.label),
                              ),
                          ],
                          onChanged: (v) => setState(() => _filterMode = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (filteredHistory.isEmpty)
                    const _EmptyNotice(
                      message: 'No completed quiz attempts match this filter.',
                    )
                  else
                    for (final attempt in filteredHistory)
                      _HistoryTile(
                        attempt: attempt,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ResultScreen.fromHistory(
                                controller: widget.controller,
                                attempt: attempt,
                              ),
                            ),
                          );
                        },
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.summary});

  final ProgressSummary? summary;

  @override
  Widget build(BuildContext context) {
    final total = summary?.totalAttempts ?? 0;
    final avg = summary?.averageScore ?? 0.0;
    final best = summary?.bestScore ?? 0.0;
    final streak = summary?.currentStreakDays ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 540 ? 4 : 2;
        const spacing = 10.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (cols - 1)) / cols;
        final cards = [
          _MetricCard(
            icon: Icons.quiz_outlined,
            label: 'Completed',
            value: '$total',
          ),
          _MetricCard(
            icon: Icons.show_chart_rounded,
            label: 'Average Score',
            value: '${avg.toStringAsFixed(1)}%',
          ),
          _MetricCard(
            icon: Icons.emoji_events_outlined,
            label: 'Best Score',
            value: '${best.toStringAsFixed(1)}%',
          ),
          _MetricCard(
            icon: Icons.local_fire_department_rounded,
            label: 'Streak',
            value: '$streak d',
          ),
        ];
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards)
              SizedBox(
                width: cardWidth,
                child: card,
              ),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.attempt, required this.onTap});

  final QuizAttempt attempt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateText = DateFormat('MMM d, y • HH:mm').format(attempt.completedAt);
    final passed = attempt.scorePercentage >= 60.0;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: passed
              ? Colors.green.withValues(alpha: 0.14)
              : Colors.orange.withValues(alpha: 0.16),
          foregroundColor: passed
              ? Colors.green.shade800
              : Colors.orange.shade900,
          child: Text(
            '${attempt.scorePercentage.toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
        title: Text(
          attempt.chapterTitle ?? 'Chapter #${attempt.chapterId}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${attempt.subjectName ?? 'Subject'} • ${attempt.mode.label}\n$dateText',
        ),
        isThreeLine: true,
        trailing: Text(
          '${attempt.correctAnswers}/${attempt.totalQuestions}',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _EmptyNotice extends StatelessWidget {
  const _EmptyNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
