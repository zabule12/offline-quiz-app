import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../models/quiz_attempt.dart';

/// Displays overall score, percentage, correct/incorrect/skipped breakdown, and time taken.
class ResultSummaryCard extends StatelessWidget {
  const ResultSummaryCard({
    super.key,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.skippedCount,
    required this.scorePercentage,
    required this.mode,
    this.timeTaken,
    this.streakDays,
    this.studentName,
    this.departmentName,
    this.studentId,
  });

  final int totalQuestions;
  final int correctAnswers;
  final int incorrectAnswers;
  final int skippedCount;
  final double scorePercentage;
  final QuizMode mode;
  final Duration? timeTaken;
  final int? streakDays;
  final String? studentName;
  final String? departmentName;
  final String? studentId;

  String _formatDuration(Duration d) {
    final mins = d.inMinutes;
    final secs = d.inSeconds % 60;
    if (mins == 0) return '${secs}s';
    return '${mins}m ${secs}s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final passed = scorePercentage >= 60.0;
    final accentColor = passed ? Colors.green.shade700 : Colors.orange.shade800;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 86,
                  height: 86,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: (scorePercentage / 100).clamp(0.0, 1.0),
                        strokeWidth: 9,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        color: accentColor,
                      ),
                      Text(
                        '${scorePercentage.toStringAsFixed(0)}%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (studentName != null &&
                          studentName!.trim().isNotEmpty) ...[
                        Text(
                          departmentName != null &&
                                  departmentName!.trim().isNotEmpty &&
                                  departmentName != 'Undeclared'
                              ? '${studentName!.trim()}, ${departmentName!.trim()} - Score: ${scorePercentage.toStringAsFixed(0)}%'
                              : '${studentName!.trim()} - Score: ${scorePercentage.toStringAsFixed(0)}%',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(
                        passed ? 'Great Work!' : 'Keep Practicing!',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Score: $correctAnswers / $totalQuestions (${scorePercentage.toStringAsFixed(1)}%)',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _InfoPill(
                            icon: Icons.school_outlined,
                            label: mode.label,
                          ),
                          if (timeTaken != null)
                            _InfoPill(
                              icon: Icons.timer_outlined,
                              label: _formatDuration(timeTaken!),
                            ),
                          if (streakDays != null && streakDays! > 0)
                            _InfoPill(
                              icon: Icons.local_fire_department_rounded,
                              label: '$streakDays day streak',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: 'Total',
                    value: '$totalQuestions',
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    label: 'Correct',
                    value: '$correctAnswers',
                    color: Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    label: 'Incorrect',
                    value: '$incorrectAnswers',
                    color: Colors.red.shade700,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    label: 'Skipped',
                    value: '$skippedCount',
                    color: Colors.amber.shade800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Review tile showing a question, student answer, correct option, and explanation.
class AttemptReviewTile extends StatelessWidget {
  const AttemptReviewTile({
    super.key,
    required this.index,
    required this.question,
    required this.studentAnswerDisplay,
    required this.correctAnswerDisplay,
    required this.isCorrect,
    required this.wasSkipped,
  });

  final int index;
  final Question question;
  final String studentAnswerDisplay;
  final String correctAnswerDisplay;
  final bool isCorrect;
  final bool wasSkipped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final statusColor = isCorrect
        ? Colors.green.shade700
        : (wasSkipped ? Colors.amber.shade800 : Colors.red.shade700);
    final statusLabel = isCorrect
        ? 'Correct'
        : (wasSkipped ? 'Skipped' : 'Incorrect');

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: statusColor.withValues(alpha: 0.14),
                  foregroundColor: statusColor,
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    statusLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${question.questionType.label} • ${question.difficulty.label}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              question.questionText,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            _AnswerComparisonLine(
              label: 'Your answer:',
              value: studentAnswerDisplay,
              color: isCorrect ? Colors.green.shade800 : Colors.red.shade800,
            ),
            if (!isCorrect) ...[
              const SizedBox(height: 6),
              _AnswerComparisonLine(
                label: 'Correct answer:',
                value: correctAnswerDisplay,
                color: Colors.green.shade800,
              ),
            ],
            if (question.explanation.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explanation',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      question.explanation,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnswerComparisonLine extends StatelessWidget {
  const _AnswerComparisonLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RichText(
      text: TextSpan(
        style: theme.textTheme.bodySmall,
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: value,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
