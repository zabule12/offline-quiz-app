# Academic Navigation Flow

The application enforces an intuitive, state-preserving academic hierarchy while remaining 100% offline:

```mermaid
flowchart TD
    Launch["App Launch (main.dart)"] -->|First Launch| Setup["ProfileSetupScreen"]
    Setup -->|Continue| Shell["ModernHomeScreen"]
    Launch -->|Returning User| Shell

    Shell --> Dashboard["AcademicDashboardScreen (Department Grid + Dynamic Courses)"]
    Dashboard -->|Tap Department Card| DeptCourses["Dynamic Course List / DepartmentDetailScreen"]
    DeptCourses -->|Tap Course Card| Course["CourseDetailScreen (Chapters & Mixed Quiz)"]
    Course -->|Tap Chapter| Config["ChapterScreen (Mode, Difficulty, Tags, Timer)"]
    Config -->|Start Quiz| Quiz["QuizScreen (5 Question Formats + Hints + Timer)"]
    Course -->|Start Mixed Course Quiz| Quiz
    Quiz -->|Submit / Auto-Submit| Result["ResultScreen (Score, Explanations, Review)"]
```

## Step-by-Step Screen Progression

1. **Academic Dashboard (`AcademicDashboardScreen`)**:
   - Displays the welcome greeting (`Welcome, [Name] - [Department]`), quick metrics, and the **Academic Departments** grid (`Computer Science`, `Management`, `Accounting`, `Engineering`, `Electrical Engineering`, `Mathematics`).
   - Selecting a department highlights its card, activates the downward flow arrow, and dynamically loads only courses belonging to that department underneath `"Select a Course"`.
2. **Department Detail (`DepartmentDetailScreen`)**:
   - Optional dedicated full-screen view of a department's courses (`View All`), with search by course name/code and a guarded Continue button (`Select a Course to Continue`) that blocks proceeding until a course is picked.
3. **Course Detail (`CourseDetailScreen`)**:
   - Lists chapters inside the chosen course (`CS-201`, `ACC-201`, etc.) plus a **Start Mixed Course Quiz** action.
4. **Chapter Configurator (`ChapterScreen`)**:
   - Configures Study vs Test mode, difficulty/progressive mode, tags, keyword search, timer, and shuffling before launching `QuizScreen`.
5. **Quiz & Results (`QuizScreen` → `ResultScreen`)**:
   - `SelectionIndicator` preserves visual context (`Department → Course → Chapter`) at every step, and AppBar back arrows allow returning to any previous level without losing selection state.
