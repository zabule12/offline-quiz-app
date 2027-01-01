import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'profile_setup.dart';
import 'quiz_screen.dart';

/// Main academic dashboard implementing a same-screen interactive accordion
/// hierarchy: Department -> Course -> Chapter -> 5 Separate Question Types -> Quiz.
class AcademicDashboardScreen extends StatefulWidget {
  const AcademicDashboardScreen({
    super.key,
    required this.controller,
    this.onOpenCategories,
    this.onOpenProgress,
  });

  final AppController controller;
  final VoidCallback? onOpenCategories;
  final VoidCallback? onOpenProgress;

  @override
  State<AcademicDashboardScreen> createState() =>
      _AcademicDashboardScreenState();
}

class _AcademicDashboardScreenState extends State<AcademicDashboardScreen> {
  int? _expandedDepartmentId;
  int? _expandedCourseId;
  int? _expandedChapterId;
  QuestionType? _selectedQuestionType;
  QuizMode _quizMode = QuizMode.study;

  final Map<int, List<CourseModel>> _coursesByDepartment = {};
  final Map<int, List<Chapter>> _chaptersByCourse = {};
  final Map<int, Map<QuestionType, int>> _chapterTypeCounts = {};

  bool _loadingCourses = false;
  bool _loadingChapters = false;
  bool _loadingTypeCounts = false;

  @override
  void initState() {
    super.initState();
    _quizMode = widget.controller.defaultMode;
  }

  Future<void> _toggleDepartment(DepartmentModel department) async {
    if (_expandedDepartmentId == department.id) {
      setState(() {
        _expandedDepartmentId = null;
        _expandedCourseId = null;
        _expandedChapterId = null;
        _selectedQuestionType = null;
      });
      widget.controller.selectDepartment(null);
      return;
    }

    setState(() {
      _expandedDepartmentId = department.id;
      _expandedCourseId = null;
      _expandedChapterId = null;
      _selectedQuestionType = null;
      _loadingCourses = !_coursesByDepartment.containsKey(department.id);
    });
    widget.controller.selectDepartment(department);

    if (!_coursesByDepartment.containsKey(department.id)) {
      final courses = await widget.controller.fetchCourses(department.id);
      if (!mounted) return;
      setState(() {
        _coursesByDepartment[department.id] = courses;
        _loadingCourses = false;
      });
    }
  }

  Future<void> _toggleCourse(CourseModel course) async {
    if (_expandedCourseId == course.id) {
      setState(() {
        _expandedCourseId = null;
        _expandedChapterId = null;
        _selectedQuestionType = null;
      });
      widget.controller.selectCourse(null);
      return;
    }

    final subjectId = course.subjectId ?? course.id;
    setState(() {
      _expandedCourseId = course.id;
      _expandedChapterId = null;
      _selectedQuestionType = null;
      _loadingChapters = !_chaptersByCourse.containsKey(subjectId);
    });
    widget.controller.selectCourse(course);

    if (!_chaptersByCourse.containsKey(subjectId)) {
      final chapters = await widget.controller.getChaptersForSubject(subjectId);
      if (!mounted) return;
      setState(() {
        _chaptersByCourse[subjectId] = chapters;
        _loadingChapters = false;
      });
    }
  }

  Future<void> _toggleChapter(Chapter chapter) async {
    final chapterId = chapter.id;
    if (chapterId == null) return;

    if (_expandedChapterId == chapterId) {
      setState(() {
        _expandedChapterId = null;
        _selectedQuestionType = null;
      });
      return;
    }

    setState(() {
      _expandedChapterId = chapterId;
      _selectedQuestionType = null;
      _loadingTypeCounts = !_chapterTypeCounts.containsKey(chapterId);
    });

    if (!_chapterTypeCounts.containsKey(chapterId)) {
      final counts =
          await widget.controller.getQuestionCountsByTypeForChapter(chapterId);
      if (!mounted) return;
      setState(() {
        _chapterTypeCounts[chapterId] = counts;
        _loadingTypeCounts = false;
      });
    }
  }

