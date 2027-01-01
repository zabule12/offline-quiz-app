/**
 * js/storage.js — Versioned Offline Storage (IndexedDB primary + localStorage fallback)
 * Ensures updates migrate safely without wiping user history, notes, SRS, or custom content.
 */
import { CONFIG } from "./config.js";

const STORE_NAME = "kv";
let dbPromise = null;
let storageBackend = "localStorage";

export const STORAGE_KEYS = {
  META: "meta",
  CONTENT: "content",
  ATTEMPTS: "attempts",
  IN_PROGRESS: "inProgress",
  SRS: "srs",
  NOTES: "notes",
  PROFILE: "profile",
  SETTINGS: "settings"
};

function lsKey(key) {
  return `${CONFIG.STORAGE_FALLBACK_PREFIX}${key}`;
}

function safeLocalGet(key, fallback = null) {
  try {
    const raw = localStorage.getItem(lsKey(key));
    if (!raw) return fallback;
    return JSON.parse(raw);
  } catch {
    return fallback;
  }
}

function safeLocalSet(key, val) {
  try {
    localStorage.setItem(lsKey(key), JSON.stringify(val));
    return true;
  } catch {
    return false;
  }
}

function safeLocalRemove(key) {
  try {
    localStorage.removeItem(lsKey(key));
  } catch {
    // Ignore storage restriction errors
  }
}

function openDatabase() {
  if (dbPromise) return dbPromise;

  dbPromise = new Promise((resolve) => {
    if (typeof indexedDB === "undefined") {
      storageBackend = "localStorage";
      resolve(null);
      return;
    }

    try {
      const req = indexedDB.open(CONFIG.DB_NAME, CONFIG.DB_VERSION);
      req.onupgradeneeded = (event) => {
        const db = event.target.result;
        if (!db.objectStoreNames.contains(STORE_NAME)) {
          db.createObjectStore(STORE_NAME);
        }
      };
      req.onsuccess = (event) => {
        storageBackend = "IndexedDB";
        resolve(event.target.result);
      };
      req.onerror = () => {
        storageBackend = "localStorage";
        resolve(null);
      };
    } catch {
      storageBackend = "localStorage";
      resolve(null);
    }
  });

  return dbPromise;
}

export function getStorageBackendName() {
  return storageBackend;
}

export async function getItem(key, fallback = null) {
  const db = await openDatabase();
  if (!db) {
    return safeLocalGet(key, fallback);
  }

  return new Promise((resolve) => {
    try {
      const tx = db.transaction(STORE_NAME, "readonly");
      const store = tx.objectStore(STORE_NAME);
      const req = store.get(key);
      req.onsuccess = () => {
        if (req.result !== undefined) {
          resolve(req.result);
        } else {
          // Check localStorage mirror if migrating from fallback
          resolve(safeLocalGet(key, fallback));
        }
      };
      req.onerror = () => resolve(safeLocalGet(key, fallback));
    } catch {
      resolve(safeLocalGet(key, fallback));
    }
  });
}

export async function setItem(key, value) {
  // Always mirror to localStorage when possible for fast sync resilience
  const lsOk = safeLocalSet(key, value);
  const db = await openDatabase();
  if (!db) {
    return lsOk;
  }

  return new Promise((resolve) => {
    try {
      const tx = db.transaction(STORE_NAME, "readwrite");
      const store = tx.objectStore(STORE_NAME);
      const req = store.put(value, key);
      req.onsuccess = () => resolve(true);
      req.onerror = () => resolve(lsOk);
    } catch {
      resolve(lsOk);
    }
  });
}

export async function removeItem(key) {
  safeLocalRemove(key);
  const db = await openDatabase();
  if (!db) return;

  return new Promise((resolve) => {
    try {
      const tx = db.transaction(STORE_NAME, "readwrite");
      const store = tx.objectStore(STORE_NAME);
      const req = store.delete(key);
      req.onsuccess = () => resolve();
      req.onerror = () => resolve();
    } catch {
      resolve();
    }
  });
}

export function getDefaultProfile() {
  return {
    studentName: "Student",
    departmentFocus: "",
    dailyGoal: CONFIG.DEFAULT_DAILY_GOAL,
    pinnedCourseIds: ["cs-201"],
    examCountdowns: [], // [{ id, courseId, title, examDate }]
    lastPosition: {
      activeTab: "home",
      openDeptId: "dept-cs",
      openCourseId: "cs-201",
      openChapterId: "cs201-ch1",
      selectedTypeKey: null
    },
    instructorPinHash: null, // Lazily initialized if not set
    updatedAt: new Date().toISOString()
  };
}

export function getDefaultSettings() {
  const prefersDark =
    typeof window !== "undefined" &&
    window.matchMedia &&
    window.matchMedia("(prefers-color-scheme: dark)").matches;
  const prefersReduced =
    typeof window !== "undefined" &&
    window.matchMedia &&
    window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  return {
    theme: prefersDark ? "dark" : "light",
    fontSize: "md", // sm | md | lg
    dyslexicFont: false,
    reducedMotion: Boolean(prefersReduced),
    soundEnabled: false,
    ttsEnabled: false,
    shuffleQuestions: false,
    shuffleOptions: false,
    examTimerMinutes: CONFIG.MOCK_EXAM_DEFAULT_MINUTES,
    timedSecondsPerQ: CONFIG.TIMED_QUESTION_SECONDS,
    language: "en"
  };
}

