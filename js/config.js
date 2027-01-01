/**
 * js/config.js — Single Source of Truth for App Branding & Core Constants
 * Change APP_NAME here to rebrand across the entire UI, header, title, and certificates.
 */
export const CONFIG = {
  APP_NAME: "ExamReady",
  APP_TAGLINE: "Offline University Study & Exam Platform",
  APP_VERSION: "2.0.0",
  DB_NAME: "examready_db",
  DB_VERSION: 2,
  STORAGE_FALLBACK_PREFIX: "examready_v2_",
  DEFAULT_DAILY_GOAL: 20,
  DAILY_CHALLENGE_COUNT: 5,
  MOCK_EXAM_DEFAULT_MINUTES: 15,
  TIMED_QUESTION_SECONDS: 25,
  HINT_SCORE_PENALTY: 0.15, // 15% penalty when a hint is revealed in Practice mode
  CERTIFICATE_PASS_PERCENT: 80,
  WEAK_TOPIC_THRESHOLD: 60,
  SUGGEST_HARDER_THRESHOLD: 80,
  DEFAULT_INSTRUCTOR_PIN: "1234"
};

export const QUESTION_TYPES = [
  {
    key: "multipleChoice",
    label: "Multiple Choice",
    shortLabel: "MCQ",
    description: "Select the single best answer from four choices.",
    icon: "list"
  },
  {
    key: "trueFalse",
    label: "True or False",
    shortLabel: "T/F",
    description: "Evaluate whether the statement is true or false.",
    icon: "toggle"
  },
  {
    key: "matching",
    label: "Matching",
    shortLabel: "Matching",
    description: "Pair each left-column concept with its right-column match.",
    icon: "link"
  },
  {
    key: "fillBlank",
    label: "Fill in the Blank",
    shortLabel: "Fill Blank",
    description: "Type the missing term, formula, or numeric value.",
    icon: "edit"
  },
  {
    key: "shortAnswer",
    label: "Short Answer",
    shortLabel: "Short Ans",
    description: "Explain concisely using essential academic concepts.",
    icon: "note"
  }
];

export const STUDY_MODES = [
  {
    key: "practice",
    label: "Practice",
    description: "Instant feedback, detailed explanations, and optional hints."
  },
  {
    key: "exam",
    label: "Exam Simulation",
    description: "Timed exam conditions. No hints or answers until submission."
  },
  {
    key: "timed",
    label: "Timed Challenge",
    description: "Per-question countdown timer with speed & streak points."
  },
  {
    key: "weakSpots",
    label: "Weak Spots (SRS)",
    description: "Spaced-repetition review focused on due and missed questions."
  },
  {
    key: "flashcards",
    label: "Flashcards",
    description: "Flip cards actively and mark Got it or Review again."
  },
  {
    key: "mixed",
    label: "Mixed Review",
    description: "Combines questions across all chapters in this course (same type)."
  }
];