  Future<void> _confirmAndLaunchQuiz(
    DepartmentModel department,
    CourseModel course,
    Chapter chapter,
  ) async {
    final type = _selectedQuestionType;
    final chapterId = chapter.id;
    if (type == null || chapterId == null) return;

    final config = QuizConfig(
      mode: _quizMode,
      questionTypeFilter: type,
      shuffleQuestions: false,
      shuffleOptions: true,
    );

    final items = await widget.controller.loadChapterQuiz(chapterId, config);
    if (!mounted) return;

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No ${QuestionTypeSelector.displayTitle(type)} questions in ${chapter.title}.',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Start ${QuestionTypeSelector.displayTitle(type)} Quiz'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Department: ${department.name}'),
            const SizedBox(height: 4),
            Text('Course: ${course.code} • ${course.name}'),
            const SizedBox(height: 4),
            Text('Chapter: ${chapter.title}'),
            const SizedBox(height: 4),
            Text(
              'Questions: ${items.length} (${QuestionTypeSelector.displayTitle(type)} only)',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text('Mode: ${_quizMode.label}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            key: const Key('confirm_start_quiz_button'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.goldenYellow,
              foregroundColor: AppTheme.navyBlue,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start Quiz'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await Navigator.of(context).push(
      buildSmoothRoute<void>(
        QuizScreen(
          controller: widget.controller,
          subject: course.toSubject(),
          chapter: chapter,
          config: config,
          initialQuestions: items,
          departmentName: department.name,
          courseName: course.code.isNotEmpty
              ? '${course.code} ${course.name}'
              : course.name,
          selectedQuestionType: type,
        ),
      ),
    );
  }

  void _openEditProfile() {
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        ProfileSetupScreen(
          controller: widget.controller,
          isEditing: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = widget.controller;
    final user = ctrl.activeUser;
    final summary = ctrl.progressSummary;
    final departments = ctrl.departmentModels;
    final perfMap = {
      for (final sp in summary?.subjectPerformances ?? <SubjectPerformance>[])
        sp.subjectId: sp.averageScore,
    };

    final hasProfile = user != null && user.name != User.defaultName;
    final profileText = hasProfile
        ? 'Welcome, ${user.name} - ${user.department}'
        : 'Welcome, Student';

    DepartmentModel? activeDept;
    for (final d in departments) {
      if (d.id == _expandedDepartmentId) {
        activeDept = d;
        break;
      }
    }
    CourseModel? activeCourse;
    if (activeDept != null) {
      for (final c in _coursesByDepartment[activeDept.id] ?? <CourseModel>[]) {
        if (c.id == _expandedCourseId) {
          activeCourse = c;
          break;
        }
      }
    }
    Chapter? activeChapter;
    if (activeCourse != null) {
      final subjId = activeCourse.subjectId ?? activeCourse.id;
      for (final ch in _chaptersByCourse[subjId] ?? <Chapter>[]) {
        if (ch.id == _expandedChapterId) {
          activeChapter = ch;
          break;
        }
      }
    }

    final int currentStep = activeDept == null
        ? 0
        : (activeCourse == null ? 1 : (activeChapter == null ? 2 : 3));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          children: [
            Image.asset(
              'assets/icon/adaptive_foreground.png',
              width: 38,
              height: 38,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              semanticLabel: 'Offline Quiz App logo',
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Offline Quiz App',
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Study anywhere, even offline.',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.goldenYellow,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppTheme.goldenYellow),
            onPressed: _openEditProfile,
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Edit Profile'),
          ),
          IconButton(
            tooltip: 'Offline Mode Active',
            icon: const Icon(
              Icons.offline_pin_rounded,
              color: AppTheme.goldenYellow,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'All departments, courses, chapters, and quizzes run 100% offline.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SelectionIndicator(
            activeStep: currentStep,
            departmentName: activeDept?.name,
            courseName: activeCourse?.name,
            chapterTitle: activeChapter?.title,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: ctrl.refreshAll,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _NavyWelcomeCard(
                    profileGreeting: profileText,
                    studentIdLabel: hasProfile
                        ? 'Student ID: ${user.displayStudentId}'
                        : 'Local SQLite Storage • Offline Ready',
                    streakDays: summary?.currentStreakDays ?? 0,
                    attemptsCount: summary?.totalAttempts ?? 0,
                    averageScore: summary?.averageScore ?? 0.0,
                    onOpenProgress: widget.onOpenProgress,
                    onEditProfile: _openEditProfile,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Academic Departments',
                          style: theme.textTheme.titleLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.goldenYellowSoft,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.goldenYellow),
                        ),
                        child: Text(
                          '${departments.length} departments',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppTheme.navyBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap a department → course → chapter to choose a question type and start.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  if (departments.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('No departments available'),
                        ),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isTablet = constraints.maxWidth >= 900;
                        if (!isTablet) {
                          return Column(
                            children: [
                              for (final dept in departments)
                                DepartmentAccordion(
                                  department: dept,
                                  isExpanded: _expandedDepartmentId == dept.id,
                                  courses:
                                      _coursesByDepartment[dept.id] ?? const [],
                                  isLoadingCourses:
                                      _loadingCourses &&
                                      _expandedDepartmentId == dept.id,
                                  expandedCourseId: _expandedCourseId,
                                  chaptersByCourse: _chaptersByCourse,
                                  isLoadingChapters: _loadingChapters,
                                  expandedChapterId: _expandedChapterId,
                                  chapterTypeCounts: _chapterTypeCounts,
                                  isLoadingTypeCounts: _loadingTypeCounts,
                                  selectedQuestionType: _selectedQuestionType,
                                  quizMode: _quizMode,
                                  subjectPerfMap: perfMap,
                                  onToggleDepartment: () =>
                                      _toggleDepartment(dept),
                                  onToggleCourse: _toggleCourse,
                                  onToggleChapter: _toggleChapter,
                                  onSelectQuestionType: (type) => setState(
                                    () => _selectedQuestionType = type,
                                  ),
                                  onChangeMode: (mode) =>
                                      setState(() => _quizMode = mode),
                                  onStartQuiz: (course, chapter) =>
                                      _confirmAndLaunchQuiz(
                                        dept,
                                        course,
                                        chapter,
                                      ),
                                ),
                            ],
                          );
                        }

                        // Responsive 2-column layout on wide tablets/desktops
                        const spacing = 14.0;
                        final colWidth = (constraints.maxWidth - spacing) / 2;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: 4,
                          children: [
                            for (final dept in departments)
                              SizedBox(
                                width: _expandedDepartmentId == dept.id
                                    ? constraints.maxWidth
                                    : colWidth,
                                child: DepartmentAccordion(
                                  department: dept,
                                  isExpanded: _expandedDepartmentId == dept.id,
                                  courses:
                                      _coursesByDepartment[dept.id] ?? const [],
                                  isLoadingCourses:
                                      _loadingCourses &&
                                      _expandedDepartmentId == dept.id,
                                  expandedCourseId: _expandedCourseId,
                                  chaptersByCourse: _chaptersByCourse,
                                  isLoadingChapters: _loadingChapters,
                                  expandedChapterId: _expandedChapterId,
                                  chapterTypeCounts: _chapterTypeCounts,
                                  isLoadingTypeCounts: _loadingTypeCounts,
                                  selectedQuestionType: _selectedQuestionType,
                                  quizMode: _quizMode,
                                  subjectPerfMap: perfMap,
                                  onToggleDepartment: () =>
                                      _toggleDepartment(dept),
                                  onToggleCourse: _toggleCourse,
                                  onToggleChapter: _toggleChapter,
                                  onSelectQuestionType: (type) => setState(
                                    () => _selectedQuestionType = type,
                                  ),
                                  onChangeMode: (mode) =>
                                      setState(() => _quizMode = mode),
                                  onStartQuiz: (course, chapter) =>
                                      _confirmAndLaunchQuiz(
                                        dept,
                                        course,
                                        chapter,
                                      ),
                                ),
                              ),
                          ],
                        );
                      },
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

class _NavyWelcomeCard extends StatelessWidget {
  const _NavyWelcomeCard({
    required this.profileGreeting,
    required this.studentIdLabel,
    required this.streakDays,
    required this.attemptsCount,
    required this.averageScore,
    this.onOpenProgress,
    required this.onEditProfile,
  });

  final String profileGreeting;
  final String studentIdLabel;
  final int streakDays;
  final int attemptsCount;
  final double averageScore;
  final VoidCallback? onOpenProgress;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.navyBlue,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.goldenYellow, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profileGreeting,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.pureWhite,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      studentIdLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.goldenYellow,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.goldenYellow,
                  foregroundColor: AppTheme.navyBlue,
                ),
                tooltip: 'Profile Settings',
                onPressed: onEditProfile,
                icon: const Icon(Icons.manage_accounts_outlined),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _NavyMetricPill(
                icon: Icons.local_fire_department_rounded,
                label: '$streakDays day streak',
                onTap: onOpenProgress,
              ),
              _NavyMetricPill(
                icon: Icons.assignment_turned_in_outlined,
                label: '$attemptsCount quizzes',
                onTap: onOpenProgress,
              ),
              _NavyMetricPill(
                icon: Icons.analytics_outlined,
                label: '${averageScore.toStringAsFixed(0)}% avg',
                onTap: onOpenProgress,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavyMetricPill extends StatelessWidget {
  const _NavyMetricPill({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      backgroundColor: AppTheme.pureWhite,
      side: const BorderSide(color: AppTheme.goldenYellow),
      avatar: Icon(icon, size: 16, color: AppTheme.navyBlue),
      label: Text(
        label,
        style: const TextStyle(
          color: AppTheme.navyBlue,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
      onPressed: onTap ?? () {},
    );
  }
}
