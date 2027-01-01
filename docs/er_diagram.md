# Database Entity-Relationship (ER) Diagram

All data is stored locally on the Android device in SQLite (`offline_quiz_app.db`) with `PRAGMA foreign_keys = ON`.

```mermaid
erDiagram
    Users ||--o{ QuizAttempts : "takes"
    Subjects ||--o{ Chapters : "contains"
    Subjects ||--o{ QuizAttempts : "attempted_in"
    Chapters ||--o{ Questions : "includes"
    Chapters ||--o{ QuizAttempts : "scoped_to"
    Questions ||--o{ Options : "has"
    Questions ||--o{ AttemptAnswers : "answered_in"
    QuizAttempts ||--o{ AttemptAnswers : "records"
    Options ||--o{ AttemptAnswers : "selected_in"

    Users {
        INTEGER id PK
        TEXT name
        TEXT created_at
    }

    Subjects {
        INTEGER id PK
        TEXT name
        TEXT description
    }

    Chapters {
        INTEGER id PK
        INTEGER subject_id FK
        TEXT title
        TEXT description
    }

    Questions {
        INTEGER id PK
        INTEGER chapter_id FK
        TEXT question_text
        TEXT question_type
        TEXT difficulty
        TEXT explanation
        TEXT hint_text
        TEXT tags
    }

    Options {
        INTEGER id PK
        INTEGER question_id FK
        TEXT option_text
        INTEGER is_correct
    }

    QuizAttempts {
        INTEGER id PK
        INTEGER user_id FK
        INTEGER subject_id FK
        INTEGER chapter_id FK
        TEXT mode
        INTEGER total_questions
        INTEGER correct_answers
        REAL score_percentage
        TEXT completed_at
    }

    AttemptAnswers {
        INTEGER id PK
        INTEGER attempt_id FK
        INTEGER question_id FK
        INTEGER selected_option_id FK
        TEXT selected_answer_text
        INTEGER is_correct
    }
```

## Question Type Representation in `Options`

- **`multiple_choice`**: 4 rows in `Options`; the correct choice has `is_correct = 1`.
- **`true_false`**: 2 rows (`True`, `False`) in `Options`; the correct choice has `is_correct = 1`.
- **`matching`**: Pair rows stored as `"Left Term => Right Description"` with `is_correct = 1`; student responses are stored in `AttemptAnswers.selected_answer_text` as JSON maps.
- **`ordering`**: Canonical sequence items inserted in order (`id ASC`); student responses are stored in `AttemptAnswers.selected_answer_text` as JSON arrays.
- **`fill_in_blank`**: Accepted case-insensitive answers stored in `Options` with `is_correct = 1`; student text is stored in `AttemptAnswers.selected_answer_text`.
