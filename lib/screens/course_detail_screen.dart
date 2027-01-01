import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../widgets/widgets.dart';
import 'chapter_screen.dart';
import 'quiz_screen.dart';

/// Displays chapters within a selected [CourseModel] and allows starting a quiz.
class CourseDetailScreen extends StatefulWidget {
  const CourseDetailScreen({
    super.key,
    required this.controller,
    required this.department,
    required this.course,
  });

  final AppController controller;
  final DepartmentModel department;
  final CourseModel course;

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late Future<List<Chapter>> _chaptersFuture;
  String _chapterQuery = '';

  Subject get _subject => widget.course.toSubject();

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  void _loadChapters() {
    final subjectId = widget.course.subjectId ?? widget.course.id;
    _chaptersFuture = widget.controller.getChaptersForSubject(subjectId);
  }

  Future<void> _startMixedCourseQuiz() async {
    final subjectId = widget.course.subjectId ?? widget.course.id;
    final config = QuizConfig(
      mode: widget.controller.defaultMode,
      progressiveDifficulty: true,
    );
    final items = await widget.controller.loadSubjectQuiz(subjectId, config);
    if (!mounted) return;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No questions are available in this course yet.'),
        ),
      );
      return;
    }
    final firstChapterId = items.first.question.chapterId;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          controller: widget.controller,
          subject: _subject,
          chapter: Chapter(
            id: firstChapterId,
            subjectId: subjectId,
            title: 'All Chapters (Mixed)',
          ),
          config: config,
          initialQuestions: items,
          departmentName: widget.department.name,
          courseName: '${widget.course.code} ${widget.course.name}'.trim(),
        ),
      ),
    );
    if (mounted) {
      setState(_loadChapters);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Courses',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.course.code.isNotEmpty
              ? '${widget.course.code} • ${widget.course.name}'
              : widget.course.name,
        ),
      ),
      body: Column(
        children: [
          SelectionIndicator(
            activeStep: 3,
            departmentName: widget.department.name,
            courseName: widget.course.name,
          ),
          Expanded(
            child: FutureBuilder<List<Chapter>>(
              future: _chaptersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Unable to load chapters: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final allChapters = snapshot.data ?? const [];
                final q = _chapterQuery.trim().toLowerCase();
                final chapters = q.isEmpty
                    ? allChapters
                    : allChapters
                        .where(
                          (c) =>
                              c.title.toLowerCase().contains(q) ||
                              c.description.toLowerCase().contains(q),
                        )
                        .toList();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (widget.course.code.isNotEmpty)
                                  Chip(
                                    avatar: const Icon(
                                      Icons.bookmark_outline,
                                      size: 16,
                                    ),
                                    label: Text(widget.course.code),
                                  ),
                                Chip(
                                  avatar: const Icon(
                                    Icons.apartment_rounded,
                                    size: 16,
                                  ),
                                  label: Text(widget.department.name),
                                ),
                                Chip(
                                  avatar: const Icon(
                                    Icons.layers_outlined,
                                    size: 16,
                                  ),
                                  label: Text('${allChapters.length} chapters'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.course.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (widget.course.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                widget.course.description,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              onPressed: allChapters.isEmpty
                                  ? null
                                  : _startMixedCourseQuiz,
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('Start Mixed Course Quiz'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText: 'Filter chapters...',
                      ),
                      onChanged: (v) => setState(() => _chapterQuery = v),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Course Chapters',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (chapters.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(28),
                        alignment: Alignment.center,
                        child: Text(
                          allChapters.isEmpty
                              ? 'No chapters available in this course yet.'
                              : 'No chapters match "$_chapterQuery".',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      for (int i = 0; i < chapters.length; i++) ...[
                        ChapterCard(
                          index: i + 1,
                          chapter: chapters[i],
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ChapterScreen(
                                  controller: widget.controller,
                                  subject: _subject,
                                  chapter: chapters[i],
                                ),
                              ),
                            );
                            if (mounted) {
                              setState(_loadChapters);
                            }
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
