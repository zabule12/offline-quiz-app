# Question Category Flow

The Question Category system lets students focus on one question format at a time without mixing formats in a single session, operating **100% offline** via local SQLite queries.

```mermaid
flowchart TD
    Dash["AcademicDashboardScreen / Categories Tab"] --> CatSel["CategorySelectionScreen (5 Question Types)"]
    CatSel -->|Tap Category + Continue| TypeList["QuestionTypeScreen (Filtered Questions Only)"]
    TypeList -->|Tap Question| Detail["QuestionDetailScreen (Single-Question Practice + Animated Feedback)"]
    TypeList -->|Start Typed Quiz| Quiz["QuizScreen (Strictly Selected QuestionType)"]
    Detail -->|Full Quiz| Quiz
    Quiz -->|Submit| Result["ResultScreen (Score, Explanations, History)"]
```

## Step-by-Step Behavior
1. **Category Selection (`CategorySelectionScreen`)**:
   - Queries `DatabaseService.getQuestionCountsByType()` locally from SQLite.
   - Renders `Multiple Choice`, `True / False`, `Matching`, `Fill in the Blank`, and `Short Answer` cards with distinct gradients and icons.
   - Keeps the Continue button disabled until a category is chosen, updates the AppBar title (`"[Category] Selected"`), and highlights the active card.
2. **Filtered Question List (`QuestionTypeScreen`)**:
   - Calls `QuizEngine.loadQuestionsByType(type, config)` so only questions matching `question_type == type.dbValue` are shown.
   - Supports difficulty filtering (`All`, `Easy`, `Medium`, `Hard`) within the chosen format.
   - Students can inspect individual questions in `QuestionDetailScreen` or launch a full typed quiz in `QuizScreen`.
3. **Interactive Practice (`QuestionDetailScreen` & `QuizScreen`)**:
   - Displays `"Question X of Y"`, linear progress bar, difficulty/tag chips, and the type-appropriate input control (`MultipleChoiceAnswerView`, `TrueFalseAnswerView`, `MatchingAnswerView`, `FillInBlankAnswerView`, or `ShortAnswerInputView`).
   - Plays `AnimatedValidationFeedback` (scaling green check or shaking red X) when checking answers in study/practice mode.
4. **Backward Navigation**:
   - Every screen provides an AppBar back arrow returning cleanly to the previous step (`Quiz → Questions → Category → Dashboard`) while keeping local selection context intact.
