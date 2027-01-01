# Use Case Diagram

```mermaid
flowchart LR
    Student(["University Student (Offline User)"])

    subgraph App["Offline Quiz Application"]
        UC1["Manage Local Student Profile"]
        UC2["Browse & Search Subjects"]
        UC3["Select Chapter & Configure Quiz"]
        UC4["Take Quiz (Study / Test Mode)"]
        UC5["Request Question Hints"]
        UC6["Auto-Evaluate & View Explanations"]
        UC7["View Quiz History & Weak Areas"]
        UC8["Track Study Streak & Trends"]
        UC9["Export & Restore SQLite Backup"]
    end

    Student --> UC1
    Student --> UC2
    Student --> UC3
    Student --> UC4
    Student --> UC5
    Student --> UC6
    Student --> UC7
    Student --> UC8
    Student --> UC9
```

## Primary User Workflow

1. Student launches the app offline; local profile and seeded academic subjects load from SQLite.
2. Student selects a subject, views chapters, and picks a chapter.
3. Student configures Study vs Test mode, difficulty/progressive filter, topic tags, keyword search, and optional timer.
4. Student answers questions across any of the 5 formats, optionally uses hints or skips/revisits questions.
5. On submission (or timer expiry), `QuizEngine` evaluates all responses, saves the attempt and answers atomically, and displays the score, percentage, and explanations.
6. Student reviews past attempts, score trends, subject mastery, and weak chapters in **Progress & Analytics**, or backs up data in **Profile & Settings**.
