import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../widgets/widgets.dart';
import 'chapter_screen.dart';
import 'quiz_screen.dart';

/// Displays chapters under a selected [Subject] and subject-level quiz launch.
class SubjectScreen extends StatefulWidget {
  const SubjectScreen({
    super.key,
    required this.controller,
    required this.subject,
  });

  final AppController controller;
  final Subject subject;

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  late Future<List<Chapter>> _chaptersFuture;
  String _chapterQuery = '';

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  void _loadChapters() {
    final id = widget.subject.id;
    _chaptersFuture = id == null
        ? Future.value(const [])
        : widget.controller.getChaptersForSubject(id);
  }

  Future<void> _startSubjectPractice() async {
    final subjectId = widget.subject.id;
    if (subjectId == null) return;
    final config = QuizConfig(
      mode: widget.controller.defaultMode,
      progressiveDifficulty: true,
    );
    final items = await widget.controller.loadSubjectQuiz(subjectId, config);
    if (!mounted) return;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No questions are available in this subject yet.'),
        ),
      );
      return;
    }
    final firstChapterId = items.first.question.chapterId;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          controller: widget.controller,
          subject: widget.subject,
          chapter: Chapter(
            id: firstChapterId,
            subjectId: subjectId,
            title: 'All Chapters (Mixed)',
          ),
          config: config,
          initialQuestions: items,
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
        title: Text(
          widget.subject.courseCode.isNotEmpty
              ? '${widget.subject.courseCode} • ${widget.subject.name}'
              : widget.subject.name,
        ),
      ),
      body: Column(
        children: [
          BreadcrumbBar(
            items: [
              BreadcrumbItem(
                label: 'Departments',
                onTap: () => Navigator.of(context).pop(),
              ),
              BreadcrumbItem(
                label: widget.subject.departmentName,
                onTap: () => Navigator.of(context).pop(),
              ),
              BreadcrumbItem(label: widget.subject.name),
            ],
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
                      elevation: 0,
                      color: colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: colorScheme.outlineVariant),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (widget.subject.courseCode.isNotEmpty)
                                  Chip(
                                    avatar: const Icon(
                                      Icons.bookmark_outline,
                                      size: 16,
                                    ),
                                    label: Text(widget.subject.courseCode),
                                  ),
                                Chip(
                                  avatar: const Icon(
                                    Icons.apartment_rounded,
                                    size: 16,
                                  ),
                                  label: Text(widget.subject.departmentName),
                                ),
                                Chip(
                                  avatar: const Icon(
                                    Icons.workspace_premium_outlined,
                                    size: 16,
                                  ),
                                  label: Text('${widget.subject.credits} credits'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.subject.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (widget.subject.description.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                widget.subject.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Chip(
                                  avatar: const Icon(Icons.layers_outlined, size: 16),
                                  label: Text('${allChapters.length} chapters'),
                                ),
                                FilledButton.icon(
                                  onPressed: allChapters.isEmpty
                                      ? null
                                      : _startSubjectPractice,
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: const Text('Mixed Subject Quiz'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded),
                        hintText: 'Filter chapters...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onChanged: (v) => setState(() => _chapterQuery = v),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Chapters',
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
                              ? 'No chapters have been added to this subject yet.'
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
                                  subject: widget.subject,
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
