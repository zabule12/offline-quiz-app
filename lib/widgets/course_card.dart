import 'package:material_ui/material_ui.dart';

import '../models/course_model.dart';

/// Selectable ListTile-style course card with leading icon, course name,
/// course code, active-state left accent border, and trailing chevron.
class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    required this.onTap,
    this.isSelected = false,
    this.averageScore,
  });

  final CourseModel course;
  final VoidCallback onTap;
  final bool isSelected;
  final double? averageScore;

  static IconData iconForCourse(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('data')) return Icons.account_tree_rounded;
    if (lower.contains('software')) return Icons.code_rounded;
    if (lower.contains('database')) return Icons.storage_rounded;
    if (lower.contains('network')) return Icons.hub_rounded;
    if (lower.contains('operating')) return Icons.memory_rounded;
    if (lower.contains('logic') || lower.contains('circuit')) {
      return Icons.developer_board_rounded;
    }
    if (lower.contains('signal')) return Icons.graphic_eq_rounded;
    if (lower.contains('account')) return Icons.receipt_long_outlined;
    if (lower.contains('management') || lower.contains('operations')) {
      return Icons.business_center_outlined;
    }
    if (lower.contains('algebra') || lower.contains('discrete')) {
      return Icons.functions_rounded;
    }
    if (lower.contains('mechanic')) return Icons.bolt_rounded;
    return Icons.menu_book_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${course.name}, code ${course.code}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer.withValues(alpha: 0.35)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isSelected)
                    Container(
                      width: 5,
                      color: colorScheme.primary,
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colorScheme.primary
                                  : colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              iconForCourse(course.name),
                              color: isSelected
                                  ? colorScheme.onPrimary
                                  : colorScheme.onPrimaryContainer,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  course.name,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    if (course.code.isNotEmpty) ...[
                                      Text(
                                        course.code,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    if (course.questionCount > 0)
                                      Text(
                                        '${course.chapterCount} ch • ${course.questionCount} Qs',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (averageScore != null) ...[
                            Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: averageScore! >= 70
                                    ? Colors.green.withValues(alpha: 0.12)
                                    : Colors.orange.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                '${averageScore!.toStringAsFixed(0)}%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: averageScore! >= 70
                                      ? Colors.green.shade800
                                      : Colors.orange.shade900,
                                ),
                              ),
                            ),
                          ],
                          Icon(
                            isSelected
                                ? Icons.check_circle_rounded
                                : Icons.chevron_right_rounded,
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
