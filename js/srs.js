/**
 * js/srs.js — Spaced Repetition (1 -> 3 -> 7 -> 14 -> 30 days),
 * Weak-Spot Quiz Builder, and Adaptive Difficulty Prompts.
 */
import { CONFIG, QUESTION_TYPES } from "./config.js";

export const SRS_INTERVAL_DAYS = [1, 3, 7, 14, 30];
const DAY_MS = 24 * 60 * 60 * 1000;

export function updateSrsRecord(existingEntry, isCorrect, confidence = "sure", nowMs = Date.now()) {
  const prev = existingEntry || {
    intervalIndex: 0,
    streak: 0,
    lapses: 0,
    lastCorrect: null,
    dueAt: nowMs,
    lastReviewedAt: null
  };

  if (!isCorrect) {
    return {
      intervalIndex: 0,
      streak: 0,
      lapses: (prev.lapses || 0) + 1,
      lastCorrect: false,
      dueAt: nowMs + SRS_INTERVAL_DAYS[0] * DAY_MS,
      lastReviewedAt: nowMs
    };
  }

  let nextIdx = typeof prev.intervalIndex === "number" ? prev.intervalIndex : 0;
  if (prev.lastCorrect === true) {
    // Advance interval step (conservative step if student marked "unsure")
    if (confidence !== "unsure") {
      nextIdx = Math.min(SRS_INTERVAL_DAYS.length - 1, nextIdx + 1);
    }
  } else {
    nextIdx = 0; // First correct recovery starts at 1-day confirmation
  }

  return {
    intervalIndex: nextIdx,
    streak: (prev.streak || 0) + 1,
    lapses: prev.lapses || 0,
    lastCorrect: true,
    dueAt: nowMs + SRS_INTERVAL_DAYS[nextIdx] * DAY_MS,
    lastReviewedAt: nowMs
  };
}

export function isDueForReview(entry, nowMs = Date.now()) {
  if (!entry) return false;
  if (entry.lastCorrect === false) return true;
  return typeof entry.dueAt === "number" && entry.dueAt <= nowMs;
}

/**
 * Collects weak/missed/due questions across content for a single question type.
 * Never mixes question types inside a single quiz.
 */
export function buildWeakSpotsQuestions(content, srsMap, typeKey, filters = {}) {
  const nowMs = Date.now();
  const candidates = [];

  for (const dept of content?.departments || []) {
    if (filters.deptId && dept.id !== filters.deptId) continue;
    for (const course of dept.courses || []) {
      if (filters.courseId && course.id !== filters.courseId) continue;
      for (const ch of course.chapters || []) {
        if (filters.chapterId && ch.id !== filters.chapterId) continue;
        const list = ch.questions?.[typeKey] || [];
        for (const q of list) {
          if (filters.difficulty && filters.difficulty !== "all" && q.difficulty !== filters.difficulty) {
            continue;
          }
          if (filters.tag && filters.tag !== "all" && !(q.tags || []).includes(filters.tag)) {
            continue;
          }
          const srsEntry = srsMap?.[q.id];
          const missed = srsEntry && srsEntry.lastCorrect === false;
          const due = isDueForReview(srsEntry, nowMs);
          if (missed || due) {
            candidates.push({
              ...q,
              _context: { deptId: dept.id, courseId: course.id, chapterId: ch.id, chapterTitle: ch.title },
              _priority: missed ? 0 : 1,
              _lapses: srsEntry?.lapses || 0
            });
          }
        }
      }
    }
  }

  candidates.sort((a, b) => a._priority - b._priority || b._lapses - a._lapses);
  return candidates;
}

/**
 * Counts all due or previously missed questions across every type.
 */
export function countDueQuestions(content, srsMap) {
  const nowMs = Date.now();
  let total = 0;
  for (const dept of content?.departments || []) {
    for (const course of dept.courses || []) {
      for (const ch of course.chapters || []) {
        for (const t of QUESTION_TYPES) {
          for (const q of ch.questions?.[t.key] || []) {
            if (isDueForReview(srsMap?.[q.id], nowMs)) {
              total++;
            }
          }
        }
      }
    }
  }
  return total;
}

/**
 * Detects a weak (chapter, type) pair below threshold to surface smart recommendations.
 */
export function detectWeakTopicSuggestion(content, attempts) {
  if (!Array.isArray(attempts) || attempts.length === 0) return null;

  const grouped = {};
  for (const att of attempts) {
    if (!att.chapterId || !att.typeKey || att.mode === "flashcards") continue;
    const key = `${att.chapterId}::${att.typeKey}`;
    if (!grouped[key]) {
      grouped[key] = {
        deptId: att.deptId,
        courseId: att.courseId,
        chapterId: att.chapterId,
        chapterTitle: att.chapterTitle,
        typeKey: att.typeKey,
        typeLabel: att.typeLabel,
        sumPct: 0,
        count: 0,
        latestAt: att.completedAt
      };
    }
    grouped[key].sumPct += att.percentage || 0;
    grouped[key].count += 1;
    if (att.completedAt > grouped[key].latestAt) {
      grouped[key].latestAt = att.completedAt;
    }
  }

  let worst = null;
  for (const entry of Object.values(grouped)) {
    const avg = Math.round(entry.sumPct / entry.count);
    if (avg < CONFIG.WEAK_TOPIC_THRESHOLD) {
      if (!worst || avg < worst.accuracy) {
        worst = { ...entry, accuracy: avg };
      }
    }
  }

  if (!worst) return null;

  // Verify the chapter & type still exist in content
  let exists = false;
  for (const d of content?.departments || []) {
    for (const c of d.courses || []) {
      for (const ch of c.chapters || []) {
        if (ch.id === worst.chapterId && (ch.questions?.[worst.typeKey] || []).length > 0) {
          exists = true;
          worst.deptId = d.id;
          worst.courseId = c.id;
          worst.chapterTitle = ch.title;
        }
      }
    }
  }
  if (!exists) return null;

  const typeInfo = QUESTION_TYPES.find((t) => t.key === worst.typeKey);
  const label = typeInfo ? typeInfo.label : worst.typeLabel || worst.typeKey;
  return {
    ...worst,
    typeLabel: label,
    message: `You average ${worst.accuracy}% in ${worst.chapterTitle} (${label}). Practice now?`
  };
}
