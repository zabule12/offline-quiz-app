/**
 * js/analytics.js — Mastery Levels, Streaks, Badges, Personal Records,
 * Course Completion, Exam Countdowns, and Chart Data Aggregations.
 */
import { CONFIG, QUESTION_TYPES } from "./config.js";

export function toLocalDateKey(isoOrDate) {
  const d = isoOrDate instanceof Date ? isoOrDate : new Date(isoOrDate);
  if (Number.isNaN(d.getTime())) return null;
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, "0");
  const day = String(d.getDate()).padStart(2, "0");
  return `${y}-${m}-${day}`;
}

export function getBestScoreFor(attempts, chapterId, typeKey) {
  let best = null;
  for (const att of attempts || []) {
    if (att.chapterId === chapterId && att.typeKey === typeKey && typeof att.percentage === "number") {
      if (best === null || att.percentage > best) {
        best = att.percentage;
      }
    }
  }
  return best;
}

export function getTypeMastery(attempts, chapterId, typeKey) {
  const matching = (attempts || []).filter(
    (a) => a.chapterId === chapterId && a.typeKey === typeKey && a.mode !== "flashcards"
  );
  if (!matching.length) return { label: "Not started", tier: 0, best: null };
  const recent = matching.slice(0, 3);
  const avg = Math.round(recent.reduce((s, a) => s + (a.percentage || 0), 0) / recent.length);
  const best = Math.max(...matching.map((a) => a.percentage || 0));

  if (avg >= 85 && matching.length >= 2) return { label: "Mastered", tier: 3, best };
  if (avg >= 65) return { label: "Proficient", tier: 2, best };
  return { label: "Learning", tier: 1, best };
}

export function getChapterMastery(attempts, chapterId) {
  const matching = (attempts || []).filter((a) => a.chapterId === chapterId && a.mode !== "flashcards");
  if (!matching.length) return { label: "Not started", tier: 0, avg: 0, count: 0 };
  const recent = matching.slice(0, 5);
  const avg = Math.round(recent.reduce((s, a) => s + (a.percentage || 0), 0) / recent.length);
  if (avg >= 85 && matching.length >= 2) return { label: "Mastered", tier: 3, avg, count: matching.length };
  if (avg >= 65) return { label: "Proficient", tier: 2, avg, count: matching.length };
  return { label: "Learning", tier: 1, avg, count: matching.length };
}

export function getCourseCompletion(course, attempts) {
  const chapters = course?.chapters || [];
  let totalSlots = 0;
  let completedSlots = 0;
  let scoreSum = 0;
  let scoredCount = 0;

  for (const ch of chapters) {
    for (const t of QUESTION_TYPES) {
      const qs = ch.questions?.[t.key] || [];
      if (!qs.length) continue;
      totalSlots++;
      const best = getBestScoreFor(attempts, ch.id, t.key);
      if (best !== null) {
        completedSlots++;
        scoreSum += best;
        scoredCount++;
      }
    }
  }

  const completionPct = totalSlots > 0 ? Math.round((completedSlots / totalSlots) * 100) : 0;
  const avgBestPct = scoredCount > 0 ? Math.round(scoreSum / scoredCount) : 0;
  const certificateEligible =
    totalSlots > 0 &&
    completedSlots >= Math.max(2, Math.floor(totalSlots * 0.5)) &&
    avgBestPct >= CONFIG.CERTIFICATE_PASS_PERCENT;

  return {
    totalSlots,
    completedSlots,
    completionPct,
    avgBestPct,
    certificateEligible
  };
}

export function computeStreaksAndGoal(attempts) {
  const todayKey = toLocalDateKey(new Date());
  const byDay = {};

  for (const att of attempts || []) {
    const dk = toLocalDateKey(att.completedAt);
    if (!dk) continue;
    if (!byDay[dk]) {
      byDay[dk] = { questions: 0, seconds: 0, attempts: 0 };
    }
    byDay[dk].questions += att.total || 0;
    byDay[dk].seconds += att.timeTakenSec || 0;
    byDay[dk].attempts += 1;
  }

  const dayKeys = Object.keys(byDay).sort();
  let longestStreak = 0;
  let run = 0;
  let prevTime = null;

  for (const dk of dayKeys) {
    const t = new Date(`${dk}T00:00:00`).getTime();
    if (prevTime !== null && Math.round((t - prevTime) / 86400000) === 1) {
      run += 1;
    } else {
      run = 1;
    }
    if (run > longestStreak) longestStreak = run;
    prevTime = t;
  }

  // Current streak: counts backwards from today, or yesterday if student hasn't quizzed today yet
  let currentStreak = 0;
  const todayDate = new Date(`${todayKey}T00:00:00`);
  const yesterdayDate = new Date(todayDate.getTime() - 86400000);
  let cursor = byDay[todayKey] ? todayDate : byDay[toLocalDateKey(yesterdayDate)] ? yesterdayDate : null;

  while (cursor) {
    const k = toLocalDateKey(cursor);
    if (byDay[k]) {
      currentStreak += 1;
      cursor = new Date(cursor.getTime() - 86400000);
    } else {
      break;
    }
  }

  return {
    currentStreak,
    longestStreak,
    todayQuestions: byDay[todayKey]?.questions || 0,
    byDay
  };
}

