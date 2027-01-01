import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

/// Displays the 5 strictly separated Question Types inside an expanded chapter
/// using the Navy Blue / White / Golden Yellow 3-color design system.
class QuestionTypeSelector extends StatelessWidget {
  const QuestionTypeSelector({
    super.key,
    required this.chapter,
    required this.countsByType,
    required this.selectedType,
    required this.quizMode,
    required this.onSelectType,
    required this.onChangeMode,
    required this.onStartQuiz,
    this.isLoadingCounts = false,
  });

  final Chapter chapter;
  final Map<QuestionType, int> countsByType;
  final QuestionType? selectedType;
  final QuizMode quizMode;
  final ValueChanged<QuestionType> onSelectType;
  final ValueChanged<QuizMode> onChangeMode;
  final VoidCallback onStartQuiz;
  final bool isLoadingCounts;

  static const List<QuestionType> supportedTypes = [
    QuestionType.multipleChoice,
    QuestionType.trueFalse,
    QuestionType.matching,
    QuestionType.fillInBlank,
    QuestionType.shortAnswer,
  ];

  static String displayTitle(QuestionType type) {
    if (type == QuestionType.trueFalse) return 'True or False';
    return type.label;
  }

  static IconData iconForType(QuestionType type) {
    switch (type) {
      case QuestionType.multipleChoice:
        return Icons.checklist_rounded;
      case QuestionType.trueFalse:
        return Icons.rule_rounded;
      case QuestionType.matching:
        return Icons.compare_arrows_rounded;
      case QuestionType.fillInBlank:
        return Icons.edit_note_rounded;
      case QuestionType.shortAnswer:
        return Icons.short_text_rounded;
      case QuestionType.ordering:
        return Icons.format_list_numbered_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (isLoadingCounts) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
        ),
      );
    }

    final selectedCount =
        selectedType != null ? (countsByType[selectedType] ?? 0) : 0;
    final canStart = selectedType != null && selectedCount > 0;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.offWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.category_outlined,
                size: 16,
                color: AppTheme.navyBlue,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Select a Question Type (No Mixing)',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.navyBlue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCols = constraints.maxWidth >= 520;
              if (!twoCols) {
                return Column(
                  children: [
                    for (final type in supportedTypes) ...[
                      _QuestionTypeRowCard(
                        type: type,
                        title: displayTitle(type),
                        icon: iconForType(type),
                        count: countsByType[type] ?? 0,
                        isSelected: selectedType == type,
                        onTap: () => onSelectType(type),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                );
              }
              const spacing = 8.0;
              final itemWidth = (constraints.maxWidth - spacing) / 2;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final type in supportedTypes)
                    SizedBox(
                      width: itemWidth,
                      child: _QuestionTypeRowCard(
                        type: type,
                        title: displayTitle(type),
                        icon: iconForType(type),
                        count: countsByType[type] ?? 0,
                        isSelected: selectedType == type,
                        onTap: () => onSelectType(type),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Mode:',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppTheme.navyBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Study'),
                selected: quizMode == QuizMode.study,
                selectedColor: AppTheme.goldenYellow,
                labelStyle: const TextStyle(
                  color: AppTheme.navyBlue,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => onChangeMode(QuizMode.study),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Test'),
                selected: quizMode == QuizMode.test,
                selectedColor: AppTheme.goldenYellow,
                labelStyle: const TextStyle(
                  color: AppTheme.navyBlue,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => onChangeMode(QuizMode.test),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            key: Key('start_chapter_type_quiz_${chapter.id ?? 0}'),
            onPressed: canStart ? onStartQuiz : null,
            style: FilledButton.styleFrom(
              backgroundColor:
                  canStart ? AppTheme.goldenYellow : AppTheme.cardBorder,
              foregroundColor: AppTheme.navyBlue,
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
            icon: Icon(
              canStart ? Icons.play_arrow_rounded : Icons.lock_outline_rounded,
            ),
            label: Text(
              selectedType == null
                  ? 'Choose a Question Type to Start Quiz'
                  : (selectedCount == 0
                        ? 'No ${displayTitle(selectedType!)} Questions in Chapter'
                        : 'Start ${displayTitle(selectedType!)} Quiz ($selectedCount)'),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionTypeRowCard extends StatelessWidget {
  const _QuestionTypeRowCard({
    required this.type,
    required this.title,
    required this.icon,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final QuestionType type;
  final String title;
  final IconData icon;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasQuestions = count > 0;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$title, $count questions',
      child: Material(
        color: isSelected ? AppTheme.goldenYellowSoft : AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? AppTheme.goldenYellow : AppTheme.cardBorder,
                width: isSelected ? 2.0 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.goldenYellow
                        : AppTheme.navyBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: isSelected ? AppTheme.navyBlue : AppTheme.pureWhite,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppTheme.navyBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.goldenYellow
                        : (hasQuestions
                              ? AppTheme.navyBlue.withValues(alpha: 0.08)
                              : AppTheme.offWhite),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$count Qs',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppTheme.navyBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
