# Offline Student Profile Architecture

## 1. System Overview
The offline student profile system personalizes the **Offline Quiz Application for University Students** using a **"Name + Department + Optional Student ID"** model stored locally in SQLite (`id = 1` single-profile-per-device pattern). It operates **100% offline** with zero network requests, tokens, or cloud sync.

```mermaid
flowchart TD
    Main["main.dart (App Launch)"] --> Init["AppController.initialize()"]
    Init --> PS["ProfileService.initializeProfile()"]
    PS --> DB["SqliteDatabaseService (Users id=1)"]
    PS -->|isNew: true| Setup["ProfileSetupScreen"]
    PS -->|isNew: false| Home["HomeScreen (Profile Banner)"]
    Setup -->|saveProfile| DB
    Setup -->|onSaved| Home
    Home -->|Edit Profile| Setup
    Home --> Quiz["QuizScreen (user_id = 1)"]
    Quiz --> Result["ResultScreen ([Name], [Department] - Score: X%)"]
    Home --> Progress["ProgressScreen (Profile Stats & History)"]
    Home --> Settings["ProfileScreen (Edit / Reset / About)"]
    Settings -->|resetProfile| DB
```

## 2. Database Schema (`Users` Table)

| Column | Type | Constraints | Purpose |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Fixed to `1` for single-device profile |
| `name` | `TEXT` | `NOT NULL` | Backward-compatible student name column |
| `students_name` | `TEXT` | `NOT NULL DEFAULT 'Unnamed Student'` | Stored student name |
| `department_name` | `TEXT` | `NOT NULL DEFAULT 'Undeclared'` | Stored university department |
| `student_id` | `TEXT` | `UNIQUE` (nullable) | Optional university student ID |
| `created_at` | `TEXT` | `NOT NULL` | ISO-8601 creation timestamp |

### Backward-Compatible Migration
When upgrading an existing database (`_dbVersion = 2`), `SqliteDatabaseService._migrateUsersTable` inspects `PRAGMA table_info(Users)` and runs `ALTER TABLE` to add `students_name`, `department_name`, and `student_id` (plus a partial unique index `idx_users_student_id`), preserving existing `Users` and `QuizAttempts` records.

## 3. Data Flow
1. **Startup**: `main.dart` invokes `AppController.initialize()` -> `ProfileService.initializeProfile()`.
2. **Routing**: `OfflineQuizApp` mounts `ProfileSetupScreen` when `isNew == true`, or `HomeScreen` when returning (`isNew == false`).
3. **Quiz & Analytics**: All `QuizAttempts` record `user_id = 1`. `ResultScreen` and `ProgressScreen` read `AppController.activeUser` to personalize headers and reports.
4. **Reset**: `ProfileService.resetProfile()` executes a transaction clearing `AttemptAnswers`, `QuizAttempts`, and `Users`, returning the app to first-launch setup.
