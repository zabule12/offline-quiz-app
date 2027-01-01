import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Visual flow indicator displaying the academic navigation hierarchy:
/// `Dashboard -> Department -> Course -> Chapter -> Quiz -> Results`.
class SelectionIndicator extends StatelessWidget {
  const SelectionIndicator({
    super.key,
    required this.activeStep,
    this.departmentName,
    this.courseName,
    this.chapterTitle,
  });

  /// 0: Dashboard, 1: Department, 2: Course, 3: Chapter, 4: Quiz, 5: Results
  final int activeStep;
  final String? departmentName;
  final String? courseName;
  final String? chapterTitle;

  static const _labels = [
    'Dashboard',
    'Department',
    'Course',
    'Chapter',
    'Quiz',
    'Results',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant, width: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < _labels.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  _FlowStepBadge(
                    label: _labels[i],
                    isCompleted: i < activeStep,
                    isActive: i == activeStep,
                  ),
                ],
              ],
            ),
          ),
          if (departmentName != null ||
              courseName != null ||
              chapterTitle != null) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (departmentName != null)
                  _SelectionTag(
                    icon: Icons.apartment_rounded,
                    label: departmentName!,
                  ),
                if (courseName != null)
                  _SelectionTag(
                    icon: Icons.menu_book_rounded,
                    label: courseName!,
                  ),
                if (chapterTitle != null)
                  _SelectionTag(
                    icon: Icons.layers_outlined,
                    label: chapterTitle!,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FlowStepBadge extends StatelessWidget {
  const _FlowStepBadge({
    required this.label,
    required this.isCompleted,
    required this.isActive,
  });

  final String label;
  final bool isCompleted;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color bg = isActive
        ? AppTheme.goldenYellow
        : (isCompleted
              ? AppTheme.navyBlue
              : AppTheme.offWhite);
    final Color fg = isActive
        ? AppTheme.navyBlue
        : (isCompleted
              ? AppTheme.pureWhite
              : AppTheme.mutedNavyText);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCompleted) ...[
            Icon(Icons.check_rounded, size: 12, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: isActive || isCompleted
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionTag extends StatelessWidget {
  const _SelectionTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colorScheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Downward flow arrow connector between dashboard sections, matching the
/// screenshot's visual selection flow.
class FlowArrowConnector extends StatelessWidget {
  const FlowArrowConnector({super.key, this.isActive = true});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isActive
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 24,
            color: isActive
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
