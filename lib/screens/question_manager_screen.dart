import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';

/// In-app Content Management (CRUD) studio for creating, editing, searching,
/// and deleting courses, chapters, and questions of all types without editing SQLite.
class QuestionManagerScreen extends StatefulWidget {
  const QuestionManagerScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<QuestionManagerScreen> createState() => _QuestionManagerScreenState();
}

class _QuestionManagerScreenState extends State<QuestionManagerScreen> {
  Subject? _selectedSubject;
  Chapter? _selectedChapter;
  List<Chapter> _chapters = const [];
  List<Question> _questions = const [];
  String _search = '';
  QuestionType? _typeFilter;
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    _unlocked = widget.controller.activeAccount?.isInstructor == true;
    _initSelection();
  }

  Future<void> _initSelection() async {
    final subjects = widget.controller.subjects;
    if (subjects.isEmpty) return;
    _selectedSubject = subjects.first;
    await _loadChapters(_selectedSubject!);
  }

  Future<void> _loadChapters(Subject subj) async {
    final chaps = await widget.controller.getChaptersForSubject(subj.id ?? 0);
    if (!mounted) return;
    setState(() {
      _selectedSubject = subj;
      _chapters = chaps;
      _selectedChapter = chaps.isNotEmpty ? chaps.first : null;
    });
    if (_selectedChapter?.id != null) {
      await _loadQuestions(_selectedChapter!.id!);
    } else {
      setState(() => _questions = const []);
    }
  }

  Future<void> _loadQuestions(int chapterId) async {
    final qs = await widget.controller.getQuestionsForChapter(chapterId);
    if (!mounted) return;
    setState(() => _questions = qs);
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _addOrEditSubject([Subject? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.courseCode ?? '');
    final deptCtrl = TextEditingController(
      text: existing?.departmentName ?? 'Computer Science',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Course' : 'Edit Course'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: deptCtrl,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: codeCtrl,
                decoration: const InputDecoration(labelText: 'Course Code'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Course Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final subj = Subject(
                id: existing?.id,
                name: nameCtrl.text.trim(),
                departmentName: deptCtrl.text.trim(),
                courseCode: codeCtrl.text.trim(),
                description: descCtrl.text.trim(),
              );
              if (existing == null) {
                final created = await widget.controller.createSubject(subj);
                await _loadChapters(created);
              } else {
                await widget.controller.updateSubject(subj);
                await _loadChapters(subj);
              }
              if (ctx.mounted) Navigator.of(ctx).pop(true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) _snack('Course saved.');
  }

  Future<void> _addOrEditChapter([Chapter? existing]) async {
    final subj = _selectedSubject;
    if (subj?.id == null) return;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Chapter' : 'Edit Chapter'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Chapter Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) return;
              final ch = Chapter(
                id: existing?.id,
                subjectId: subj!.id!,
                title: titleCtrl.text.trim(),
                description: descCtrl.text.trim(),
              );
              if (existing == null) {
                final created = await widget.controller.createChapter(ch);
                await _loadChapters(subj);
                setState(() => _selectedChapter = created);
                await _loadQuestions(created.id!);
              } else {
                await widget.controller.updateChapter(ch);
                await _loadChapters(subj);
              }
              if (ctx.mounted) Navigator.of(ctx).pop(true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) _snack('Chapter saved.');
  }

  Future<void> _addOrEditQuestion([Question? existing]) async {
    final chap = _selectedChapter;
    if (chap?.id == null) return;

    final existingOpts = existing?.id != null
        ? await widget.controller.getOptionsForQuestion(existing!.id!)
        : <Option>[];

    QuestionType type = existing?.questionType ?? QuestionType.multipleChoice;
    Difficulty diff = existing?.difficulty ?? Difficulty.medium;
    final promptCtrl = TextEditingController(text: existing?.questionText ?? '');
    final explCtrl = TextEditingController(text: existing?.explanation ?? '');
    final hintCtrl = TextEditingController(text: existing?.hintText ?? '');
    final tagsCtrl = TextEditingController(text: existing?.tagsCsv ?? '');
    final answerLinesCtrl = TextEditingController(
      text: existingOpts.isEmpty
          ? ''
          : existingOpts
              .map((o) => o.isCorrect ? '*${o.optionText}' : o.optionText)
              .join('\n'),
    );

    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'Add Question' : 'Edit Question'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<QuestionType>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Question Type'),
                  items: [
                    for (final t in QuestionType.values)
                      DropdownMenuItem(value: t, child: Text(t.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setLocal(() => type = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<Difficulty>(
                  initialValue: diff,
                  decoration: const InputDecoration(labelText: 'Difficulty'),
                  items: [
                    for (final d in Difficulty.values)
                      DropdownMenuItem(value: d, child: Text(d.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setLocal(() => diff = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: promptCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Question Prompt'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: answerLinesCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Options / Answer (one per line)',
                    hintText: 'Prefix correct MC/TF line with *',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: explCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Explanation'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hintCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Hint (optional)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tagsCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tags (comma-separated)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (promptCtrl.text.trim().isEmpty) return;
                final lines = answerLinesCtrl.text
                    .split('\n')
                    .map((l) => l.trim())
                    .where((l) => l.isNotEmpty)
                    .toList();
                final opts = <Option>[];
                for (int i = 0; i < lines.length; i++) {
                  final raw = lines[i];
                  final markedCorrect = raw.startsWith('*');
                  final cleanText =
                      markedCorrect ? raw.substring(1).trim() : raw;
                  opts.add(
                    Option(
                      questionId: existing?.id ?? 0,
                      optionText: cleanText,
                      isCorrect:
                          markedCorrect ||
                          type == QuestionType.fillInBlank ||
                          type == QuestionType.shortAnswer ||
                          type == QuestionType.matching ||
                          type == QuestionType.ordering ||
                          (lines.length == 1),
                    ),
                  );
                }
                final q = Question(
                  id: existing?.id,
                  chapterId: chap!.id!,
                  questionText: promptCtrl.text.trim(),
                  questionType: type,
                  difficulty: diff,
                  explanation: explCtrl.text.trim(),
                  hintText: hintCtrl.text.trim().isEmpty
                      ? null
                      : hintCtrl.text.trim(),
                  tags: Question.parseTags(tagsCtrl.text),
                );
                if (existing == null) {
                  await widget.controller.createQuestion(q, opts);
                } else {
                  await widget.controller.updateQuestion(q, opts);
                }
                await _loadQuestions(chap.id!);
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) _snack('Question saved to SQLite.');
  }

  Widget _buildPinGate() {
    final pinCtrl = TextEditingController();
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Card(
          margin: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 40,
                  color: AppTheme.navyBlue,
                ),
                const SizedBox(height: 12),
                Text(
                  'Instructor Access Required',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sign in as an Instructor account or enter the default authoring PIN (1234).',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: pinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Instructor PIN'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    if (pinCtrl.text.trim() == '1234') {
                      setState(() => _unlocked = true);
                    } else {
                      _snack('Incorrect PIN.');
                    }
                  },
                  child: const Text('Unlock Editor'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjects = widget.controller.subjects;
    final filtered = _questions.where((q) {
      if (_typeFilter != null && q.questionType != _typeFilter) return false;
      if (_search.trim().isNotEmpty &&
          !q.questionText.toLowerCase().contains(_search.toLowerCase()) &&
          !q.tagsCsv.toLowerCase().contains(_search.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Question Manager (CRUD)')),
      floatingActionButton: _unlocked && _selectedChapter != null
          ? FloatingActionButton.extended(
              onPressed: () => _addOrEditQuestion(),
              backgroundColor: AppTheme.goldenYellow,
              foregroundColor: AppTheme.navyBlue,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Question'),
            )
          : null,
      body: !_unlocked
          ? _buildPinGate()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => _addOrEditSubject(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Course'),
                    ),
                    if (_selectedSubject != null)
                      OutlinedButton.icon(
                        onPressed: () => _addOrEditSubject(_selectedSubject),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Course'),
                      ),
                    if (_selectedSubject != null)
                      FilledButton.tonalIcon(
                        onPressed: () => _addOrEditChapter(),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Chapter'),
                      ),
                    if (_selectedChapter != null)
                      OutlinedButton.icon(
                        onPressed: () => _addOrEditChapter(_selectedChapter),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Chapter'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _selectedSubject?.id,
                  decoration: const InputDecoration(labelText: 'Select Course'),
                  items: [
                    for (final s in subjects)
                      DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (id) {
                    final s = subjects.where((e) => e.id == id).firstOrNull;
                    if (s != null) _loadChapters(s);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: _selectedChapter?.id,
                  decoration: const InputDecoration(
                    labelText: 'Select Chapter',
                  ),
                  items: [
                    for (final c in _chapters)
                      DropdownMenuItem(value: c.id, child: Text(c.title)),
                  ],
                  onChanged: (id) {
                    final ch = _chapters.where((e) => e.id == id).firstOrNull;
                    setState(() => _selectedChapter = ch);
                    if (ch?.id != null) _loadQuestions(ch!.id!);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    labelText: 'Filter by keyword or tag',
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _typeFilter == null,
                        onSelected: (_) => setState(() => _typeFilter = null),
                      ),
                      const SizedBox(width: 6),
                      for (final t in QuestionType.values) ...[
                        FilterChip(
                          label: Text(t.label),
                          selected: _typeFilter == t,
                          onSelected: (_) => setState(() => _typeFilter = t),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Questions (${filtered.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final q in filtered)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(q.questionText),
                      subtitle: Text(
                        '${q.questionType.label} • ${q.difficulty.label}',
                      ),
                      trailing: Wrap(
                        children: [
                          IconButton(
                            tooltip: 'Edit question',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _addOrEditQuestion(q),
                          ),
                          IconButton(
                            tooltip: 'Delete question',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              if (q.id != null) {
                                await widget.controller.deleteQuestion(q.id!);
                                if (_selectedChapter?.id != null) {
                                  await _loadQuestions(_selectedChapter!.id!);
                                }
                              }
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