export function computeBadges(attempts, content) {
  const graded = (attempts || []).filter((a) => a.mode !== "flashcards");
  const totalQuestions = (attempts || []).reduce((s, a) => s + (a.total || 0), 0);
  const { longestStreak } = computeStreaksAndGoal(attempts);
  const hasPerfect = graded.some((a) => a.percentage === 100 && (a.total || 0) >= 3);

  // Comeback badge: improved by >= 20% on same chapter+type
  const seenScores = {};
  let hasComeback = false;
  const chronological = graded.slice().reverse();
  for (const a of chronological) {
    const key = `${a.chapterId}::${a.typeKey}`;
    if (seenScores[key] !== undefined && (a.percentage || 0) - seenScores[key] >= 20) {
      hasComeback = true;
    }
    if (seenScores[key] === undefined || (a.percentage || 0) < seenScores[key]) {
      seenScores[key] = a.percentage || 0;
    }
  }

  let hasCourseComplete = false;
  for (const d of content?.departments || []) {
    for (const c of d.courses || []) {
      const comp = getCourseCompletion(c, graded);
      if (comp.completionPct === 100 && comp.avgBestPct >= 70) {
        hasCourseComplete = true;
      }
    }
  }

  return [
    {
      id: "first-quiz",
      title: "First Quiz",
      description: "Complete your first practice or exam session.",
      unlocked: (attempts || []).length >= 1
    },
    {
      id: "streak-7",
      title: "7-Day Streak",
      description: "Study consecutively for 7 calendar days.",
      unlocked: longestStreak >= 7
    },
    {
      id: "questions-100",
      title: "100 Questions",
      description: "Answer at least 100 questions offline.",
      unlocked: totalQuestions >= 100
    },
    {
      id: "perfect-score",
      title: "Perfect Score",
      description: "Earn 100% on a quiz with 3+ questions.",
      unlocked: hasPerfect
    },
    {
      id: "comeback",
      title: "Comeback",
      description: "Improve an earlier chapter score by +20% or more.",
      unlocked: hasComeback
    },
    {
      id: "course-complete",
      title: "Course Complete",
      description: "Complete every question type in a course with >= 70% average.",
      unlocked: hasCourseComplete
    }
  ];
}

