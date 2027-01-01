/**
 * js/quiz-engine.js — Question Preparation, Auto-Checking (with partial matching
 * credit & numeric tolerance), Scoring, Review Filtering, TTS & Feedback Audio.
 */
import { CONFIG } from "./config.js";

export function normalizeText(value) {
  if (value === null || value === undefined) return "";
  return String(value).trim().toLowerCase().replace(/\s+/g, " ");
}

export function shuffleArray(arr) {
  const copy = arr.slice();
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [copy[i], copy[j]] = [copy[j], copy[i]];
  }
  return copy;
}

/**
 * Deterministic shuffle of right-column matching options so renders stay stable.
 */
export function buildStableMatchingRightOrder(question) {
  const pairs = Array.isArray(question?.pairs) ? question.pairs : [];
  const items = pairs.map((p) => p.right);
  if (items.length <= 1) return items;

  let seed = 0;
  const idStr = String(question?.id || "q");
  for (let i = 0; i < idStr.length; i++) {
    seed = (seed * 31 + idStr.charCodeAt(i)) % 1000003;
  }

  const arr = items.slice();
  for (let j = arr.length - 1; j > 0; j--) {
    seed = (seed * 1664525 + 1013904223) % 4294967296;
    const k = seed % (j + 1);
    [arr[j], arr[k]] = [arr[k], arr[j]];
  }

  if (arr.every((v, i) => v === items[i]) && arr.length > 1) {
    arr.push(arr.shift());
  }
  return arr;
}

/**
 * Prepares a session's question list (never mutates original seed objects).
 * Keeps strictly ONE question type per quiz.
 */
export function prepareSessionQuestions(rawQuestions, { shuffleQuestions = false, shuffleOptions = false, difficulty = "all", tag = "all", limit = null } = {}) {
  let list = (rawQuestions || []).map((q) => structuredClone(q));

  if (difficulty && difficulty !== "all") {
    list = list.filter((q) => q.difficulty === difficulty);
  }
  if (tag && tag !== "all") {
    list = list.filter((q) => Array.isArray(q.tags) && q.tags.includes(tag));
  }

  if (shuffleQuestions) {
    list = shuffleArray(list);
  }

  if (limit && limit > 0 && list.length > limit) {
    list = list.slice(0, limit);
  }

  if (shuffleOptions) {
    list = list.map((q) => {
      if (Array.isArray(q.options) && q.options.length > 1 && typeof q.answerIndex === "number") {
        const indexed = q.options.map((text, idx) => ({ text, isCorrect: idx === q.answerIndex }));
        const mixed = shuffleArray(indexed);
        q.options = mixed.map((item) => item.text);
        q.answerIndex = mixed.findIndex((item) => item.isCorrect);
      }
      return q;
    });
  }

  return list;
}

export function isAnswerProvided(typeKey, question, userAnswer) {
  if (!question) return false;
  switch (typeKey) {
    case "multipleChoice":
      return typeof userAnswer === "number" && !Number.isNaN(userAnswer);
    case "trueFalse":
      return typeof userAnswer === "boolean";
    case "matching": {
      const pairs = Array.isArray(question.pairs) ? question.pairs : [];
      if (!pairs.length || !userAnswer || typeof userAnswer !== "object") return false;
      return pairs.some((p) => userAnswer[p.left] && String(userAnswer[p.left]).trim() !== "");
    }
    case "fillBlank":
    case "shortAnswer":
      return typeof userAnswer === "string" && userAnswer.trim().length > 0;
    default:
      return false;
  }
}

export function isMatchingComplete(question, userAnswer) {
  const pairs = Array.isArray(question?.pairs) ? question.pairs : [];
  if (!pairs.length || !userAnswer || typeof userAnswer !== "object") return false;
  return pairs.every((p) => userAnswer[p.left] && String(userAnswer[p.left]).trim() !== "");
}

function parseNumericMaybe(str) {
  if (typeof str !== "string" && typeof str !== "number") return null;
  const cleaned = String(str).replace(/[$,%\s]/g, "").replace(/,/g, "");
  if (!cleaned) return null;
  const num = Number(cleaned);
  return Number.isFinite(num) ? num : null;
}

