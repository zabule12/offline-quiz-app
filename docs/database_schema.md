# Database Schema (`offline_quiz_app.db`)

All persistence uses local SQLite via `sqflite` with `PRAGMA foreign_keys = ON`.

## 1. `Users`
Stores the single local student profile (`id = 1`).

| Column | Type | Constraints | Notes |
| :--- | :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Single profile uses `id = 1` |
| `name` | `TEXT` | `NOT NULL` | Legacy display name column |
| `students_name` | `TEXT` | `NOT NULL DEFAULT 'Unnamed Student'` | Student full name |
| `department_name` | `TEXT` | `NOT NULL DEFAULT 'Undeclared'` | Academic department |
| `student_id` | `TEXT` | `UNIQUE` (nullable) | Optional student ID (`null` -> `"Not provided"`) |
| `created_at` | `TEXT` | `NOT NULL` | ISO-8601 timestamp |

## 2. `Subjects`
| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `name` | `TEXT` | `NOT NULL` |
| `description` | `TEXT` | `NOT NULL DEFAULT ''` |

## 3. `Chapters`
| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `subject_id` | `INTEGER` | `NOT NULL REFERENCES Subjects(id) ON DELETE CASCADE` |
| `title` | `TEXT` | `NOT NULL` |
| `description` | `TEXT` | `NOT NULL DEFAULT ''` |

## 4. `Questions`
| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `chapter_id` | `INTEGER` | `NOT NULL REFERENCES Chapters(id) ON DELETE CASCADE` |
| `question_text` | `TEXT` | `NOT NULL` |
| `question_type` | `TEXT` | `NOT NULL` (`multiple_choice`, `true_false`, `matching`, `ordering`, `fill_in_blank`) |
| `difficulty` | `TEXT` | `NOT NULL` (`easy`, `medium`, `hard`) |
| `explanation` | `TEXT` | `NOT NULL DEFAULT ''` |
| `hint_text` | `TEXT` | Nullable |
| `tags` | `TEXT` | `NOT NULL DEFAULT ''` |

## 5. `Options`
| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `question_id` | `INTEGER` | `NOT NULL REFERENCES Questions(id) ON DELETE CASCADE` |
| `option_text` | `TEXT` | `NOT NULL` |
| `is_correct` | `INTEGER` | `NOT NULL DEFAULT 0` |

## 6. `QuizAttempts`
| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `user_id` | `INTEGER` | `NOT NULL REFERENCES Users(id) ON DELETE CASCADE` |
| `subject_id` | `INTEGER` | `NOT NULL REFERENCES Subjects(id) ON DELETE CASCADE` |
| `chapter_id` | `INTEGER` | `NOT NULL REFERENCES Chapters(id) ON DELETE CASCADE` |
| `mode` | `TEXT` | `NOT NULL` (`study` \| `test`) |
| `total_questions` | `INTEGER` | `NOT NULL` |
| `correct_answers` | `INTEGER` | `NOT NULL` |
| `score_percentage` | `REAL` | `NOT NULL` |
| `completed_at` | `TEXT` | `NOT NULL` |

## 7. `AttemptAnswers`
| Column | Type | Constraints |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `attempt_id` | `INTEGER` | `NOT NULL REFERENCES QuizAttempts(id) ON DELETE CASCADE` |
| `question_id` | `INTEGER` | `NOT NULL REFERENCES Questions(id) ON DELETE CASCADE` |
| `selected_option_id` | `INTEGER` | `REFERENCES Options(id) ON DELETE SET NULL` |
| `selected_answer_text` | `TEXT` | Nullable |
| `is_correct` | `INTEGER` | `NOT NULL DEFAULT 0` |
