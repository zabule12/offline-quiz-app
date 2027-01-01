import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../widgets/widgets.dart';
import 'profile_screen.dart';
import 'profile_setup.dart';
import 'progress_screen.dart';
import 'subject_screen.dart';

/// Root navigation shell with interactive Department -> Course -> Quiz flow,
/// Progress analytics, and Profile/Settings tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  String? _selectedDepartmentName;
  Subject? _selectedCourse;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DepartmentCategory> _filteredDepartments(List<DepartmentCategory> all) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where(
          (d) =>
              d.name.toLowerCase().contains(q) ||
              d.shortCode.toLowerCase().contains(q) ||
              d.description.toLowerCase().contains(q) ||
              d.courses.any(
                (c) =>
                    c.name.toLowerCase().contains(q) ||
                    c.courseCode.toLowerCase().contains(q),
              ),
        )
        .toList();
  }

  List<Subject> _filteredCourses(List<Subject> courses) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return courses;
    return courses
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.courseCode.toLowerCase().contains(q) ||
              c.description.toLowerCase().contains(q),
        )
        .toList();
  }

  void _selectDepartment(DepartmentCategory department) {
    setState(() {
      _selectedDepartmentName = department.name;
      _selectedCourse = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _clearDepartmentSelection() {
    setState(() {
      _selectedDepartmentName = null;
      _selectedCourse = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _selectCourse(Subject course) {
    setState(() {
      _selectedCourse = course;
    });
  }

  void _proceedToSelectedCourse() {
    final course = _selectedCourse;
    if (_selectedDepartmentName == null || course == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a department and a course first.'),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SubjectScreen(
          controller: widget.controller,
          subject: course,
        ),
      ),
    );
  }

  void _openEditProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileSetupScreen(
          controller: widget.controller,
          isEditing: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;

        if (ctrl.isLoading && ctrl.subjects.isEmpty) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final allDepartments = ctrl.departments;
        DepartmentCategory? activeDepartment;
        if (_selectedDepartmentName != null) {
          for (final d in allDepartments) {
            if (d.name == _selectedDepartmentName) {
              activeDepartment = d;
              break;
            }
          }
        }

        final pages = [
          _ExploreCoursesTab(
            controller: ctrl,
            searchController: _searchController,
            searchQuery: _searchQuery,
            allDepartments: _filteredDepartments(allDepartments),
            selectedDepartment: activeDepartment,
            departmentCourses: activeDepartment == null
                ? const []
                : _filteredCourses(activeDepartment.courses),
            selectedCourse: _selectedCourse,
            onSearchChanged: (value) => setState(() => _searchQuery = value),
            onSelectDepartment: _selectDepartment,
            onBackToDepartments: _clearDepartmentSelection,
            onSelectCourse: _selectCourse,
            onClearCourse: () => setState(() => _selectedCourse = null),
            onProceedToQuiz: _proceedToSelectedCourse,
            onOpenProgress: () => setState(() => _selectedTab = 1),
            onOpenProfile: _openEditProfile,
          ),
          ProgressScreen(
            controller: ctrl,
            onSelectTab: (idx) => setState(() => _selectedTab = idx),
          ),
          ProfileScreen(controller: ctrl),
        ];

        final isWide = MediaQuery.sizeOf(context).width >= 760;

        return Scaffold(
          body: Row(
            children: [
              if (isWide)
                NavigationRail(
                  selectedIndex: _selectedTab,
                  onDestinationSelected: (idx) =>
                      setState(() => _selectedTab = idx),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.school_outlined),
                      selectedIcon: Icon(Icons.school_rounded),
                      label: Text('Courses'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.insights_outlined),
                      selectedIcon: Icon(Icons.insights_rounded),
                      label: Text('Progress'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: Text('Profile'),
                    ),
                  ],
                ),
              Expanded(child: pages[_selectedTab]),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedTab,
                  onDestinationSelected: (idx) =>
                      setState(() => _selectedTab = idx),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.school_outlined),
                      selectedIcon: Icon(Icons.school_rounded),
                      label: 'Courses',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.insights_outlined),
                      selectedIcon: Icon(Icons.insights_rounded),
                      label: 'Progress',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profile',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _ExploreCoursesTab extends StatelessWidget {
  const _ExploreCoursesTab({
    required this.controller,
    required this.searchController,
    required this.searchQuery,
    required this.allDepartments,
    required this.selectedDepartment,
    required this.departmentCourses,
    required this.selectedCourse,
    required this.onSearchChanged,
    required this.onSelectDepartment,
    required this.onBackToDepartments,
    required this.onSelectCourse,
    required this.onClearCourse,
    required this.onProceedToQuiz,
    required this.onOpenProgress,
    required this.onOpenProfile,
  });

  final AppController controller;
  final TextEditingController searchController;
  final String searchQuery;
  final List<DepartmentCategory> allDepartments;
  final DepartmentCategory? selectedDepartment;
  final List<Subject> departmentCourses;
  final Subject? selectedCourse;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<DepartmentCategory> onSelectDepartment;
  final VoidCallback onBackToDepartments;
  final ValueChanged<Subject> onSelectCourse;
  final VoidCallback onClearCourse;
  final VoidCallback onProceedToQuiz;
  final VoidCallback onOpenProgress;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final user = controller.activeUser;
    final summary = controller.progressSummary;
    final subjectPerfMap = {
      for (final sp in summary?.subjectPerformances ?? <SubjectPerformance>[])
        sp.subjectId: sp.averageScore,
    };
    final inDepartmentView = selectedDepartment != null;

    return PopScope(
      canPop: !inDepartmentView,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && inDepartmentView) {
          onBackToDepartments();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: inDepartmentView
              ? IconButton(
                  tooltip: 'Back to Departments',
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: onBackToDepartments,
                )
              : null,
          title: Text(
            inDepartmentView
                ? selectedDepartment!.name
                : 'University Offline Quiz',
          ),
          actions: [
            TextButton.icon(
              onPressed: onOpenProfile,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit Profile'),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: 'Offline Ready',
                icon: Icon(
                  Icons.offline_pin_rounded,
                  color: Colors.green.shade700,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'All departments, courses, and quizzes run 100% offline.',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            BreadcrumbBar(
              items: [
                BreadcrumbItem(
                  label: 'Departments',
                  onTap: inDepartmentView ? onBackToDepartments : null,
                ),
                if (inDepartmentView)
                  BreadcrumbItem(
                    label: selectedDepartment!.name,
                    onTap: selectedCourse != null ? onClearCourse : null,
                  ),
                if (inDepartmentView && selectedCourse != null)
                  BreadcrumbItem(label: selectedCourse!.name),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.refreshAll,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _StudentWelcomeBanner(
                      user: user,
                      summary: summary,
                      onTapProfile: onOpenProfile,
                      onTapProgress: onOpenProgress,
                    ),
                    const SizedBox(height: 14),
                    AcademicStepIndicator(
                      hasDepartment: inDepartmentView,
                      hasCourse: selectedCourse != null,
                      onTapDepartmentStep: onBackToDepartments,
                    ),
                    const SizedBox(height: 14),
                    if (controller.errorMessage != null)
                      Card(
                        color: colorScheme.errorContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            controller.errorMessage!,
                            style: TextStyle(color: colorScheme.onErrorContainer),
                          ),
                        ),
                      ),
                    TextField(
                      controller: searchController,
                      onChanged: onSearchChanged,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: inDepartmentView
                            ? 'Search courses in ${selectedDepartment!.name}...'
                            : 'Search departments or course codes...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  searchController.clear();
                                  onSearchChanged('');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: !inDepartmentView
                          ? _DepartmentsSection(
                              key: const ValueKey('departments_view'),
                              departments: allDepartments,
                              selectedDepartmentName: selectedDepartment?.name,
                              onSelectDepartment: onSelectDepartment,
                            )
                          : _CoursesSection(
                              key: ValueKey('courses_${selectedDepartment!.name}'),
                              department: selectedDepartment!,
                              courses: departmentCourses,
                              selectedCourse: selectedCourse,
                              subjectPerfMap: subjectPerfMap,
                              onBackToDepartments: onBackToDepartments,
                              onSelectCourse: onSelectCourse,
                            ),
                    ),
                  ],
                ),
              ),
            ),
            if (inDepartmentView)
              _CourseSelectionActionBar(
                department: selectedDepartment!,
                selectedCourse: selectedCourse,
                onProceed: onProceedToQuiz,
              ),
          ],
        ),
      ),
    );
  }
}

