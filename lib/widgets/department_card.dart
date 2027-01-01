import 'package:material_ui/material_ui.dart';

import '../models/department.dart';
import '../models/department_model.dart';
import '../theme/app_theme.dart';

/// Modern academic department card inspired by the clean card-grid layout.
///
/// Supports [DepartmentModel] (default) and [DepartmentCategory] via [DepartmentCard.category].
class DepartmentCard extends StatelessWidget {
  DepartmentCard({
    super.key,
    required DepartmentModel department,
    required this.onTap,
    this.isSelected = false,
  }) : departmentName = department.name,
       iconName = department.iconName,
       courseCount = department.courseCount,
       shortCode = department.shortCode;

  DepartmentCard.category({
    super.key,
    required DepartmentCategory department,
    required this.onTap,
    this.isSelected = false,
  }) : departmentName = department.name,
       iconName = _inferIconName(department.name),
       courseCount = department.courseCount,
       shortCode = department.shortCode;

  final String departmentName;
  final String iconName;
  final int courseCount;
  final String shortCode;
  final VoidCallback onTap;
  final bool isSelected;

  static String _inferIconName(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('computer')) return 'code';
    if (lower.contains('management') || lower.contains('business')) {
      return 'briefcase';
    }
    if (lower.contains('account')) return 'calculator';
    if (lower.contains('electrical')) return 'electrical';
    if (lower.contains('engineering')) return 'flask';
    if (lower.contains('math')) return 'functions';
    if (lower.contains('physics')) return 'science';
    return 'school';
  }

  static IconData iconForDepartment(String nameOrIcon) {
    final lower = nameOrIcon.toLowerCase();
    if (lower == 'code' || lower.contains('computer')) {
      return Icons.code_rounded;
    }
    if (lower == 'briefcase' ||
        lower.contains('management') ||
        lower.contains('business')) {
      return Icons.business_center_outlined;
    }
    if (lower == 'calculator' || lower.contains('account')) {
      return Icons.calculate_outlined;
    }
    if (lower == 'flask' ||
        (lower.contains('engineering') && !lower.contains('electrical'))) {
      return Icons.science_outlined;
    }
    if (lower == 'electrical' || lower.contains('electrical')) {
      return Icons.electrical_services_rounded;
    }
    if (lower == 'functions' || lower.contains('math')) {
      return Icons.functions_rounded;
    }
    if (lower.contains('physics')) return Icons.bolt_rounded;
    return Icons.school_outlined;
  }

  static Color accentForDepartment(String name, ColorScheme scheme) {
    return AppTheme.navyBlue;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = accentForDepartment(departmentName, colorScheme);
    final courseText =
        courseCount == 1 ? '1 available course' : '$courseCount available courses';

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$departmentName department, $courseText',
      child: AnimatedScale(
        scale: isSelected ? 1.01 : 1.0,
        duration: const Duration(milliseconds: 180),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 148),
          decoration: BoxDecoration(
            color: isSelected
                ? accent.withValues(alpha: 0.08)
                : colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? accent : colorScheme.outlineVariant,
              width: isSelected ? 2.0 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? accent.withValues(alpha: 0.16)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: isSelected ? 14 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? accent
                                : accent.withValues(alpha: 0.11),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            iconForDepartment(
                              iconName.isNotEmpty ? iconName : departmentName,
                            ),
                            color: isSelected ? Colors.white : accent,
                            size: 28,
                          ),
                        ),
                        const Spacer(),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              shortCode,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      departmentName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      courseText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isSelected
                            ? accent
                            : colorScheme.onSurfaceVariant,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Visual 3-step indicator for `Department -> Course -> Quiz`.
class AcademicStepIndicator extends StatelessWidget {
  const AcademicStepIndicator({
    super.key,
    required this.hasDepartment,
    required this.hasCourse,
    this.onTapDepartmentStep,
  });

  final bool hasDepartment;
  final bool hasCourse;
  final VoidCallback? onTapDepartmentStep;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StepPill(
              stepNumber: '1',
              label: 'Department',
              isActive: !hasDepartment,
              isCompleted: hasDepartment,
              onTap: hasDepartment ? onTapDepartmentStep : null,
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
          Expanded(
            child: _StepPill(
              stepNumber: '2',
              label: 'Course',
              isActive: hasDepartment && !hasCourse,
              isCompleted: hasCourse,
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: colorScheme.onSurfaceVariant,
          ),
          const Expanded(
            child: _StepPill(
              stepNumber: '3',
              label: 'Quiz',
              isActive: false,
              isCompleted: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({
    required this.stepNumber,
    required this.label,
    required this.isActive,
    required this.isCompleted,
    this.onTap,
  });

  final String stepNumber;
  final String label;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bg = isCompleted
        ? Colors.green.withValues(alpha: 0.14)
        : (isActive ? colorScheme.primaryContainer : Colors.transparent);
    final fg = isCompleted
        ? Colors.green.shade800
        : (isActive
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 10,
              backgroundColor: isCompleted
                  ? Colors.green.shade700
                  : (isActive
                        ? colorScheme.primary
                        : colorScheme.surfaceContainerHighest),
              foregroundColor: isCompleted || isActive
                  ? Colors.white
                  : colorScheme.onSurfaceVariant,
              child: isCompleted
                  ? const Icon(Icons.check_rounded, size: 12)
                  : Text(
                      stepNumber,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight:
                      isActive || isCompleted ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
