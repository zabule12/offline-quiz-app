import 'package:material_ui/material_ui.dart';

import '../models/analytics_models.dart';
import '../models/quiz_attempt.dart';

/// Custom-painted line chart displaying recent quiz score trends (0-100%).
class ScoreTrendChart extends StatelessWidget {
  const ScoreTrendChart({
    super.key,
    required this.attempts,
  });

  final List<QuizAttempt> attempts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (attempts.isEmpty) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'Complete a quiz to view your score trend.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    // Show oldest -> newest left to right.
    final ordered = attempts.reversed.toList();

    return Container(
      height: 170,
      padding: const EdgeInsets.fromLTRB(12, 14, 16, 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: CustomPaint(
        size: const Size(double.infinity, 140),
        painter: _TrendPainter(
          scores: ordered.map((a) => a.scorePercentage).toList(),
          lineColor: colorScheme.primary,
          gridColor: colorScheme.outlineVariant,
          labelColor: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.scores,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<double> scores;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 32.0;
    const rightPad = 8.0;
    const topPad = 8.0;
    const bottomPad = 18.0;
    final chartW = (size.width - leftPad - rightPad).clamp(1.0, size.width);
    final chartH = (size.height - topPad - bottomPad).clamp(1.0, size.height);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.7;

    for (final pct in [0, 50, 100]) {
      final y = topPad + chartH * (1 - pct / 100);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '$pct%',
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    if (scores.isEmpty) return;

    final points = <Offset>[];
    for (int i = 0; i < scores.length; i++) {
      final x = scores.length == 1
          ? leftPad + chartW / 2
          : leftPad + (chartW * i / (scores.length - 1));
      final clamped = scores[i].clamp(0.0, 100.0);
      final y = topPad + chartH * (1 - clamped / 100.0);
      points.add(Offset(x, y));
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, linePaint);
    }

    final dotFill = Paint()..color = lineColor;
    final dotStroke = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    for (final p in points) {
      canvas.drawCircle(p, 4.5, dotFill);
      canvas.drawCircle(p, 4.5, dotStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.scores != scores || oldDelegate.lineColor != lineColor;
  }
}

/// Progress bar tile summarizing one subject's performance.
class SubjectPerformanceTile extends StatelessWidget {
  const SubjectPerformanceTile({
    super.key,
    required this.performance,
  });

  final SubjectPerformance performance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avg = performance.averageScore;
    final barColor = avg >= 75
        ? Colors.green.shade600
        : (avg >= 60 ? Colors.amber.shade700 : Colors.red.shade600);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  performance.subjectName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (performance.isWeak)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Needs Focus',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.red.shade800,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Text(
                '${avg.toStringAsFixed(1)}% (${performance.attemptCount}x)',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (avg / 100).clamp(0.0, 1.0),
              minHeight: 8,
              color: barColor,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
