# Testing Documentation

## 1. Test Strategy & Coverage Matrix

| Category | File | Scope Covered |
| :--- | :--- | :--- |
| **Unit Tests** | `test/unit_quiz_engine_test.dart` | Score & percentage calculation (`0` questions edge case), answer evaluation for all 5 question types (`multiple_choice`, `true_false`, `matching`, `ordering`, `fill_in_blank`), missing options safety, difficulty/tag/keyword filtering, progressive ordering, shuffling |
| **Unit Tests** | `test/unit_progress_and_models_test.dart` | Consecutive-day streak calculation (active today, active yesterday, broken streak, empty history), subject/chapter averages, weak chapter detection (`< 60%`), question-type accuracy, `User.validateName` input validation, model serialization |
| **Widget Tests** | `test/widget_test.dart` | `SubjectCard`, `ChapterCard`, `BreadcrumbBar`, `QuizProgressHeader`, `QuizTimerBadge`, `MultipleChoiceAnswerView`, `TrueFalseAnswerView`, `FillInBlankAnswerView`, `ResultSummaryCard`, `AttemptReviewTile` |
| **Integration Tests** | `test/integration_flow_test.dart` | Full offline flow using an in-memory `DatabaseService`: App launch → Home subjects → Select subject → Chapters displayed → Select chapter → Start quiz → Answer questions → Submit → Result screen accuracy & explanation → Progress & History persistence |
| **Offline Device Tests** | Manual / Android APK | Airplane mode (Wi-Fi & mobile data disabled): app launch, SQLite seed initialization, browsing, taking quizzes, saving attempts, reviewing history, backup/restore |

## 2. Evaluation Criteria Verification

1. **Navigation works**: Breadcrumbs (`Home → Subject → Chapter`), bottom nav / rail tabs, and question navigator jump between screens and questions cleanly.
2. **Questions retrieved correctly**: `QuizEngine` loads chapter/subject questions and hydrates options cleanly; handles empty chapters and missing options safely.
3. **Answers evaluated accurately**: Verified across all 5 question formats including case-insensitive/whitespace-normalized `fill_in_blank`, full-pair `matching`, and exact-sequence `ordering`.
4. **Scores and percentages correct**: `(correct / total) * 100` verified with `0/0 -> 0.0%` guard.
5. **Attempts stored & previous results viewable**: `ProgressService` + `SqliteDatabaseService` persist `QuizAttempts` and `AttemptAnswers` in an atomic SQLite transaction and reconstruct `AttemptAnswerDetail`s on review.
6. **Core functions work offline**: Zero network calls or internet permissions required for core quiz, analytics, profile, or backup workflows.
