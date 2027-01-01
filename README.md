# ExamReady — Offline-First University Study & Exam Platform

**ExamReady** is a zero-dependency, offline-first study and exam preparation web app built with plain HTML, CSS, and vanilla JavaScript (ES modules). It uses **only three brand colors** — Navy Blue (`#0B1F4B`), White (`#FFFFFF`), and Golden Yellow (`#F5B700`) — and stores all course content, attempts, notes, bookmarks, settings, and spaced-repetition (SRS) schedules locally on the device.

> **Note:** The app name (`ExamReady`), version, daily goal defaults, hint penalty, certificate threshold, and default instructor PIN can all be changed in a single file: [js/config.js](./js/config.js).

---

## Project Structure

```text
index.html                  Semantic app shell, header, breadcrumb, master-detail grid, mobile bottom nav
manifest.json               Installable PWA manifest (#0B1F4B theme, local PNG icons)
sw.js                       Cache-first Service Worker pre-caching all offline assets
icons/
  icon-192.png              Local PWA icon (192x192)
  icon-512.png              Local PWA icon (512x512)
css/
  tokens.css                CSS custom properties (colors, light/dark themes, spacing, radius, type, motion)
  base.css                  Reset, typography, WCAG focus ring, 44px touch targets, print certificate CSS
  components.css            Header, master-detail shell, accordion tree, quiz engine, charts, modal, toast
js/
  config.js                 Central branding and threshold constants
  strings.js                Localized UI strings (supports LTR and RTL layout switching)
  icons.js                  Minimal inline SVG icons
  storage.js                Versioned IndexedDB wrapper (automatic localStorage fallback & migrations)
  srs.js                    Spaced repetition (1 -> 3 -> 7 -> 14 -> 30 days) & weak-topic detection
  quiz-engine.js            Auto-checking for all 5 types, partial matching, tolerance, TTS, audio
  analytics.js              Mastery levels, streaks, badges, records, completion rings, heatmap, SVG data
  importexport.js           JSON pack validation/merge, CSV template & bulk importer, downloads
  state.js                  Central reactive store, global offline search, PIN hashing
  app.js                    Main ES module controller, timers, SW update flow, keyboard shortcuts
  ui/
    utils.js                HTML escaping, SVG progress rings, duration/date formatting
    course-tree.js          Same-screen accordion (Dept -> Course -> Chapter -> 5 Type cards) & breadcrumb
    dashboard.js            Home dashboard, daily goal ring, streak, quick actions, countdowns, search
    quiz-view.js            Mode picker, active quiz, flashcards, results, filterable review
    progress-view.js        SVG analytics charts, heatmap, badges, printable certificate, history
    profile-editor.js       Profile, accessibility settings, Instructor Mode CRUD studio & preview
data/
  seed-data.js              Seed pack: 2 departments, 4 courses, 10 chapters, 300 questions (6/type/ch)
```

*(Earlier Flutter project files under `lib/`, `android/`, `ios/`, `test/`, and `docs/` remain untouched in the repository.)*

---

## How to Run

### Recommended (ES Modules + Full PWA & Offline Caching)
Modern browsers block ES module imports (`<script type="module">`) when opened directly via `file://` CORS restrictions. Start any lightweight local static server from this folder:

```powershell
python -m http.server 8080
```

Then open `http://localhost:8080/index.html` in Chrome, Edge, Firefox, or Safari. Once loaded once, the Service Worker pre-caches every file so the app continues working with zero internet connection.

### Direct `index.html` Open
Opening `index.html` directly displays a friendly offline banner explaining the local server command if your browser blocks `file://` ES module imports.

---

## How to Install as a PWA

1. Serve the folder over `http://localhost` (or HTTPS on a local/intranet host).
2. In Chrome or Edge, click the **Install** button that appears in the ExamReady header (or the browser address bar install icon).
3. Launch **ExamReady** as a standalone desktop or mobile app. When a new version of `sw.js` is cached, an **Update available** button appears in the header to activate it cleanly.

---

## How to Add or Edit Content

1. Open the **Profile** tab.
2. Scroll to **Instructor Content Authoring Mode** and enter the default PIN: **`1234`** (stored hashed; you can change it immediately inside the studio).
3. Select a **Department**, **Course**, **Chapter**, and **Question Type** from the dropdowns.
4. Use the forms to:
   - **Create, edit, or delete** departments, courses, chapters, and questions of all 5 formats.
   - Insert Unicode math symbols (`² ³ √ ∑ ≥ ≤ ≠ ± × ÷ π α θ Δ →`) into prompts.
   - Attach local **images** (stored offline as data URLs).
   - Click **Preview Question** before saving.
5. **Bulk Import via CSV:** Click **Download CSV Template**, fill in rows for any combination of the 5 types, and import into the selected chapter.
6. **Share Course Packs (.json):** Click **Export Content Pack (.json)** to transfer via USB/Bluetooth/messaging, or import packs using **Import Content Pack (.json)** (validates schema and merges safely by ID without duplicates).
7. **Full Backup & Restore:** Export/restore ALL user data (content, attempts, SRS schedules, notes, bookmarks, profile, and settings) as a single JSON file.

