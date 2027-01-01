import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'question_type_screen.dart';

/// Dedicated screen for choosing a question category (Multiple Choice,
/// True/False, Matching, Fill in the Blank, Short Answer).
class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen({
    super.key,
    required this.controller,
    this.onBackToDashboard,
  });

  final AppController controller;
  final VoidCallback? onBackToDashboard;

  @override
  State<CategorySelectionScreen> createState() =>
      _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  QuestionType? _selectedCategory;
  Map<QuestionType, int> _counts = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    final counts = await widget.controller.getQuestionCountsByType();
    if (!mounted) return;
    setState(() {
      _counts = counts;
      _loading = false;
    });
  }

  void _openSelectedCategory() {
    final type = _selectedCategory;
    if (type == null) return;
    Navigator.of(context).push(
      buildSmoothRoute<void>(
        QuestionTypeScreen(
          controller: widget.controller,
          questionType: type,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selected = _selectedCategory;

    return Scaffold(
      appBar: AppBar(
        leading: widget.onBackToDashboard != null ||
                Navigator.of(context).canPop()
            ? IconButton(
                tooltip: 'Back to Dashboard',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    widget.onBackToDashboard?.call();
                  }
                },
              )
            : null,
        title: Text(
          selected == null
              ? 'Question Categories'
              : '${selected.label} Selected',
        ),
      ),
      body: Column(
        children: [
          const CategoryFlowStepBar(
            currentStep: 1,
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
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0066CC), Color(0xFF009688)],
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
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.category_rounded,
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
                                    'Choose a Question Type',
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Practice one question format at a time for focused mastery.',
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
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 960
                              ? 3
                              : (constraints.maxWidth >= 600 ? 2 : 1);
                          if (cols == 1) {
                            return Column(
                              children: [
                                for (final type
                                    in CategoryStyle.primaryCategories) ...[
                                  CategoryCard(
                                    type: type,
                                    questionCount: _counts[type] ?? 0,
                                    isSelected: _selectedCategory == type,
                                    onTap: () => setState(
                                      () => _selectedCategory = type,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ],
                            );
                          }
                          const spacing = 12.0;
                          final width =
                              (constraints.maxWidth - spacing * (cols - 1)) /
                                  cols;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              for (final type
                                  in CategoryStyle.primaryCategories)
                                SizedBox(
                                  width: width,
                                  child: CategoryCard(
                                    type: type,
                                    questionCount: _counts[type] ?? 0,
                                    isSelected: _selectedCategory == type,
                                    onTap: () => setState(
                                      () => _selectedCategory = type,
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
                key: const Key('category_continue_button'),
                onPressed:
                    _selectedCategory == null ? null : _openSelectedCategory,
                icon: Icon(
                  _selectedCategory == null
                      ? Icons.lock_outline_rounded
                      : Icons.arrow_forward_rounded,
                ),
                label: Text(
                  _selectedCategory == null
                      ? 'Select a Category to Continue'
                      : 'View ${_selectedCategory!.label} Questions',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
