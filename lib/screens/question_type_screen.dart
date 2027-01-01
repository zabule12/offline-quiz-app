import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'question_detail_screen.dart';
import 'quiz_screen.dart';

/// Displays only questions matching a single [QuestionType] category.
class QuestionTypeScreen extends StatefulWidget {
  const QuestionTypeScreen({
    super.key,
    required this.controller,
    required this.questionType,
  });

  final AppController controller;
  final QuestionType questionType;

  @override
  State<QuestionTypeScreen> createState() => _QuestionTypeScreenState();
}

class _QuestionTypeScreenState extends State<QuestionTypeScreen> {
  List<QuizQuestionItem> _allItems = const [];
  Difficulty? _difficultyFilter;
  int? _selectedQuestionIndex;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTypedQuestions();
  }

  Future<void> _loadTypedQuestions() async {
    setState(() => _loading = true);
    final items = await widget.controller.loadQuestionsByType(
      widget.questionType,
      QuizConfig(
        mode: widget.controller.defaultMode,
        questionTypeFilter: widget.questionType,
        shuffleQuestions: false,
        shuffleOptions: false,
      ),
    );
    if (!mounted) return;
    setState(() {
      _allItems = items;
      _loading = false;
    });
  }

  List<QuizQuestionItem> get _filteredItems {
    if (_difficultyFilter == null) return _allItems;
    return _allItems
        .where((i) => i.question.difficulty == _difficultyFilter)
        .toList();
  }

  void _openQuestionDetail(List<QuizQuestionItem> items, int index) {
    setState(() => _selectedQuestionIndex = index);
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        QuestionDetailScreen(
          controller: widget.controller,
          questionType: widget.questionType,
          questions: items,
          initialIndex: index,
        ),
      ),
    );
  }

  Future<void> _startTypedQuiz(List<QuizQuestionItem> items) async {
    if (items.isEmpty) return;
    final subjects = widget.controller.subjects;
    final firstSubject = subjects.isNotEmpty
        ? subjects.first
        : const Subject(id: 1, name: 'Academic Practice');
    final firstChapterId = items.first.question.chapterId;

    final config = QuizConfig(
      mode: widget.controller.defaultMode,
      questionTypeFilter: widget.questionType,
      difficultyFilter: _difficultyFilter,
      shuffleQuestions: false,
      shuffleOptions: true,
    );

    await Navigator.of(context).push(
      buildSmoothRoute<void>(
        QuizScreen(
          controller: widget.controller,
          subject: firstSubject,
          chapter: Chapter(
            id: firstChapterId,
            subjectId: firstSubject.id ?? 1,
            title: '${widget.questionType.label} Practice',
          ),
          config: config,
          initialQuestions: items,
          departmentName: widget.questionType.label,
          courseName: '${items.length} Questions',
          selectedQuestionType: widget.questionType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final style = CategoryStyle.of(widget.questionType);
    final items = _filteredItems;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Categories',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('${widget.questionType.label} Quiz'),
      ),
      body: Column(
        children: [
          const CategoryFlowStepBar(
            currentStep: 2,
            steps: ['Dashboard', 'Category', 'Questions', 'Quiz', 'Results'],
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: style.gradientColors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                style.icon,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.questionType.label,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${items.length} questions of this type • No mixed formats',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.92),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('All Difficulties'),
                              selected: _difficultyFilter == null,
                              onSelected: (_) =>
                                  setState(() => _difficultyFilter = null),
                            ),
                            const SizedBox(width: 8),
                            for (final d in Difficulty.values) ...[
                              ChoiceChip(
                                label: Text(d.label),
                                selected: _difficultyFilter == d,
                                onSelected: (_) =>
                                    setState(() => _difficultyFilter = d),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (items.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(28),
                          alignment: Alignment.center,
                          child: Text(
                            'No ${widget.questionType.label} questions available for this filter.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      else
                        for (int i = 0; i < items.length; i++) ...[
                          _TypedQuestionListTile(
                            index: i + 1,
                            item: items[i],
                            accentColor: style.accentColor,
                            isSelected: _selectedQuestionIndex == i,
                            onTap: () => _openQuestionDetail(items, i),
                          ),
                          const SizedBox(height: 10),
                        ],
                    ],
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
                key: const Key('start_typed_quiz_button'),
                style: FilledButton.styleFrom(
                  backgroundColor: style.accentColor,
                ),
                onPressed:
                    items.isEmpty ? null : () => _startTypedQuiz(items),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text('Start ${widget.questionType.label} Quiz'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypedQuestionListTile extends StatelessWidget {
  const _TypedQuestionListTile({
    required this.index,
    required this.item,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  final int index;
  final QuizQuestionItem item;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final q = item.question;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isSelected
            ? accentColor.withValues(alpha: 0.08)
            : colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? accentColor : colorScheme.outlineVariant,
          width: isSelected ? 1.8 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor: accentColor.withValues(alpha: 0.14),
            foregroundColor: accentColor,
            child: Text(
              '$index',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          title: Text(
            q.questionText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    q.difficulty.label,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
                for (final tag in q.displayTags.take(2))
                  Text(
                    '#$tag',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accentColor,
                    ),
                  ),
              ],
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: accentColor,
          ),
        ),
      ),
    );
  }
}
