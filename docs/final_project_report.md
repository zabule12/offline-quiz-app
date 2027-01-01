# Final Project Report — Offline Quiz Application for University Students

## 1. Executive Summary
The **Offline Quiz Application for University Students** is an Android-targeted Flutter application engineered to support self-paced academic study and assessment with zero internet dependency. All subjects, chapters, multi-format questions, student profiles, quiz attempts, analytics, and backups reside locally on the device using SQLite (`sqflite`), `path_provider`, `shared_preferences`, and `intl`.

## 2. Implemented Architecture & Database
- **Layered Architecture**:
  - `lib/models/`: Immutable domain models (`User`, `Subject`, `Chapter`, `Question`, `Option`, `QuizAttempt`, `AttemptAnswer`, `QuizConfig`, analytics and session models).
  - `lib/services/`: `DatabaseService` (`SqliteDatabaseService` + `seed_data.dart`), `QuizEngine`, `ProgressService`, `ProfileService`, and `AppController`.
  - `lib/widgets/`: Reusable Material 3 components (`BreadcrumbBar`, `SubjectCard`, `ChapterCard`, `QuizProgressHeader`, `QuizTimerBadge`, 5-format answer views, `ResultSummaryCard`, `AttemptReviewTile`, `ScoreTrendChart`, and dialogs).
  - `lib/screens/`: 7 cohesive screens (`HomeScreen`, `SubjectScreen`, `ChapterScreen`, `QuizScreen`, `ResultScreen`, `ProgressScreen`, `ProfileScreen`).
- **Pre-Seeded SQLite Database (`assets/offline_quiz_seed.db`)**:
  - 7 relational tables with foreign key constraints and indexes.
  - Seeded with 5 university computer science subjects, 10 chapters, 33 curated questions across all 5 formats (`multiple_choice`, `true_false`, `matching`, `ordering`, `fill_in_blank`), difficulty tiers, tags, hints, explanations, and 2 offline PNG diagrams (`assets/images/`).

## 3. Features Delivered
- **Core Features (1–11)**: Local student profiles (`STU-XXXX`), Subject/Chapter browsing, multi-format quiz delivery with Prev/Next/Skip navigation, automatic evaluation, score & percentage calculation, detailed answer & explanation review, persistent quiz history, learning analytics & weak-area detection, and 100% offline operation.
- **Enhanced Features (A–N)**: All 5 question types, Total & Per-Question timers with auto-submit, Difficulty filters & Progressive mode, Tag & Keyword filters, Study vs Test modes, limited Hints, Question/Option shuffling, Consecutive-day Streaks, Analytics dashboard with custom-painted trend chart, SQLite Backup & Restore, Offline text summary copy/share, Local PNG diagram media support, Progress headers, and Breadcrumb navigation.

## 4. Verification & Deliverables
- Static analysis (`flutter analyze`) passes with zero issues.
- Automated unit, widget, and integration tests validate scoring, evaluation, streak computation, UI components, and end-to-end quiz flows.
- Release/Debug Android APK built via `flutter build apk`.
- Complete documentation suite generated in `docs/` (`architecture_diagram.md`, `er_diagram.md`, `use_case_diagram.md`, `ui_design.md`, `testing_documentation.md`, `user_guide.md`, `final_project_report.md`).
