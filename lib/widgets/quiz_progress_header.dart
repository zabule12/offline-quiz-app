import 'package:material_ui/material_ui.dart';

import '../models/quiz_attempt.dart';

/// Displays `Question X of Y`, answered count, mode badge, and progress bar.
class QuizProgressHeader extends StatelessWidget {
  const QuizProgressHeader({
    super.key,
    required this.currentIndex,
    required this.totalQuestions,
    required this.answeredCount,
    required this.mode,
    this.trailing,
  });

  final int currentIndex;
  final int totalQuestions;
  final int answeredCount;
  final QuizMode mode;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final safeTotal = totalQuestions <= 0 ? 1 : totalQuestions;
    final progress = ((currentIndex + 1) / safeTotal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Question ${totalQuestions == 0 ? 0 : currentIndex + 1} of $totalQuestions',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: mode == QuizMode.study
                      ? colorScheme.tertiaryContainer
                      : colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  mode.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: mode == QuizMode.study
                        ? colorScheme.onTertiaryContainer
                        : colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const Spacer(),
              if (trailing != null) ...[
                trailing!,
                const SizedBox(width: 8),
              ],
              Text(
                '$answeredCount/$totalQuestions answered',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: totalQuestions == 0 ? 0 : progress,
              minHeight: 7,
              backgroundColor: colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

/// Displays remaining quiz or per-question countdown seconds as `mm:ss`.
class QuizTimerBadge extends StatelessWidget {
  const QuizTimerBadge({
    super.key,
    required this.remainingSeconds,
  });

  final int remainingSeconds;

  String get formattedTime {
    final safe = remainingSeconds < 0 ? 0 : remainingSeconds;
    final mins = (safe ~/ 60).toString().padLeft(2, '0');
    final secs = (safe % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUrgent = remainingSeconds <= 15;
    final isWarning = remainingSeconds <= 60 && !isUrgent;
    final Color bg = isUrgent
        ? Colors.red.withValues(alpha: 0.14)
        : (isWarning
              ? Colors.orange.withValues(alpha: 0.14)
              : theme.colorScheme.secondaryContainer);
    final Color fg = isUrgent
        ? Colors.red.shade800
        : (isWarning
              ? Colors.orange.shade900
              : theme.colorScheme.onSecondaryContainer);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 15, color: fg),
          const SizedBox(width: 4),
          Text(
            formattedTime,
            style: theme.textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
