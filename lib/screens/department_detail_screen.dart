import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../widgets/widgets.dart';
import 'course_detail_screen.dart';

/// Displays courses belonging to a selected [DepartmentModel] and prevents
/// proceeding until a course is selected.
class DepartmentDetailScreen extends StatefulWidget {
  const DepartmentDetailScreen({
    super.key,
    required this.controller,
    required this.department,
  });

  final AppController controller;
  final DepartmentModel department;

  @override
  State<DepartmentDetailScreen> createState() => _DepartmentDetailScreenState();
}

class _DepartmentDetailScreenState extends State<DepartmentDetailScreen> {
  late Future<List<CourseModel>> _coursesFuture;
  CourseModel? _selectedCourse;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final existing = widget.controller.selectedCourse;
    if (existing != null && existing.departmentId == widget.department.id) {
      _selectedCourse = existing;
    }
    _coursesFuture = widget.controller.fetchCourses(widget.department.id);
  }

  void _openSelectedCourse() {
    final course = _selectedCourse;
    if (course == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourseDetailScreen(
          controller: widget.controller,
          department: widget.department,
          course: course,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final summary = widget.controller.progressSummary;
    final perfMap = {
      for (final sp in summary?.subjectPerformances ?? <SubjectPerformance>[])
        sp.subjectId: sp.averageScore,
    };

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Dashboard',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.department.name),
      ),
      body: Column(
        children: [
          SelectionIndicator(
            activeStep: _selectedCourse == null ? 1 : 2,
            departmentName: widget.department.name,
            courseName: _selectedCourse?.name,
          ),
          Expanded(
            child: FutureBuilder<List<CourseModel>>(
              future: _coursesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Unable to load courses: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final allCourses = snapshot.data ?? const [];
                final q = _searchQuery.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? allCourses
                    : allCourses
                        .where(
                          (c) =>
                              c.name.toLowerCase().contains(q) ||
                              c.code.toLowerCase().contains(q) ||
                              c.description.toLowerCase().contains(q),
                        )
                        .toList();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: DepartmentCard.accentForDepartment(
                                  widget.department.name,
                                  colorScheme,
                                ).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                DepartmentCard.iconForDepartment(
                                  widget.department.iconName.isNotEmpty
                                      ? widget.department.iconName
                                      : widget.department.name,
                                ),
                                color: DepartmentCard.accentForDepartment(
                                  widget.department.name,
                                  colorScheme,
                                ),
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Select a Course',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${widget.department.name} • ${allCourses.length} available courses',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText: 'Search courses by name or code...',
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(28),
                        alignment: Alignment.center,
                        child: Text(
                          'No courses available',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      for (final course in filtered) ...[
                        CourseCard(
                          course: course,
                          isSelected: _selectedCourse?.id == course.id,
                          averageScore: perfMap[course.subjectId ?? course.id],
                          onTap: () {
                            setState(() => _selectedCourse = course);
                            widget.controller.selectCourse(course);
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant, width: 0.7),
                ),
              ),
              child: FilledButton.icon(
                key: const Key('department_detail_continue_button'),
                onPressed: _selectedCourse == null ? null : _openSelectedCourse,
                icon: Icon(
                  _selectedCourse == null
                      ? Icons.lock_outline_rounded
                      : Icons.arrow_forward_rounded,
                ),
                label: Text(
                  _selectedCourse == null
                      ? 'Select a Course to Continue'
                      : 'Explore ${_selectedCourse!.code} Chapters',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
