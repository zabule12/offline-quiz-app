/**
 * js/app.js — ExamReady Main ES Module Controller
 * Coordinates storage migrations, same-screen navigation, study modes, timers,
 * spaced repetition updates, analytics, instructor editing, and PWA updates.
 */
import { CONFIG, QUESTION_TYPES, STUDY_MODES } from "./config.js";
import { SEED_DATA } from "../data/seed-data.js";
import { icon } from "./icons.js";
import { getStrings } from "./strings.js";
import {
  STORAGE_KEYS,
  clearAllData,
  exportAllBackup,
  getItem,
  importAllBackup,
  initStorage,
  removeItem,
  setItem
} from "./storage.js";
import {
  findChapter,
  findCourse,
  findDepartment,
  getState,
  getTypeMeta,
  hashPin,
  persistLastPosition,
  setState,
  showToast,
  subscribe
} from "./state.js";
import {
  evaluateQuestion,
  evaluateQuiz,
  isAnswerProvided,
  playFeedbackTone,
  prepareSessionQuestions,
  speakText,
  stopSpeaking
} from "./quiz-engine.js";
import { buildWeakSpotsQuestions, updateSrsRecord } from "./srs.js";
import {
  generateCsvTemplate,
  mergeContentPack,
  parseQuestionsCsv,
  triggerFileDownload,
  validateContentPack
} from "./importexport.js";
import { renderBreadcrumbHtml, renderCourseTreeHtml } from "./ui/course-tree.js";
import { renderDashboardHtml, renderSearchViewHtml } from "./ui/dashboard.js";
import {
  renderActiveQuizHtml,
  renderFlashcardViewHtml,
  renderModePickerHtml,
  renderResultsViewHtml,
  renderReviewViewHtml
} from "./ui/quiz-view.js";
import { renderProgressViewHtml } from "./ui/progress-view.js";
import { renderProfileAndSettingsHtml } from "./ui/profile-editor.js";
import { escapeHtml, formatDuration } from "./ui/utils.js";

let timerHandle = null;
let cachedInProgress = null;
let selectedCertCourseId = null;
let modalConfirmCallback = null;
let isSubmittingAttempt = false;
let deferredInstallPrompt = null;
let waitingServiceWorker = null;
let editorSelection = {
  deptId: null,
  courseId: null,
  chapterId: null,
  typeKey: "multipleChoice",
  editingContainer: null,
  editingQuestion: null,
  previewHtml: ""
};

/* -------------------------------------------------------------------------- */
/* Theme, Accessibility & Live Regions                                        */
/* -------------------------------------------------------------------------- */

function applyAppearanceSettings(settings) {
  const root = document.documentElement;
  const s = settings || {};
  root.setAttribute("data-theme", s.theme === "dark" ? "dark" : "light");
  root.setAttribute("data-font-size", s.fontSize || "md");
  root.setAttribute("data-dyslexic", s.dyslexicFont ? "true" : "false");
  root.setAttribute("data-reduced-motion", s.reducedMotion ? "true" : "false");

  const strings = getStrings(s.language || "en");
  root.setAttribute("dir", strings.dir || "ltr");
}

function announceLive(message) {
  const el = document.getElementById("live-announcer");
  if (el) el.textContent = message;
}

/* -------------------------------------------------------------------------- */
/* Timers & Auto-Save                                                         */
/* -------------------------------------------------------------------------- */

function stopQuizTimer() {
  if (timerHandle) {
    clearInterval(timerHandle);
    timerHandle = null;
  }
}

async function persistActiveProgress(session) {
  cachedInProgress = session;
  if (!session) {
    await removeItem(STORAGE_KEYS.IN_PROGRESS);
  } else {
    await setItem(STORAGE_KEYS.IN_PROGRESS, session);
  }
}

function startQuizTimer() {
  stopQuizTimer();
  const s = getState().activeSession;
  if (!s || s.remainingSeconds === null || s.remainingSeconds === undefined) return;

  timerHandle = setInterval(() => {
    const curr = getState();
    const sess = curr.activeSession;
    if (!sess || curr.stageView !== "quiz") {
      stopQuizTimer();
      return;
    }

    sess.remainingSeconds = Math.max(0, sess.remainingSeconds - 1);
    const badge = document.getElementById("quiz-timer-display");
    if (badge) {
      badge.innerHTML = `${icon("clock", { size: 15 })} ${formatDuration(sess.remainingSeconds)}`;
      badge.classList.toggle("is-urgent", sess.remainingSeconds <= 30);
    }

    if (sess.remainingSeconds <= 0) {
      if (sess.mode === "exam") {
        stopQuizTimer();
        showToast("Time expired — submitting your exam automatically.");
        finalizeQuizAttempt();
      } else if (sess.mode === "timed") {
        const q = sess.questions[sess.currentIndex];
        if (q) sess.locked[q.id] = true;
        if (sess.currentIndex < sess.questions.length - 1) {
          sess.currentIndex += 1;
          sess.remainingSeconds = sess.timedSecondsPerQ || CONFIG.TIMED_QUESTION_SECONDS;
          persistActiveProgress(sess);
          renderApp();
        } else {
          stopQuizTimer();
          finalizeQuizAttempt();
        }
      }
    }
  }, 1000);
}

/* -------------------------------------------------------------------------- */
/* Modal Confirmation                                                         */
/* -------------------------------------------------------------------------- */

function openModal(title, message, confirmLabel, onConfirm) {
  const modal = document.getElementById("app-modal");
  if (!modal) {
    onConfirm?.();
    return;
  }
  document.getElementById("modal-title").textContent = title;
  document.getElementById("modal-message").textContent = message;
  document.getElementById("modal-confirm-btn").textContent = confirmLabel || "Confirm";
  modalConfirmCallback = onConfirm;
  modal.hidden = false;
  document.getElementById("modal-confirm-btn").focus();
}

function closeModal() {
  const modal = document.getElementById("app-modal");
  if (modal) modal.hidden = true;
  modalConfirmCallback = null;
}

/* -------------------------------------------------------------------------- */
/* Session Builders & Quiz Submission                                         */
/* -------------------------------------------------------------------------- */

async function launchSession({
  deptId,
  courseId,
  chapterId,
  typeKey,
  mode,
  rawQuestions,
  titleOverride = null,
  customModeConfig = null
}) {
  const state = getState();
  const mc = customModeConfig || state.modeConfig;
  const dept = deptId ? findDepartment(deptId) : null;
  const course = dept && courseId ? findCourse(dept.id, courseId) : null;
  const chapter = course && chapterId ? findChapter(dept.id, course.id, chapterId) : null;
  const typeMeta = getTypeMeta(typeKey);

  let pool = rawQuestions;
  if (!pool) {
    if (mode === "weakSpots") {
      pool = buildWeakSpotsQuestions(state.content, state.srs, typeKey, {
        chapterId,
        difficulty: mc.difficulty,
        tag: mc.tag
      });
    } else if (mode === "mixed" && course) {
      pool = (course.chapters || []).flatMap((ch) => ch.questions?.[typeKey] || []);
    } else if (chapter) {
      pool = chapter.questions?.[typeKey] || [];
    } else {
      pool = [];
    }
  }

  const prepared = prepareSessionQuestions(pool, {
    shuffleQuestions: mc.shuffleQuestions || mode === "timed",
    shuffleOptions: mc.shuffleOptions,
    difficulty: mc.difficulty,
    tag: mc.tag,
    limit: mc.limit || null
  });

  if (!prepared.length) {
    showToast(
      mode === "weakSpots"
        ? "No due or missed questions yet for this type — try Practice or Exam mode first!"
        : "No questions match the selected filters."
    );
    return;
  }

  const modeMeta = STUDY_MODES.find((m) => m.key === mode) || STUDY_MODES[0];
  const remainingSeconds =
    mode === "exam"
      ? (mc.examMinutes || state.settings.examTimerMinutes || 15) * 60
      : mode === "timed"
      ? mc.timedSecondsPerQ || state.settings.timedSecondsPerQ || 25
      : null;

  const session = {
    id: `sess-${Date.now()}`,
    deptId: dept?.id || deptId || null,
    courseId: course?.id || courseId || null,
    courseCode: course?.code || "",
    chapterId: chapter?.id || chapterId || null,
    chapterTitle: titleOverride || chapter?.title || course?.name || "Study Session",
    typeKey,
    typeLabel: typeMeta?.label || typeKey,
    mode,
    modeLabel: modeMeta.label,
    questions: prepared,
    currentIndex: 0,
    answers: {},
    locked: {},
    flagged: {},
    confidence: {},
    hintsUsed: {},
    selfMarked: {},
    flashFlipped: false,
    flashResults: {},
    noteDrawerOpen: false,
    matchingActiveLeft: null,
    startedAtMs: Date.now(),
    remainingSeconds,
    timedSecondsPerQ: mc.timedSecondsPerQ || 25
  };

  await persistActiveProgress(session);

  setState({
    activeTab: "courses",
    openDeptId: session.deptId || state.openDeptId,
    openCourseId: session.courseId || state.openCourseId,
    openChapterId: session.chapterId || state.openChapterId,
    selectedTypeKey: typeKey,
    activeSession: session,
    stageView: mode === "flashcards" ? "flashcard" : "quiz"
  });

  if (mode === "exam" || mode === "timed") {
    startQuizTimer();
  } else {
    stopQuizTimer();
  }
}

