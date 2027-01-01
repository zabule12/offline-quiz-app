import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import 'course_expandable_tile.dart';
import 'department_card.dart';

/// Expandable Department card that reveals its Courses, Chapters, and 5
/// separated Question Types in-place on the same screen.
class DepartmentAccordion extends StatelessWidget {
  const DepartmentAccordion({
    super.key,
    required this.department,
    required this.isExpanded,
    required this.courses,
    required this.isLoadingCourses,
    required this.expandedCourseId,
    required this.chaptersByCourse,
    required this.isLoadingChapters,
    required this.expandedChapterId,
    required this.chapterTypeCounts,
    required this.isLoadingTypeCounts,
    required this.selectedQuestionType,
    required this.quizMode,
    required this.subjectPerfMap,
    required this.onToggleDepartment,
    required this.onToggleCourse,
    required this.onToggleChapter,
    required this.onSelectQuestionType,
    required this.onChangeMode,
    required this.onStartQuiz,
  });

  final DepartmentModel department;
  final bool isExpanded;
  final List<CourseModel> courses;
  final bool isLoadingCourses;
  final int? expandedCourseId;
  final Map<int, List<Chapter>> chaptersByCourse;
  final bool isLoadingChapters;
  final int? expandedChapterId;
  final Map<int, Map<QuestionType, int>> chapterTypeCounts;
  final bool isLoadingTypeCounts;
  final QuestionType? selectedQuestionType;
  final QuizMode quizMode;
  final Map<int, double> subjectPerfMap;
  final VoidCallback onToggleDepartment;
  final ValueChanged<CourseModel> onToggleCourse;
  final ValueChanged<Chapter> onToggleChapter;
  final ValueChanged<QuestionType> onSelectQuestionType;
  final ValueChanged<QuizMode> onChangeMode;
  final void Function(CourseModel course, Chapter chapter) onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final courseText = department.courseCount == 1
        ? '1 available course'
        : '${department.courseCount} available courses';

    return Semantics(
      container: true,
      label: '${department.name} department, $courseText',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isExpanded ? AppTheme.goldenYellow : AppTheme.cardBorder,
            width: isExpanded ? 2.2 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navyBlue.withValues(
                alpha: isExpanded ? 0.12 : 0.05,
              ),
              blurRadius: isExpanded ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Material(
              color: isExpanded ? AppTheme.navyBlue : AppTheme.pureWhite,
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(12),
                bottom: Radius.circular(isExpanded ? 0 : 12),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onToggleDepartment,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isExpanded
                              ? AppTheme.goldenYellow
                              : AppTheme.navyBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          DepartmentCard.iconForDepartment(
                            department.iconName.isNotEmpty
                                ? department.iconName
                                : department.name,
                          ),
                          color: isExpanded
                              ? AppTheme.navyBlue
                              : AppTheme.pureWhite,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              department.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: isExpanded
                                    ? AppTheme.pureWhite
                                    : AppTheme.navyBlue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              courseText,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isExpanded
                                    ? AppTheme.goldenYellow
                                    : AppTheme.mutedNavyText,
                                fontWeight: isExpanded
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isExpanded
                              ? AppTheme.goldenYellow
                              : AppTheme.navyBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          department.shortCode,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppTheme.navyBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: isExpanded
                              ? AppTheme.goldenYellow
                              : AppTheme.navyBlue,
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
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: isLoadingCourses
                          ? const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                  ),
                                ),
                              ),
                            )
                          : courses.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                'No courses available in ${department.name}.',
                                style: theme.textTheme.bodySmall,
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    'Courses in ${department.name}',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: AppTheme.navyBlue,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                for (final course in courses)
                                  CourseExpandableTile(
                                    course: course,
                                    isExpanded: expandedCourseId == course.id,
                                    chapters:
                                        chaptersByCourse[course.subjectId ??
                                            course.id] ??
                                        const [],
                                    isLoadingChapters:
                                        isLoadingChapters &&
                                        expandedCourseId == course.id,
                                    expandedChapterId: expandedChapterId,
                                    chapterTypeCounts: chapterTypeCounts,
                                    isLoadingTypeCounts: isLoadingTypeCounts,
                                    selectedQuestionType: selectedQuestionType,
                                    quizMode: quizMode,
                                    averageScore:
                                        subjectPerfMap[course.subjectId ??
                                            course.id],
                                    onToggleCourse: () =>
                                        onToggleCourse(course),
                                    onToggleChapter: onToggleChapter,
                                    onSelectQuestionType: onSelectQuestionType,
                                    onChangeMode: onChangeMode,
                                    onStartQuiz: (chapter) =>
                                        onStartQuiz(course, chapter),
                                  ),
                              ],
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