class _DepartmentsSection extends StatelessWidget {
  const _DepartmentsSection({
    super.key,
    required this.departments,
    required this.selectedDepartmentName,
    required this.onSelectDepartment,
  });

  final List<DepartmentCategory> departments;
  final String? selectedDepartmentName;
  final ValueChanged<DepartmentCategory> onSelectDepartment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Academic Departments',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(
              '${departments.length} departments',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Select a department to explore its courses and unlock quizzes.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (departments.isEmpty)
          const _EmptyFilterMessage(message: 'No matching departments found.')
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 900
                  ? 3
                  : (constraints.maxWidth >= 560 ? 2 : 1);
              if (cols == 1) {
                return Column(
                  children: [
                    for (final dept in departments) ...[
                      DepartmentCard.category(
                        department: dept,
                        isSelected: dept.name == selectedDepartmentName,
                        onTap: () => onSelectDepartment(dept),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              }
              const spacing = 12.0;
              final cardWidth =
                  (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final dept in departments)
                    SizedBox(
                      width: cardWidth,
                      child: DepartmentCard.category(
                        department: dept,
                        isSelected: dept.name == selectedDepartmentName,
                        onTap: () => onSelectDepartment(dept),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _CoursesSection extends StatelessWidget {
  const _CoursesSection({
    super.key,
    required this.department,
    required this.courses,
    required this.selectedCourse,
    required this.subjectPerfMap,
    required this.onBackToDepartments,
    required this.onSelectCourse,
  });

  final DepartmentCategory department;
  final List<Subject> courses;
  final Subject? selectedCourse;
  final Map<int, double> subjectPerfMap;
  final VoidCallback onBackToDepartments;
  final ValueChanged<Subject> onSelectCourse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accent = DepartmentCard.accentForDepartment(
      department.name,
      colorScheme,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Icon(
                DepartmentCard.iconForDepartment(department.name),
                color: accent,
                size: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Department: ${department.name}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${department.courseCount} available courses • Tap a course below',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onBackToDepartments,
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: const Text('Change'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              'Available Courses',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(
              '${courses.length} shown',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (courses.isEmpty)
          const _EmptyFilterMessage(
            message: 'No matching courses found in this department.',
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 900
                  ? 3
                  : (constraints.maxWidth >= 560 ? 2 : 1);
              if (cols == 1) {
                return Column(
                  children: [
                    for (final course in courses) ...[
                      SubjectCard(
                        subject: course,
                        averageScore: subjectPerfMap[course.id],
                        isSelected: selectedCourse?.id == course.id,
                        onTap: () => onSelectCourse(course),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              }
              const spacing = 12.0;
              final cardWidth =
                  (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final course in courses)
                    SizedBox(
                      width: cardWidth,
                      child: SubjectCard(
                        subject: course,
                        averageScore: subjectPerfMap[course.id],
                        isSelected: selectedCourse?.id == course.id,
                        onTap: () => onSelectCourse(course),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _CourseSelectionActionBar extends StatelessWidget {
  const _CourseSelectionActionBar({
    required this.department,
    required this.selectedCourse,
    required this.onProceed,
  });

  final DepartmentCategory department;
  final Subject? selectedCourse;
  final VoidCallback onProceed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final course = selectedCourse;
    final canProceed = course != null;

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(color: colorScheme.outlineVariant, width: 0.7),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              canProceed
                  ? 'Selected: ${department.shortCode} → ${course.displayCode} ${course.name}'
                  : 'Select a course in ${department.name} to access quizzes.',
              style: theme.textTheme.labelMedium?.copyWith(
                color: canProceed
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
                fontWeight: canProceed ? FontWeight.w700 : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const Key('continue_to_quiz_button'),
              onPressed: canProceed ? onProceed : null,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: Icon(
                canProceed ? Icons.play_arrow_rounded : Icons.lock_outline,
              ),
              label: Text(
                canProceed
                    ? 'Continue to ${course.displayCode} Quizzes'
                    : 'Select a Course to Start Quiz',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFilterMessage extends StatelessWidget {
  const _EmptyFilterMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(28),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 42,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentWelcomeBanner extends StatelessWidget {
  const _StudentWelcomeBanner({
    required this.user,
    required this.summary,
    required this.onTapProfile,
    required this.onTapProgress,
  });

  final User? user;
  final ProgressSummary? summary;
  final VoidCallback onTapProfile;
  final VoidCallback onTapProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final streak = summary?.currentStreakDays ?? 0;
    final avg = summary?.averageScore ?? 0.0;
    final attempts = summary?.totalAttempts ?? 0;
    final currentUser = user;
    final hasProfile =
        currentUser != null && currentUser.name != User.defaultName;
    final welcomeLine = hasProfile
        ? 'Welcome, ${currentUser.name} - ${currentUser.department}'
        : 'Welcome, Student';
    final idLine = hasProfile
        ? 'Student ID: ${currentUser.displayStudentId}'
        : 'Offline Ready • Set up your profile';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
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
                      welcomeLine,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      idLine,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Edit Profile',
                onPressed: onTapProfile,
                icon: const Icon(Icons.manage_accounts_outlined),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _BannerMetricChip(
                icon: Icons.local_fire_department_rounded,
                label: '$streak day streak',
                onTap: onTapProgress,
              ),
              _BannerMetricChip(
                icon: Icons.assignment_turned_in_outlined,
                label: '$attempts quizzes taken',
                onTap: onTapProgress,
              ),
              _BannerMetricChip(
                icon: Icons.analytics_outlined,
                label: '${avg.toStringAsFixed(0)}% avg score',
                onTap: onTapProgress,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BannerMetricChip extends StatelessWidget {
  const _BannerMetricChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ActionChip(
      avatar: Icon(icon, size: 17),
      label: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: onTap,
    );
  }
}