async function finalizeQuizAttempt() {
  if (isSubmittingAttempt) return;
  isSubmittingAttempt = true;
  stopQuizTimer();
  stopSpeaking();
  try {
  const state = getState();
  const sess = state.activeSession;
  if (!sess || !sess.questions?.length) return;

  const timeTakenSec = Math.max(1, Math.round((Date.now() - (sess.startedAtMs || Date.now())) / 1000));
  sess.timeTakenSec = timeTakenSec;

  // Snapshot notes for review archive
  const notesSnapshot = {};
  for (const q of sess.questions) {
    if (state.notes?.[q.id]?.note) {
      notesSnapshot[q.id] = state.notes[q.id].note;
    }
  }
  sess.notesSnapshot = notesSnapshot;

  const evaluation = evaluateQuiz(sess.typeKey, sess.questions, sess);

  // Update Spaced Repetition (SRS) locally for every answered or skipped question
  const nextSrs = { ...state.srs };
  for (const item of evaluation.items) {
    nextSrs[item.question.id] = updateSrsRecord(
      nextSrs[item.question.id],
      item.evaluation.isCorrect,
      item.confidence || "sure"
    );
  }

  const attemptRecord = {
    id: `att-${Date.now()}`,
    completedAt: new Date().toISOString(),
    deptId: sess.deptId,
    courseId: sess.courseId,
    courseCode: sess.courseCode,
    chapterId: sess.chapterId,
    chapterTitle: sess.chapterTitle,
    typeKey: sess.typeKey,
    typeLabel: sess.typeLabel,
    mode: sess.mode,
    total: evaluation.total,
    correct: evaluation.correct,
    percentage: evaluation.percentage,
    timeTakenSec,
    sessionSnapshot: {
      ...sess,
      questions: sess.questions
    }
  };

  const nextAttempts = [attemptRecord, ...(state.attempts || [])];
  await Promise.all([
    setItem(STORAGE_KEYS.ATTEMPTS, nextAttempts),
    setItem(STORAGE_KEYS.SRS, nextSrs),
    persistActiveProgress(null)
  ]);

  setState({
    attempts: nextAttempts,
    srs: nextSrs,
    lastEvaluation: evaluation,
    lastAttemptId: attemptRecord.id,
    stageView: "results",
    reviewFilter: "all"
  });

  announceLive(`Quiz completed: ${evaluation.correct} of ${evaluation.total}, ${evaluation.percentage} percent.`);
  } finally {
    isSubmittingAttempt = false;
  }
}

async function finishFlashcardsDeck() {
  const state = getState();
  const sess = state.activeSession;
  if (!sess) return;

  const nextSrs = { ...state.srs };
  let gotCount = 0;
  for (const q of sess.questions) {
    const res = sess.flashResults?.[q.id];
    const ok = res === "got";
    if (ok) gotCount++;
    if (res) {
      nextSrs[q.id] = updateSrsRecord(nextSrs[q.id], ok, "sure");
    }
  }

  const total = sess.questions.length;
  const pct = total > 0 ? Math.round((gotCount / total) * 100) : 0;
  const timeTakenSec = Math.max(1, Math.round((Date.now() - (sess.startedAtMs || Date.now())) / 1000));

  const attemptRecord = {
    id: `att-${Date.now()}`,
    completedAt: new Date().toISOString(),
    deptId: sess.deptId,
    courseId: sess.courseId,
    courseCode: sess.courseCode,
    chapterId: sess.chapterId,
    chapterTitle: sess.chapterTitle,
    typeKey: sess.typeKey,
    typeLabel: sess.typeLabel,
    mode: "flashcards",
    total,
    correct: gotCount,
    percentage: pct,
    timeTakenSec
  };

  const nextAttempts = [attemptRecord, ...(state.attempts || [])];
  await Promise.all([
    setItem(STORAGE_KEYS.ATTEMPTS, nextAttempts),
    setItem(STORAGE_KEYS.SRS, nextSrs),
    persistActiveProgress(null)
  ]);

  setState({
    attempts: nextAttempts,
    srs: nextSrs,
    activeSession: null,
    stageView: "modePicker"
  });
  showToast(`Flashcard deck complete: ${gotCount}/${total} marked "Got It".`);
}

/* -------------------------------------------------------------------------- */
/* Quick Launch Actions                                                       */
/* -------------------------------------------------------------------------- */

function pickRandomChapterAndType(content) {
  const candidates = [];
  for (const d of content?.departments || []) {
    for (const c of d.courses || []) {
      for (const ch of c.chapters || []) {
        for (const t of QUESTION_TYPES) {
          const qs = ch.questions?.[t.key] || [];
          if (qs.length > 0) {
            candidates.push({ dept: d, course: c, chapter: ch, typeKey: t.key, qs });
          }
        }
      }
    }
  }
  if (!candidates.length) return null;
  return candidates[Math.floor(Math.random() * candidates.length)];
}

function handleQuickWeakSpots() {
  const state = getState();
  let chosenType = null;
  let pool = [];
  for (const t of QUESTION_TYPES) {
    const found = buildWeakSpotsQuestions(state.content, state.srs, t.key);
    if (found.length > pool.length) {
      pool = found;
      chosenType = t.key;
    }
  }
  if (!pool.length) {
    showToast("No due weak spots yet — complete any quiz first to build your SRS queue!");
    return;
  }
  launchSession({
    deptId: pool[0]._context?.deptId || null,
    courseId: pool[0]._context?.courseId || null,
    chapterId: pool[0]._context?.chapterId || null,
    typeKey: chosenType,
    mode: "weakSpots",
    rawQuestions: pool,
    titleOverride: "Weak Spots SRS Review",
    customModeConfig: { ...state.modeConfig, shuffleQuestions: true, limit: 10 }
  });
}

function handleQuickRandom(mode = "practice", limit = null, titleOverride = null) {
  const state = getState();
  const picked = pickRandomChapterAndType(state.content);
  if (!picked) {
    showToast("No questions available yet.");
    return;
  }
  launchSession({
    deptId: picked.dept.id,
    courseId: picked.course.id,
    chapterId: picked.chapter.id,
    typeKey: picked.typeKey,
    mode,
    rawQuestions: picked.qs,
    titleOverride,
    customModeConfig: {
      ...state.modeConfig,
      shuffleQuestions: true,
      shuffleOptions: state.settings.shuffleOptions,
      limit
    }
  });
}

/* -------------------------------------------------------------------------- */
/* Instructor Content Authoring Helpers                                       */
/* -------------------------------------------------------------------------- */

function readFileAsText(file) {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(String(reader.result || ""));
    reader.onerror = () => reject(new Error("Could not read file."));
    reader.readAsText(file);
  });
}

function readFileAsDataUrl(file) {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(String(reader.result || ""));
    reader.onerror = () => reject(new Error("Could not read image."));
    reader.readAsDataURL(file);
  });
}

async function saveUpdatedContent(nextContent) {
  await setItem(STORAGE_KEYS.CONTENT, nextContent);
  setState({ content: nextContent });
}

/* -------------------------------------------------------------------------- */
/* Main Render Loop                                                           */
/* -------------------------------------------------------------------------- */

