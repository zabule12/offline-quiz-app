# System Architecture Diagram

The **Offline Quiz Application for University Students** follows a strict three-layer offline architecture so presentation widgets remain decoupled from business rules and local SQLite persistence.

```mermaid
flowchart TD
    subgraph Presentation["Presentation Layer (lib/screens & lib/widgets)"]
        Home["HomeScreen (Subjects, Search, Nav Shell)"]
        Subject["SubjectScreen (Chapters, Mixed Quiz)"]
        Chapter["ChapterScreen (Filters, Modes, Timer)"]
        Quiz["QuizScreen (5 Question Types, Hints, Timer)"]
        Result["ResultScreen (Score, Explanations, Filter)"]
        Progress["ProgressScreen (Analytics, Trend Chart, History)"]
        Profile["ProfileScreen (Local Profiles, Preferences, Backup)"]
    end

    subgraph Logic["Business Logic Layer (lib/services)"]
        Ctrl["AppController (ChangeNotifier / Provider)"]
        Engine["QuizEngine (Retrieval, Filter, Shuffle, Evaluation)"]
        ProgSvc["ProgressService (Averages, Weak Areas, Streaks)"]
        ProfSvc["ProfileService (Profile CRUD, Preferences)"]
    end

    subgraph Data["Data & Local Storage Layer"]
        DB["SqliteDatabaseService (sqflite)"]
        Seed["assets/offline_quiz_seed.db + seed_data.dart"]
        Prefs["SharedPreferences (Theme, Active User, Defaults)"]
        Backups["Device Storage Backups (path_provider)"]
    end

    Home --> Ctrl
    Subject --> Ctrl
    Chapter --> Ctrl
    Quiz --> Ctrl
    Result --> Ctrl
    Progress --> Ctrl
    Profile --> Ctrl

    Ctrl --> Engine
    Ctrl --> ProgSvc
    Ctrl --> ProfSvc
    Ctrl --> DB

    Engine --> DB
    ProgSvc --> DB
    ProfSvc --> DB
    ProfSvc --> Prefs

    DB --> Seed
    DB --> Backups
```

## Layer Responsibilities

1. **Presentation Layer (`lib/screens/`, `lib/widgets/`)**:
   - Renders responsive Material 3 UI for phones and tablets (`NavigationBar` on narrow screens, `NavigationRail` and multi-column subject grids on wider screens).
   - Displays breadcrumb trails (`Home → Subject → Chapter`), progress headers, countdown timers, and interactive widgets for all 5 question types.
2. **Business Logic Layer (`lib/services/`)**:
   - `QuizEngine`: Filters questions by difficulty, tag, and keyword; applies progressive difficulty or shuffling; evaluates all 5 question formats; computes scores and percentages.
   - `ProgressService`: Records attempts transactionally, aggregates subject/chapter averages, detects weak areas (`< 60%`), tracks accuracy by question type, and calculates consecutive-day streaks.
   - `ProfileService`: Manages local student profiles and user preferences without network calls.
3. **Data Layer (`lib/models/`, `lib/services/database_service.dart`, `assets/`)**:
   - `SqliteDatabaseService`: Manages the 7-table SQLite schema via `sqflite`, copies/seeds initial curriculum data from `assets/offline_quiz_seed.db`, and handles offline backup export/restore with header & schema validation.
