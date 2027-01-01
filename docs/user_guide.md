# Student User Guide — Offline Quiz Application

Welcome to the **Offline Quiz Application for University Students**. Everything in this app works **100% offline** with no Wi-Fi or mobile data required.

## 1. Your Profile - Name, Department, and Student ID
- **First Launch Setup**: When you open the app for the first time, enter your **Student Name** (required), select your **Department** (`Computer Science`, `Electrical Engineering`, `Mathematics`, `Physics`, `Chemistry`, `Business`, or `Other`), and optionally enter your **Student ID** (shown as `"Not provided"` if left blank). Tap **Continue** to save locally.
- **Automatic Recall**: Your profile is remembered automatically in local SQLite (`id = 1`) across app restarts with no internet connection required.
- **Personalization**: Your name and department appear on the **Home** welcome banner (`Welcome, [Name] - [Department]`), on **Quiz Result** cards (`[Name], [Department] - Score: X%`), and on your **Progress & Analytics** header.
- **Edit Profile**: Tap **Edit Profile** in the Home app bar or open **Profile → Change Name/Department/Student ID** to update your details at any time.
- **Reset Profile Data**: Open **Profile → Reset Profile Data** to clear your profile, quiz history, and progress and return to the initial setup screen.
- **Preferences & About**: In the **Profile** tab, choose your **App Theme** (System, Light, Dark), **Default Quiz Mode** (Study Mode or Test Mode), or tap **About** to view app version and offline status.

## 2. Navigating Departments, Courses & Chapters
1. **Academic Dashboard**: Open the **Dashboard** tab to view all **Academic Departments** (`Computer Science`, `Management`, `Accounting`, `Engineering`, `Electrical Engineering`, `Mathematics`).
2. **Select a Department**: Tap any department card. The card highlights, and the **Select a Course** section below updates dynamically to show only courses in that department (or tap **View All** to browse with course search).
3. **Select a Course**: Tap a course card (e.g., `CS-201 Data Structures & Algorithms` or `ACC-201 Financial Accounting`) to open **Course Chapters**, or select a course in **Department Detail** and tap **Explore Chapters**.
4. **Navigate Back Safely**: Use the top-left back arrow at any screen (`Course → Department → Dashboard`) without losing your active department or course selection.
5. **Launch a Quiz**: Select a chapter to open the **Chapter Quiz Configurator**, or tap **Start Mixed Course Quiz** to practice across all chapters of the course.

## 2B. Practicing by Question Category (Question Types)
1. Open the **Categories** tab (or tap **Practice by Question Category** on the Dashboard).
2. Choose one of the five question formats: **Multiple Choice**, **True / False**, **Matching**, **Fill in the Blank**, or **Short Answer**.
3. Tap **View [Category] Questions** to browse only questions of that type (with optional difficulty filter).
4. Tap any question to practice with immediate **Prev / Next** navigation and animated answer feedback, or tap **Start [Category] Quiz** for a full scored session in that format.

## 3. Configuring a Quiz
Before starting a chapter quiz, you can customize:
- **Quiz Mode**:
  - **Study Mode**: Check each answer immediately and read the explanation before moving on.
  - **Test Mode**: Answer all questions without hints/feedback reveals until you submit at the end.
- **Difficulty & Progression**: Filter by `Easy`, `Medium`, `Hard`, `All`, or enable **Progressive (Easy → Hard)**.
- **Topic Tags & Keyword Search**: Tap any topic tag chip or enter a keyword to focus on specific subtopics.
- **Timer Mode**: Choose `No Timer`, `Total Quiz Timer` (2–15 minutes), or `Per-Question Timer` (30–90 seconds). When time expires, the quiz automatically advances or submits.
- **Shuffle**: Toggle randomization of question and option order.

## 4. Answering Supported Question Types
1. **Multiple Choice**: Tap one of the 4 labeled options (`A`–`D`).
2. **True / False**: Tap `True` or `False`.
3. **Matching**: Select the matching description from the dropdown next to each term.
4. **Ordering**: Use the Up (`↑`) and Down (`↓`) arrows to arrange steps from first (`1`) to last.
5. **Fill in the Blank**: Type the missing term or phrase in the text box.

Use **Prev**, **Skip**, **Next**, or the **Grid icon** in the top bar to jump between questions. Tap **Hint** (when available) for a study clue.

## 5. Reviewing Results & Explanations
- After submitting, view your **Score**, **Percentage**, **Correct / Incorrect / Skipped** counts, and elapsed time.
- Filter the review list by **All**, **Incorrect**, or **Correct** to study explanations for missed questions.
- Tap **Copy Result Summary** to copy a plain-text report to your clipboard, or **Retake Quiz** to practice again.

## 6. Tracking Progress & Streaks
- Open the **Progress** tab to inspect:
  - **Total Completed Quizzes**, **Average Score**, **Best Score**, and **Consecutive-Day Study Streak**.
  - **Score Trend Over Time** line chart.
  - **Performance by Subject** and **Weak Chapters (< 60%)** needing review.
  - **Accuracy by Question Type** and filterable **Quiz History** (tap any past attempt to open its full answer review).

## 7. Offline SQLite Backup & Restore
- Open **Profile → Offline Backup & Restore (SQLite)**.
- Tap **Export Backup** to save a timestamped `.db` backup file in local device storage.
- Tap **Restore** next to any listed backup to restore your profiles, questions, and history.
- Tap **Reset Seed Data** if you ever want to restore the original curriculum database.
