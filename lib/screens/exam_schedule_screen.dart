import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/app_controller.dart';
import '../theme/app_theme.dart';
import 'quiz_screen.dart';

/// Manages scheduled timed exams with countdowns, time limits, and direct
/// timed Exam Mode launching (no hints, auto-submit on expiry).
class ExamScheduleScreen extends StatefulWidget {
  const ExamScheduleScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ExamScheduleScreen> createState() => _ExamScheduleScreenState();
}

class _ExamScheduleScreenState extends State<ExamScheduleScreen> {
  Future<void> _openAddExamDialog() async {
    final subjects = widget.controller.subjects;
    if (subjects.isEmpty) return;

    Subject selectedSubject = subjects.first;
    List<Chapter> chapters = await widget.controller.getChaptersForSubject(
      selectedSubject.id ?? 1,
    );
    Chapter? selectedChapter = chapters.isNotEmpty ? chapters.first : null;
    final titleCtrl = TextEditingController(text: 'Midterm Timed Simulation');
    int minutes = 10;
    bool perQuestion = false;
    QuestionType? selectedType;
    DateTime examDate = DateTime.now().add(const Duration(days: 7));

    if (!mounted) return;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Schedule Timed Exam'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Exam Title'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: selectedSubject.id,
                  decoration: const InputDecoration(labelText: 'Course'),
                  items: [
                    for (final s in subjects)
                      DropdownMenuItem(value: s.id, child: Text(s.name)),
                  ],
                  onChanged: (id) async {
                    if (id == null) return;
                    final nextSubj = subjects.firstWhere((s) => s.id == id);
                    final nextChaps =
                        await widget.controller.getChaptersForSubject(id);
                    setLocal(() {
                      selectedSubject = nextSubj;
                      chapters = nextChaps;
                      selectedChapter =
                          nextChaps.isNotEmpty ? nextChaps.first : null;
                    });
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: selectedChapter?.id,
                  decoration: const InputDecoration(labelText: 'Chapter'),
                  items: [
                    for (final ch in chapters)
                      DropdownMenuItem(value: ch.id, child: Text(ch.title)),
                  ],
                  onChanged: (id) {
                    setLocal(() {
                      selectedChapter =
                          chapters.where((c) => c.id == id).firstOrNull;
                    });
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<QuestionType?>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Question Type Filter',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('All Question Types'),
                    ),
                    for (final t in QuestionType.values)
                      DropdownMenuItem(value: t, child: Text(t.label)),
                  ],
                  onChanged: (v) => setLocal(() => selectedType = v),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        perQuestion
                            ? 'Per-question: ${minutes * 10}s'
                            : 'Total limit: $minutes min',
                      ),
                    ),
                    DropdownButton<int>(
                      value: minutes,
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1')),
                        DropdownMenuItem(value: 3, child: Text('3')),
                        DropdownMenuItem(value: 5, child: Text('5')),
                        DropdownMenuItem(value: 10, child: Text('10')),
                        DropdownMenuItem(value: 15, child: Text('15')),
                        DropdownMenuItem(value: 30, child: Text('30')),
                      ],
                      onChanged: (v) {
                        if (v != null) setLocal(() => minutes = v);
                      },
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Per-question countdown'),
                  value: perQuestion,
                  onChanged: (v) => setLocal(() => perQuestion = v),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: examDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setLocal(() => examDate = picked);
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 16),
                  label: Text(
                    'Exam Date: ${DateFormat('MMM d, y').format(examDate)}',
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
              onPressed: selectedChapter == null
                  ? null
                  : () async {
                      await widget.controller.addScheduledExam(
                        ScheduledExam(
                          subjectId: selectedSubject.id ?? 1,
                          chapterId: selectedChapter!.id ?? 1,
                          title: titleCtrl.text.trim().isEmpty
                              ? 'Scheduled Exam'
                              : titleCtrl.text.trim(),
                          questionType: selectedType,
                          durationSeconds:
                              perQuestion ? minutes * 10 : minutes * 60,
                          perQuestionTimer: perQuestion,
                          examDate: examDate,
                          createdAt: DateTime.now(),
                        ),
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop(true);
                    },
              child: const Text('Schedule'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Timed exam scheduled locally.')),
      );
    }
  }

  Future<void> _launchScheduledExam(ScheduledExam exam) async {
    final subj = widget.controller.subjects
        .where((s) => s.id == exam.subjectId)
        .firstOrNull;
    if (subj == null) return;
    final chapters = await widget.controller.getChaptersForSubject(
      exam.subjectId,
    );
    final chap = chapters.where((c) => c.id == exam.chapterId).firstOrNull;
    if (chap == null) return;

    final config = QuizConfig(
      mode: QuizMode.test,
      questionTypeFilter: exam.questionType,
      timerMode: exam.perQuestionTimer
          ? TimerMode.perQuestion
          : TimerMode.totalQuiz,
      timerSeconds: exam.durationSeconds,
      maxHintsPerQuestion: 0,
      shuffleQuestions: true,
      shuffleOptions: true,
    );

    final items = await widget.controller.loadChapterQuiz(
      exam.chapterId,
      config,
    );
    if (!mounted) return;
    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No questions found for this scheduled exam.'),
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      buildSmoothRoute<void>(
        QuizScreen(
          controller: widget.controller,
          subject: subj,
          chapter: chap,
          config: config,
          initialQuestions: items,
          selectedQuestionType: exam.questionType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final exams = widget.controller.scheduledExams;
        return Scaffold(
          appBar: AppBar(title: const Text('Exam Schedule & Timers')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddExamDialog,
            backgroundColor: AppTheme.goldenYellow,
            foregroundColor: AppTheme.navyBlue,
            icon: const Icon(Icons.add_alarm_rounded),
            label: const Text('Schedule Exam'),
          ),
          body: exams.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No timed exams scheduled yet.\nTap "Schedule Exam" to add a countdown and simulated exam.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: exams.length,
                  itemBuilder: (context, idx) {
                    final exam = exams[idx];
                    final limitText = exam.perQuestionTimer
                        ? '${exam.durationSeconds}s / question'
                        : '${(exam.durationSeconds / 60).round()} min total';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    exam.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    exam.isCompleted
                                        ? 'Completed'
                                        : '${exam.daysRemaining}d left',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  backgroundColor: exam.isCompleted
                                      ? AppTheme.navyBlue
                                      : AppTheme.goldenYellow,
                                  labelStyle: TextStyle(
                                    color: exam.isCompleted
                                        ? AppTheme.pureWhite
                                        : AppTheme.navyBlue,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${DateFormat('MMM d, y').format(exam.examDate)} • $limitText • ${exam.questionType?.label ?? "All types"}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: () => _launchScheduledExam(exam),
                                  icon: const Icon(Icons.timer_rounded, size: 18),
                                  label: const Text('Start Timed Exam'),
                                ),
                                OutlinedButton(
                                  onPressed: () => widget.controller
                                      .toggleExamCompleted(exam),
                                  child: Text(
                                    exam.isCompleted
                                        ? 'Reopen'
                                        : 'Mark Done',
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete exam',
                                  icon: const Icon(Icons.delete_outline_rounded),
                                  onPressed: () {
                                    if (exam.id != null) {
                                      widget.controller
                                          .deleteScheduledExam(exam.id!);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
