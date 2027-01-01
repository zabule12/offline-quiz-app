/**
 * js/strings.js — Localized UI Strings (structured for easy translation & RTL support)
 */
export const STRINGS = {
  en: {
    dir: "ltr",
    langName: "English",
    nav: {
      home: "Home",
      courses: "Courses",
      progress: "Progress",
      profile: "Profile"
    },
    status: {
      worksOffline: "Works offline",
      updateAvailable: "Update available — Reload",
      savedOffline: "Saved locally",
      offlineBanner: "Offline mode active — all study tools work without internet."
    },
    search: {
      placeholder: "Search courses, chapters, or questions...",
      noResults: "No matching departments, courses, chapters, or questions.",
      heading: "Search Results"
    },
    dashboard: {
      welcomeBack: "Welcome back",
      continueTitle: "Continue Where You Left Off",
      dailyGoal: "Daily Goal",
      streak: "Study Streak",
      days: "days",
      quickActions: "Quick Actions",
      weakSpotsBtn: "Practice Weak Spots",
      randomQuizBtn: "Random Quiz",
      mockExamBtn: "Mock Exam",
      dailyChallengeBtn: "Daily Challenge (5 Qs)",
      pinnedCourses: "Pinned Courses",
      recentResults: "Recent Results",
      examCountdowns: "Exam Countdowns",
      setExamDate: "Set Exam Date"
    },
    quiz: {
      startQuiz: "Start Session",
      previous: "Previous",
      next: "Next",
      submit: "Submit Answers",
      checkAnswer: "Check Answer",
      useHint: "Show Hint (-15%)",
      flagQuestion: "Flag",
      flagged: "Flagged",
      addNote: "Personal Note",
      speak: "Read Aloud",
      sure: "Sure",
      notSure: "Not sure",
      backToChapter: "Back to Chapter"
    },
    progress: {
      title: "My Progress & Analytics",
      accuracyOverTime: "Accuracy Over Time",
      byCourse: "Performance by Course",
      byType: "Performance by Question Type",
      heatmap: "Study Activity Heatmap",
      weeklySummary: "Weekly Summary",
      badges: "Achievements",
      records: "Personal Records",
      history: "Attempt History",
      certificate: "Certificate of Completion"
    },
    profile: {
      title: "Profile, Settings & Content Manager",
      studentMode: "Student Mode",
      instructorMode: "Instructor Mode",
      unlockInstructor: "Unlock Instructor Mode",
      lockInstructor: "Exit Instructor Mode",
      clearAll: "Clear All Data"
    }
  },
  ar_rtl_demo: {
    dir: "rtl",
    langName: "English (RTL Layout Test)",
    nav: {
      home: "Home",
      courses: "Courses",
      progress: "Progress",
      profile: "Profile"
    },
    status: {
      worksOffline: "Works offline",
      updateAvailable: "Update available — Reload",
      savedOffline: "Saved locally",
      offlineBanner: "Offline mode active — all study tools work without internet."
    },
    search: {
      placeholder: "Search courses, chapters, or questions...",
      noResults: "No matching departments, courses, chapters, or questions.",
      heading: "Search Results"
    },
    dashboard: {
      welcomeBack: "Welcome back",
      continueTitle: "Continue Where You Left Off",
      dailyGoal: "Daily Goal",
      streak: "Study Streak",
      days: "days",
      quickActions: "Quick Actions",
      weakSpotsBtn: "Practice Weak Spots",
      randomQuizBtn: "Random Quiz",
      mockExamBtn: "Mock Exam",
      dailyChallengeBtn: "Daily Challenge (5 Qs)",
      pinnedCourses: "Pinned Courses",
      recentResults: "Recent Results",
      examCountdowns: "Exam Countdowns",
      setExamDate: "Set Exam Date"
    },
    quiz: {
      startQuiz: "Start Session",
      previous: "Previous",
      next: "Next",
      submit: "Submit Answers",
      checkAnswer: "Check Answer",
      useHint: "Show Hint (-15%)",
      flagQuestion: "Flag",
      flagged: "Flagged",
      addNote: "Personal Note",
      speak: "Read Aloud",
      sure: "Sure",
      notSure: "Not sure",
      backToChapter: "Back to Chapter"
    },
    progress: {
      title: "My Progress & Analytics",
      accuracyOverTime: "Accuracy Over Time",
      byCourse: "Performance by Course",
      byType: "Performance by Question Type",
      heatmap: "Study Activity Heatmap",
      weeklySummary: "Weekly Summary",
      badges: "Achievements",
      records: "Personal Records",
      history: "Attempt History",
      certificate: "Certificate of Completion"
    },
    profile: {
      title: "Profile, Settings & Content Manager",
      studentMode: "Student Mode",
      instructorMode: "Instructor Mode",
      unlockInstructor: "Unlock Instructor Mode",
      lockInstructor: "Exit Instructor Mode",
      clearAll: "Clear All Data"
    }
  }
};

export function getStrings(lang = "en") {
  return STRINGS[lang] || STRINGS.en;
}