function renderApp() {
  const state = getState();
  if (!state.ready) return;

  applyAppearanceSettings(state.settings);

  // Header status badges
  const offlineEl = document.getElementById("offline-badge");
  if (offlineEl) {
    offlineEl.textContent = state.isOffline ? "Offline ready (No network)" : "Works offline";
  }
  const updateBtn = document.getElementById("update-available-btn");
  if (updateBtn) {
    updateBtn.hidden = !state.updateAvailable;
  }

  const themeBtn = document.getElementById("theme-toggle-btn");
  if (themeBtn) {
    const isDark = state.settings?.theme === "dark";
    themeBtn.innerHTML = `${icon(isDark ? "sun" : "moon", { size: 17 })} <span class="hide-sm">${isDark ? "Light" : "Dark"}</span>`;
    themeBtn.setAttribute("aria-label", `Switch to ${isDark ? "light" : "dark"} theme`);
  }

  // Breadcrumb
  const breadcrumbEl = document.getElementById("breadcrumb-list");
  if (breadcrumbEl) {
    breadcrumbEl.innerHTML = renderBreadcrumbHtml(state);
  }

  // Course Tree (Sidebar on desktop, Courses view on mobile)
  const treeHtml = renderCourseTreeHtml(state);
  const desktopTree = document.getElementById("desktop-course-tree");
  if (desktopTree) desktopTree.innerHTML = treeHtml;

  // Bottom Nav active states
  document.querySelectorAll("[data-bottom-tab]").forEach((btn) => {
    const tab = btn.getAttribute("data-bottom-tab");
    const active = state.activeTab === tab;
    btn.classList.toggle("is-active", active);
    btn.setAttribute("aria-current", active ? "page" : "false");
  });

  // Top Desktop Nav Pills
  document.querySelectorAll("[data-top-tab]").forEach((btn) => {
    const tab = btn.getAttribute("data-top-tab");
    btn.classList.toggle("is-active", state.activeTab === tab);
  });

  // Toast (must update on every tab before early returns)
  const toastEl = document.getElementById("app-toast");
  if (toastEl) {
    toastEl.textContent = state.toastMessage || "";
    toastEl.hidden = !state.toastMessage;
  }

  // Detail Stage
  const stageEl = document.getElementById("main-stage");
  if (!stageEl) return;

  if (state.stageView === "search" && state.searchQuery.trim()) {
    stageEl.innerHTML = renderSearchViewHtml(state);
    return;
  }

  if (state.activeTab === "progress") {
    stageEl.innerHTML = renderProgressViewHtml(state, selectedCertCourseId);
    return;
  }

  if (state.activeTab === "profile") {
    const allDepts = state.content?.departments || [];
    editorSelection = {
      ...editorSelection,
      deptId: editorSelection.deptId || state.openDeptId || allDepts[0]?.id || null,
      courseId: editorSelection.courseId || state.openCourseId || null,
      chapterId: editorSelection.chapterId || state.openChapterId || null,
      typeKey: editorSelection.typeKey || state.selectedTypeKey || "multipleChoice",
      allDepts
    };
    stageEl.innerHTML = renderProfileAndSettingsHtml(state, editorSelection);
    return;
  }

  if (state.activeTab === "courses") {
    // On mobile, when stageView is 'courses-browse' or no quiz selected, render accordion above/alongside mode picker
    let html = `<div class="mobile-only-tree">${treeHtml}</div>`;
    if (state.stageView === "quiz") {
      html = renderActiveQuizHtml(state);
    } else if (state.stageView === "flashcard") {
      html = renderFlashcardViewHtml(state);
    } else if (state.stageView === "results") {
      html = renderResultsViewHtml(state);
    } else if (state.stageView === "review") {
      html = renderReviewViewHtml(state);
    } else if (state.stageView === "modePicker" && state.selectedTypeKey) {
      html += renderModePickerHtml(state);
    } else {
      html += renderModePickerHtml(state);
    }
    stageEl.innerHTML = html;
    return;
  }

  // Home Tab
  stageEl.innerHTML = renderDashboardHtml(state, cachedInProgress);
}

/* -------------------------------------------------------------------------- */
/* Event Handling                                                             */
/* -------------------------------------------------------------------------- */

