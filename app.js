/**
 * Offline Academic Quiz Application
 * Pure vanilla JavaScript SPA with localStorage persistence and zero external dependencies.
 */
(function (global) {
  "use strict";

  /* -------------------------------------------------------------------------- */
  /* 1. Constants & Metadata                                                    */
  /* -------------------------------------------------------------------------- */

  var STORAGE_RESULTS_KEY = "offline_quiz_results_v1";
  var STORAGE_PROGRESS_KEY = "offline_quiz_progress_v1";
  var MAX_RECENT_RESULTS = 20;

  var QUESTION_TYPES = [
    {
      key: "multipleChoice",
      label: "Multiple Choice",
      shortLabel: "Multiple Choice",
      description: "Choose the single best option from four choices.",
      icon: "list"
    },
    {
      key: "trueFalse",
      label: "True or False",
      shortLabel: "True / False",
      description: "Determine whether each statement is accurate.",
      icon: "toggle"
    },
    {
      key: "matching",
      label: "Matching",
      shortLabel: "Matching",
      description: "Pair each item in the left column with its match on the right.",
      icon: "link"
    },
    {
      key: "fillBlank",
      label: "Fill in the Blank",
      shortLabel: "Fill in the Blank",
      description: "Type the missing term or phrase (case-insensitive).",
      icon: "edit"
    },
    {
      key: "shortAnswer",
      label: "Short Answer",
      shortLabel: "Short Answer",
      description: "Write a concise response checked against key concepts.",
      icon: "note"
    }
  ];

  var ICONS = {
    code:
      '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="16 18 22 12 16 6"></polyline><polyline points="8 6 2 12 8 18"></polyline></svg>',
    briefcase:
      '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="7" width="20" height="14" rx="2"></rect><path d="M16 7V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v2"></path></svg>',
    book:
      '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path></svg>',
    chevron:
      '<svg class="chevron-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"></polyline></svg>',
    list:
      '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="5" cy="6" r="1.5"></circle><line x1="10" y1="6" x2="21" y2="6"></line><circle cx="5" cy="12" r="1.5"></circle><line x1="10" y1="12" x2="21" y2="12"></line><circle cx="5" cy="18" r="1.5"></circle><line x1="10" y1="18" x2="21" y2="18"></line></svg>',
    toggle:
      '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="6" width="20" height="12" rx="6"></rect><circle cx="16" cy="12" r="3"></circle></svg>',
    link:
      '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"></path><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"></path></svg>',
    edit:
      '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 20h9"></path><path d="M16.5 3.5a2.121 2.121 0 0 1 3 3L7 19l-4 1 1-4L16.5 3.5z"></path></svg>',
    note:
      '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="8" y1="13" x2="16" y2="13"></line><line x1="8" y1="17" x2="13" y2="17"></line></svg>',
    hero:
      '<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 10v6M2 10l10-5 10 5-10 5z"></path><path d="M6 12v5c3 3 9 3 12 0v-5"></path></svg>'
  };

  /* -------------------------------------------------------------------------- */
  /* 2. Pure Helpers, Scoring & Evaluation Engine                               */
  /* -------------------------------------------------------------------------- */

  function escapeHtml(value) {
    if (value === null || value === undefined) return "";
    return String(value)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  function normalizeText(value) {
    if (value === null || value === undefined) return "";
    return String(value).trim().toLowerCase().replace(/\s+/g, " ");
  }

  function getTypeConfig(typeKey) {
    for (var i = 0; i < QUESTION_TYPES.length; i++) {
      if (QUESTION_TYPES[i].key === typeKey) {
        return QUESTION_TYPES[i];
      }
    }
    return null;
  }

  /**
   * Deterministically or pseudo-randomly permutes right-hand matching labels so
   * they are not trivially aligned row-for-row with the left column.
   */
  function buildShuffledRightItems(question) {
    var pairs = Array.isArray(question && question.pairs) ? question.pairs : [];
    var items = pairs.map(function (p) {
      return p.right;
    });
    if (items.length <= 1) return items;

    // Seeded shuffle based on question id for predictability and stability across renders
    var seed = 0;
    var idStr = String((question && question.id) || "q");
    for (var i = 0; i < idStr.length; i++) {
      seed = (seed * 31 + idStr.charCodeAt(i)) % 1000003;
    }

    var arr = items.slice();
    for (var j = arr.length - 1; j > 0; j--) {
      seed = (seed * 1664525 + 1013904223) % 4294967296;
      var k = seed % (j + 1);
      var tmp = arr[j];
      arr[j] = arr[k];
      arr[k] = tmp;
    }

    // Ensure at least one element moved if all stayed in original positions
    var same = true;
    for (var m = 0; m < arr.length; m++) {
      if (arr[m] !== items[m]) {
        same = false;
        break;
      }
    }
    if (same && arr.length > 1) {
      var first = arr.shift();
      arr.push(first);
    }
    return arr;
  }

  function isAnswerProvided(typeKey, question, userAnswer) {
    if (!question) return false;
    switch (typeKey) {
      case "multipleChoice":
        return typeof userAnswer === "number" && !isNaN(userAnswer);
      case "trueFalse":
        return typeof userAnswer === "boolean";
      case "matching": {
        var pairs = Array.isArray(question.pairs) ? question.pairs : [];
        if (!pairs.length || !userAnswer || typeof userAnswer !== "object") return false;
        for (var i = 0; i < pairs.length; i++) {
          var left = pairs[i].left;
          if (!userAnswer[left] || String(userAnswer[left]).trim() === "") {
            return false;
          }
        }
        return true;
      }
      case "fillBlank":
      case "shortAnswer":
        return typeof userAnswer === "string" && userAnswer.trim().length > 0;
      default:
        return false;
    }
  }

  function evaluateQuestion(typeKey, question, userAnswer) {
    if (!question) {
      return { isCorrect: false, hasAnswer: false, matchedKeywords: [], totalKeywords: 0 };
    }
    var hasAnswer = isAnswerProvided(typeKey, question, userAnswer);
    if (!hasAnswer) {
      return { isCorrect: false, hasAnswer: false, matchedKeywords: [], totalKeywords: 0 };
    }

    switch (typeKey) {
      case "multipleChoice":
        return {
          isCorrect: userAnswer === question.answerIndex,
          hasAnswer: true
        };

      case "trueFalse":
        return {
          isCorrect: userAnswer === question.answer,
          hasAnswer: true
        };

      case "matching": {
        var pairs = Array.isArray(question.pairs) ? question.pairs : [];
        if (!pairs.length) return { isCorrect: false, hasAnswer: false };
        var allMatch = true;
        for (var i = 0; i < pairs.length; i++) {
          var p = pairs[i];
          if (normalizeText(userAnswer[p.left]) !== normalizeText(p.right)) {
            allMatch = false;
            break;
          }
        }
        return { isCorrect: allMatch, hasAnswer: true };
      }

      case "fillBlank": {
        var normInput = normalizeText(userAnswer);
        var accepted = Array.isArray(question.accepted) ? question.accepted : [];
        var matched = accepted.some(function (ans) {
          return normalizeText(ans) === normInput;
        });
        return { isCorrect: matched, hasAnswer: true };
      }

      case "shortAnswer": {
        var normText = normalizeText(userAnswer);
        var keywords = Array.isArray(question.keywords) ? question.keywords : [];
        var acceptedList = Array.isArray(question.accepted) ? question.accepted : [];

        // Exact alternative match passes immediately
        if (
          acceptedList.some(function (ans) {
            return normalizeText(ans) === normText;
          })
        ) {
          return {
            isCorrect: true,
            hasAnswer: true,
            matchedKeywords: keywords.slice(),
            totalKeywords: keywords.length
          };
        }

        var matchedKeywords = [];
        for (var k = 0; k < keywords.length; k++) {
          var kw = normalizeText(keywords[k]);
          if (kw && normText.indexOf(kw) !== -1) {
            matchedKeywords.push(keywords[k]);
          }
        }
        // Require at least half of listed keywords (minimum 1) when keywords are defined
        var requiredCount = keywords.length > 0 ? Math.max(1, Math.ceil(keywords.length / 2)) : 0;
        var passes = keywords.length > 0 ? matchedKeywords.length >= requiredCount : normText.length > 0;
        return {
          isCorrect: passes,
          hasAnswer: true,
          matchedKeywords: matchedKeywords,
          totalKeywords: keywords.length
        };
      }

      default:
        return { isCorrect: false, hasAnswer: false };
    }
  }

  function evaluateQuiz(typeKey, questions, answersMap) {
    var list = Array.isArray(questions) ? questions : [];
    var total = list.length;
    var correct = 0;
    var items = [];

    for (var i = 0; i < list.length; i++) {
      var q = list[i];
      var userAns = answersMap ? answersMap[q.id] : undefined;
      var result = evaluateQuestion(typeKey, q, userAns);
      if (result.isCorrect) {
        correct++;
      }
      items.push({
        question: q,
        index: i,
        userAnswer: userAns,
        evaluation: result
      });
    }

    var percentage = total > 0 ? Math.round((correct / total) * 100) : 0;
    return {
      total: total,
      correct: correct,
      incorrect: total - correct,
      percentage: percentage,
      items: items
    };
  }

  function formatUserAnswer(typeKey, question, userAnswer) {
    if (!isAnswerProvided(typeKey, question, userAnswer)) {
      return "No answer provided";
    }
    switch (typeKey) {
      case "multipleChoice": {
        var opts = Array.isArray(question.options) ? question.options : [];
        return opts[userAnswer] !== undefined ? opts[userAnswer] : "Invalid selection";
      }
      case "trueFalse":
        return userAnswer ? "True" : "False";
      case "matching": {
        var pairs = Array.isArray(question.pairs) ? question.pairs : [];
        return pairs
          .map(function (p) {
            return p.left + " -> " + (userAnswer[p.left] || "Unpaired");
          })
          .join(" | ");
      }
      case "fillBlank":
      case "shortAnswer":
        return String(userAnswer).trim();
      default:
        return "";
    }
  }

  function formatCorrectAnswer(typeKey, question) {
    if (!question) return "";
    switch (typeKey) {
      case "multipleChoice": {
        var opts = Array.isArray(question.options) ? question.options : [];
        return opts[question.answerIndex] !== undefined ? opts[question.answerIndex] : "";
      }
      case "trueFalse":
        return question.answer ? "True" : "False";
      case "matching": {
        var pairs = Array.isArray(question.pairs) ? question.pairs : [];
        return pairs
          .map(function (p) {
            return p.left + " -> " + p.right;
          })
          .join(" | ");
      }
      case "fillBlank": {
        var accepted = Array.isArray(question.accepted) ? question.accepted : [];
        return accepted.length ? accepted[0] : "";
      }
      case "shortAnswer":
        if (question.modelAnswer) return question.modelAnswer;
        if (Array.isArray(question.keywords) && question.keywords.length) {
          return "Key concepts: " + question.keywords.join(", ");
        }
        return "";
      default:
        return "";
    }
  }

  function getPerformanceMessage(percentage) {
    if (percentage >= 90) return "Outstanding mastery! You demonstrated strong command of this section.";
    if (percentage >= 75) return "Solid work! Review any missed details to lock in full mastery.";
    if (percentage >= 50) return "Good progress. Revisit the explanations below and try another round.";
    return "Keep practicing. Use Review Answers below to study each concept and retry.";
  }

  /* -------------------------------------------------------------------------- */
  /* 3. Safe Local Storage Layer                                                */
  /* -------------------------------------------------------------------------- */

  function getSafeStorage(customStorage) {
    if (customStorage) return customStorage;
    try {
      if (typeof global !== "undefined" && global.localStorage) {
        return global.localStorage;
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  function loadResults(customStorage) {
    var storage = getSafeStorage(customStorage);
    if (!storage) return [];
    try {
      var raw = storage.getItem(STORAGE_RESULTS_KEY);
      if (!raw) return [];
      var parsed = JSON.parse(raw);
      return Array.isArray(parsed) ? parsed : [];
    } catch (e) {
      return [];
    }
  }

  function saveResult(record, customStorage) {
    var storage = getSafeStorage(customStorage);
    var current = loadResults(storage);
    current.unshift(record);
    if (current.length > MAX_RECENT_RESULTS) {
      current = current.slice(0, MAX_RECENT_RESULTS);
    }
    if (storage) {
      try {
        storage.setItem(STORAGE_RESULTS_KEY, JSON.stringify(current));
      } catch (e) {
        // Ignore quota/private mode errors safely
      }
    }
    return current;
  }

  function clearSavedResults(customStorage) {
    var storage = getSafeStorage(customStorage);
    if (storage) {
      try {
        storage.removeItem(STORAGE_RESULTS_KEY);
      } catch (e) {
        // Ignore safely
      }
    }
    return [];
  }

  function getBestScoreFor(results, chapterId, typeKey) {
    if (!Array.isArray(results) || !chapterId || !typeKey) return null;
    var best = null;
    for (var i = 0; i < results.length; i++) {
      var r = results[i];
      if (r && r.chapterId === chapterId && r.typeKey === typeKey && typeof r.percentage === "number") {
        if (best === null || r.percentage > best) {
          best = r.percentage;
        }
      }
    }
    return best;
  }

  function loadInProgress(customStorage) {
    var storage = getSafeStorage(customStorage);
    if (!storage) return null;
    try {
      var raw = storage.getItem(STORAGE_PROGRESS_KEY);
      if (!raw) return null;
      var parsed = JSON.parse(raw);
      return parsed && typeof parsed === "object" ? parsed : null;
    } catch (e) {
      return null;
    }
  }

  function saveInProgress(payload, customStorage) {
    var storage = getSafeStorage(customStorage);
    if (!storage) return;
    try {
      storage.setItem(STORAGE_PROGRESS_KEY, JSON.stringify(payload));
    } catch (e) {
      // Ignore storage errors safely
    }
  }

  function clearInProgress(customStorage) {
    var storage = getSafeStorage(customStorage);
    if (!storage) return;
    try {
      storage.removeItem(STORAGE_PROGRESS_KEY);
    } catch (e) {
      // Ignore safely
    }
  }

  /* -------------------------------------------------------------------------- */
  /* 4. Data Lookup Helpers                                                     */
  /* -------------------------------------------------------------------------- */

  function getDepartments() {
    var data = global.QUIZ_DATA;
    if (!data || !Array.isArray(data.departments)) return [];
    return data.departments;
  }

  function findDepartment(deptId) {
    var depts = getDepartments();
    for (var i = 0; i < depts.length; i++) {
      if (depts[i].id === deptId) return depts[i];
    }
    return null;
  }

  function findCourse(deptId, courseId) {
    var dept = findDepartment(deptId);
    if (!dept || !Array.isArray(dept.courses)) return null;
    for (var i = 0; i < dept.courses.length; i++) {
      if (dept.courses[i].id === courseId) return dept.courses[i];
    }
    return null;
  }

  function findChapter(deptId, courseId, chapterId) {
    var course = findCourse(deptId, courseId);
    if (!course || !Array.isArray(course.chapters)) return null;
    for (var i = 0; i < course.chapters.length; i++) {
      if (course.chapters[i].id === chapterId) return course.chapters[i];
    }
    return null;
  }

  function getChapterQuestions(chapter, typeKey) {
    if (!chapter || !chapter.questions || !typeKey) return [];
    var list = chapter.questions[typeKey];
    return Array.isArray(list) ? list : [];
  }

  function groupCoursesByCategory(courses) {
    var groups = [];
    var map = {};
    (courses || []).forEach(function (course) {
      var cat = course.category || "Core Courses";
      if (!map[cat]) {
        map[cat] = { category: cat, courses: [] };
        groups.push(map[cat]);
      }
      map[cat].courses.push(course);
    });
    return groups;
  }

  /* -------------------------------------------------------------------------- */
  /* 5. Application State & DOM Controller                                      */
  /* -------------------------------------------------------------------------- */

  var state = {
    openDeptId: null,
    openCourseId: null,
    openChapterId: null,
    selectedTypeKey: null,
    // stageMode: "empty" | "preview" | "quiz" | "results" | "review"
    stageMode: "empty",
    currentQuestionIndex: 0,
    answers: {}, // { [questionId]: answerValue }
    locked: {}, // { [questionId]: boolean }
    matchingSelectedLeft: null,
    matchingRightCache: {}, // { [questionId]: string[] }
    lastEvaluation: null,
    reviewFilter: "all", // "all" | "correct" | "incorrect"
    isSubmitting: false
  };

  var modalActionCallback = null;
  var lastFocusedBeforeModal = null;

  function getDomRefs() {
    return {
      breadcrumbList: document.getElementById("breadcrumb-list"),
      accordionRoot: document.getElementById("department-accordion-root"),
      recentCountBadge: document.getElementById("recent-count-badge"),
      recentResultsList: document.getElementById("recent-results-list"),
      clearResultsBtn: document.getElementById("clear-results-btn"),
      quizStage: document.getElementById("quiz-stage"),
      stageContent: document.getElementById("stage-content"),
      confirmModal: document.getElementById("confirm-modal"),
      modalTitle: document.getElementById("modal-title"),
      modalMessage: document.getElementById("modal-message"),
      modalCancelBtn: document.getElementById("modal-cancel-btn"),
      modalConfirmBtn: document.getElementById("modal-confirm-btn")
    };
  }

  function persistQuizProgress() {
    if (state.stageMode !== "quiz" || !state.selectedTypeKey) {
      return;
    }
    saveInProgress({
      openDeptId: state.openDeptId,
      openCourseId: state.openCourseId,
      openChapterId: state.openChapterId,
      selectedTypeKey: state.selectedTypeKey,
      currentQuestionIndex: state.currentQuestionIndex,
      answers: state.answers,
      locked: state.locked,
      updatedAt: new Date().toISOString()
    });
  }

  function restoreInProgressIfAvailable() {
    var saved = loadInProgress();
    if (!saved || !saved.openDeptId || !saved.openCourseId || !saved.openChapterId || !saved.selectedTypeKey) {
      return false;
    }
    var chapter = findChapter(saved.openDeptId, saved.openCourseId, saved.openChapterId);
    var typeCfg = getTypeConfig(saved.selectedTypeKey);
    var questions = getChapterQuestions(chapter, saved.selectedTypeKey);
    if (!chapter || !typeCfg || !questions.length) {
      clearInProgress();
      return false;
    }

    state.openDeptId = saved.openDeptId;
    state.openCourseId = saved.openCourseId;
    state.openChapterId = saved.openChapterId;
    state.selectedTypeKey = saved.selectedTypeKey;
    state.stageMode = "quiz";
    var idx = typeof saved.currentQuestionIndex === "number" ? saved.currentQuestionIndex : 0;
    state.currentQuestionIndex = Math.max(0, Math.min(idx, questions.length - 1));
    state.answers = saved.answers && typeof saved.answers === "object" ? saved.answers : {};
    state.locked = saved.locked && typeof saved.locked === "object" ? saved.locked : {};
    state.matchingSelectedLeft = null;
    state.matchingRightCache = {};
    state.lastEvaluation = null;
    return true;
  }

  function resetActiveQuizState() {
    state.currentQuestionIndex = 0;
    state.answers = {};
    state.locked = {};
    state.matchingSelectedLeft = null;
    state.matchingRightCache = {};
    state.lastEvaluation = null;
    state.reviewFilter = "all";
    state.isSubmitting = false;
  }

  /* -------------------------------------------------------------------------- */
  /* 6. Navigation Actions (Same-Screen Accordion & Breadcrumbs)                */
  /* -------------------------------------------------------------------------- */

  function toggleDepartment(deptId) {
    if (state.openDeptId === deptId) {
      state.openDeptId = null;
      state.openCourseId = null;
      state.openChapterId = null;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
    } else {
      state.openDeptId = deptId;
      state.openCourseId = null;
      state.openChapterId = null;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
    }
    resetActiveQuizState();
    renderAll();
  }

  function toggleCourse(deptId, courseId) {
    state.openDeptId = deptId;
    if (state.openCourseId === courseId) {
      state.openCourseId = null;
      state.openChapterId = null;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
    } else {
      state.openCourseId = courseId;
      state.openChapterId = null;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
    }
    resetActiveQuizState();
    renderAll();
  }

  function toggleChapter(deptId, courseId, chapterId) {
    state.openDeptId = deptId;
    state.openCourseId = courseId;
    if (state.openChapterId === chapterId) {
      state.openChapterId = null;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
    } else {
      state.openChapterId = chapterId;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
    }
    resetActiveQuizState();
    renderAll();
  }

  function selectQuestionType(deptId, courseId, chapterId, typeKey) {
    state.openDeptId = deptId;
    state.openCourseId = courseId;
    state.openChapterId = chapterId;
    state.selectedTypeKey = typeKey;
    state.stageMode = "preview";
    clearInProgress();
    resetActiveQuizState();
    renderAll();

    // Scroll quiz stage smoothly into view on stacked mobile/tablet viewports
    var stage = document.getElementById("quiz-stage");
    if (stage && typeof global.innerWidth === "number" && global.innerWidth < 960) {
      try {
        stage.scrollIntoView({ behavior: "smooth", block: "start" });
      } catch (e) {
        stage.scrollIntoView();
      }
    }
  }

  function jumpToBreadcrumb(level) {
    if (level === "home") {
      state.openDeptId = null;
      state.openCourseId = null;
      state.openChapterId = null;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
      resetActiveQuizState();
    } else if (level === "dept") {
      state.openCourseId = null;
      state.openChapterId = null;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
      resetActiveQuizState();
    } else if (level === "course") {
      state.openChapterId = null;
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
      resetActiveQuizState();
    } else if (level === "chapter") {
      state.selectedTypeKey = null;
      state.stageMode = "empty";
      clearInProgress();
      resetActiveQuizState();
    } else if (level === "type" && state.selectedTypeKey) {
      state.stageMode = "preview";
      clearInProgress();
      resetActiveQuizState();
    }
    renderAll();
  }

  /* -------------------------------------------------------------------------- */
  /* 7. Renderers: Breadcrumb, Accordion Tree, Recent Results                   */
  /* -------------------------------------------------------------------------- */

  function renderBreadcrumb() {
    var refs = getDomRefs();
    if (!refs.breadcrumbList) return;

    var dept = state.openDeptId ? findDepartment(state.openDeptId) : null;
    var course = dept && state.openCourseId ? findCourse(dept.id, state.openCourseId) : null;
    var chapter = course && state.openChapterId ? findChapter(dept.id, course.id, state.openChapterId) : null;
    var typeCfg = state.selectedTypeKey ? getTypeConfig(state.selectedTypeKey) : null;

    var crumbs = [
      {
        level: "home",
        label: "All Departments",
        current: !dept
      }
    ];

    if (dept) {
      crumbs.push({
        level: "dept",
        label: dept.name,
        current: !course
      });
    }
    if (course) {
      crumbs.push({
        level: "course",
        label: course.code + ": " + course.name,
        current: !chapter
      });
    }
    if (chapter) {
      crumbs.push({
        level: "chapter",
        label: chapter.title,
        current: !typeCfg
      });
    }
    if (typeCfg) {
      crumbs.push({
        level: "type",
        label: typeCfg.label,
        current: true
      });
    }

    var html = crumbs
      .map(function (c, idx) {
        var sep = idx > 0 ? '<span class="crumb-sep" aria-hidden="true">&rsaquo;</span>' : "";
        return (
          sep +
          '<button type="button" class="crumb-btn' +
          (c.current ? " is-current" : "") +
          '" data-crumb-level="' +
          escapeHtml(c.level) +
          '"' +
          (c.current ? ' aria-current="page"' : "") +
          ">" +
          escapeHtml(c.label) +
          "</button>"
        );
      })
      .join("");

    refs.breadcrumbList.innerHTML = html;
  }

  function renderAccordion() {
    var refs = getDomRefs();
    if (!refs.accordionRoot) return;

    var departments = getDepartments();
    if (!departments.length) {
      refs.accordionRoot.innerHTML =
        '<div class="empty-chapter-note">No departments found in data.js. Add departments to window.QUIZ_DATA.departments to get started.</div>';
      return;
    }

    var savedResults = loadResults();

    var html = departments
      .map(function (dept) {
        var isDeptOpen = state.openDeptId === dept.id;
        var courses = Array.isArray(dept.courses) ? dept.courses : [];
        var deptIcon = ICONS[dept.icon] || ICONS.book;
        var courseGroups = groupCoursesByCategory(courses);

        var coursesHtml = "";
        if (!courses.length) {
          coursesHtml = '<div class="empty-chapter-note">No courses available in this department yet.</div>';
        } else {
          coursesHtml = courseGroups
            .map(function (grp) {
              var cardsHtml = grp.courses
                .map(function (course) {
                  var isCourseOpen = isDeptOpen && state.openCourseId === course.id;
                  var chapters = Array.isArray(course.chapters) ? course.chapters : [];

                  var chaptersHtml = "";
                  if (!chapters.length) {
                    chaptersHtml = '<div class="empty-chapter-note">No chapters available for this course yet.</div>';
                  } else {
                    chaptersHtml = chapters
                      .map(function (chapter) {
                        var isChapterOpen = isCourseOpen && state.openChapterId === chapter.id;

                        var typesHtml = QUESTION_TYPES.map(function (typeCfg) {
                          var qList = getChapterQuestions(chapter, typeCfg.key);
                          var count = qList.length;
                          var isActiveType =
                            isChapterOpen && state.selectedTypeKey === typeCfg.key;
                          var bestPct = getBestScoreFor(savedResults, chapter.id, typeCfg.key);
                          var bestBadge =
                            bestPct !== null
                              ? '<span class="type-best">Best: ' + bestPct + "%</span>"
                              : '<span class="type-best">' +
                                (count > 0 ? "Ready to practice" : "No questions yet") +
                                "</span>";

                          return (
                            '<button type="button" class="type-card-btn' +
                            (isActiveType ? " is-active" : "") +
                            '" data-action="select-type" data-dept-id="' +
                            escapeHtml(dept.id) +
                            '" data-course-id="' +
                            escapeHtml(course.id) +
                            '" data-chapter-id="' +
                            escapeHtml(chapter.id) +
                            '" data-type-key="' +
                            escapeHtml(typeCfg.key) +
                            '" aria-pressed="' +
                            (isActiveType ? "true" : "false") +
                            '">' +
                            '<span class="type-card-left">' +
                            '<span class="type-icon">' +
                            (ICONS[typeCfg.icon] || ICONS.list) +
                            "</span>" +
                            "<span>" +
                            '<span class="type-name">' +
                            escapeHtml(typeCfg.label) +
                            "</span>" +
                            bestBadge +
                            "</span>" +
                            "</span>" +
                            '<span class="count-pill">' +
                            count +
                            " Q" +
                            (count === 1 ? "" : "s") +
                            "</span>" +
                            "</button>"
                          );
                        }).join("");

                        return (
                          '<div class="chapter-card' +
                          (isChapterOpen ? " is-open" : "") +
                          '">' +
                          '<button type="button" class="chapter-trigger" data-action="toggle-chapter" data-dept-id="' +
                          escapeHtml(dept.id) +
                          '" data-course-id="' +
                          escapeHtml(course.id) +
                          '" data-chapter-id="' +
                          escapeHtml(chapter.id) +
                          '" aria-expanded="' +
                          (isChapterOpen ? "true" : "false") +
                          '">' +
                          "<div>" +
                          '<span class="chapter-title">' +
                          escapeHtml(chapter.title) +
                          "</span>" +
                          '<span class="chapter-sub">' +
                          escapeHtml(chapter.description || "Select a question type below") +
                          "</span>" +
                          "</div>" +
                          ICONS.chevron +
                          "</button>" +
                          '<div class="accordion-body">' +
                          '<div class="accordion-inner">' +
                          '<div class="types-wrap" role="group" aria-label="Question types for ' +
                          escapeHtml(chapter.title) +
                          '">' +
                          typesHtml +
                          "</div>" +
                          "</div>" +
                          "</div>" +
                          "</div>"
                        );
                      })
                      .join("");
                  }

                  return (
                    '<div class="course-card' +
                    (isCourseOpen ? " is-open" : "") +
                    '">' +
                    '<button type="button" class="course-trigger" data-action="toggle-course" data-dept-id="' +
                    escapeHtml(dept.id) +
                    '" data-course-id="' +
                    escapeHtml(course.id) +
                    '" aria-expanded="' +
                    (isCourseOpen ? "true" : "false") +
                    '">' +
                    '<div class="course-trigger-left">' +
                    '<span class="course-code-badge">' +
                    escapeHtml(course.code || "COURSE") +
                    "</span>" +
                    "<div>" +
                    '<span class="course-title">' +
                    escapeHtml(course.name) +
                    "</span>" +
                    '<span class="course-sub">' +
                    chapters.length +
                    " chapter" +
                    (chapters.length === 1 ? "" : "s") +
                    "</span>" +
                    "</div>" +
                    "</div>" +
                    ICONS.chevron +
                    "</button>" +
                    '<div class="accordion-body">' +
                    '<div class="accordion-inner">' +
                    '<div class="chapters-wrap">' +
                    chaptersHtml +
                    "</div>" +
                    "</div>" +
                    "</div>" +
                    "</div>"
                  );
                })
                .join("");

              return (
                '<div class="course-category-label">' +
                escapeHtml(grp.category) +
                "</div>" +
                cardsHtml
              );
            })
            .join("");
        }

        return (
          '<article class="dept-card' +
          (isDeptOpen ? " is-open" : "") +
          '">' +
          '<button type="button" class="dept-trigger" data-action="toggle-dept" data-dept-id="' +
          escapeHtml(dept.id) +
          '" aria-expanded="' +
          (isDeptOpen ? "true" : "false") +
          '">' +
          '<div class="dept-trigger-left">' +
          '<div class="dept-icon-box">' +
          deptIcon +
          "</div>" +
          '<div class="dept-meta">' +
          '<h3 class="dept-title">' +
          escapeHtml(dept.name) +
          "</h3>" +
          '<p class="dept-sub">' +
          courses.length +
          " course" +
          (courses.length === 1 ? "" : "s") +
          " &middot; " +
          escapeHtml(dept.description || "") +
          "</p>" +
          "</div>" +
          "</div>" +
          ICONS.chevron +
          "</button>" +
          '<div class="accordion-body">' +
          '<div class="accordion-inner">' +
          '<div class="courses-wrap">' +
          coursesHtml +
          "</div>" +
          "</div>" +
          "</div>" +
          "</article>"
        );
      })
      .join("");

    refs.accordionRoot.innerHTML = html;
  }

  function renderRecentResults() {
    var refs = getDomRefs();
    if (!refs.recentResultsList || !refs.recentCountBadge) return;

    var results = loadResults();
    refs.recentCountBadge.textContent = String(results.length);
    if (refs.clearResultsBtn) {
      refs.clearResultsBtn.disabled = results.length === 0;
    }

    if (!results.length) {
      refs.recentResultsList.innerHTML =
        '<p class="recent-empty">No completed quizzes yet. Your saved scores will appear here automatically.</p>';
      return;
    }

    var html = results
      .slice(0, 6)
      .map(function (r) {
        var dateLabel = "";
        try {
          dateLabel = new Date(r.date).toLocaleDateString(undefined, {
            month: "short",
            day: "numeric"
          });
        } catch (e) {
          dateLabel = "";
        }
        return (
          '<div class="recent-row">' +
          '<div class="recent-row-main">' +
          '<p class="recent-title">' +
          escapeHtml(r.chapterTitle || "Chapter") +
          " &middot; " +
          escapeHtml(r.typeLabel || "") +
          "</p>" +
          '<p class="recent-meta">' +
          escapeHtml((r.courseCode ? r.courseCode + " - " : "") + (r.departmentName || "")) +
          (dateLabel ? " &middot; " + escapeHtml(dateLabel) : "") +
          "</p>" +
          "</div>" +
          '<span class="recent-score-pill">' +
          escapeHtml(String(r.correct)) +
          "/" +
          escapeHtml(String(r.total)) +
          " (" +
          escapeHtml(String(r.percentage)) +
          "%)" +
          "</span>" +
          "</div>"
        );
      })
      .join("");

    refs.recentResultsList.innerHTML = html;
  }

  /* -------------------------------------------------------------------------- */
  /* 8. Stage Renderers (Empty, Preview, Quiz, Results, Review)                 */
  /* -------------------------------------------------------------------------- */

  function renderStageEmpty(refs) {
    var dept = state.openDeptId ? findDepartment(state.openDeptId) : null;
    var course = dept && state.openCourseId ? findCourse(dept.id, state.openCourseId) : null;
    var chapter = course && state.openChapterId ? findChapter(dept.id, course.id, state.openChapterId) : null;

    var title = "Select a Question Type to Begin";
    var hint =
      "Expand a Department on the left, open a Course and Chapter, then pick one of the five separated question types to launch your quiz right here.";

    if (chapter) {
      title = chapter.title;
      hint =
        "Choose one of the 5 separated question types under \"" +
        chapter.title +
        "\" (Multiple Choice, True or False, Matching, Fill in the Blank, or Short Answer).";
    } else if (course) {
      title = course.code + ": " + course.name;
      hint = "Select a chapter under this course to reveal its five question-type practice sets.";
    } else if (dept) {
      title = dept.name;
      hint = "Select a course inside " + dept.name + " to browse its chapters.";
    }

    refs.stageContent.innerHTML =
      '<div class="stage-empty">' +
      '<div class="hero-badge">' +
      ICONS.hero +
      "</div>" +
      '<h2 class="stage-title">' +
      escapeHtml(title) +
      "</h2>" +
      '<p class="stage-desc">' +
      escapeHtml(hint) +
      "</p>" +
      "</div>";
  }

  function renderStagePreview(refs, dept, course, chapter, typeCfg, questions) {
    var best = getBestScoreFor(loadResults(), chapter.id, typeCfg.key);
    var hasQuestions = questions.length > 0;

    refs.stageContent.innerHTML =
      '<div class="stage-preview">' +
      '<span class="course-code-badge">' +
      escapeHtml(course.code + " / " + dept.name) +
      "</span>" +
      '<h2 class="stage-title">' +
      escapeHtml(chapter.title + " - " + typeCfg.label) +
      "</h2>" +
      '<p class="stage-desc">' +
      escapeHtml(typeCfg.description) +
      " " +
      escapeHtml(chapter.description || "") +
      "</p>" +
      '<div class="stats-row">' +
      '<div class="stat-box">' +
      '<span class="stat-label">Questions</span>' +
      '<span class="stat-value">' +
      questions.length +
      "</span>" +
      "</div>" +
      '<div class="stat-box">' +
      '<span class="stat-label">Question Format</span>' +
      '<span class="stat-value">' +
      escapeHtml(typeCfg.shortLabel) +
      "</span>" +
      "</div>" +
      '<div class="stat-box">' +
      '<span class="stat-label">Best Score</span>' +
      '<span class="stat-value">' +
      (best !== null ? best + "%" : "No attempts") +
      "</span>" +
      "</div>" +
      "</div>" +
      (hasQuestions
        ? '<div class="result-actions-row">' +
          '<button type="button" class="btn btn-gold" data-action="start-quiz">Start Quiz (' +
          questions.length +
          " Questions)</button>" +
          '<button type="button" class="btn btn-secondary" data-action="back-to-chapters">Back to Chapters</button>' +
          "</div>"
        : '<div class="empty-chapter-note">This chapter does not have any ' +
          escapeHtml(typeCfg.label) +
          " questions yet. Select another question type on the left or add questions in data.js.</div>") +
      "</div>";
  }

  function renderQuestionBody(typeCfg, question, userAnswer, isLocked) {
    var evalResult = isLocked ? evaluateQuestion(typeCfg.key, question, userAnswer) : null;

    switch (typeCfg.key) {
      case "multipleChoice": {
        var options = Array.isArray(question.options) ? question.options : [];
        if (!options.length) {
          return '<div class="empty-chapter-note">No options configured for this question.</div>';
        }
        var letters = ["A", "B", "C", "D", "E", "F"];
        return (
          '<div class="options-stack" role="radiogroup" aria-label="Answer choices">' +
          options
            .map(function (optText, idx) {
              var isSelected = userAnswer === idx;
              var cls = "option-btn";
              if (isLocked) {
                if (idx === question.answerIndex) {
                  cls += " is-correct";
                } else if (isSelected && idx !== question.answerIndex) {
                  cls += " is-incorrect";
                }
              } else if (isSelected) {
                cls += " is-selected";
              }
              var marker = "";
              if (isLocked && idx === question.answerIndex) {
                marker = '<span aria-hidden="true">&#10003;</span>';
              } else if (isLocked && isSelected && idx !== question.answerIndex) {
                marker = '<span aria-hidden="true">&#10007;</span>';
              }
              return (
                '<button type="button" class="' +
                cls +
                '" data-action="select-mc" data-option-index="' +
                idx +
                '"' +
                (isLocked ? " disabled" : "") +
                ' aria-checked="' +
                (isSelected ? "true" : "false") +
                '" role="radio">' +
                '<span class="option-letter">' +
                (letters[idx] || idx + 1) +
                "</span>" +
                '<span class="option-text">' +
                escapeHtml(optText) +
                "</span>" +
                marker +
                "</button>"
              );
            })
            .join("") +
          "</div>"
        );
      }

      case "trueFalse": {
        var tfChoices = [
          { label: "True", value: true, tag: "T" },
          { label: "False", value: false, tag: "F" }
        ];
        return (
          '<div class="options-row-2" role="radiogroup" aria-label="True or False choices">' +
          tfChoices
            .map(function (choice) {
              var isSelected = userAnswer === choice.value;
              var cls = "option-btn";
              if (isLocked) {
                if (choice.value === question.answer) {
                  cls += " is-correct";
                } else if (isSelected && choice.value !== question.answer) {
                  cls += " is-incorrect";
                }
              } else if (isSelected) {
                cls += " is-selected";
              }
              var marker = "";
              if (isLocked && choice.value === question.answer) {
                marker = '<span aria-hidden="true">&#10003;</span>';
              } else if (isLocked && isSelected && choice.value !== question.answer) {
                marker = '<span aria-hidden="true">&#10007;</span>';
              }
              return (
                '<button type="button" class="' +
                cls +
                '" data-action="select-tf" data-tf-value="' +
                (choice.value ? "true" : "false") +
                '"' +
                (isLocked ? " disabled" : "") +
                ' aria-checked="' +
                (isSelected ? "true" : "false") +
                '" role="radio">' +
                '<span class="option-letter">' +
                choice.tag +
                "</span>" +
                '<span class="option-text">' +
                choice.label +
                "</span>" +
                marker +
                "</button>"
              );
            })
            .join("") +
          "</div>"
        );
      }

      case "matching": {
        var pairs = Array.isArray(question.pairs) ? question.pairs : [];
        if (!pairs.length) {
          return '<div class="empty-chapter-note">No matching pairs configured for this question.</div>';
        }
        if (!state.matchingRightCache[question.id]) {
          state.matchingRightCache[question.id] = buildShuffledRightItems(question);
        }
        var rightItems = state.matchingRightCache[question.id];
        var currentMap = userAnswer && typeof userAnswer === "object" ? userAnswer : {};

        // Build reverse lookup: rightLabel -> leftLabel
        var rightToLeft = {};
        pairs.forEach(function (p) {
          if (currentMap[p.left]) {
            rightToLeft[currentMap[p.left]] = p.left;
          }
        });

        var leftHtml = pairs
          .map(function (p, idx) {
            var isActive = !isLocked && state.matchingSelectedLeft === p.left;
            var pairedVal = currentMap[p.left] || "";
            var cls = "match-item-btn";
            if (isActive) cls += " is-active";
            else if (pairedVal) cls += " is-paired";

            return (
              '<button type="button" class="' +
              cls +
              '" data-action="match-left" data-left-key="' +
              escapeHtml(p.left) +
              '"' +
              (isLocked ? " disabled" : "") +
              ">" +
              "<span>" +
              (idx + 1) +
              ". " +
              escapeHtml(p.left) +
              "</span>" +
              (pairedVal
                ? '<span class="pair-tag">&#8594; ' + escapeHtml(pairedVal) + "</span>"
                : "") +
              "</button>"
            );
          })
          .join("");

        var rightHtml = rightItems
          .map(function (rLabel) {
            var ownerLeft = rightToLeft[rLabel];
            var cls = "match-item-btn" + (ownerLeft ? " is-paired" : "");
            return (
              '<button type="button" class="' +
              cls +
              '" data-action="match-right" data-right-val="' +
              escapeHtml(rLabel) +
              '"' +
              (isLocked ? " disabled" : "") +
              ">" +
              "<span>" +
              escapeHtml(rLabel) +
              "</span>" +
              (ownerLeft ? '<span class="pair-tag">Paired</span>' : "") +
              "</button>"
            );
          })
          .join("");

        var mobileSelectsHtml = pairs
          .map(function (p) {
            var selectedVal = currentMap[p.left] || "";
            var optsHtml =
              '<option value="">-- Choose match --</option>' +
              rightItems
                .map(function (rLabel) {
                  return (
                    '<option value="' +
                    escapeHtml(rLabel) +
                    '"' +
                    (selectedVal === rLabel ? " selected" : "") +
                    ">" +
                    escapeHtml(rLabel) +
                    "</option>"
                  );
                })
                .join("");

            return (
              '<label class="match-select-row">' +
              "<span>" +
              escapeHtml(p.left) +
              "</span>" +
              '<select data-action="match-select" data-left-key="' +
              escapeHtml(p.left) +
              '"' +
              (isLocked ? " disabled" : "") +
              ">" +
              optsHtml +
              "</select>" +
              "</label>"
            );
          })
          .join("");

        var summaryChips = pairs
          .map(function (p) {
            var val = currentMap[p.left];
            if (!val) return "";
            var statusPrefix = "";
            if (isLocked) {
              statusPrefix = normalizeText(val) === normalizeText(p.right) ? "&#10003; " : "&#10007; ";
            }
            return (
              '<span class="paired-chip">' +
              statusPrefix +
              escapeHtml(p.left) +
              " &rarr; " +
              escapeHtml(val) +
              "</span>"
            );
          })
          .filter(Boolean)
          .join("");

        return (
          '<p class="matching-helper">' +
          (isLocked
            ? "Answer locked. Review your pairings below."
            : state.matchingSelectedLeft
            ? 'Selected "' +
              escapeHtml(state.matchingSelectedLeft) +
              '". Now click its match in Column B.'
            : "Click an item in Column A, then click its corresponding match in Column B.") +
          "</p>" +
          '<div class="matching-columns">' +
          '<div class="matching-col"><div class="matching-col-title">Column A</div>' +
          leftHtml +
          "</div>" +
          '<div class="matching-col"><div class="matching-col-title">Column B</div>' +
          rightHtml +
          "</div>" +
          "</div>" +
          '<div class="matching-mobile-selects">' +
          mobileSelectsHtml +
          "</div>" +
          (summaryChips ? '<div class="paired-summary">' + summaryChips + "</div>" : "")
        );
      }

      case "fillBlank": {
        var val = typeof userAnswer === "string" ? userAnswer : "";
        return (
          '<div>' +
          '<label class="stat-label" for="fill-blank-input">Your Answer (case-insensitive)</label>' +
          '<input id="fill-blank-input" type="text" class="text-answer-input" data-action="input-text" value="' +
          escapeHtml(val) +
          '" placeholder="Type the missing word or phrase..." autocomplete="off"' +
          (isLocked ? " disabled" : "") +
          " />" +
          "</div>"
        );
      }

      case "shortAnswer": {
        var textVal = typeof userAnswer === "string" ? userAnswer : "";
        return (
          '<div>' +
          '<label class="stat-label" for="short-answer-input">Your Short Response</label>' +
          '<textarea id="short-answer-input" class="text-answer-area" data-action="input-text" placeholder="Write a concise academic answer covering the key concepts..."' +
          (isLocked ? " disabled" : "") +
          ">" +
          escapeHtml(textVal) +
          "</textarea>" +
          "</div>"
        );
      }

      default:
        return "";
    }
  }

  function renderFeedbackBanner(typeCfg, question, userAnswer) {
    var evalResult = evaluateQuestion(typeCfg.key, question, userAnswer);
    var cls = evalResult.isCorrect ? "is-correct" : "is-incorrect";
    var markerHtml = evalResult.isCorrect
      ? '<span class="mark-badge is-correct" aria-hidden="true">&#10003;</span> Correct'
      : '<span class="mark-badge is-incorrect" aria-hidden="true">&#10007;</span> Incorrect';

    var correctDisplay = formatCorrectAnswer(typeCfg.key, question);
    var extraLine = "";
    if (!evalResult.isCorrect || typeCfg.key === "shortAnswer") {
      extraLine =
        '<p class="feedback-explanation"><strong>' +
        (typeCfg.key === "shortAnswer" ? "Model Answer: " : "Correct Answer: ") +
        "</strong>" +
        escapeHtml(correctDisplay) +
        "</p>";
    }

    var explanationLine = question.explanation
      ? '<p class="feedback-explanation">' + escapeHtml(question.explanation) + "</p>"
      : "";

    return (
      '<div class="feedback-banner ' +
      cls +
      '" role="status" aria-live="polite">' +
      '<div class="feedback-head">' +
      markerHtml +
      "</div>" +
      extraLine +
      explanationLine +
      "</div>"
    );
  }

  function renderStageQuiz(refs, dept, course, chapter, typeCfg, questions) {
    if (!questions.length) {
      renderStagePreview(refs, dept, course, chapter, typeCfg, questions);
      return;
    }

    if (state.currentQuestionIndex >= questions.length) {
      state.currentQuestionIndex = questions.length - 1;
    }
    var idx = state.currentQuestionIndex;
    var q = questions[idx];
    var userAnswer = state.answers[q.id];
    var isLocked = Boolean(state.locked[q.id]);
    var hasAnswer = isAnswerProvided(typeCfg.key, q, userAnswer);

    var answeredCount = 0;
    questions.forEach(function (item) {
      if (isAnswerProvided(typeCfg.key, item, state.answers[item.id])) {
        answeredCount++;
      }
    });

    var progressPct = Math.round(((idx + 1) / questions.length) * 100);

    var navPillsHtml = questions
      .map(function (item, qIdx) {
        var pillAns = state.answers[item.id];
        var pillHas = isAnswerProvided(typeCfg.key, item, pillAns);
        var pillLocked = Boolean(state.locked[item.id]);
        var cls = "q-nav-pill";
        if (qIdx === idx) cls += " is-current";
        if (pillLocked) {
          var ev = evaluateQuestion(typeCfg.key, item, pillAns);
          cls += ev.isCorrect ? " is-locked-correct" : " is-locked-wrong";
        } else if (pillHas) {
          cls += " is-answered";
        }
        return (
          '<button type="button" class="' +
          cls +
          '" data-action="jump-question" data-q-index="' +
          qIdx +
          '" aria-label="Go to question ' +
          (qIdx + 1) +
          '">' +
          (qIdx + 1) +
          "</button>"
        );
      })
      .join("");

    refs.stageContent.innerHTML =
      '<div>' +
      '<div class="quiz-top-meta">' +
      '<div>' +
      '<div class="quiz-counter">Question ' +
      (idx + 1) +
      " of " +
      questions.length +
      "</div>" +
      '<span class="stat-label">' +
      escapeHtml(chapter.title + " - " + typeCfg.label) +
      " &middot; " +
      answeredCount +
      "/" +
      questions.length +
      " answered</span>" +
      "</div>" +
      '<button type="button" class="btn btn-secondary btn-sm" data-action="back-to-chapters">Exit Quiz</button>' +
      "</div>" +
      '<div class="progress-track" aria-hidden="true">' +
      '<div class="progress-fill" style="width: ' +
      progressPct +
      '%"></div>' +
      "</div>" +
      '<div class="q-nav-grid" aria-label="Question navigator">' +
      navPillsHtml +
      "</div>" +
      '<h2 class="question-prompt">' +
      escapeHtml(q.prompt) +
      "</h2>" +
      renderQuestionBody(typeCfg, q, userAnswer, isLocked) +
      (isLocked ? renderFeedbackBanner(typeCfg, q, userAnswer) : "") +
      '<div class="quiz-footer-actions">' +
      '<div class="quiz-nav-pair">' +
      '<button type="button" class="btn btn-secondary" data-action="prev-question"' +
      (idx === 0 ? " disabled" : "") +
      ">Previous</button>" +
      '<button type="button" class="btn btn-secondary" data-action="next-question"' +
      (idx === questions.length - 1 ? " disabled" : "") +
      ">Next</button>" +
      "</div>" +
      '<div class="quiz-nav-pair">' +
      (!isLocked
        ? '<button type="button" class="btn btn-primary" data-action="check-answer"' +
          (hasAnswer ? "" : " disabled") +
          ">Check Answer</button>"
        : "") +
      '<button type="button" class="btn btn-gold" data-action="request-submit">Submit Answers</button>' +
      "</div>" +
      "</div>" +
      "</div>";
  }

  function renderStageResults(refs, dept, course, chapter, typeCfg) {
    var ev = state.lastEvaluation;
    if (!ev) {
      state.stageMode = "preview";
      renderStage(refs);
      return;
    }

    refs.stageContent.innerHTML =
      '<div>' +
      '<span class="course-code-badge">' +
      escapeHtml(course.code + " - " + chapter.title + " - " + typeCfg.label) +
      "</span>" +
      '<div class="result-score-hero">' +
      '<div class="score-circle" aria-label="Score percentage">' +
      ev.percentage +
      "%" +
      "</div>" +
      '<div class="result-summary">' +
      "<h2>" +
      ev.correct +
      " out of " +
      ev.total +
      " Correct</h2>" +
      "<p>" +
      escapeHtml(getPerformanceMessage(ev.percentage)) +
      "</p>" +
      "</div>" +
      "</div>" +
      '<div class="stats-row">' +
      '<div class="stat-box"><span class="stat-label">Correct</span><span class="stat-value">&#10003; ' +
      ev.correct +
      "</span></div>" +
      '<div class="stat-box"><span class="stat-label">Incorrect</span><span class="stat-value">&#10007; ' +
      ev.incorrect +
      "</span></div>" +
      '<div class="stat-box"><span class="stat-label">Accuracy</span><span class="stat-value">' +
      ev.percentage +
      "%</span></div>" +
      "</div>" +
      '<div class="result-actions-row">' +
      '<button type="button" class="btn btn-primary" data-action="open-review">Review Answers</button>' +
      '<button type="button" class="btn btn-gold" data-action="retry-quiz">Retry</button>' +
      '<button type="button" class="btn btn-secondary" data-action="back-to-chapters">Back to Chapters</button>' +
      "</div>" +
      "</div>";
  }

  function renderStageReview(refs, dept, course, chapter, typeCfg) {
    var ev = state.lastEvaluation;
    if (!ev) {
      state.stageMode = "preview";
      renderStage(refs);
      return;
    }

    var filter = state.reviewFilter || "all";
    var filteredItems = ev.items.filter(function (entry) {
      if (filter === "correct") return entry.evaluation.isCorrect;
      if (filter === "incorrect") return !entry.evaluation.isCorrect;
      return true;
    });

    var listHtml = filteredItems.length
      ? filteredItems
          .map(function (entry) {
            var q = entry.question;
            var ok = entry.evaluation.isCorrect;
            var cls = ok ? "is-correct" : "is-incorrect";
            var badge = ok
              ? '<span class="mark-badge is-correct" aria-hidden="true">&#10003;</span> Correct'
              : '<span class="mark-badge is-incorrect" aria-hidden="true">&#10007;</span> Incorrect';

            return (
              '<article class="review-item ' +
              cls +
              '">' +
              '<div class="review-item-head">' +
              '<span class="stat-label">Question ' +
              (entry.index + 1) +
              "</span>" +
              '<span class="review-mark">' +
              badge +
              "</span>" +
              "</div>" +
              '<h3 class="review-prompt">' +
              escapeHtml(q.prompt) +
              "</h3>" +
              '<div class="review-answer-grid">' +
              '<div class="review-answer-line"><strong>Your Answer: </strong>' +
              escapeHtml(formatUserAnswer(typeCfg.key, q, entry.userAnswer)) +
              "</div>" +
              '<div class="review-answer-line"><strong>' +
              (typeCfg.key === "shortAnswer" ? "Model Answer: " : "Correct Answer: ") +
              "</strong>" +
              escapeHtml(formatCorrectAnswer(typeCfg.key, q)) +
              "</div>" +
              (q.explanation
                ? '<div class="review-answer-line"><strong>Explanation: </strong>' +
                  escapeHtml(q.explanation) +
                  "</div>"
                : "") +
              "</div>" +
              "</article>"
            );
          })
          .join("")
      : '<div class="empty-chapter-note">No questions match this filter.</div>';

    refs.stageContent.innerHTML =
      '<div>' +
      '<div class="quiz-top-meta">' +
      '<div>' +
      '<h2 class="stage-title" style="font-size:1.25rem;margin-bottom:2px;">Answer Review &middot; ' +
      ev.correct +
      "/" +
      ev.total +
      " (" +
      ev.percentage +
      "%)</h2>" +
      '<span class="stat-label">' +
      escapeHtml(course.code + " - " + chapter.title + " - " + typeCfg.label) +
      "</span>" +
      "</div>" +
      '<div class="quiz-nav-pair">' +
      '<button type="button" class="btn btn-gold btn-sm" data-action="retry-quiz">Retry</button>' +
      '<button type="button" class="btn btn-secondary btn-sm" data-action="back-to-chapters">Back to Chapters</button>' +
      "</div>" +
      "</div>" +
      '<div class="filter-tabs" role="tablist" aria-label="Filter reviewed questions">' +
      '<button type="button" class="filter-tab' +
      (filter === "all" ? " is-active" : "") +
      '" data-action="set-filter" data-filter="all">All (' +
      ev.total +
      ")</button>" +
      '<button type="button" class="filter-tab' +
      (filter === "correct" ? " is-active" : "") +
      '" data-action="set-filter" data-filter="correct">&#10003; Correct (' +
      ev.correct +
      ")</button>" +
      '<button type="button" class="filter-tab' +
      (filter === "incorrect" ? " is-active" : "") +
      '" data-action="set-filter" data-filter="incorrect">&#10007; Incorrect (' +
      ev.incorrect +
      ")</button>" +
      "</div>" +
      '<div class="review-list">' +
      listHtml +
      "</div>" +
      "</div>";
  }

  function renderStage() {
    var refs = getDomRefs();
    if (!refs.stageContent) return;

    var dept = state.openDeptId ? findDepartment(state.openDeptId) : null;
    var course = dept && state.openCourseId ? findCourse(dept.id, state.openCourseId) : null;
    var chapter = course && state.openChapterId ? findChapter(dept.id, course.id, state.openChapterId) : null;
    var typeCfg = state.selectedTypeKey ? getTypeConfig(state.selectedTypeKey) : null;

    if (!dept || !course || !chapter || !typeCfg || state.stageMode === "empty") {
      renderStageEmpty(refs);
      return;
    }

    var questions = getChapterQuestions(chapter, typeCfg.key);

    if (state.stageMode === "preview") {
      renderStagePreview(refs, dept, course, chapter, typeCfg, questions);
    } else if (state.stageMode === "quiz") {
      renderStageQuiz(refs, dept, course, chapter, typeCfg, questions);
    } else if (state.stageMode === "results") {
      renderStageResults(refs, dept, course, chapter, typeCfg);
    } else if (state.stageMode === "review") {
      renderStageReview(refs, dept, course, chapter, typeCfg);
    } else {
      renderStageEmpty(refs);
    }
  }

  function renderAll() {
    renderBreadcrumb();
    renderAccordion();
    renderRecentResults();
    renderStage();
  }

  /* -------------------------------------------------------------------------- */
  /* 9. Quiz Flow Actions & Modal                                               */
  /* -------------------------------------------------------------------------- */

  function openConfirmModal(title, message, confirmLabel, onConfirm) {
    var refs = getDomRefs();
    if (!refs.confirmModal) {
      if (onConfirm) onConfirm();
      return;
    }
    lastFocusedBeforeModal = document.activeElement;
    modalActionCallback = onConfirm;
    refs.modalTitle.textContent = title;
    refs.modalMessage.textContent = message;
    refs.modalConfirmBtn.textContent = confirmLabel || "Confirm";
    refs.confirmModal.hidden = false;
    refs.modalConfirmBtn.focus();
  }

  function closeConfirmModal() {
    var refs = getDomRefs();
    if (!refs.confirmModal) return;
    refs.confirmModal.hidden = true;
    modalActionCallback = null;
    if (lastFocusedBeforeModal && typeof lastFocusedBeforeModal.focus === "function") {
      lastFocusedBeforeModal.focus();
    }
  }

  function getActiveQuizContext() {
    var dept = state.openDeptId ? findDepartment(state.openDeptId) : null;
    var course = dept && state.openCourseId ? findCourse(dept.id, state.openCourseId) : null;
    var chapter = course && state.openChapterId ? findChapter(dept.id, course.id, state.openChapterId) : null;
    var typeCfg = state.selectedTypeKey ? getTypeConfig(state.selectedTypeKey) : null;
    var questions = chapter && typeCfg ? getChapterQuestions(chapter, typeCfg.key) : [];
    return { dept: dept, course: course, chapter: chapter, typeCfg: typeCfg, questions: questions };
  }

  function finalizeQuizSubmission() {
    if (state.isSubmitting) return;
    state.isSubmitting = true;

    var ctx = getActiveQuizContext();
    if (!ctx.chapter || !ctx.typeCfg || !ctx.questions.length) {
      state.isSubmitting = false;
      return;
    }

    var ev = evaluateQuiz(ctx.typeCfg.key, ctx.questions, state.answers);
    state.lastEvaluation = ev;
    state.stageMode = "results";
    state.reviewFilter = "all";

    saveResult({
      id: "res-" + Date.now(),
      date: new Date().toISOString(),
      departmentId: ctx.dept.id,
      departmentName: ctx.dept.name,
      courseId: ctx.course.id,
      courseCode: ctx.course.code,
      courseName: ctx.course.name,
      chapterId: ctx.chapter.id,
      chapterTitle: ctx.chapter.title,
      typeKey: ctx.typeCfg.key,
      typeLabel: ctx.typeCfg.label,
      correct: ev.correct,
      total: ev.total,
      percentage: ev.percentage,
      answers: state.answers
    });

    clearInProgress();
    state.isSubmitting = false;
    renderAll();
  }

  function requestQuizSubmission() {
    var ctx = getActiveQuizContext();
    if (!ctx.questions.length || !ctx.typeCfg) return;

    var unansweredCount = 0;
    ctx.questions.forEach(function (q) {
      if (!isAnswerProvided(ctx.typeCfg.key, q, state.answers[q.id])) {
        unansweredCount++;
      }
    });

    if (unansweredCount > 0) {
      openConfirmModal(
        "Submit with Unanswered Questions?",
        "You still have " +
          unansweredCount +
          " unanswered question" +
          (unansweredCount === 1 ? "" : "s") +
          ". Unanswered questions will be scored as incorrect.",
        "Submit Anyway",
        finalizeQuizSubmission
      );
    } else {
      finalizeQuizSubmission();
    }
  }

  function handleCheckAnswer() {
    var ctx = getActiveQuizContext();
    var q = ctx.questions[state.currentQuestionIndex];
    if (!q || !ctx.typeCfg) return;
    if (!isAnswerProvided(ctx.typeCfg.key, q, state.answers[q.id])) return;
    state.locked[q.id] = true;
    state.matchingSelectedLeft = null;
    persistQuizProgress();
    renderStage();
  }

  function handleMatchingPair(leftKey, rightVal) {
    var ctx = getActiveQuizContext();
    var q = ctx.questions[state.currentQuestionIndex];
    if (!q || state.locked[q.id]) return;

    var currentMap =
      state.answers[q.id] && typeof state.answers[q.id] === "object"
        ? Object.assign({}, state.answers[q.id])
        : {};

    // Prevent two left items sharing the same right value
    Object.keys(currentMap).forEach(function (k) {
      if (currentMap[k] === rightVal && k !== leftKey) {
        delete currentMap[k];
      }
    });

    if (rightVal) {
      currentMap[leftKey] = rightVal;
    } else {
      delete currentMap[leftKey];
    }

    state.answers[q.id] = currentMap;
    state.matchingSelectedLeft = null;
    persistQuizProgress();
    renderStage();
  }

  function syncQuizFooterState() {
    var ctx = getActiveQuizContext();
    var q = ctx.questions[state.currentQuestionIndex];
    if (!q || !ctx.typeCfg) return;
    var hasAnswer = isAnswerProvided(ctx.typeCfg.key, q, state.answers[q.id]);
    var checkBtn = document.querySelector('[data-action="check-answer"]');
    if (checkBtn) {
      checkBtn.disabled = !hasAnswer;
    }
    var navPill = document.querySelector('[data-action="jump-question"][data-q-index="' + state.currentQuestionIndex + '"]');
    if (navPill && !state.locked[q.id]) {
      if (hasAnswer) navPill.classList.add("is-answered");
      else navPill.classList.remove("is-answered");
    }
  }

  /* -------------------------------------------------------------------------- */
  /* 10. Delegated Event Listeners & Initialization                             */
  /* -------------------------------------------------------------------------- */

  function bindEvents() {
    var refs = getDomRefs();

    if (refs.breadcrumbList) {
      refs.breadcrumbList.addEventListener("click", function (e) {
        var btn = e.target.closest("[data-crumb-level]");
        if (!btn) return;
        jumpToBreadcrumb(btn.getAttribute("data-crumb-level"));
      });
    }

    if (refs.accordionRoot) {
      refs.accordionRoot.addEventListener("click", function (e) {
        var el = e.target.closest("[data-action]");
        if (!el) return;
        var action = el.getAttribute("data-action");
        var deptId = el.getAttribute("data-dept-id");
        var courseId = el.getAttribute("data-course-id");
        var chapterId = el.getAttribute("data-chapter-id");
        var typeKey = el.getAttribute("data-type-key");

        if (action === "toggle-dept") toggleDepartment(deptId);
        else if (action === "toggle-course") toggleCourse(deptId, courseId);
        else if (action === "toggle-chapter") toggleChapter(deptId, courseId, chapterId);
        else if (action === "select-type") selectQuestionType(deptId, courseId, chapterId, typeKey);
      });
    }

    if (refs.stageContent) {
      refs.stageContent.addEventListener("click", function (e) {
        var el = e.target.closest("[data-action]");
        if (!el) return;
        var action = el.getAttribute("data-action");
        var ctx = getActiveQuizContext();
        var q = ctx.questions[state.currentQuestionIndex];

        if (action === "start-quiz" || action === "retry-quiz") {
          if (!ctx.questions.length) return;
          resetActiveQuizState();
          state.stageMode = "quiz";
          persistQuizProgress();
          renderAll();
        } else if (action === "back-to-chapters") {
          state.selectedTypeKey = null;
          state.stageMode = "empty";
          clearInProgress();
          resetActiveQuizState();
          renderAll();
        } else if (action === "select-mc" && q && !state.locked[q.id]) {
          state.answers[q.id] = Number(el.getAttribute("data-option-index"));
          persistQuizProgress();
          renderStage();
        } else if (action === "select-tf" && q && !state.locked[q.id]) {
          state.answers[q.id] = el.getAttribute("data-tf-value") === "true";
          persistQuizProgress();
          renderStage();
        } else if (action === "match-left" && q && !state.locked[q.id]) {
          var leftKey = el.getAttribute("data-left-key");
          state.matchingSelectedLeft = state.matchingSelectedLeft === leftKey ? null : leftKey;
          renderStage();
        } else if (action === "match-right" && q && !state.locked[q.id]) {
          var rightVal = el.getAttribute("data-right-val");
          if (state.matchingSelectedLeft) {
            handleMatchingPair(state.matchingSelectedLeft, rightVal);
          }
        } else if (action === "prev-question") {
          if (state.currentQuestionIndex > 0) {
            state.currentQuestionIndex--;
            state.matchingSelectedLeft = null;
            persistQuizProgress();
            renderStage();
          }
        } else if (action === "next-question") {
          if (state.currentQuestionIndex < ctx.questions.length - 1) {
            state.currentQuestionIndex++;
            state.matchingSelectedLeft = null;
            persistQuizProgress();
            renderStage();
          }
        } else if (action === "jump-question") {
          var targetIdx = Number(el.getAttribute("data-q-index"));
          if (!isNaN(targetIdx) && targetIdx >= 0 && targetIdx < ctx.questions.length) {
            state.currentQuestionIndex = targetIdx;
            state.matchingSelectedLeft = null;
            persistQuizProgress();
            renderStage();
          }
        } else if (action === "check-answer") {
          handleCheckAnswer();
        } else if (action === "request-submit") {
          requestQuizSubmission();
        } else if (action === "open-review") {
          state.stageMode = "review";
          state.reviewFilter = "all";
          renderStage();
        } else if (action === "set-filter") {
          state.reviewFilter = el.getAttribute("data-filter") || "all";
          renderStage();
        }
      });

      refs.stageContent.addEventListener("input", function (e) {
        if (e.target && e.target.getAttribute("data-action") === "input-text") {
          var ctx = getActiveQuizContext();
          var q = ctx.questions[state.currentQuestionIndex];
          if (!q || state.locked[q.id]) return;
          state.answers[q.id] = e.target.value;
          persistQuizProgress();
          syncQuizFooterState();
        }
      });

      refs.stageContent.addEventListener("change", function (e) {
        if (e.target && e.target.getAttribute("data-action") === "match-select") {
          var lKey = e.target.getAttribute("data-left-key");
          handleMatchingPair(lKey, e.target.value);
        }
      });
    }

    if (refs.clearResultsBtn) {
      refs.clearResultsBtn.addEventListener("click", function () {
        openConfirmModal(
          "Clear All Saved Results?",
          "This will remove your Recent Results history and per-chapter best scores from this browser.",
          "Clear Results",
          function () {
            clearSavedResults();
            renderAll();
          }
        );
      });
    }

    if (refs.modalCancelBtn) {
      refs.modalCancelBtn.addEventListener("click", closeConfirmModal);
    }

    if (refs.modalConfirmBtn) {
      refs.modalConfirmBtn.addEventListener("click", function () {
        var cb = modalActionCallback;
        closeConfirmModal();
        if (typeof cb === "function") cb();
      });
    }

    if (refs.confirmModal) {
      refs.confirmModal.addEventListener("click", function (e) {
        if (e.target === refs.confirmModal) {
          closeConfirmModal();
        }
      });
    }

    document.addEventListener("keydown", function (e) {
      var modal = document.getElementById("confirm-modal");
      if (e.key === "Escape" && modal && !modal.hidden) {
        closeConfirmModal();
      }
    });
  }

  function registerServiceWorkerSafely() {
    if (
      typeof navigator !== "undefined" &&
      "serviceWorker" in navigator &&
      typeof location !== "undefined" &&
      (location.protocol === "http:" || location.protocol === "https:")
    ) {
      navigator.serviceWorker.register("./sw.js").catch(function () {
        // Offline file:// or restricted origin: ignore cleanly
      });
    }
  }

  function init() {
    if (typeof document === "undefined") return;
    restoreInProgressIfAvailable();
    bindEvents();
    renderAll();
    registerServiceWorkerSafely();
  }

  if (typeof document !== "undefined") {
    if (document.readyState === "loading") {
      document.addEventListener("DOMContentLoaded", init);
    } else {
      init();
    }
  }

  // Expose pure helpers for testing and diagnostics
  global.OfflineQuizEngine = {
    QUESTION_TYPES: QUESTION_TYPES,
    normalizeText: normalizeText,
    buildShuffledRightItems: buildShuffledRightItems,
    isAnswerProvided: isAnswerProvided,
    evaluateQuestion: evaluateQuestion,
    evaluateQuiz: evaluateQuiz,
    formatUserAnswer: formatUserAnswer,
    formatCorrectAnswer: formatCorrectAnswer,
    loadResults: loadResults,
    saveResult: saveResult,
    clearSavedResults: clearSavedResults,
    getBestScoreFor: getBestScoreFor,
    loadInProgress: loadInProgress,
    saveInProgress: saveInProgress,
    clearInProgress: clearInProgress
  };
})(typeof window !== "undefined" ? window : globalThis);