export function computeAnalytics(content, attempts) {
  const graded = (attempts || []).filter((a) => a.mode !== "flashcards");
  const { currentStreak, longestStreak, todayQuestions, byDay } = computeStreaksAndGoal(attempts);
  const badges = computeBadges(attempts, content);

  const bestScore = graded.length ? Math.max(...graded.map((a) => a.percentage || 0)) : 0;
  const timedAttempts = graded.filter((a) => (a.timeTakenSec || 0) > 0 && (a.total || 0) >= 3);
  const fastestQuizSec = timedAttempts.length ? Math.min(...timedAttempts.map((a) => a.timeTakenSec)) : null;

  const totalQuestions = graded.reduce((s, a) => s + (a.total || 0), 0);
  const totalStudySec = (attempts || []).reduce((s, a) => s + (a.timeTakenSec || 0), 0);
  const avgSecPerQuestion = totalQuestions > 0 ? Math.round(totalStudySec / totalQuestions) : 0;

  // Chronological timeline (last 12 graded attempts)
  const timeline = graded
    .slice(0, 12)
    .reverse()
    .map((a, idx) => ({
      label: `#${idx + 1}`,
      title: a.chapterTitle || "Session",
      percentage: a.percentage || 0,
      date: toLocalDateKey(a.completedAt)
    }));

  // Performance by course
  const courseMap = {};
  for (const d of content?.departments || []) {
    for (const c of d.courses || []) {
      courseMap[c.id] = { id: c.id, code: c.code, name: c.name, sumPct: 0, count: 0 };
    }
  }
  for (const a of graded) {
    if (a.courseId && courseMap[a.courseId]) {
      courseMap[a.courseId].sumPct += a.percentage || 0;
      courseMap[a.courseId].count += 1;
    }
  }
  const byCourse = Object.values(courseMap).map((c) => ({
    ...c,
    avg: c.count > 0 ? Math.round(c.sumPct / c.count) : 0
  }));

  // Performance by question type
  const byType = QUESTION_TYPES.map((t) => {
    const list = graded.filter((a) => a.typeKey === t.key);
    const avg = list.length ? Math.round(list.reduce((s, a) => s + (a.percentage || 0), 0) / list.length) : 0;
    return { key: t.key, label: t.shortLabel, fullLabel: t.label, avg, count: list.length };
  });

  // Strongest & weakest chapters
  const chStats = {};
  for (const a of graded) {
    if (!a.chapterId) continue;
    if (!chStats[a.chapterId]) {
      chStats[a.chapterId] = {
        chapterId: a.chapterId,
        title: a.chapterTitle || a.chapterId,
        courseCode: a.courseCode || "",
        sumPct: 0,
        count: 0
      };
    }
    chStats[a.chapterId].sumPct += a.percentage || 0;
    chStats[a.chapterId].count += 1;
  }
  const chapterRankings = Object.values(chStats)
    .map((c) => ({ ...c, avg: Math.round(c.sumPct / c.count) }))
    .sort((a, b) => b.avg - a.avg);

  const strongestChapters = chapterRankings.slice(0, 3);
  const weakestChapters = chapterRankings.slice().reverse().slice(0, 3);

  // Weekly Summary (last 7 days)
  const weekAgoMs = Date.now() - 7 * 86400000;
  const weekGraded = graded.filter((a) => new Date(a.completedAt).getTime() >= weekAgoMs);
  const weekQuestions = weekGraded.reduce((s, a) => s + (a.total || 0), 0);
  const weekAccuracy = weekGraded.length
    ? Math.round(weekGraded.reduce((s, a) => s + (a.percentage || 0), 0) / weekGraded.length)
    : 0;

  const weekCourseScores = {};
  for (const a of weekGraded) {
    const label = a.courseCode || a.courseName || "Course";
    if (!weekCourseScores[label]) weekCourseScores[label] = { label, sum: 0, count: 0 };
    weekCourseScores[label].sum += a.percentage || 0;
    weekCourseScores[label].count += 1;
  }
  const weekRanked = Object.values(weekCourseScores)
    .map((c) => ({ label: c.label, avg: Math.round(c.sum / c.count) }))
    .sort((a, b) => b.avg - a.avg);

  // 84-day (12 weeks) activity heatmap
  const heatmapDays = [];
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  for (let i = 83; i >= 0; i--) {
    const d = new Date(today.getTime() - i * 86400000);
    const dk = toLocalDateKey(d);
    const qCount = byDay[dk]?.questions || 0;
    const level = qCount === 0 ? 0 : qCount < 5 ? 1 : qCount < 15 ? 2 : qCount < 25 ? 3 : 4;
    heatmapDays.push({ dateKey: dk, questions: qCount, level });
  }

  // Last 7 days study time bars
  const studyTimeDays = [];
  for (let i = 6; i >= 0; i--) {
    const d = new Date(today.getTime() - i * 86400000);
    const dk = toLocalDateKey(d);
    const mins = Math.round((byDay[dk]?.seconds || 0) / 60);
    studyTimeDays.push({
      label: d.toLocaleDateString(undefined, { weekday: "short" }),
      minutes: mins,
      questions: byDay[dk]?.questions || 0
    });
  }

  return {
    currentStreak,
    longestStreak,
    todayQuestions,
    totalAttempts: graded.length,
    totalQuestions,
    totalStudyMinutes: Math.round(totalStudySec / 60),
    avgSecPerQuestion,
    bestScore,
    fastestQuizSec,
    badges,
    timeline,
    byCourse,
    byType,
    strongestChapters,
    weakestChapters,
    weeklySummary: {
      questions: weekQuestions,
      accuracy: weekAccuracy,
      bestSubject: weekRanked[0] ? `${weekRanked[0].label} (${weekRanked[0].avg}%)` : "—",
      weakestSubject:
        weekRanked.length > 1
          ? `${weekRanked[weekRanked.length - 1].label} (${weekRanked[weekRanked.length - 1].avg}%)`
          : weekRanked[0]
          ? `${weekRanked[0].label} (${weekRanked[0].avg}%)`
          : "—"
    },
    heatmapDays,
    studyTimeDays
  };
}