function bindEvents() {
  document.addEventListener("click", async (e) => {
    const state = getState();

    // 1. Navigation & Accordion
    const navEl = e.target.closest("[data-nav]");
    if (navEl) {
      const nav = navEl.getAttribute("data-nav");
      if (nav === "toggle-dept") {
        const dId = navEl.getAttribute("data-dept");
        const nextOpen = state.openDeptId === dId ? null : dId;
        setState({
          openDeptId: nextOpen,
          openCourseId: null,
          openChapterId: null,
          selectedTypeKey: null,
          activeTab: "courses",
          stageView: "modePicker"
        });
        await persistLastPosition();
        return;
      }
      if (nav === "toggle-course") {
        const dId = navEl.getAttribute("data-dept");
        const cId = navEl.getAttribute("data-course");
        const nextCourse = state.openCourseId === cId ? null : cId;
        setState({
          openDeptId: dId,
          openCourseId: nextCourse,
          openChapterId: null,
          selectedTypeKey: null,
          activeTab: "courses",
          stageView: "modePicker"
        });
        await persistLastPosition();
        return;
      }
      if (nav === "toggle-chapter") {
        const dId = navEl.getAttribute("data-dept");
        const cId = navEl.getAttribute("data-course");
        const chId = navEl.getAttribute("data-chapter");
        const nextCh = state.openChapterId === chId ? null : chId;
        setState({
          openDeptId: dId,
          openCourseId: cId,
          openChapterId: nextCh,
          selectedTypeKey: null,
          activeTab: "courses",
          stageView: "modePicker"
        });
        await persistLastPosition();
        return;
      }
      if (nav === "select-type") {
        const dId = navEl.getAttribute("data-dept");
        const cId = navEl.getAttribute("data-course");
        const chId = navEl.getAttribute("data-chapter");
        const tKey = navEl.getAttribute("data-type");
        stopQuizTimer();
        setState({
          activeTab: "courses",
          openDeptId: dId,
          openCourseId: cId,
          openChapterId: chId,
          selectedTypeKey: tKey,
          stageView: "modePicker",
          modeConfig: {
            ...state.modeConfig,
            shuffleQuestions: Boolean(state.settings?.shuffleQuestions),
            shuffleOptions: Boolean(state.settings?.shuffleOptions),
            examMinutes: state.settings?.examTimerMinutes || CONFIG.MOCK_EXAM_DEFAULT_MINUTES
          }
        });
        await persistLastPosition();
        document.getElementById("main-stage")?.scrollIntoView({ behavior: "smooth", block: "start" });
        return;
      }
      if (nav === "crumb") {
        const lvl = navEl.getAttribute("data-level");
        stopQuizTimer();
        if (lvl === "home") {
          setState({ activeTab: "home", stageView: "dashboard" });
        } else if (lvl === "dept") {
          setState({ activeTab: "courses", openCourseId: null, openChapterId: null, selectedTypeKey: null, stageView: "modePicker" });
        } else if (lvl === "course") {
          setState({ activeTab: "courses", openChapterId: null, selectedTypeKey: null, stageView: "modePicker" });
        } else if (lvl === "chapter") {
          setState({ activeTab: "courses", selectedTypeKey: null, stageView: "modePicker" });
        } else if (lvl === "type") {
          setState({ activeTab: "courses", stageView: "modePicker" });
        }
        await persistLastPosition();
        return;
      }
    }

    // 2. Top & Bottom Tabs
    const tabBtn = e.target.closest("[data-bottom-tab], [data-top-tab]");
    if (tabBtn) {
      const targetTab = tabBtn.getAttribute("data-bottom-tab") || tabBtn.getAttribute("data-top-tab");
      stopQuizTimer();
      setState({
        activeTab: targetTab,
        stageView: targetTab === "home" ? "dashboard" : targetTab === "courses" ? "modePicker" : targetTab,
        searchQuery: ""
      });
      const searchInput = document.getElementById("global-search-input");
      if (searchInput) searchInput.value = "";
      await persistLastPosition();
      return;
    }

    // 3. Quiz Interactions
    const quizEl = e.target.closest("[data-quiz]");
    if (quizEl && state.activeSession) {
      const qAction = quizEl.getAttribute("data-quiz");
      const sess = state.activeSession;
      const q = sess.questions[sess.currentIndex];

      if (qAction === "select-mc" && q && !sess.locked[q.id]) {
        sess.answers[q.id] = Number(quizEl.getAttribute("data-idx"));
        await persistActiveProgress(sess);
        renderApp();
        return;
      }
      if (qAction === "select-tf" && q && !sess.locked[q.id]) {
        sess.answers[q.id] = quizEl.getAttribute("data-val") === "true";
        await persistActiveProgress(sess);
        renderApp();
        return;
      }
      if (qAction === "match-left" && q && !sess.locked[q.id]) {
        const left = quizEl.getAttribute("data-left");
        sess.matchingActiveLeft = sess.matchingActiveLeft === left ? null : left;
        renderApp();
        return;
      }
      if (qAction === "match-right" && q && !sess.locked[q.id]) {
        const right = quizEl.getAttribute("data-right");
        if (sess.matchingActiveLeft) {
          const map = { ...(sess.answers[q.id] || {}) };
          Object.keys(map).forEach((k) => {
            if (map[k] === right && k !== sess.matchingActiveLeft) delete map[k];
          });
          map[sess.matchingActiveLeft] = right;
          sess.answers[q.id] = map;
          sess.matchingActiveLeft = null;
          await persistActiveProgress(sess);
          renderApp();
        }
        return;
      }
      if (qAction === "set-confidence" && q && !sess.locked[q.id]) {
        const val = quizEl.getAttribute("data-val");
        sess.confidence[q.id] = sess.confidence[q.id] === val ? null : val;
        await persistActiveProgress(sess);
        renderApp();
        return;
      }
      if (qAction === "reveal-hint" && q && !sess.locked[q.id]) {
        sess.hintsUsed[q.id] = true;
        await persistActiveProgress(sess);
        renderApp();
        return;
      }
      if (qAction === "toggle-flag" && q) {
        const nextFlag = !(sess.flagged?.[q.id] || state.notes?.[q.id]?.flagged);
        sess.flagged[q.id] = nextFlag;
        const nextNotes = {
          ...state.notes,
          [q.id]: { ...(state.notes?.[q.id] || {}), flagged: nextFlag }
        };
        await Promise.all([setItem(STORAGE_KEYS.NOTES, nextNotes), persistActiveProgress(sess)]);
        setState({ notes: nextNotes });
        return;
      }
      if (qAction === "toggle-note") {
        sess.noteDrawerOpen = !sess.noteDrawerOpen;
        renderApp();
        return;
      }
      if (qAction === "speak-q" && q) {
        const spoke = speakText(q.prompt);
        if (!spoke) showToast("Offline text-to-speech is not supported in this browser.");
        return;
      }
      if (qAction === "prev-q") {
        if (sess.currentIndex > 0) {
          sess.currentIndex -= 1;
          sess.matchingActiveLeft = null;
          sess.flashFlipped = false;
          if (sess.mode === "timed") sess.remainingSeconds = sess.timedSecondsPerQ || 25;
          await persistActiveProgress(sess);
          renderApp();
        }
        return;
      }
      if (qAction === "next-q") {
        if (sess.currentIndex < sess.questions.length - 1) {
          sess.currentIndex += 1;
          sess.matchingActiveLeft = null;
          sess.flashFlipped = false;
          if (sess.mode === "timed") sess.remainingSeconds = sess.timedSecondsPerQ || 25;
          await persistActiveProgress(sess);
          renderApp();
        }
        return;
      }
      if (qAction === "jump-q") {
        const target = Number(quizEl.getAttribute("data-idx"));
        if (target >= 0 && target < sess.questions.length) {
          sess.currentIndex = target;
          sess.matchingActiveLeft = null;
          if (sess.mode === "timed") sess.remainingSeconds = sess.timedSecondsPerQ || 25;
          await persistActiveProgress(sess);
          renderApp();
        }
        return;
      }
      if (qAction === "check-answer" && q) {
        if (!isAnswerProvided(sess.typeKey, q, sess.answers[q.id])) return;
        sess.locked[q.id] = true;
        const ev = evaluateQuestion(sess.typeKey, q, sess.answers[q.id]);
        playFeedbackTone(ev.isCorrect, state.settings?.soundEnabled);
        announceLive(ev.isCorrect ? "Correct answer." : "Incorrect answer.");
        await persistActiveProgress(sess);
        renderApp();
        return;
      }
      if (qAction === "request-submit") {
        const unanswered = sess.questions.filter((item) => !isAnswerProvided(sess.typeKey, item, sess.answers[item.id])).length;
        if (unanswered > 0) {
          openModal(
            "Submit with Unanswered Questions?",
            `You still have ${unanswered} unanswered question${unanswered === 1 ? "" : "s"}. Submit anyway?`,
            "Submit Answers",
            finalizeQuizAttempt
          );
        } else {
          finalizeQuizAttempt();
        }
        return;
      }
      if (qAction === "save-exit") {
        stopQuizTimer();
        await persistActiveProgress(sess);
        setState({ activeTab: "home", stageView: "dashboard" });
        showToast("Session saved locally. Resume anytime from Home.");
        return;
      }
      if (qAction === "flip-flashcard") {
        sess.flashFlipped = !sess.flashFlipped;
        renderApp();
        return;
      }
      if (qAction === "flash-mark" && q) {
        sess.flashResults[q.id] = quizEl.getAttribute("data-status");
        if (sess.currentIndex < sess.questions.length - 1) {
          sess.currentIndex += 1;
          sess.flashFlipped = false;
          await persistActiveProgress(sess);
          renderApp();
        } else {
          await finishFlashcardsDeck();
        }
        return;
      }
      if (qAction === "finish-flashcards") {
        await finishFlashcardsDeck();
        return;
      }
    }

    // 4. General App Actions
    const actEl = e.target.closest("[data-action]");
    if (!actEl) return;
    const action = actEl.getAttribute("data-action");

    if (action === "toggle-theme") {
      const nextTheme = state.settings?.theme === "dark" ? "light" : "dark";
      const nextSettings = { ...state.settings, theme: nextTheme };
      await setItem(STORAGE_KEYS.SETTINGS, nextSettings);
      setState({ settings: nextSettings });
    } else if (action === "toggle-pin") {
      const cId = actEl.getAttribute("data-course");
      const current = new Set(state.profile?.pinnedCourseIds || []);
      if (current.has(cId)) current.delete(cId);
      else current.add(cId);
      const nextProfile = { ...state.profile, pinnedCourseIds: [...current] };
      await setItem(STORAGE_KEYS.PROFILE, nextProfile);
      setState({ profile: nextProfile });
    } else if (action === "resume-inprogress" && cachedInProgress) {
      setState({
        activeTab: "courses",
        openDeptId: cachedInProgress.deptId,
        openCourseId: cachedInProgress.courseId,
        openChapterId: cachedInProgress.chapterId,
        selectedTypeKey: cachedInProgress.typeKey,
        activeSession: cachedInProgress,
        stageView: cachedInProgress.mode === "flashcards" ? "flashcard" : "quiz"
      });
      if (cachedInProgress.mode === "exam" || cachedInProgress.mode === "timed") {
        startQuizTimer();
      }
    } else if (action === "quick-weak-spots") {
      handleQuickWeakSpots();
    } else if (action === "quick-random") {
      handleQuickRandom("practice", null, "Random Practice");
    } else if (action === "quick-mock-exam") {
      handleQuickRandom("exam", null, "Mock Exam Simulation");
    } else if (action === "quick-daily-challenge") {
      handleQuickRandom("timed", CONFIG.DAILY_CHALLENGE_COUNT, "Daily Challenge");
    } else if (action === "go-progress") {
      setState({ activeTab: "progress", stageView: "progress" });
    } else if (action === "jump-course") {
      const dId = actEl.getAttribute("data-dept");
      const cId = actEl.getAttribute("data-course");
      const course = findCourse(dId, cId);
      const firstCh = course?.chapters?.[0];
      setState({
        activeTab: "courses",
        openDeptId: dId,
        openCourseId: cId,
        openChapterId: firstCh?.id || null,
        selectedTypeKey: firstCh ? "multipleChoice" : null,
        stageView: "modePicker"
      });
      await persistLastPosition();
    } else if (action === "jump-search") {
      const dId = actEl.getAttribute("data-dept") || null;
      const cId = actEl.getAttribute("data-course") || null;
      const chId = actEl.getAttribute("data-chapter") || null;
      const tKey = actEl.getAttribute("data-type") || null;
      const searchInput = document.getElementById("global-search-input");
      if (searchInput) searchInput.value = "";
      setState({
        activeTab: "courses",
        openDeptId: dId,
        openCourseId: cId,
        openChapterId: chId,
        selectedTypeKey: tKey,
        stageView: "modePicker",
        searchQuery: ""
      });
      await persistLastPosition();
    } else if (action === "clear-search") {
      const searchInput = document.getElementById("global-search-input");
      if (searchInput) searchInput.value = "";
      setState({
        searchQuery: "",
        stageView: state.activeTab === "home" ? "dashboard" : "modePicker"
      });
    } else if (action === "remove-countdown") {
      const id = actEl.getAttribute("data-id");
      const next = (state.profile?.examCountdowns || []).filter((c) => c.id !== id);
      const nextProfile = { ...state.profile, examCountdowns: next };
      await setItem(STORAGE_KEYS.PROFILE, nextProfile);
      setState({ profile: nextProfile });
    } else if (action === "select-mode") {
      const mode = actEl.getAttribute("data-mode");
      setState({ modeConfig: { ...state.modeConfig, mode } });
    } else if (action === "set-difficulty") {
      setState({ modeConfig: { ...state.modeConfig, difficulty: actEl.getAttribute("data-value") } });
    } else if (action === "start-session") {
      await launchSession({
        deptId: state.openDeptId,
        courseId: state.openCourseId,
        chapterId: state.openChapterId,
        typeKey: state.selectedTypeKey,
        mode: state.modeConfig.mode
      });
    } else if (action === "back-to-chapter") {
      stopQuizTimer();
      setState({ activeTab: "courses", stageView: "modePicker", activeSession: null });
    } else if (action === "open-review") {
      setState({ stageView: "review", reviewFilter: "all" });
    } else if (action === "back-to-results") {
      setState({ stageView: "results" });
    } else if (action === "set-review-filter") {
      setState({ reviewFilter: actEl.getAttribute("data-filter") || "all" });
    } else if (action === "retry-session" && state.activeSession) {
      await launchSession({
        deptId: state.activeSession.deptId,
        courseId: state.activeSession.courseId,
        chapterId: state.activeSession.chapterId,
        typeKey: state.activeSession.typeKey,
        mode: state.activeSession.mode,
        rawQuestions: state.activeSession.questions
      });
    } else if (action === "retry-wrong" && state.lastEvaluation && state.activeSession) {
      const wrongQs = state.lastEvaluation.items.filter((x) => !x.evaluation.isCorrect).map((x) => x.question);
      await launchSession({
        deptId: state.activeSession.deptId,
        courseId: state.activeSession.courseId,
        chapterId: state.activeSession.chapterId,
        typeKey: state.activeSession.typeKey,
        mode: "practice",
        rawQuestions: wrongQs,
        titleOverride: `${state.activeSession.chapterTitle} (Wrong Questions)`
      });
    } else if (action === "self-mark-right" && state.activeSession) {
      const qId = actEl.getAttribute("data-qid");
      state.activeSession.selfMarked[qId] = true;
      const reEval = evaluateQuiz(state.activeSession.typeKey, state.activeSession.questions, state.activeSession);
      const nextSrs = {
        ...state.srs,
        [qId]: updateSrsRecord(state.srs?.[qId], true, "sure")
      };
      const nextAttempts = (state.attempts || []).map((a) =>
        a.id === state.lastAttemptId
          ? {
              ...a,
              correct: reEval.correct,
              percentage: reEval.percentage,
              sessionSnapshot: { ...state.activeSession }
            }
          : a
      );
      await Promise.all([setItem(STORAGE_KEYS.ATTEMPTS, nextAttempts), setItem(STORAGE_KEYS.SRS, nextSrs)]);
      setState({ attempts: nextAttempts, srs: nextSrs, lastEvaluation: reEval });
      showToast("Marked correct and updated your attempt score & SRS.");
    } else if (action === "open-attempt-review") {
      const attId = actEl.getAttribute("data-attempt-id");
      const att = (state.attempts || []).find((a) => a.id === attId);
      if (!att || !att.sessionSnapshot) {
        showToast("Detailed question snapshot is unavailable for flashcard summaries.");
        return;
      }
      const snap = structuredClone(att.sessionSnapshot);
      const ev = evaluateQuiz(snap.typeKey, snap.questions, snap);
      setState({
        activeTab: "courses",
        openDeptId: snap.deptId || state.openDeptId,
        openCourseId: snap.courseId || state.openCourseId,
        openChapterId: snap.chapterId || state.openChapterId,
        selectedTypeKey: snap.typeKey,
        activeSession: snap,
        lastEvaluation: ev,
        lastAttemptId: att.id,
        stageView: "review",
        reviewFilter: "all"
      });
    } else if (action === "print-certificate") {
      window.print();
    } else if (action === "export-content-pack") {
      triggerFileDownload(
        `examready-content-${new Date().toISOString().slice(0, 10)}.json`,
        JSON.stringify(state.content, null, 2)
      );
      showToast("Exported content pack JSON.");
    } else if (action === "export-full-backup") {
      const backup = await exportAllBackup();
      triggerFileDownload(
        `examready-backup-${new Date().toISOString().slice(0, 10)}.json`,
        JSON.stringify(backup, null, 2)
      );
      showToast("Full user backup exported.");
    } else if (action === "download-csv-template") {
      triggerFileDownload("examready-questions-template.csv", generateCsvTemplate(), "text/csv");
    } else if (action === "clear-all-data") {
      openModal(
        "Confirm Reset (Step 1 of 2)",
        "This will erase all quiz history, SRS spaced repetition data, notes, and custom questions.",
        "Continue Reset",
        () => {
          openModal(
            "Final Confirmation (Step 2 of 2)",
            "Are you completely sure? All local ExamReady data will be restored to factory defaults.",
            "Yes, Erase Everything",
            async () => {
              const fresh = await clearAllData(SEED_DATA);
              cachedInProgress = null;
              stopQuizTimer();
              setState({ ...fresh, activeTab: "home", stageView: "dashboard", activeSession: null, instructorUnlocked: false });
              showToast("All user data cleared and seed data restored.");
            }
          );
        }
      );
    } else if (action === "lock-instructor") {
      setState({ instructorUnlocked: false });
    } else if (action === "insert-math") {
      const sym = actEl.getAttribute("data-sym");
      const ta = document.getElementById("editor-prompt-input");
      if (ta && sym) {
        const start = ta.selectionStart ?? ta.value.length;
        const end = ta.selectionEnd ?? ta.value.length;
        ta.value = ta.value.slice(0, start) + sym + ta.value.slice(end);
        ta.focus();
      }
    } else if (action === "edit-dept") {
      editorSelection.editingContainer = "dept";
      renderApp();
    } else if (action === "edit-course") {
      editorSelection.editingContainer = "course";
      renderApp();
    } else if (action === "edit-chapter") {
      editorSelection.editingContainer = "chapter";
      renderApp();
    } else if (action === "cancel-edit-container") {
      editorSelection.editingContainer = null;
      renderApp();
    } else if (action === "edit-question") {
      const qId = actEl.getAttribute("data-qid");
      const depts = state.content?.departments || [];
      const dept = depts.find((d) => d.id === editorSelection.deptId) || depts[0];
      const course = dept?.courses.find((c) => c.id === editorSelection.courseId) || dept?.courses[0];
      const chapter = course?.chapters.find((ch) => ch.id === editorSelection.chapterId) || course?.chapters[0];
      const found = (chapter?.questions?.[editorSelection.typeKey] || []).find((q) => q.id === qId) || null;
      editorSelection.editingQuestion = found;
      editorSelection.previewHtml = "";
      renderApp();
      document.getElementById("editor-prompt-input")?.focus();
    } else if (action === "cancel-edit-question") {
      editorSelection.editingQuestion = null;
      editorSelection.previewHtml = "";
      renderApp();
    } else if (action === "preview-editor-question") {
      const form = document.querySelector('[data-form="add-question"]');
      if (!form) return;
      const fd = new FormData(form);
      const tKey = editorSelection.typeKey || "multipleChoice";
      const prompt = String(fd.get("prompt") || "").trim() || "(Empty prompt)";
      const diff = String(fd.get("difficulty") || "medium");
      const expl = String(fd.get("explanation") || "").trim();
      let detailHtml = "";
      if (tKey === "multipleChoice") {
        const opts = [fd.get("opt0"), fd.get("opt1"), fd.get("opt2"), fd.get("opt3")];
        const ansIdx = Number(fd.get("answerIndex") || 0);
        detailHtml = `<ul class="flashcard-opts">${opts.map((o, i) => `<li><strong>${["A", "B", "C", "D"][i]}:</strong> ${escapeHtml(String(o || ""))}${i === ansIdx ? " &#10003;" : ""}</li>`).join("")}</ul>`;
      } else if (tKey === "trueFalse") {
        detailHtml = `<p><strong>Answer:</strong> ${fd.get("tfAnswer") === "true" ? "True" : "False"}</p>`;
      } else if (tKey === "matching") {
        detailHtml = `<pre style="white-space:pre-wrap;font-size:0.85rem;">${escapeHtml(String(fd.get("matchingLines") || ""))}</pre>`;
      } else if (tKey === "fillBlank") {
        detailHtml = `<p><strong>Accepted:</strong> ${escapeHtml(String(fd.get("acceptedList") || ""))}</p>`;
      } else if (tKey === "shortAnswer") {
        detailHtml = `<p><strong>Keywords:</strong> ${escapeHtml(String(fd.get("keywords") || ""))}</p><p><strong>Model Answer:</strong> ${escapeHtml(String(fd.get("modelAnswer") || ""))}</p>`;
      }
      editorSelection.previewHtml = `
        <div class="meta-pills"><span class="badge-pill badge-gold">Live Preview</span><span class="badge-pill">${escapeHtml(diff)}</span></div>
        <h4 style="margin:8px 0;">${escapeHtml(prompt)}</h4>
        ${detailHtml}
        ${expl ? `<p class="muted-text" style="margin-top:8px;"><strong>Explanation:</strong> ${escapeHtml(expl)}</p>` : ""}
      `;
      renderApp();
    } else if (action === "delete-dept") {
      const id = actEl.getAttribute("data-id");
      const next = structuredClone(state.content);
      next.departments = next.departments.filter((d) => d.id !== id);
      editorSelection.deptId = next.departments[0]?.id || null;
      editorSelection.editingContainer = null;
      editorSelection.editingQuestion = null;
      await saveUpdatedContent(next);
      showToast("Department deleted.");
    } else if (action === "delete-course") {
      const id = actEl.getAttribute("data-id");
      const next = structuredClone(state.content);
      for (const d of next.departments) d.courses = d.courses.filter((c) => c.id !== id);
      editorSelection.courseId = null;
      editorSelection.editingContainer = null;
      editorSelection.editingQuestion = null;
      await saveUpdatedContent(next);
      showToast("Course deleted.");
    } else if (action === "delete-chapter") {
      const id = actEl.getAttribute("data-id");
      const next = structuredClone(state.content);
      for (const d of next.departments) {
        for (const c of d.courses) c.chapters = c.chapters.filter((ch) => ch.id !== id);
      }
      editorSelection.chapterId = null;
      editorSelection.editingContainer = null;
      editorSelection.editingQuestion = null;
      await saveUpdatedContent(next);
      showToast("Chapter deleted.");
    } else if (action === "delete-question") {
      const qId = actEl.getAttribute("data-qid");
      const next = structuredClone(state.content);
      for (const d of next.departments) {
        for (const c of d.courses) {
          for (const ch of c.chapters) {
            for (const t of QUESTION_TYPES) {
              if (ch.questions?.[t.key]) {
                ch.questions[t.key] = ch.questions[t.key].filter((q) => q.id !== qId);
              }
            }
          }
        }
      }
      if (editorSelection.editingQuestion?.id === qId) {
        editorSelection.editingQuestion = null;
      }
      await saveUpdatedContent(next);
      showToast("Question deleted.");
    } else if (action === "reload-update") {
      if (waitingServiceWorker) {
        waitingServiceWorker.postMessage({ type: "SKIP_WAITING" });
      } else {
        window.location.reload();
      }
    }
  });

  // Form Submissions (Countdowns, Profile, Instructor PIN, Content Editor)
  document.addEventListener("submit", async (e) => {
    const form = e.target.closest("[data-form]");
    if (!form) return;
    e.preventDefault();
    const state = getState();
    const fType = form.getAttribute("data-form");
    const fd = new FormData(form);

    if (fType === "add-countdown") {
      const courseId = fd.get("courseId");
      const examDate = fd.get("examDate");
      if (!courseId || !examDate) return;
      const nextCountdowns = [
        ...(state.profile?.examCountdowns || []),
        { id: `cd-${Date.now()}`, courseId, examDate }
      ];
      const nextProfile = { ...state.profile, examCountdowns: nextCountdowns };
      await setItem(STORAGE_KEYS.PROFILE, nextProfile);
      setState({ profile: nextProfile });
      showToast("Exam countdown added.");
    } else if (fType === "save-profile") {
      const studentName = String(fd.get("studentName") || "").trim() || "Student";
      const dailyGoal = Math.max(5, Math.min(200, Number(fd.get("dailyGoal")) || 20));
      const nextProfile = { ...state.profile, studentName, dailyGoal };
      await setItem(STORAGE_KEYS.PROFILE, nextProfile);
      setState({ profile: nextProfile });
      showToast("Profile updated.");
    } else if (fType === "unlock-instructor") {
      const enteredHash = await hashPin(fd.get("pin"));
      const expectedHash = state.profile?.instructorPinHash || (await hashPin(CONFIG.DEFAULT_INSTRUCTOR_PIN));
      if (enteredHash === expectedHash) {
        setState({ instructorUnlocked: true });
        showToast("Instructor Mode unlocked.");
      } else {
        showToast("Incorrect PIN.");
      }
    } else if (fType === "change-pin") {
      const newPin = String(fd.get("newPin") || "").trim();
      if (newPin.length < 4) return;
      const nextHash = await hashPin(newPin);
      const nextProfile = { ...state.profile, instructorPinHash: nextHash };
      await setItem(STORAGE_KEYS.PROFILE, nextProfile);
      setState({ profile: nextProfile });
      form.reset();
      showToast("Instructor PIN updated.");
    } else if (fType === "add-department") {
      const name = String(fd.get("name") || "").trim();
      if (!name) return;
      const next = structuredClone(state.content);
      const newId = `dept-${Date.now()}`;
      next.departments.push({
        id: newId,
        name,
        description: String(fd.get("description") || "").trim(),
        icon: "book",
        courses: []
      });
      editorSelection.deptId = newId;
      await saveUpdatedContent(next);
      showToast(`Added department "${name}".`);
    } else if (fType === "add-course") {
      const next = structuredClone(state.content);
      const dept = next.departments.find((d) => d.id === editorSelection.deptId) || next.departments[0];
      if (!dept) return;
      const newId = `course-${Date.now()}`;
      dept.courses.push({
        id: newId,
        code: String(fd.get("code") || "NEW-101").trim(),
        category: String(fd.get("category") || "Electives").trim(),
        name: String(fd.get("name") || "").trim(),
        description: "",
        chapters: []
      });
      editorSelection.courseId = newId;
      await saveUpdatedContent(next);
      showToast("Course created.");
    } else if (fType === "add-chapter") {
      const next = structuredClone(state.content);
      const dept = next.departments.find((d) => d.id === editorSelection.deptId) || next.departments[0];
      const course = dept?.courses.find((c) => c.id === editorSelection.courseId) || dept?.courses[0];
      if (!course) return;
      const newId = `ch-${Date.now()}`;
      course.chapters.push({
        id: newId,
        title: String(fd.get("title") || "").trim(),
        description: String(fd.get("description") || "").trim(),
        questions: { multipleChoice: [], trueFalse: [], matching: [], fillBlank: [], shortAnswer: [] }
      });
      editorSelection.chapterId = newId;
      await saveUpdatedContent(next);
      showToast("Chapter created.");
    } else if (fType === "update-department") {
      const next = structuredClone(state.content);
      const dept = next.departments.find((d) => d.id === editorSelection.deptId) || next.departments[0];
      if (!dept) return;
      dept.name = String(fd.get("name") || dept.name).trim();
      dept.description = String(fd.get("description") || "").trim();
      editorSelection.editingContainer = null;
      await saveUpdatedContent(next);
      showToast("Department updated.");
    } else if (fType === "update-course") {
      const next = structuredClone(state.content);
      const dept = next.departments.find((d) => d.id === editorSelection.deptId) || next.departments[0];
      const course = dept?.courses.find((c) => c.id === editorSelection.courseId) || dept?.courses[0];
      if (!course) return;
      course.code = String(fd.get("code") || course.code).trim();
      course.category = String(fd.get("category") || course.category).trim();
      course.name = String(fd.get("name") || course.name).trim();
      editorSelection.editingContainer = null;
      await saveUpdatedContent(next);
      showToast("Course updated.");
    } else if (fType === "update-chapter") {
      const next = structuredClone(state.content);
      const dept = next.departments.find((d) => d.id === editorSelection.deptId) || next.departments[0];
      const course = dept?.courses.find((c) => c.id === editorSelection.courseId) || dept?.courses[0];
      const chapter = course?.chapters.find((ch) => ch.id === editorSelection.chapterId) || course?.chapters[0];
      if (!chapter) return;
      chapter.title = String(fd.get("title") || chapter.title).trim();
      chapter.description = String(fd.get("description") || "").trim();
      editorSelection.editingContainer = null;
      await saveUpdatedContent(next);
      showToast("Chapter updated.");
    } else if (fType === "add-question") {
      const next = structuredClone(state.content);
      const dept = next.departments.find((d) => d.id === editorSelection.deptId) || next.departments[0];
      const course = dept?.courses.find((c) => c.id === editorSelection.courseId) || dept?.courses[0];
      const chapter = course?.chapters.find((ch) => ch.id === editorSelection.chapterId) || course?.chapters[0];
      if (!chapter) return;

      const tKey = editorSelection.typeKey || "multipleChoice";
      const editingId = String(fd.get("editingQuestionId") || "").trim();
      const prevQ = editingId ? (chapter.questions?.[tKey] || []).find((x) => x.id === editingId) : null;
      const imgFile = form.querySelector('input[name="imageFile"]')?.files?.[0];
      let imageData = prevQ?.imageData || null;
      if (imgFile) {
        try {
          imageData = await readFileAsDataUrl(imgFile);
        } catch {
          showToast("Could not read attached image.");
          return;
        }
      }

      const q = {
        id: prevQ ? prevQ.id : `q-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`,
        prompt: String(fd.get("prompt") || "").trim(),
        explanation: String(fd.get("explanation") || "").trim(),
        difficulty: String(fd.get("difficulty") || "medium"),
        tags: String(fd.get("tags") || "").split(",").map((s) => s.trim()).filter(Boolean),
        examSource: String(fd.get("examSource") || "").trim() || undefined,
        hint: String(fd.get("hint") || "").trim() || undefined,
        imageData: imageData || undefined,
        updatedAt: new Date().toISOString()
      };

      if (tKey === "multipleChoice") {
        q.options = [fd.get("opt0"), fd.get("opt1"), fd.get("opt2"), fd.get("opt3")].map((v) => String(v || "").trim());
        q.answerIndex = Number(fd.get("answerIndex") || 0);
      } else if (tKey === "trueFalse") {
        q.answer = fd.get("tfAnswer") === "true";
      } else if (tKey === "matching") {
        const pairs = String(fd.get("matchingLines") || "")
          .split(/\r?\n/)
          .map((line) => line.split("="))
          .filter((parts) => parts.length === 2 && parts[0].trim() && parts[1].trim())
          .map(([l, r]) => ({ left: l.trim(), right: r.trim() }));
        if (pairs.length < 2) {
          showToast("Matching questions require at least 2 valid Left = Right lines.");
          return;
        }
        q.pairs = pairs;
      } else if (tKey === "fillBlank") {
        q.accepted = String(fd.get("acceptedList") || "").split("|").map((s) => s.trim()).filter(Boolean);
        const tol = String(fd.get("tolerance") || "").trim();
        if (tol !== "" && !Number.isNaN(Number(tol))) {
          q.tolerance = Number(tol);
        }
      } else if (tKey === "shortAnswer") {
        q.keywords = String(fd.get("keywords") || "").split(",").map((s) => s.trim()).filter(Boolean);
        q.modelAnswer = String(fd.get("modelAnswer") || "").trim();
      }

      chapter.questions[tKey] = chapter.questions[tKey] || [];
      if (prevQ) {
        const idx = chapter.questions[tKey].findIndex((x) => x.id === prevQ.id);
        if (idx !== -1) chapter.questions[tKey][idx] = q;
      } else {
        chapter.questions[tKey].push(q);
      }
      editorSelection.editingQuestion = null;
      editorSelection.previewHtml = "";
      await saveUpdatedContent(next);
      form.reset();
      showToast(prevQ ? "Question updated locally." : "Question saved locally.");
    }
  });

  // Inputs & Change Events
  document.addEventListener("input", async (e) => {
    const state = getState();

    if (e.target.id === "global-search-input") {
      const q = e.target.value;
      setState({
        searchQuery: q,
        stageView: q.trim() ? "search" : state.activeTab === "home" ? "dashboard" : "modePicker"
      });
      return;
    }

    if (e.target.getAttribute("data-quiz") === "input-text" && state.activeSession) {
      const sess = state.activeSession;
      const q = sess.questions[sess.currentIndex];
      if (!q || sess.locked[q.id]) return;
      sess.answers[q.id] = e.target.value;
      await persistActiveProgress(sess);
      const checkBtn = document.querySelector('[data-quiz="check-answer"]');
      if (checkBtn) checkBtn.disabled = !isAnswerProvided(sess.typeKey, q, e.target.value);
      return;
    }

    if (e.target.getAttribute("data-quiz") === "note-input" && state.activeSession) {
      const sess = state.activeSession;
      const q = sess.questions[sess.currentIndex];
      if (!q) return;
      const nextNotes = {
        ...state.notes,
        [q.id]: { ...(state.notes?.[q.id] || {}), note: e.target.value }
      };
      state.notes = nextNotes;
      await setItem(STORAGE_KEYS.NOTES, nextNotes);
    }
  });

  document.addEventListener("change", async (e) => {
    const state = getState();
    const el = e.target;

    // Matching mobile dropdown
    if (el.getAttribute("data-quiz") === "match-select" && state.activeSession) {
      const sess = state.activeSession;
      const q = sess.questions[sess.currentIndex];
      if (!q || sess.locked[q.id]) return;
      const left = el.getAttribute("data-left");
      const map = { ...(sess.answers[q.id] || {}) };
      if (el.value) {
        Object.keys(map).forEach((k) => {
          if (map[k] === el.value && k !== left) delete map[k];
        });
        map[left] = el.value;
      } else {
        delete map[left];
      }
      sess.answers[q.id] = map;
      await persistActiveProgress(sess);
      renderApp();
      return;
    }

    // Mode Config controls
    if (el.getAttribute("data-action") === "config-select") {
      setState({ modeConfig: { ...state.modeConfig, [el.getAttribute("data-key")]: el.value } });
      return;
    }
    if (el.getAttribute("data-action") === "config-number") {
      setState({ modeConfig: { ...state.modeConfig, [el.getAttribute("data-key")]: Number(el.value) || 15 } });
      return;
    }
    if (el.getAttribute("data-action") === "config-check") {
      setState({ modeConfig: { ...state.modeConfig, [el.getAttribute("data-key")]: el.checked } });
      return;
    }

    // Certificate selector
    if (el.getAttribute("data-action") === "select-cert-course") {
      selectedCertCourseId = el.value;
      renderApp();
      return;
    }

    // Settings controls
    if (el.getAttribute("data-setting")) {
      const next = { ...state.settings, [el.getAttribute("data-setting")]: el.value };
      await setItem(STORAGE_KEYS.SETTINGS, next);
      setState({ settings: next });
      return;
    }
    if (el.getAttribute("data-setting-num")) {
      const next = { ...state.settings, [el.getAttribute("data-setting-num")]: Number(el.value) || 15 };
      await setItem(STORAGE_KEYS.SETTINGS, next);
      setState({ settings: next });
      return;
    }
    if (el.getAttribute("data-setting-check")) {
      const next = { ...state.settings, [el.getAttribute("data-setting-check")]: el.checked };
      await setItem(STORAGE_KEYS.SETTINGS, next);
      setState({ settings: next });
      return;
    }

    // Instructor editor dropdowns
    if (el.getAttribute("data-editor")) {
      const which = el.getAttribute("data-editor");
      if (which === "dept") {
        editorSelection.deptId = el.value;
        editorSelection.courseId = null;
        editorSelection.chapterId = null;
      } else if (which === "course") {
        editorSelection.courseId = el.value;
        editorSelection.chapterId = null;
      } else if (which === "chapter") {
        editorSelection.chapterId = el.value;
      } else if (which === "type") {
        editorSelection.typeKey = el.value;
      }
      editorSelection.editingContainer = null;
      editorSelection.editingQuestion = null;
      editorSelection.previewHtml = "";
      renderApp();
      return;
    }

    // File Imports (JSON pack, Full Backup, CSV)
    const imp = el.getAttribute("data-import");
    if (imp && el.files?.[0]) {
      try {
        const text = await readFileAsText(el.files[0]);
        if (imp === "json-pack") {
          const parsed = JSON.parse(text);
          const check = validateContentPack(parsed);
          if (!check.valid) throw new Error(check.error);
          const merged = mergeContentPack(state.content, parsed);
          await saveUpdatedContent(merged.content);
          showToast(
            `Pack merged: +${merged.summary.addedQuestions} new Qs, ${merged.summary.updatedQuestions} updated.`
          );
        } else if (imp === "full-backup") {
          const parsed = JSON.parse(text);
          const restored = await importAllBackup(parsed, SEED_DATA);
          cachedInProgress = null;
          setState({ ...restored });
          showToast("Full backup restored successfully.");
        } else if (imp === "csv-questions") {
          const importedList = parseQuestionsCsv(text);
          const next = structuredClone(state.content);
          const dept = next.departments.find((d) => d.id === editorSelection.deptId) || next.departments[0];
          const course = dept?.courses.find((c) => c.id === editorSelection.courseId) || dept?.courses[0];
          const ch = course?.chapters.find((x) => x.id === editorSelection.chapterId) || course?.chapters[0];
          if (!ch) throw new Error("Select a target chapter first.");
          for (const entry of importedList) {
            ch.questions[entry.typeKey] = ch.questions[entry.typeKey] || [];
            ch.questions[entry.typeKey].push(entry.question);
          }
          await saveUpdatedContent(next);
          showToast(`Imported ${importedList.length} questions from CSV.`);
        }
      } catch (err) {
        showToast(err.message || "Import failed — check file format.");
      }
      el.value = "";
    }
  });

  // Keyboard shortcuts during active quiz
  document.addEventListener("keydown", async (e) => {
    const modal = document.getElementById("app-modal");
    if (e.key === "Escape" && modal && !modal.hidden) {
      closeModal();
      return;
    }

    const activeTag = document.activeElement?.tagName;
    if (["INPUT", "TEXTAREA", "SELECT"].includes(activeTag)) return;

    const state = getState();
    const sess = state.activeSession;
    if (state.stageView !== "quiz" || !sess) return;
    const q = sess.questions[sess.currentIndex];
    if (!q) return;

    if (["1", "2", "3", "4"].includes(e.key) && !sess.locked[q.id]) {
      const idx = Number(e.key) - 1;
      if (sess.typeKey === "multipleChoice" && q.options?.[idx] !== undefined) {
        sess.answers[q.id] = idx;
        await persistActiveProgress(sess);
        renderApp();
      } else if (sess.typeKey === "trueFalse" && (idx === 0 || idx === 1)) {
        sess.answers[q.id] = idx === 0;
        await persistActiveProgress(sess);
        renderApp();
      }
    } else if (e.key === "ArrowLeft" && sess.currentIndex > 0) {
      sess.currentIndex -= 1;
      await persistActiveProgress(sess);
      renderApp();
    } else if (e.key === "ArrowRight" && sess.currentIndex < sess.questions.length - 1) {
      sess.currentIndex += 1;
      await persistActiveProgress(sess);
      renderApp();
    } else if (e.key.toLowerCase() === "f") {
      document.querySelector('[data-quiz="toggle-flag"]')?.click();
    } else if (e.key === "Enter" && sess.mode === "practice" && !sess.locked[q.id]) {
      if (isAnswerProvided(sess.typeKey, q, sess.answers[q.id])) {
        document.querySelector('[data-quiz="check-answer"]')?.click();
      }
    }
  });

  // Modal & Offline listeners
  document.getElementById("modal-cancel-btn")?.addEventListener("click", closeModal);
  document.getElementById("modal-confirm-btn")?.addEventListener("click", () => {
    const cb = modalConfirmCallback;
    closeModal();
    cb?.();
  });
  document.getElementById("app-modal")?.addEventListener("click", (e) => {
    if (e.target.id === "app-modal") closeModal();
  });

  window.addEventListener("online", () => setState({ isOffline: false }));
  window.addEventListener("offline", () => setState({ isOffline: true }));

  // PWA Install Prompt
  const installBtn = document.getElementById("install-pwa-btn");
  window.addEventListener("beforeinstallprompt", (e) => {
    e.preventDefault();
    deferredInstallPrompt = e;
    if (installBtn) installBtn.hidden = false;
  });
  installBtn?.addEventListener("click", async () => {
    if (!deferredInstallPrompt) return;
    deferredInstallPrompt.prompt();
    try {
      await deferredInstallPrompt.userChoice;
    } catch {
      // ignore
    }
    deferredInstallPrompt = null;
    installBtn.hidden = true;
  });
}