function normalizeContentTree(rawContent, seedData) {
  const base = rawContent && Array.isArray(rawContent.departments) ? rawContent : structuredClone(seedData);
  base.schemaVersion = CONFIG.DB_VERSION;
  base.departments.forEach((dept) => {
    dept.courses = Array.isArray(dept.courses) ? dept.courses : [];
    dept.courses.forEach((course) => {
      course.chapters = Array.isArray(course.chapters) ? course.chapters : [];
      course.chapters.forEach((ch) => {
        ch.questions = ch.questions || {};
        for (const t of ["multipleChoice", "trueFalse", "matching", "fillBlank", "shortAnswer"]) {
          ch.questions[t] = Array.isArray(ch.questions[t]) ? ch.questions[t] : [];
          ch.questions[t].forEach((q) => {
            q.difficulty = q.difficulty || "medium";
            q.tags = Array.isArray(q.tags) ? q.tags : [];
            q.updatedAt = q.updatedAt || new Date().toISOString();
          });
        }
      });
    });
  });
  return base;
}

/**
 * Initialize storage, perform forward migrations without erasing user data,
 * and seed initial university departments/courses/chapters/questions.
 */
export async function initStorage(seedData) {
  const meta = await getItem(STORAGE_KEYS.META, null);
  let content = await getItem(STORAGE_KEYS.CONTENT, null);
  let attempts = await getItem(STORAGE_KEYS.ATTEMPTS, []);
  let srs = await getItem(STORAGE_KEYS.SRS, {});
  let notes = await getItem(STORAGE_KEYS.NOTES, {}); // { [qId]: { flagged: boolean, note: string } }
  let profile = await getItem(STORAGE_KEYS.PROFILE, null);
  let settings = await getItem(STORAGE_KEYS.SETTINGS, null);
  const inProgress = await getItem(STORAGE_KEYS.IN_PROGRESS, null);

  const needsSeed = !content || !Array.isArray(content.departments) || content.departments.length === 0;
  content = normalizeContentTree(needsSeed ? structuredClone(seedData) : content, seedData);

  if (!Array.isArray(attempts)) attempts = [];
  if (!srs || typeof srs !== "object") srs = {};
  if (!notes || typeof notes !== "object") notes = {};
  profile = { ...getDefaultProfile(), ...(profile || {}) };
  profile.lastPosition = { ...getDefaultProfile().lastPosition, ...(profile.lastPosition || {}) };
  settings = { ...getDefaultSettings(), ...(settings || {}) };

  // Migrate schema version safely
  if (!meta || (meta.schemaVersion || 0) < CONFIG.DB_VERSION) {
    await setItem(STORAGE_KEYS.META, {
      schemaVersion: CONFIG.DB_VERSION,
      appVersion: CONFIG.APP_VERSION,
      seededPackId: seedData.packId || "seed-v2",
      migratedAt: new Date().toISOString()
    });
    await setItem(STORAGE_KEYS.CONTENT, content);
    await setItem(STORAGE_KEYS.ATTEMPTS, attempts);
    await setItem(STORAGE_KEYS.SRS, srs);
    await setItem(STORAGE_KEYS.NOTES, notes);
    await setItem(STORAGE_KEYS.PROFILE, profile);
    await setItem(STORAGE_KEYS.SETTINGS, settings);
  } else if (needsSeed) {
    await setItem(STORAGE_KEYS.CONTENT, content);
  }

  return {
    content,
    attempts,
    srs,
    notes,
    profile,
    settings,
    inProgress
  };
}

export async function exportAllBackup() {
  const [meta, content, attempts, srs, notes, profile, settings] = await Promise.all([
    getItem(STORAGE_KEYS.META, {}),
    getItem(STORAGE_KEYS.CONTENT, { departments: [] }),
    getItem(STORAGE_KEYS.ATTEMPTS, []),
    getItem(STORAGE_KEYS.SRS, {}),
    getItem(STORAGE_KEYS.NOTES, {}),
    getItem(STORAGE_KEYS.PROFILE, getDefaultProfile()),
    getItem(STORAGE_KEYS.SETTINGS, getDefaultSettings())
  ]);

  return {
    backupType: "examready_full_backup",
    schemaVersion: CONFIG.DB_VERSION,
    exportedAt: new Date().toISOString(),
    data: { meta, content, attempts, srs, notes, profile, settings }
  };
}

export async function importAllBackup(payload, seedData) {
  if (!payload || payload.backupType !== "examready_full_backup" || !payload.data) {
    throw new Error("Invalid backup file format.");
  }
  const d = payload.data;
  const content = normalizeContentTree(d.content, seedData);
  const attempts = Array.isArray(d.attempts) ? d.attempts : [];
  const srs = d.srs && typeof d.srs === "object" ? d.srs : {};
  const notes = d.notes && typeof d.notes === "object" ? d.notes : {};
  const profile = { ...getDefaultProfile(), ...(d.profile || {}) };
  const settings = { ...getDefaultSettings(), ...(d.settings || {}) };

  await Promise.all([
    setItem(STORAGE_KEYS.CONTENT, content),
    setItem(STORAGE_KEYS.ATTEMPTS, attempts),
    setItem(STORAGE_KEYS.SRS, srs),
    setItem(STORAGE_KEYS.NOTES, notes),
    setItem(STORAGE_KEYS.PROFILE, profile),
    setItem(STORAGE_KEYS.SETTINGS, settings),
    removeItem(STORAGE_KEYS.IN_PROGRESS)
  ]);

  return { content, attempts, srs, notes, profile, settings, inProgress: null };
}

export async function clearAllData(seedData) {
  await Promise.all(Object.values(STORAGE_KEYS).map((k) => removeItem(k)));
  return initStorage(seedData);
}
