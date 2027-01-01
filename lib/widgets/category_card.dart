import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../theme/app_theme.dart';

/// Visual metadata (consistent Navy / White / Golden Yellow) for each [QuestionType].
class CategoryStyle {
  const CategoryStyle({
    required this.type,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.accentColor,
  });

  final QuestionType type;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final Color accentColor;

  static const List<QuestionType> primaryCategories = [
    QuestionType.multipleChoice,
    QuestionType.trueFalse,
    QuestionType.matching,
    QuestionType.fillInBlank,
    QuestionType.shortAnswer,
  ];

  static CategoryStyle of(QuestionType type) {
    switch (type) {
      case QuestionType.multipleChoice:
        return const CategoryStyle(
          type: QuestionType.multipleChoice,
          subtitle: 'Select the best answer from four choices',
          icon: Icons.checklist_rounded,
          gradientColors: [AppTheme.navyBlue, AppTheme.navyBlue],
          accentColor: AppTheme.navyBlue,
        );
      case QuestionType.trueFalse:
        return const CategoryStyle(
          type: QuestionType.trueFalse,
          subtitle: 'Evaluate statements as True or False',
          icon: Icons.rule_rounded,
          gradientColors: [AppTheme.navyBlue, AppTheme.navyBlue],
          accentColor: AppTheme.navyBlue,
        );
      case QuestionType.matching:
        return const CategoryStyle(
          type: QuestionType.matching,
          subtitle: 'Pair related academic concepts and terms',
          icon: Icons.compare_arrows_rounded,
          gradientColors: [AppTheme.navyBlue, AppTheme.navyBlue],
          accentColor: AppTheme.navyBlue,
        );
      case QuestionType.fillInBlank:
        return const CategoryStyle(
          type: QuestionType.fillInBlank,
          subtitle: 'Type the missing term to complete the statement',
          icon: Icons.edit_note_rounded,
          gradientColors: [AppTheme.navyBlue, AppTheme.navyBlue],
          accentColor: AppTheme.navyBlue,
        );
      case QuestionType.shortAnswer:
        return const CategoryStyle(
          type: QuestionType.shortAnswer,
          subtitle: 'Write a concise conceptual explanation',
          icon: Icons.short_text_rounded,
          gradientColors: [AppTheme.navyBlue, AppTheme.navyBlue],
          accentColor: AppTheme.navyBlue,
        );
      case QuestionType.ordering:
        return const CategoryStyle(
          type: QuestionType.ordering,
          subtitle: 'Arrange sequential steps in the right order',
          icon: Icons.format_list_numbered_rounded,
          gradientColors: [AppTheme.navyBlue, AppTheme.navyBlue],
          accentColor: AppTheme.navyBlue,
        );
    }
  }
}

/// Clean Navy Blue / White / Golden Yellow card for selecting a question category.
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.type,
    required this.questionCount,
    required this.onTap,
    this.isSelected = false,
  });

  final QuestionType type;
  final int questionCount;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(type);
    final theme = Theme.of(context);
    final countLabel =
        questionCount == 1 ? '1 question' : '$questionCount questions';

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${type.label} category, $countLabel',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 120),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.goldenYellowSoft : AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppTheme.goldenYellow : AppTheme.cardBorder,
            width: isSelected ? 2.2 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navyBlue.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.goldenYellow
                              : AppTheme.navyBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          style.icon,
                          color: isSelected
                              ? AppTheme.navyBlue
                              : AppTheme.pureWhite,
                          size: 24,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.goldenYellow
                              : AppTheme.navyBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isSelected) ...[
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: AppTheme.navyBlue,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              isSelected ? 'Selected' : countLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppTheme.navyBlue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    type.label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppTheme.navyBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    style.subtitle,
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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

/// Top step progress bar showing the current step in Navy Blue & Golden Yellow.
class CategoryFlowStepBar extends StatelessWidget {
  const CategoryFlowStepBar({
    super.key,
    required this.currentStep,
    required this.steps,
  });

  final int currentStep;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safeTotal = steps.isEmpty ? 1 : steps.length;
    final progress = ((currentStep + 1) / safeTotal).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: AppTheme.pureWhite,
        border: Border(
          bottom: BorderSide(color: AppTheme.cardBorder, width: 0.8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < steps.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 14,
                        color: AppTheme.mutedNavyText,
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: i == currentStep
                          ? AppTheme.goldenYellow
                          : (i < currentStep
                                ? AppTheme.navyBlue
                                : AppTheme.offWhite),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: i <= currentStep
                            ? Colors.transparent
                            : AppTheme.cardBorder,
                      ),
                    ),
                    child: Text(
                      steps[i],
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: i == currentStep
                            ? AppTheme.navyBlue
                            : (i < currentStep
                                  ? AppTheme.pureWhite
                                  : AppTheme.mutedNavyText),
                        fontWeight: i <= currentStep
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              color: AppTheme.goldenYellow,
              backgroundColor: const Color(0xFFE2E8F0),
            ),
          ),
        ],
      ),
    );
  }
}
