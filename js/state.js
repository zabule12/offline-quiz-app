/**
 * js/state.js — Central Reactive App State, Content Lookups, Search, & PIN Hashing
 */
import { CONFIG, QUESTION_TYPES } from "./config.js";
import { STORAGE_KEYS, setItem } from "./storage.js";

let state = {
  ready: false,
  content: { departments: [] },
  attempts: [],
  srs: {},
  notes: {},
  profile: null,
  settings: null,
  activeTab: "home", // home | courses | progress | profile
  openDeptId: null,
  openCourseId: null,
  openChapterId: null,
  selectedTypeKey: null,
  stageView: "dashboard", // dashboard | modePicker | quiz | flashcard | results | review | search
  searchQuery: "",
  modeConfig: {
    mode: "practice",
    difficulty: "all",
    tag: "all",
    shuffleQuestions: false,
    shuffleOptions: false,
    examMinutes: CONFIG.MOCK_EXAM_DEFAULT_MINUTES,
    timedSecondsPerQ: CONFIG.TIMED_QUESTION_SECONDS
  },
  activeSession: null,
  lastEvaluation: null,
  lastAttemptId: null,
  reviewFilter: "all",
  instructorUnlocked: false,
  updateAvailable: false,
  isOffline: typeof navigator !== "undefined" ? !navigator.onLine : false,
  toastMessage: ""
};

const listeners = new Set();

export function getState() {
  return state;
}

export function subscribe(fn) {
  listeners.add(fn);
  return () => listeners.delete(fn);
}

export function setState(patch) {
  state = { ...state, ...patch };
  for (const fn of listeners) {
    fn(state);
  }
}

export function showToast(msg) {
  setState({ toastMessage: msg });
  setTimeout(() => {
    if (state.toastMessage === msg) {
      setState({ toastMessage: "" });
    }
  }, 3200);
}

export async function persistLastPosition() {
  if (!state.profile) return;
  const updatedProfile = {
    ...state.profile,
    lastPosition: {
      activeTab: state.activeTab,
      openDeptId: state.openDeptId,
      openCourseId: state.openCourseId,
      openChapterId: state.openChapterId,
      selectedTypeKey: state.selectedTypeKey
    },
    updatedAt: new Date().toISOString()
  };
  state.profile = updatedProfile;
  await setItem(STORAGE_KEYS.PROFILE, updatedProfile);
}

export function findDepartment(deptId) {
  return (state.content?.departments || []).find((d) => d.id === deptId) || null;
}

export function findCourse(deptId, courseId) {
  const d = findDepartment(deptId);
  return d ? (d.courses || []).find((c) => c.id === courseId) || null : null;
}

export function findCourseById(courseId) {
  for (const d of state.content?.departments || []) {
    for (const c of d.courses || []) {
      if (c.id === courseId) return { dept: d, course: c };
    }
  }
  return null;
}

export function findChapter(deptId, courseId, chapterId) {
  const c = findCourse(deptId, courseId);
  return c ? (c.chapters || []).find((ch) => ch.id === chapterId) || null : null;
}

export function getTypeMeta(typeKey) {
  return QUESTION_TYPES.find((t) => t.key === typeKey) || null;
}

export function collectChapterTags(chapter, typeKey) {
  const tags = new Set();
  const list = chapter?.questions?.[typeKey] || [];
  for (const q of list) {
    for (const t of q.tags || []) tags.add(t);
  }
  return [...tags].sort();
}

/**
 * Instant offline global search across departments, courses, chapters, and question prompts.
 */
export function searchContent(query) {
  const qNorm = String(query || "").trim().toLowerCase();
  if (!qNorm) return [];

  const matches = [];
  for (const d of state.content?.departments || []) {
    if (d.name.toLowerCase().includes(qNorm) || (d.description || "").toLowerCase().includes(qNorm)) {
      matches.push({
        kind: "Department",
        title: d.name,
        subtitle: d.description || "",
        deptId: d.id,
        courseId: null,
        chapterId: null,
        typeKey: null
      });
    }
    for (const c of d.courses || []) {
      if (
        c.name.toLowerCase().includes(qNorm) ||
        (c.code || "").toLowerCase().includes(qNorm) ||
        (c.category || "").toLowerCase().includes(qNorm)
      ) {
        matches.push({
          kind: "Course",
          title: `${c.code}: ${c.name}`,
          subtitle: `${d.name} · ${c.category || ""}`,
          deptId: d.id,
          courseId: c.id,
          chapterId: null,
          typeKey: null
        });
      }
      for (const ch of c.chapters || []) {
        if (ch.title.toLowerCase().includes(qNorm) || (ch.description || "").toLowerCase().includes(qNorm)) {
          matches.push({
            kind: "Chapter",
            title: ch.title,
            subtitle: `${c.code} · ${d.name}`,
            deptId: d.id,
            courseId: c.id,
            chapterId: ch.id,
            typeKey: null
          });
        }
        for (const t of QUESTION_TYPES) {
          for (const item of ch.questions?.[t.key] || []) {
            if (
              (item.prompt || "").toLowerCase().includes(qNorm) ||
              (item.tags || []).some((tag) => tag.toLowerCase().includes(qNorm))
            ) {
              matches.push({
                kind: `${t.shortLabel} Question`,
                title: item.prompt,
                subtitle: `${c.code} › ${ch.title} › ${t.label}`,
                deptId: d.id,
                courseId: c.id,
                chapterId: ch.id,
                typeKey: t.key
              });
            }
          }
        }
      }
    }
  }
  return matches.slice(0, 30);
}

/**
 * Offline PIN hashing (uses Web Crypto SHA-256 on secure origins, with deterministic FNV-1a fallback on file://).
 */
export async function hashPin(pin) {
  const salted = `examready-pin:${String(pin || "").trim()}`;
  if (typeof crypto !== "undefined" && crypto.subtle && typeof TextEncoder !== "undefined") {
    try {
      const buf = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(salted));
      return Array.from(new Uint8Array(buf))
        .map((b) => b.toString(16).padStart(2, "0"))
        .join("");
    } catch {
      // Fallback below
    }
  }
  let h1 = 0x811c9dc5;
  for (let i = 0; i < salted.length; i++) {
    h1 ^= salted.charCodeAt(i);
    h1 = Math.imul(h1, 0x01000193);
  }
  return `fnv-${(h1 >>> 0).toString(16)}`;
}
