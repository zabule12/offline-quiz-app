import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../widgets/widgets.dart';
import 'quiz_screen.dart';

/// Displays a [Chapter] with quiz options (mode, difficulty, tags, search, timer).
class ChapterScreen extends StatefulWidget {
  const ChapterScreen({
    super.key,
    required this.controller,
    required this.subject,
    required this.chapter,
  });

  final AppController controller;
  final Subject subject;
  final Chapter chapter;

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  late QuizConfig _config;
  List<String> _availableTags = const [];
  List<QuizQuestionItem> _matchingQuestions = const [];
  bool _loading = true;
  final TextEditingController _keywordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _config = QuizConfig(
      mode: widget.controller.defaultMode,
      timerMode: widget.controller.defaultTimerMode,
      timerSeconds: widget.controller.defaultTimerSeconds,
    );
    _loadMetadata();
  }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  Future<void> _loadMetadata() async {
    setState(() => _loading = true);
    final chapterId = widget.chapter.id;
    if (chapterId == null) {
      setState(() => _loading = false);
      return;
    }
    final tags = await widget.controller.getTagsForChapter(chapterId);
    final items = await widget.controller.loadChapterQuiz(chapterId, _config);
    if (!mounted) return;
    setState(() {
      _availableTags = tags;
      _matchingQuestions = items;
      _loading = false;
    });
  }

  Future<void> _updateConfig(QuizConfig next) async {
    setState(() => _config = next);
    final chapterId = widget.chapter.id;
    if (chapterId == null) return;
    final items = await widget.controller.loadChapterQuiz(chapterId, next);
    if (!mounted) return;
    setState(() => _matchingQuestions = items);
  }

  Future<void> _startQuiz() async {
    final chapterId = widget.chapter.id;
    if (chapterId == null) return;
    final items = await widget.controller.loadChapterQuiz(chapterId, _config);
    if (!mounted) return;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No questions match the selected filters. Try clearing difficulty or tag filters.',
          ),
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          controller: widget.controller,
          subject: widget.subject,
          chapter: widget.chapter,
          config: _config,
          initialQuestions: items,
          departmentName: widget.subject.departmentName,
          courseName: widget.subject.courseCode.isNotEmpty
              ? '${widget.subject.courseCode} ${widget.subject.name}'
              : widget.subject.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapter.title),
      ),
      body: Column(
        children: [
          SelectionIndicator(
            activeStep: 3,
            departmentName: widget.subject.departmentName,
            courseName: widget.subject.name,
            chapterTitle: widget.chapter.title,
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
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
                              Text(
                                widget.chapter.title,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (widget.chapter.description.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  widget.chapter.description,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Text(
                                '${_matchingQuestions.length} matching questions ready offline',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Quiz Mode',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<QuizMode>(
                        segments: const [
                          ButtonSegment(
                            value: QuizMode.study,
                            icon: Icon(Icons.menu_book_outlined),
                            label: Text('Study Mode'),
                          ),
                          ButtonSegment(
                            value: QuizMode.test,
                            icon: Icon(Icons.assignment_outlined),
                            label: Text('Test Mode'),
                          ),
                        ],
                        selected: {_config.mode},
                        onSelectionChanged: (set) {
                          _updateConfig(_config.copyWith(mode: set.first));
                        },
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _config.mode == QuizMode.study
                            ? 'Study Mode shows immediate feedback and explanations after each question.'
                            : 'Test Mode evaluates all answers together when you submit the quiz.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Difficulty & Progression',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected:
                                _config.difficultyFilter == null &&
                                !_config.progressiveDifficulty,
                            onSelected: (_) => _updateConfig(
                              _config.copyWith(
                                clearDifficulty: true,
                                progressiveDifficulty: false,
                              ),
                            ),
                          ),
                          for (final diff in Difficulty.values)
                            ChoiceChip(
                              label: Text(diff.label),
                              selected:
                                  _config.difficultyFilter == diff &&
                                  !_config.progressiveDifficulty,
                              onSelected: (_) => _updateConfig(
                                _config.copyWith(
                                  difficultyFilter: diff,
                                  progressiveDifficulty: false,
                                ),
                              ),
                            ),
                          ChoiceChip(
                            label: const Text('Progressive (Easy → Hard)'),
                            selected: _config.progressiveDifficulty,
                            onSelected: (_) => _updateConfig(
                              _config.copyWith(
                                clearDifficulty: true,
                                progressiveDifficulty: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_availableTags.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(
                          'Filter by Topic Tag',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('All Tags'),
                              selected: _config.tagFilter == null,
                              onSelected: (_) => _updateConfig(
                                _config.copyWith(clearTag: true),
                              ),
                            ),
                            for (final tag in _availableTags)
                              ChoiceChip(
                                label: Text('#$tag'),
                                selected: _config.tagFilter == tag,
                                onSelected: (_) => _updateConfig(
                                  _config.copyWith(tagFilter: tag),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 18),
                      TextField(
                        controller: _keywordController,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search_rounded),
                          labelText: 'Keyword search (optional)',
                          hintText: 'Filter questions by keyword...',
                          border: const OutlineInputBorder(),
                          suffixIcon: _keywordController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    _keywordController.clear();
                                    _updateConfig(
                                      _config.copyWith(keywordSearch: ''),
                                    );
                                  },
                                )
                              : null,
                        ),
                        onChanged: (value) => _updateConfig(
                          _config.copyWith(keywordSearch: value),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Timer & Order',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<TimerMode>(
                        initialValue: _config.timerMode,
                        decoration: const InputDecoration(
                          labelText: 'Timer Mode',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final tm in TimerMode.values)
                            DropdownMenuItem(value: tm, child: Text(tm.label)),
                        ],
                        onChanged: (tm) {
                          if (tm == null) return;
                          final defaultSecs = tm == TimerMode.perQuestion
                              ? 45
                              : 300;
                          _updateConfig(
                            _config.copyWith(
                              timerMode: tm,
                              timerSeconds: defaultSecs,
                            ),
                          );
                        },
                      ),
                      if (_config.timerMode != TimerMode.none) ...[
                        const SizedBox(height: 10),
                        DropdownButtonFormField<int>(
                          initialValue: _config.timerSeconds,
                          decoration: InputDecoration(
                            labelText: _config.timerMode == TimerMode.perQuestion
                                ? 'Seconds per Question'
                                : 'Total Quiz Time',
                            border: const OutlineInputBorder(),
                          ),
                          items: _config.timerMode == TimerMode.perQuestion
                              ? const [
                                  DropdownMenuItem(
                                    value: 30,
                                    child: Text('30 seconds'),
                                  ),
                                  DropdownMenuItem(
                                    value: 45,
                                    child: Text('45 seconds'),
                                  ),
                                  DropdownMenuItem(
                                    value: 60,
                                    child: Text('60 seconds'),
                                  ),
                                  DropdownMenuItem(
                                    value: 90,
                                    child: Text('90 seconds'),
                                  ),
                                ]
                              : const [
                                  DropdownMenuItem(
                                    value: 120,
                                    child: Text('2 minutes'),
                                  ),
                                  DropdownMenuItem(
                                    value: 300,
                                    child: Text('5 minutes'),
                                  ),
                                  DropdownMenuItem(
                                    value: 600,
                                    child: Text('10 minutes'),
                                  ),
                                  DropdownMenuItem(
                                    value: 900,
                                    child: Text('15 minutes'),
                                  ),
                                ],
                          onChanged: (secs) {
                            if (secs == null) return;
                            _updateConfig(_config.copyWith(timerSeconds: secs));
                          },
                        ),
                      ],
                      const SizedBox(height: 10),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Shuffle questions & answer options'),
                        subtitle: const Text(
                          'Randomizes presentation order on every attempt',
                        ),
                        value: _config.shuffleQuestions,
                        onChanged: (val) => _updateConfig(
                          _config.copyWith(
                            shuffleQuestions: val,
                            shuffleOptions: val,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          if (!_loading)
            SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: colorScheme.outlineVariant,
                      width: 0.6,
                    ),
                  ),
                ),
                child: FilledButton.icon(
                  onPressed: _matchingQuestions.isEmpty ? null : _startQuiz,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    _matchingQuestions.isEmpty
                        ? 'No Matching Questions'
                        : 'Start Quiz (${_matchingQuestions.length} Questions)',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