export function evaluateQuestion(typeKey, question, userAnswer, opts = {}) {
  if (!question) {
    return { isCorrect: false, credit: 0, hasAnswer: false, matchedKeywords: [], totalKeywords: 0 };
  }

  // Allow student self-mark override for shortAnswer in review mode
  if (opts.selfMarkedCorrect === true) {
    return {
      isCorrect: true,
      credit: 1,
      hasAnswer: true,
      selfOverridden: true,
      matchedKeywords: question.keywords || [],
      totalKeywords: (question.keywords || []).length
    };
  }

  const hasAnswer = isAnswerProvided(typeKey, question, userAnswer);
  if (!hasAnswer) {
    return { isCorrect: false, credit: 0, hasAnswer: false, matchedKeywords: [], totalKeywords: 0 };
  }

  let baseCorrect = false;
  let credit = 0;
  let extra = {};

  switch (typeKey) {
    case "multipleChoice": {
      baseCorrect = userAnswer === question.answerIndex;
      credit = baseCorrect ? 1 : 0;
      break;
    }

    case "trueFalse": {
      baseCorrect = userAnswer === question.answer;
      credit = baseCorrect ? 1 : 0;
      break;
    }

    case "matching": {
      const pairs = Array.isArray(question.pairs) ? question.pairs : [];
      if (!pairs.length) break;
      let correctPairs = 0;
      for (const p of pairs) {
        if (normalizeText(userAnswer[p.left]) === normalizeText(p.right)) {
          correctPairs++;
        }
      }
      baseCorrect = correctPairs === pairs.length;
      credit = Number((correctPairs / pairs.length).toFixed(3));
      extra = { correctPairs, totalPairs: pairs.length };
      break;
    }

    case "fillBlank": {
      const normInput = normalizeText(userAnswer);
      const accepted = Array.isArray(question.accepted) ? question.accepted : [];
      let matched = accepted.some((ans) => normalizeText(ans) === normInput);

      // Numeric tolerance support (if configured on question)
      if (!matched && typeof question.tolerance === "number" && !Number.isNaN(question.tolerance)) {
        const userNum = parseNumericMaybe(userAnswer);
        if (userNum !== null) {
          matched = accepted.some((ans) => {
            const accNum = parseNumericMaybe(ans);
            return accNum !== null && Math.abs(userNum - accNum) <= question.tolerance;
          });
        }
      }
      baseCorrect = matched;
      credit = matched ? 1 : 0;
      break;
    }

    case "shortAnswer": {
      const normText = normalizeText(userAnswer);
      const keywords = Array.isArray(question.keywords) ? question.keywords : [];
      const acceptedList = Array.isArray(question.accepted) ? question.accepted : [];

      if (acceptedList.some((ans) => normalizeText(ans) === normText)) {
        baseCorrect = true;
        credit = 1;
        extra = { matchedKeywords: keywords.slice(), totalKeywords: keywords.length };
        break;
      }

      const matchedKeywords = keywords.filter((kw) => {
        const nkw = normalizeText(kw);
        return nkw && normText.includes(nkw);
      });

      const threshold =
        typeof question.minKeywords === "number" && question.minKeywords > 0
          ? question.minKeywords
          : keywords.length > 0
          ? Math.max(1, Math.ceil(keywords.length / 2))
          : 0;

      baseCorrect = keywords.length > 0 ? matchedKeywords.length >= threshold : normText.length > 0;
      credit = baseCorrect ? 1 : 0;
      extra = { matchedKeywords, totalKeywords: keywords.length };
      break;
    }

    default:
      break;
  }

  // Apply hint penalty in Practice mode without revoking correctness marker
  const finalCredit = opts.hintUsed && credit > 0
    ? Math.max(0, Number((credit - CONFIG.HINT_SCORE_PENALTY).toFixed(3)))
    : credit;

  return {
    isCorrect: baseCorrect,
    credit: finalCredit,
    hasAnswer: true,
    hintUsed: Boolean(opts.hintUsed),
    ...extra
  };
}

export function evaluateQuiz(typeKey, questions, sessionState) {
  const list = Array.isArray(questions) ? questions : [];
  const answersMap = sessionState?.answers || {};
  const hintsMap = sessionState?.hintsUsed || {};
  const confidenceMap = sessionState?.confidence || {};
  const selfMarkMap = sessionState?.selfMarked || {};
  const notesMap = sessionState?.notesSnapshot || {};

  let exactCorrect = 0;
  let weightedPoints = 0;
  let luckyGuesses = 0;
  let speedBonus = 0;

  const items = list.map((q, index) => {
    const userAnswer = answersMap[q.id];
    const evaluation = evaluateQuestion(typeKey, q, userAnswer, {
      hintUsed: Boolean(hintsMap[q.id]),
      selfMarkedCorrect: Boolean(selfMarkMap[q.id])
    });

    if (evaluation.isCorrect) {
      exactCorrect++;
      if (confidenceMap[q.id] === "unsure") {
        luckyGuesses++;
      }
      if (sessionState?.mode === "timed") {
        speedBonus += 10;
      }
    }
    weightedPoints += evaluation.credit;

    return {
      index,
      question: q,
      userAnswer,
      confidence: confidenceMap[q.id] || null,
      flagged: Boolean(sessionState?.flagged?.[q.id]),
      note: notesMap[q.id] || "",
      evaluation
    };
  });

  const total = list.length;
  const percentage = total > 0 ? Math.min(100, Math.round((weightedPoints / total) * 100)) : 0;

  return {
    total,
    correct: exactCorrect,
    incorrect: total - exactCorrect,
    weightedPoints: Number(weightedPoints.toFixed(2)),
    percentage,
    luckyGuesses,
    speedBonus,
    items
  };
}

