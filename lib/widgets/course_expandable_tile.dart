import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import 'course_card.dart';
import 'question_type_selector.dart';

/// Expandable course card revealing its chapters in-place; each chapter
/// expands in-place to display the 5 separated question types.
class CourseExpandableTile extends StatelessWidget {
  const CourseExpandableTile({
    super.key,
    required this.course,
    required this.isExpanded,
    required this.chapters,
    required this.isLoadingChapters,
    required this.expandedChapterId,
    required this.chapterTypeCounts,
    required this.isLoadingTypeCounts,
    required this.selectedQuestionType,
    required this.quizMode,
    required this.onToggleCourse,
    required this.onToggleChapter,
    required this.onSelectQuestionType,
    required this.onChangeMode,
    required this.onStartQuiz,
    this.averageScore,
  });

  final CourseModel course;
  final bool isExpanded;
  final List<Chapter> chapters;
  final bool isLoadingChapters;
  final int? expandedChapterId;
  final Map<int, Map<QuestionType, int>> chapterTypeCounts;
  final bool isLoadingTypeCounts;
  final QuestionType? selectedQuestionType;
  final QuizMode quizMode;
  final VoidCallback onToggleCourse;
  final ValueChanged<Chapter> onToggleChapter;
  final ValueChanged<QuestionType> onSelectQuestionType;
  final ValueChanged<QuizMode> onChangeMode;
  final ValueChanged<Chapter> onStartQuiz;
  final double? averageScore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpanded ? AppTheme.goldenYellow : AppTheme.cardBorder,
          width: isExpanded ? 2.0 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navyBlue.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Material(
            color: isExpanded ? AppTheme.goldenYellowSoft : AppTheme.pureWhite,
            borderRadius: BorderRadius.vertical(
              top: const Radius.circular(11),
              bottom: Radius.circular(isExpanded ? 0 : 11),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onToggleCourse,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isExpanded
                            ? AppTheme.goldenYellow
                            : AppTheme.navyBlue,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        CourseCard.iconForCourse(course.name),
                        color: isExpanded
                            ? AppTheme.navyBlue
                            : AppTheme.pureWhite,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppTheme.navyBlue,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              if (course.code.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.navyBlue.withValues(
                                      alpha: 0.08,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    course.code,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: AppTheme.navyBlue,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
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
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.goldenYellow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${averageScore!.toStringAsFixed(0)}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppTheme.navyBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppTheme.navyBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: !isExpanded
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: isLoadingChapters
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              ),
                            ),
                          )
                        : chapters.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              'No chapters available for this course.',
                              style: theme.textTheme.bodySmall,
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 2,
                                  bottom: 8,
                                ),
                                child: Text(
                                  'Chapters (${chapters.length})',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: AppTheme.navyBlue,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              for (int i = 0; i < chapters.length; i++)
                                _ChapterAccordionItem(
                                  index: i + 1,
                                  chapter: chapters[i],
                                  isExpanded:
                                      expandedChapterId == chapters[i].id,
                                  countsByType:
                                      chapterTypeCounts[chapters[i].id] ??
                                      const {},
                                  isLoadingCounts:
                                      isLoadingTypeCounts &&
                                      expandedChapterId == chapters[i].id,
                                  selectedQuestionType: selectedQuestionType,
                                  quizMode: quizMode,
                                  onToggle: () => onToggleChapter(chapters[i]),
                                  onSelectQuestionType: onSelectQuestionType,
                                  onChangeMode: onChangeMode,
                                  onStartQuiz: () => onStartQuiz(chapters[i]),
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

class _ChapterAccordionItem extends StatelessWidget {
  const _ChapterAccordionItem({
    required this.index,
    required this.chapter,
    required this.isExpanded,
    required this.countsByType,
    required this.isLoadingCounts,
    required this.selectedQuestionType,
    required this.quizMode,
    required this.onToggle,
    required this.onSelectQuestionType,
    required this.onChangeMode,
    required this.onStartQuiz,
  });

  final int index;
  final Chapter chapter;
  final bool isExpanded;
  final Map<QuestionType, int> countsByType;
  final bool isLoadingCounts;
  final QuestionType? selectedQuestionType;
  final QuizMode quizMode;
  final VoidCallback onToggle;
  final ValueChanged<QuestionType> onSelectQuestionType;
  final ValueChanged<QuizMode> onChangeMode;
  final VoidCallback onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isExpanded ? AppTheme.navyBlue : AppTheme.cardBorder,
          width: isExpanded ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        children: [
          Material(
            color: isExpanded
                ? AppTheme.navyBlue.withValues(alpha: 0.05)
                : AppTheme.pureWhite,
            borderRadius: BorderRadius.circular(9),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: isExpanded
                          ? AppTheme.goldenYellow
                          : AppTheme.navyBlue,
                      foregroundColor: isExpanded
                          ? AppTheme.navyBlue
                          : AppTheme.pureWhite,
                      child: Text(
                        '$index',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chapter.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppTheme.navyBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${chapter.questionCount} questions',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 180),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppTheme.navyBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: QuestionTypeSelector(
                chapter: chapter,
                countsByType: countsByType,
                isLoadingCounts: isLoadingCounts,
                selectedType: selectedQuestionType,
                quizMode: quizMode,
                onSelectType: onSelectQuestionType,
                onChangeMode: onChangeMode,
                onStartQuiz: onStartQuiz,
              ),
            ),
        ],
      ),
    );
  }
}