/* -------------------------------------------------------------------------- */
/* Service Worker & App Bootstrap                                             */
/* -------------------------------------------------------------------------- */

function registerPwaServiceWorker() {
  if (!("serviceWorker" in navigator)) return;
  if (location.protocol !== "http:" && location.protocol !== "https:") return;

  let refreshed = false;
  navigator.serviceWorker.addEventListener("controllerchange", () => {
    if (!refreshed) {
      refreshed = true;
      window.location.reload();
    }
  });

  navigator.serviceWorker
    .register("./sw.js")
    .then((reg) => {
      if (reg.waiting) {
        waitingServiceWorker = reg.waiting;
        setState({ updateAvailable: true });
      }
      reg.addEventListener("updatefound", () => {
        const nw = reg.installing;
        if (!nw) return;
        nw.addEventListener("statechange", () => {
          if (nw.state === "installed" && navigator.serviceWorker.controller) {
            waitingServiceWorker = nw;
            setState({ updateAvailable: true });
          }
        });
      });
    })
    .catch(() => {
      // Ignore offline/origin restrictions cleanly
    });
}

async function bootstrap() {
  window.__EXAMREADY_BOOTED__ = true;

  // Set dynamic app name in header/title
  document.title = `${CONFIG.APP_NAME} — ${CONFIG.APP_TAGLINE}`;
  const brandTitle = document.getElementById("app-brand-name");
  if (brandTitle) brandTitle.textContent = CONFIG.APP_NAME;

  subscribe(renderApp);
  bindEvents();

  const loaded = await initStorage(SEED_DATA);
  cachedInProgress = loaded.inProgress;

  const lp = loaded.profile?.lastPosition || {};
  setState({
    ready: true,
    content: loaded.content,
    attempts: loaded.attempts,
    srs: loaded.srs,
    notes: loaded.notes,
    profile: loaded.profile,
    settings: loaded.settings,
    activeTab: lp.activeTab || "home",
    openDeptId: lp.openDeptId || loaded.content.departments[0]?.id || null,
    openCourseId: lp.openCourseId || null,
    openChapterId: lp.openChapterId || null,
    selectedTypeKey: lp.selectedTypeKey || null,
    stageView: lp.activeTab === "courses" ? "modePicker" : lp.activeTab || "dashboard",
    modeConfig: {
      mode: "practice",
      difficulty: "all",
      tag: "all",
      shuffleQuestions: Boolean(loaded.settings?.shuffleQuestions),
      shuffleOptions: Boolean(loaded.settings?.shuffleOptions),
      examMinutes: loaded.settings?.examTimerMinutes || CONFIG.MOCK_EXAM_DEFAULT_MINUTES,
      timedSecondsPerQ: loaded.settings?.timedSecondsPerQ || CONFIG.TIMED_QUESTION_SECONDS
    }
  });

  registerPwaServiceWorker();
}

bootstrap();