export function filterReviewItems(items, filterKey = "all") {
  return (items || []).filter((item) => {
    switch (filterKey) {
      case "correct":
        return item.evaluation.isCorrect;
      case "incorrect":
        return !item.evaluation.isCorrect;
      case "flagged":
        return item.flagged;
      case "unanswered":
        return !item.evaluation.hasAnswer;
      case "lucky":
        return item.evaluation.isCorrect && item.confidence === "unsure";
      default:
        return true;
    }
  });
}

export function formatUserAnswer(typeKey, question, userAnswer) {
  if (!isAnswerProvided(typeKey, question, userAnswer)) {
    return "Unanswered";
  }
  switch (typeKey) {
    case "multipleChoice": {
      const opts = question?.options || [];
      return opts[userAnswer] !== undefined ? opts[userAnswer] : "Invalid option";
    }
    case "trueFalse":
      return userAnswer ? "True" : "False";
    case "matching":
      return (question?.pairs || [])
        .map((p) => `${p.left} -> ${userAnswer[p.left] || "Unpaired"}`)
        .join(" | ");
    case "fillBlank":
    case "shortAnswer":
      return String(userAnswer).trim();
    default:
      return "";
  }
}

export function formatCorrectAnswer(typeKey, question) {
  if (!question) return "";
  switch (typeKey) {
    case "multipleChoice": {
      const opts = question.options || [];
      return opts[question.answerIndex] !== undefined ? opts[question.answerIndex] : "";
    }
    case "trueFalse":
      return question.answer ? "True" : "False";
    case "matching":
      return (question.pairs || []).map((p) => `${p.left} -> ${p.right}`).join(" | ");
    case "fillBlank":
      return Array.isArray(question.accepted) && question.accepted.length ? question.accepted[0] : "";
    case "shortAnswer":
      return question.modelAnswer || `Keywords: ${(question.keywords || []).join(", ")}`;
    default:
      return "";
  }
}

export function getPerformanceMessage(percentage) {
  if (percentage >= 90) return "Outstanding mastery — you are exam-ready on this material.";
  if (percentage >= 75) return "Strong performance. Review missed nuances to reach mastery.";
  if (percentage >= 50) return "Solid start. Revisit explanations and retry your wrong questions.";
  return "Focus area identified. Review each explanation carefully and practice in Flashcard or Weak Spots mode.";
}

/**
 * Offline Text-to-Speech using Web Speech API (if supported by browser/OS).
 */
export function speakText(text) {
  if (typeof window === "undefined" || !("speechSynthesis" in window) || !text) {
    return false;
  }
  try {
    window.speechSynthesis.cancel();
    const utter = new SpeechSynthesisUtterance(String(text));
    utter.rate = 0.96;
    window.speechSynthesis.speak(utter);
    return true;
  } catch {
    return false;
  }
}

export function stopSpeaking() {
  if (typeof window !== "undefined" && "speechSynthesis" in window) {
    try {
      window.speechSynthesis.cancel();
    } catch {
      // ignore
    }
  }
}

/**
 * Optional quiet feedback tone via Web Audio API (disabled by default in settings).
 */
export function playFeedbackTone(isCorrect, soundEnabled) {
  if (!soundEnabled || typeof window === "undefined") return;
  const Ctx = window.AudioContext || window.webkitAudioContext;
  if (!Ctx) return;
  try {
    const ctx = new Ctx();
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = "sine";
    osc.frequency.value = isCorrect ? 660 : 280;
    gain.gain.setValueAtTime(0.05, ctx.currentTime);
    gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.16);
    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start();
    osc.stop(ctx.currentTime + 0.17);
  } catch {
    // ignore audio autoplay restrictions
  }
}