---

## JSON Schema for Content Packs

```json
{
  "schemaVersion": 2,
  "packId": "my-university-pack-v1",
  "updatedAt": "2026-12-23T00:00:00.000Z",
  "departments": [
    {
      "id": "dept-math",
      "name": "Mathematics",
      "description": "Calculus, linear algebra, and discrete structures.",
      "icon": "code",
      "courses": [
        {
          "id": "math-101",
          "code": "MATH-101",
          "category": "Core Quantitative",
          "name": "Linear Algebra",
          "description": "Vectors, matrices, and eigenvalues.",
          "chapters": [
            {
              "id": "math101-ch1",
              "title": "Chapter 1: Vectors & Matrices",
              "description": "Matrix operations and determinants.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "math101-c1-mc1",
                    "prompt": "What is det(Iₙ) for any n×n identity matrix?",
                    "options": ["0", "1", "n", "n²"],
                    "answerIndex": 1,
                    "difficulty": "easy",
                    "tags": ["matrices", "determinants"],
                    "examSource": "Midterm 2025",
                    "hint": "The diagonal entries are all 1.",
                    "explanation": "The determinant of an upper-triangular matrix equals the product of its diagonal entries (1)."
                  }
                ],
                "trueFalse": [
                  {
                    "id": "math101-c1-tf1",
                    "prompt": "Matrix multiplication is generally commutative (AB = BA).",
                    "answer": false,
                    "difficulty": "easy",
                    "tags": ["matrices"],
                    "explanation": "In general AB ≠ BA, and dimensions may not even match in reverse order."
                  }
                ],
                "matching": [
                  {
                    "id": "math101-c1-mat1",
                    "prompt": "Match each matrix property to its definition.",
                    "pairs": [
                      { "left": "Symmetric", "right": "Aᵀ = A" },
                      { "left": "Singular", "right": "det(A) = 0" }
                    ],
                    "difficulty": "medium",
                    "tags": ["matrices"],
                    "explanation": "Symmetric matrices equal their transpose; singular matrices are non-invertible."
                  }
                ],
                "fillBlank": [
                  {
                    "id": "math101-c1-fb1",
                    "prompt": "The trace of a 3×3 identity matrix equals ___.",
                    "accepted": ["3", "3.0"],
                    "tolerance": 0.01,
                    "difficulty": "easy",
                    "tags": ["trace"],
                    "explanation": "Trace is the sum of main diagonal entries: 1 + 1 + 1 = 3."
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "math101-c1-sa1",
                    "prompt": "When does a square matrix A have an inverse A⁻¹?",
                    "keywords": ["determinant", "nonzero", "rank"],
                    "modelAnswer": "A square n×n matrix is invertible if and only if its determinant is nonzero (equivalently, it has full rank n).",
                    "difficulty": "medium",
                    "tags": ["invertibility"],
                    "explanation": "Nonzero determinant guarantees linearly independent columns and a unique inverse."
                  }
                ]
              }
            }
          ]
        }
      ]
    }
  ]
}
```

---

## Local Data Model & Sync-Ready Storage

Storage runs via **IndexedDB** (`examready_db`, object store `kv`, schema version `2`) with automatic mirroring/fallback to `localStorage` (`examready_v2_*`). Forward migrations in `js/storage.js` preserve existing user records when `CONFIG.DB_VERSION` increases. Every entity carries a stable `id` and ISO `updatedAt` timestamp so optional cloud sync can be layered on later without restructuring.

| Key | Contents |
| --- | --- |
| `meta` | `{ schemaVersion, appVersion, seededPackId, migratedAt }` |
| `content` | Full hierarchical content tree (`departments[] -> courses[] -> chapters[] -> questions{}`) |
| `attempts` | Chronological array of completed sessions with score, mode, timing, and `sessionSnapshot` for review |
| `inProgress` | Auto-saved active quiz/flashcard state for crash-safe resumption |
| `srs` | Map of `questionId -> { intervalIndex, streak, lapses, lastCorrect, dueAt, lastReviewedAt }` |
| `notes` | Map of `questionId -> { flagged, note }` |
| `profile` | `{ studentName, dailyGoal, pinnedCourseIds, examCountdowns, lastPosition, instructorPinHash }` |
| `settings` | `{ theme, fontSize, dyslexicFont, reducedMotion, soundEnabled, shuffleQuestions, shuffleOptions, examTimerMinutes, timedSecondsPerQ, language }` |

---

## Keyboard Shortcuts (Desktop Active Quiz)

- **`1`–`4`**: Choose Multiple Choice option (or `1` = True, `2` = False)
- **`←` / `→`**: Previous / Next question
- **`F`**: Toggle Flag / Bookmark
- **`Enter`**: Check Answer (Practice mode)
