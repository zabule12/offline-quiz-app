/**
 * js/ui/quiz-view.js — Mode Picker, Active Quiz (all 5 types), Flashcards,
 * Results Breakdown, and Filterable Review Mode (with Short-Answer Self-Override).
 */
import { CONFIG, STUDY_MODES } from "../config.js";
import { getTypeMastery } from "../analytics.js";
import { icon } from "../icons.js";
import {
  buildStableMatchingRightOrder,
  evaluateQuestion,
  filterReviewItems,
  formatCorrectAnswer,
  formatUserAnswer,
  getPerformanceMessage,
  isAnswerProvided
} from "../quiz-engine.js";
import { buildWeakSpotsQuestions } from "../srs.js";
import { collectChapterTags, findChapter, findCourse, findDepartment, getTypeMeta } from "../state.js";
import { escapeHtml, formatDuration } from "./utils.js";

export function renderModePickerHtml(state) {
  const dept = findDepartment(state.openDeptId);
  const course = dept ? findCourse(dept.id, state.openCourseId) : null;
  const chapter = course ? findChapter(dept.id, course.id, state.openChapterId) : null;
  const typeMeta = getTypeMeta(state.selectedTypeKey);

  if (!dept || !course || !chapter || !typeMeta) {
    return `
      <div class="card empty-box">
        <h3>Select a Chapter &amp; Question Type</h3>
        <p>Expand a Department, Course, and Chapter in the sidebar, then select one of the five question formats.</p>
      </div>
    `;
  }

  const chapterQs = chapter.questions?.[typeMeta.key] || [];
  const mastery = getTypeMastery(state.attempts, chapter.id, typeMeta.key);
  const tags = collectChapterTags(chapter, typeMeta.key);
  const weakCount = buildWeakSpotsQuestions(state.content, state.srs, typeMeta.key, { chapterId: chapter.id }).length;
  const mixedCount = (course.chapters || []).reduce((s, ch) => s + (ch.questions?.[typeMeta.key]?.length || 0), 0);
  const mc = state.modeConfig;

  const suggestHard =
    mastery.best !== null && mastery.best >= CONFIG.SUGGEST_HARDER_THRESHOLD && mc.difficulty !== "hard";

  return `
    <div class="card stage-card">
      <div class="stage-meta-top">
        <span class="course-code-pill">${escapeHtml(course.code)} &middot; ${escapeHtml(dept.name)}</span>
        <span class="badge-pill badge-gold">${escapeHtml(mastery.label)}${mastery.best !== null ? ` &middot; Best ${mastery.best}%` : ""}</span>
      </div>

      <h2 class="stage-heading">${escapeHtml(chapter.title)} &mdash; ${escapeHtml(typeMeta.label)}</h2>
      <p class="muted-text">${escapeHtml(typeMeta.description)} ${escapeHtml(chapter.description || "")}</p>

      ${
        suggestHard
          ? `<div class="smart-prompt-banner">
              <div class="smart-prompt-text">${icon("lightbulb", { size: 17 })} <span>You already scored ${mastery.best}% here! Challenge yourself by filtering to <strong>Hard</strong> questions or trying <strong>Exam Simulation</strong>.</span></div>
              <button type="button" class="btn btn-secondary btn-sm" data-action="set-difficulty" data-value="hard">Filter Hard</button>
            </div>`
          : ""
      }

      <div class="stats-strip">
        <div class="mini-stat">
          <span class="mini-stat-label">Chapter Pool</span>
          <span class="mini-stat-val">${chapterQs.length} Qs</span>
        </div>
        <div class="mini-stat">
          <span class="mini-stat-label">Course Mixed</span>
          <span class="mini-stat-val">${mixedCount} Qs</span>
        </div>
        <div class="mini-stat">
          <span class="mini-stat-label">SRS Due / Missed</span>
          <span class="mini-stat-val">${weakCount} Qs</span>
        </div>
      </div>

      <h3 class="sub-heading">1. Choose Study Mode</h3>
      <div class="mode-grid" role="radiogroup" aria-label="Study mode">
        ${STUDY_MODES.map((m) => {
          const active = mc.mode === m.key;
          return `
            <button type="button"
              class="mode-card${active ? " is-selected" : ""}"
              data-action="select-mode"
              data-mode="${escapeHtml(m.key)}"
              role="radio"
              aria-checked="${active ? "true" : "false"}">
              <div class="mode-card-title">${escapeHtml(m.label)}</div>
              <div class="mode-card-desc">${escapeHtml(m.description)}</div>
            </button>
          `;
        }).join("")}
      </div>

      <h3 class="sub-heading">2. Session Options</h3>
      <div class="options-controls-grid">
        <label class="field-group">
          <span>Difficulty</span>
          <select data-action="config-select" data-key="difficulty">
            <option value="all"${mc.difficulty === "all" ? " selected" : ""}>All Difficulties</option>
            <option value="easy"${mc.difficulty === "easy" ? " selected" : ""}>Easy</option>
            <option value="medium"${mc.difficulty === "medium" ? " selected" : ""}>Medium</option>
            <option value="hard"${mc.difficulty === "hard" ? " selected" : ""}>Hard</option>
          </select>
        </label>

        <label class="field-group">
          <span>Topic Tag</span>
          <select data-action="config-select" data-key="tag">
            <option value="all"${mc.tag === "all" ? " selected" : ""}>All Tags</option>
            ${tags.map((t) => `<option value="${escapeHtml(t)}"${mc.tag === t ? " selected" : ""}>${escapeHtml(t)}</option>`).join("")}
          </select>
        </label>

        ${
          mc.mode === "exam"
            ? `<label class="field-group">
                <span>Exam Time Limit (minutes)</span>
                <input type="number" min="1" max="120" value="${mc.examMinutes}" data-action="config-number" data-key="examMinutes" />
              </label>`
            : mc.mode === "timed"
            ? `<label class="field-group">
                <span>Seconds per Question</span>
                <input type="number" min="5" max="180" value="${mc.timedSecondsPerQ}" data-action="config-number" data-key="timedSecondsPerQ" />
              </label>`
            : ""
        }
      </div>

      <div class="toggle-chips-row">
        <label class="check-pill">
          <input type="checkbox"${mc.shuffleQuestions ? " checked" : ""} data-action="config-check" data-key="shuffleQuestions" />
          <span>Shuffle question order</span>
        </label>
        ${
          typeMeta.key === "multipleChoice"
            ? `<label class="check-pill">
                <input type="checkbox"${mc.shuffleOptions ? " checked" : ""} data-action="config-check" data-key="shuffleOptions" />
                <span>Shuffle answer options</span>
              </label>`
            : ""
        }
      </div>

      <div class="action-bar-row">
        <button type="button" class="btn btn-gold" data-action="start-session"
          ${chapterQs.length === 0 && mc.mode !== "mixed" && mc.mode !== "weakSpots" ? "disabled" : ""}>
          Start ${escapeHtml(STUDY_MODES.find((m) => m.key === mc.mode)?.label || "Session")}
        </button>
        <button type="button" class="btn btn-secondary" data-action="back-to-chapter">Back</button>
      </div>
    </div>
  `;
}

function renderQuestionInputHtml(session, q, isLocked) {
  const userAnswer = session.answers[q.id];
  const typeKey = session.typeKey;

  switch (typeKey) {
    case "multipleChoice": {
      const options = Array.isArray(q.options) ? q.options : [];
      if (!options.length) return `<div class="empty-box">No options configured.</div>`;
      const letters = ["A", "B", "C", "D", "E", "F"];
      return `
        <div class="options-stack" role="radiogroup" aria-label="Answer options">
          ${options
            .map((opt, idx) => {
              const selected = userAnswer === idx;
              let cls = "option-btn";
              let badge = "";
              if (isLocked) {
                if (idx === q.answerIndex) {
                  cls += " is-correct";
                  badge = `<span class="ans-badge is-correct">${icon("check", { size: 15 })} Correct</span>`;
                } else if (selected && idx !== q.answerIndex) {
                  cls += " is-incorrect";
                  badge = `<span class="ans-badge is-incorrect">${icon("x", { size: 15 })} Your choice</span>`;
                }
              } else if (selected) {
                cls += " is-selected";
              }
              return `
                <button type="button" class="${cls}" data-quiz="select-mc" data-idx="${idx}"
                  ${isLocked ? "disabled" : ""} role="radio" aria-checked="${selected ? "true" : "false"}">
                  <span class="option-letter">${letters[idx] || idx + 1}</span>
                  <span class="option-text">${escapeHtml(opt)}</span>
                  ${badge}
                </button>
              `;
            })
            .join("")}
        </div>
      `;
    }

    case "trueFalse": {
      const choices = [
        { label: "True", value: true, tag: "T" },
        { label: "False", value: false, tag: "F" }
      ];
      return `
        <div class="options-row-2" role="radiogroup" aria-label="True or False">
          ${choices
            .map((c) => {
              const selected = userAnswer === c.value;
              let cls = "option-btn";
              let badge = "";
              if (isLocked) {
                if (c.value === q.answer) {
                  cls += " is-correct";
                  badge = `<span class="ans-badge is-correct">${icon("check", { size: 15 })}</span>`;
                } else if (selected) {
                  cls += " is-incorrect";
                  badge = `<span class="ans-badge is-incorrect">${icon("x", { size: 15 })}</span>`;
                }
              } else if (selected) {
                cls += " is-selected";
              }
              return `
                <button type="button" class="${cls}" data-quiz="select-tf" data-val="${c.value ? "true" : "false"}"
                  ${isLocked ? "disabled" : ""} role="radio" aria-checked="${selected ? "true" : "false"}">
                  <span class="option-letter">${c.tag}</span>
                  <span class="option-text">${c.label}</span>
                  ${badge}
                </button>
              `;
            })
            .join("")}
        </div>
      `;
    }

    case "matching": {
      const pairs = Array.isArray(q.pairs) ? q.pairs : [];
      if (!pairs.length) return `<div class="empty-box">No pairs configured.</div>`;
      const rightOrder = buildStableMatchingRightOrder(q);
      const currentMap = userAnswer && typeof userAnswer === "object" ? userAnswer : {};
      const rightUsedBy = {};
      for (const p of pairs) {
        if (currentMap[p.left]) rightUsedBy[currentMap[p.left]] = p.left;
      }

      return `
        <p class="matching-guide">
          ${
            isLocked
              ? "Answer locked. Partial credit is awarded per correctly matched pair."
              : session.matchingActiveLeft
              ? `Selected <strong>&ldquo;${escapeHtml(session.matchingActiveLeft)}&rdquo;</strong>. Now click its match in Column B.`
              : "Click an item in Column A, then click its partner in Column B (or use dropdowns on mobile)."
          }
        </p>
        <div class="matching-grid-desktop">
          <div class="matching-col">
            <div class="col-heading">Column A</div>
            ${pairs
              .map((p, idx) => {
                const active = !isLocked && session.matchingActiveLeft === p.left;
                const paired = currentMap[p.left] || "";
                return `
                  <button type="button" class="match-btn${active ? " is-active" : paired ? " is-paired" : ""}"
                    data-quiz="match-left" data-left="${escapeHtml(p.left)}" ${isLocked ? "disabled" : ""}>
                    <span>${idx + 1}. ${escapeHtml(p.left)}</span>
                    ${paired ? `<span class="pair-badge">&rarr; ${escapeHtml(paired)}</span>` : ""}
                  </button>
                `;
              })
              .join("")}
          </div>
          <div class="matching-col">
            <div class="col-heading">Column B</div>
            ${rightOrder
              .map((rText) => {
                const owner = rightUsedBy[rText];
                return `
                  <button type="button" class="match-btn${owner ? " is-paired" : ""}"
                    data-quiz="match-right" data-right="${escapeHtml(rText)}" ${isLocked ? "disabled" : ""}>
                    <span>${escapeHtml(rText)}</span>
                    ${owner ? `<span class="pair-badge">Paired</span>` : ""}
                  </button>
                `;
              })
              .join("")}
          </div>
        </div>

        <div class="matching-mobile-dropdowns">
          ${pairs
            .map(
              (p) => `
            <label class="match-select-field">
              <span>${escapeHtml(p.left)}</span>
              <select data-quiz="match-select" data-left="${escapeHtml(p.left)}" ${isLocked ? "disabled" : ""}>
                <option value="">-- Select match --</option>
                ${rightOrder
                  .map(
                    (r) => `<option value="${escapeHtml(r)}"${currentMap[p.left] === r ? " selected" : ""}>${escapeHtml(r)}</option>`
                  )
                  .join("")}
              </select>
            </label>`
            )
            .join("")}
        </div>
      `;
    }

    case "fillBlank":
      return `
        <div class="field-group">
          <label for="quiz-fill-input">Your Answer (case-insensitive${typeof q.tolerance === "number" ? `, tolerance ±${q.tolerance}` : ""})</label>
          <input id="quiz-fill-input" type="text" class="text-input" data-quiz="input-text"
            value="${escapeHtml(typeof userAnswer === "string" ? userAnswer : "")}"
            placeholder="Type exact term or value..." autocomplete="off" ${isLocked ? "disabled" : ""} />
        </div>
      `;

    case "shortAnswer":
      return `
        <div class="field-group">
          <label for="quiz-short-input">Your Short Response</label>
          <textarea id="quiz-short-input" class="text-area" data-quiz="input-text"
            placeholder="Write a concise explanation covering key academic terms..." ${isLocked ? "disabled" : ""}>${escapeHtml(typeof userAnswer === "string" ? userAnswer : "")}</textarea>
        </div>
      `;

    default:
      return "";
  }
}

export function renderActiveQuizHtml(state) {
  const session = state.activeSession;
  if (!session || !session.questions?.length) {
    return `<div class="card empty-box"><p>No questions matched the selected filters.</p><button type="button" class="btn btn-secondary" data-action="back-to-chapter">Back</button></div>`;
  }

  const idx = session.currentIndex;
  const q = session.questions[idx];
  const isLocked = Boolean(session.locked[q.id]);
  const noteObj = state.notes?.[q.id] || {};
  const isFlagged = Boolean(session.flagged?.[q.id] || noteObj.flagged);
  const conf = session.confidence?.[q.id] || null;
  const hintRevealed = Boolean(session.hintsUsed?.[q.id]);
  const hasAnswer = isAnswerProvided(session.typeKey, q, session.answers[q.id]);
  const progressPct = Math.round(((idx + 1) / session.questions.length) * 100);

  let feedbackHtml = "";
  if (isLocked) {
    const ev = evaluateQuestion(session.typeKey, q, session.answers[q.id], { hintUsed: hintRevealed });
    const cls = ev.isCorrect ? "is-correct" : "is-incorrect";
    const statusText = ev.isCorrect
      ? `${icon("check", { size: 16 })} Correct${ev.hintUsed ? " (Hint penalty -15%)" : ""}`
      : `${icon("x", { size: 16 })} Incorrect${ev.correctPairs !== undefined ? ` (${ev.correctPairs}/${ev.totalPairs} pairs matched)` : ""}`;
    feedbackHtml = `
      <div class="feedback-banner ${cls}" role="status" aria-live="polite">
        <div class="feedback-title">${statusText}</div>
        ${!ev.isCorrect || session.typeKey === "shortAnswer" ? `<p class="feedback-line"><strong>${session.typeKey === "shortAnswer" ? "Model Answer" : "Correct Answer"}:</strong> ${escapeHtml(formatCorrectAnswer(session.typeKey, q))}</p>` : ""}
        ${q.explanation ? `<p class="feedback-line">${escapeHtml(q.explanation)}</p>` : ""}
      </div>
    `;
  }

  return `
    <div class="card stage-card">
      <div class="quiz-header-row">
        <div>
          <span class="badge-pill">${escapeHtml(session.modeLabel)} &middot; ${escapeHtml(session.typeLabel)}</span>
          <div class="quiz-counter">Question ${idx + 1} of ${session.questions.length}</div>
        </div>
        <div class="quiz-header-right">
          ${
            session.remainingSeconds !== null
              ? `<span id="quiz-timer-display" class="timer-pill${session.remainingSeconds <= 30 ? " is-urgent" : ""}">${icon("clock", { size: 15 })} ${formatDuration(session.remainingSeconds)}</span>`
              : ""
          }
          <button type="button" class="btn btn-secondary btn-sm" data-quiz="save-exit">Save &amp; Exit</button>
        </div>
      </div>

      <div class="progress-track" aria-hidden="true">
        <div class="progress-fill" style="width:${progressPct}%"></div>
      </div>

      <div class="q-nav-grid" role="navigation" aria-label="Question navigator">
        ${session.questions
          .map((item, qIdx) => {
            const ans = isAnswerProvided(session.typeKey, item, session.answers[item.id]);
            const lock = Boolean(session.locked[item.id]);
            const flg = Boolean(session.flagged?.[item.id] || state.notes?.[item.id]?.flagged);
            let cls = "q-dot";
            if (qIdx === idx) cls += " is-current";
            if (flg) cls += " is-flagged";
            if (lock) {
              const ev = evaluateQuestion(session.typeKey, item, session.answers[item.id]);
              cls += ev.isCorrect ? " is-locked-correct" : " is-locked-wrong";
            } else if (ans) {
              cls += " is-answered";
            }
            return `<button type="button" class="${cls}" data-quiz="jump-q" data-idx="${qIdx}" aria-label="Question ${qIdx + 1}${flg ? ", flagged" : ""}">${qIdx + 1}</button>`;
          })
          .join("")}
      </div>

      <div class="question-meta-bar">
        <div class="meta-pills">
          <span class="badge-pill">${escapeHtml(q.difficulty || "medium")}</span>
          ${q.examSource ? `<span class="badge-pill">${escapeHtml(q.examSource)}</span>` : ""}
          ${(q.tags || []).slice(0, 3).map((t) => `<span class="badge-pill">#${escapeHtml(t)}</span>`).join("")}
        </div>
        <div class="tool-buttons">
          <button type="button" class="icon-pill-btn" data-quiz="speak-q" title="Read question aloud (F4/Offline TTS)">
            ${icon("volume", { size: 15 })} <span>Speak</span>
          </button>
          <button type="button" class="icon-pill-btn${isFlagged ? " is-active" : ""}" data-quiz="toggle-flag" title="Flag question (F)">
            ${icon("bookmark", { size: 15, filled: isFlagged })} <span>${isFlagged ? "Flagged" : "Flag"}</span>
          </button>
          <button type="button" class="icon-pill-btn${session.noteDrawerOpen ? " is-active" : ""}" data-quiz="toggle-note">
            ${icon("edit", { size: 15 })} <span>Note${noteObj.note ? " *" : ""}</span>
          </button>
        </div>
      </div>

      ${
        session.noteDrawerOpen
          ? `<div class="note-drawer">
              <label for="personal-note-input" class="muted-text">Personal study note (saved offline for this question):</label>
              <textarea id="personal-note-input" class="text-area note-textarea" data-quiz="note-input" placeholder="Write mnemonic, formula reminder, or correction note...">${escapeHtml(noteObj.note || "")}</textarea>
            </div>`
          : ""
      }

      ${q.imageData ? `<div class="question-media"><img src="${escapeHtml(q.imageData)}" alt="Question reference figure" /></div>` : ""}

      <h3 class="question-prompt">${escapeHtml(q.prompt)}</h3>

      ${renderQuestionInputHtml(session, q, isLocked)}

      <div class="confidence-hint-row">
        <div class="confidence-group" role="group" aria-label="Confidence marker">
          <span class="muted-text">Confidence:</span>
          <button type="button" class="chip-btn${conf === "sure" ? " is-selected" : ""}" data-quiz="set-confidence" data-val="sure" ${isLocked ? "disabled" : ""}>Sure</button>
          <button type="button" class="chip-btn${conf === "unsure" ? " is-selected" : ""}" data-quiz="set-confidence" data-val="unsure" ${isLocked ? "disabled" : ""}>Not sure</button>
        </div>
        ${
          session.mode === "practice" && q.hint && !isLocked
            ? `<button type="button" class="chip-btn" data-quiz="reveal-hint" ${hintRevealed ? "disabled" : ""}>
                ${icon("lightbulb", { size: 14 })} ${hintRevealed ? "Hint Shown" : "Show Hint (-15%)"}
              </button>`
            : ""
        }
      </div>

      ${hintRevealed && q.hint ? `<div class="hint-box"><strong>Hint:</strong> ${escapeHtml(q.hint)}</div>` : ""}
      ${feedbackHtml}

      <div class="quiz-footer-bar">
        <div class="btn-group">
          <button type="button" class="btn btn-secondary" data-quiz="prev-q" ${idx === 0 ? "disabled" : ""}>Previous</button>
          <button type="button" class="btn btn-secondary" data-quiz="next-q" ${idx === session.questions.length - 1 ? "disabled" : ""}>Next</button>
        </div>
        <div class="btn-group">
          ${
            session.mode === "practice" && !isLocked
              ? `<button type="button" class="btn btn-primary" data-quiz="check-answer" ${hasAnswer ? "" : "disabled"}>Check Answer</button>`
              : ""
          }
          <button type="button" class="btn btn-gold" data-quiz="request-submit">Submit Answers</button>
        </div>
      </div>

      <p class="shortcut-hint muted-text">Keyboard: 1–4 select option &middot; &larr;/&rarr; navigate &middot; F flag &middot; Enter check/next</p>
    </div>
  `;
}

export function renderFlashcardViewHtml(state) {
  const session = state.activeSession;
  if (!session || !session.questions?.length) {
    return `<div class="card empty-box"><p>No flashcards available.</p></div>`;
  }
  const idx = session.currentIndex;
  const q = session.questions[idx];
  const flipped = Boolean(session.flashFlipped);
  const status = session.flashResults?.[q.id] || null;
  const pct = Math.round(((idx + 1) / session.questions.length) * 100);

  return `
    <div class="card stage-card">
      <div class="quiz-header-row">
        <div>
          <span class="badge-pill badge-gold">Flashcards &middot; ${escapeHtml(session.typeLabel)}</span>
          <div class="quiz-counter">Card ${idx + 1} of ${session.questions.length}</div>
        </div>
        <button type="button" class="btn btn-secondary btn-sm" data-quiz="finish-flashcards">Finish Deck</button>
      </div>
      <div class="progress-track"><div class="progress-fill" style="width:${pct}%"></div></div>

      <div class="flashcard-shell${flipped ? " is-flipped" : ""}">
        <div class="flashcard-head">
          <span class="badge-pill">${escapeHtml(q.difficulty || "medium")}</span>
          <button type="button" class="icon-pill-btn" data-quiz="speak-q">${icon("volume", { size: 15 })} Speak</button>
        </div>
        ${
          !flipped
            ? `<div class="flashcard-body">
                <div class="muted-text">FRONT &middot; QUESTION</div>
                <h3 class="flashcard-prompt">${escapeHtml(q.prompt)}</h3>
                ${q.options ? `<ul class="flashcard-opts">${q.options.map((o) => `<li>${escapeHtml(o)}</li>`).join("")}</ul>` : ""}
              </div>`
            : `<div class="flashcard-body">
                <div class="muted-text">BACK &middot; ANSWER &amp; EXPLANATION</div>
                <div class="flashcard-answer">${escapeHtml(formatCorrectAnswer(session.typeKey, q))}</div>
                ${q.explanation ? `<p class="muted-text">${escapeHtml(q.explanation)}</p>` : ""}
              </div>`
        }
        <button type="button" class="btn btn-primary" data-quiz="flip-flashcard">${flipped ? "Show Question" : "Flip Card"}</button>
      </div>

      <div class="quiz-footer-bar">
        <button type="button" class="btn btn-secondary" data-quiz="prev-q" ${idx === 0 ? "disabled" : ""}>Previous</button>
        <div class="btn-group">
          <button type="button" class="btn btn-secondary${status === "again" ? " is-selected" : ""}" data-quiz="flash-mark" data-status="again">Review Again</button>
          <button type="button" class="btn btn-gold${status === "got" ? " is-selected" : ""}" data-quiz="flash-mark" data-status="got">${icon("check", { size: 16 })} Got It</button>
        </div>
      </div>
    </div>
  `;
}

export function renderResultsViewHtml(state) {
  const ev = state.lastEvaluation;
  const session = state.activeSession;
  if (!ev || !session) return "";

  const prevSame = (state.attempts || []).find(
    (a) =>
      a.id !== state.lastAttemptId &&
      a.chapterId === session.chapterId &&
      a.typeKey === session.typeKey &&
      a.mode !== "flashcards"
  );
  const delta = prevSame ? ev.percentage - prevSame.percentage : null;

  const wrongCount = ev.incorrect;
  const nextSuggestion =
    ev.percentage >= 85
      ? "Try a Hard-filtered quiz or Exam Simulation next, or move to the next chapter."
      : wrongCount > 0
      ? `Review the ${wrongCount} missed question${wrongCount === 1 ? "" : "s"} below, then click "Retry Only Wrong Questions".`
      : "Continue building your streak with another topic.";

  return `
    <div class="card stage-card">
      <span class="course-code-pill">${escapeHtml(session.courseCode || "")} &middot; ${escapeHtml(session.chapterTitle || "")} &middot; ${escapeHtml(session.typeLabel)}</span>

      <div class="result-hero">
        <div class="result-score-ring">${ev.percentage}%</div>
        <div>
          <h2 class="stage-heading">${ev.correct} / ${ev.total} Correct</h2>
          <p>${escapeHtml(getPerformanceMessage(ev.percentage))}</p>
          <div class="meta-pills">
            ${session.timeTakenSec !== undefined ? `<span class="badge-pill">Time: ${formatDuration(session.timeTakenSec)}</span>` : ""}
            ${delta !== null ? `<span class="badge-pill badge-gold">${delta >= 0 ? `+${delta}%` : `${delta}%`} vs previous attempt</span>` : ""}
            ${ev.luckyGuesses > 0 ? `<span class="badge-pill">Lucky guesses: ${ev.luckyGuesses}</span>` : ""}
            ${ev.speedBonus > 0 ? `<span class="badge-pill badge-gold">Speed bonus: +${ev.speedBonus} pts</span>` : ""}
          </div>
        </div>
      </div>

      <div class="smart-prompt-banner">
        <div class="smart-prompt-text">${icon("lightbulb", { size: 17 })} <span><strong>What to review next:</strong> ${escapeHtml(nextSuggestion)}</span></div>
      </div>

      <div class="action-bar-row">
        <button type="button" class="btn btn-primary" data-action="open-review">Review Answers</button>
        <button type="button" class="btn btn-gold" data-action="retry-session">Retry</button>
        ${wrongCount > 0 ? `<button type="button" class="btn btn-secondary" data-action="retry-wrong">Retry Only Wrong (${wrongCount})</button>` : ""}
        <button type="button" class="btn btn-secondary" data-action="back-to-chapter">Back to Chapter</button>
      </div>
    </div>
  `;
}

export function renderReviewViewHtml(state) {
  const ev = state.lastEvaluation;
  const session = state.activeSession;
  if (!ev || !session) return "";

  const filter = state.reviewFilter || "all";
  const filtered = filterReviewItems(ev.items, filter);

  const counts = {
    all: ev.items.length,
    correct: filterReviewItems(ev.items, "correct").length,
    incorrect: filterReviewItems(ev.items, "incorrect").length,
    flagged: filterReviewItems(ev.items, "flagged").length,
    unanswered: filterReviewItems(ev.items, "unanswered").length,
    lucky: filterReviewItems(ev.items, "lucky").length
  };

  const filters = [
    { key: "all", label: `All (${counts.all})` },
    { key: "correct", label: `Correct (${counts.correct})` },
    { key: "incorrect", label: `Incorrect (${counts.incorrect})` },
    { key: "flagged", label: `Flagged (${counts.flagged})` },
    { key: "unanswered", label: `Unanswered (${counts.unanswered})` },
    { key: "lucky", label: `Lucky Guesses (${counts.lucky})` }
  ];

  return `
    <div class="card stage-card">
      <div class="section-head-row">
        <div>
          <h2 class="stage-heading">Answer Review &middot; ${ev.correct}/${ev.total} (${ev.percentage}%)</h2>
          <p class="muted-text">${escapeHtml(session.chapterTitle || "")} &middot; ${escapeHtml(session.typeLabel)}</p>
        </div>
        <div class="btn-group">
          <button type="button" class="btn btn-gold btn-sm" data-action="retry-session">Retry</button>
          <button type="button" class="btn btn-secondary btn-sm" data-action="back-to-results">Results</button>
        </div>
      </div>

      <div class="filter-tabs" role="tablist" aria-label="Review filters">
        ${filters
          .map(
            (f) => `<button type="button" class="filter-tab${filter === f.key ? " is-active" : ""}" data-action="set-review-filter" data-filter="${f.key}">${escapeHtml(f.label)}</button>`
          )
          .join("")}
      </div>

      <div class="review-list">
        ${
          !filtered.length
            ? `<div class="empty-box">No questions match this filter.</div>`
            : filtered
                .map((entry) => {
                  const q = entry.question;
                  const ok = entry.evaluation.isCorrect;
                  const cls = ok ? "is-correct" : "is-incorrect";
                  const marker = ok
                    ? `<span class="ans-badge is-correct">${icon("check", { size: 14 })} Correct</span>`
                    : `<span class="ans-badge is-incorrect">${icon("x", { size: 14 })} Incorrect</span>`;
                  const note = state.notes?.[q.id]?.note || entry.note;

                  return `
                    <article class="review-card ${cls}">
                      <div class="review-card-head">
                        <div class="meta-pills">
                          <span class="badge-pill">Q${entry.index + 1}</span>
                          ${marker}
                          ${entry.flagged ? `<span class="badge-pill badge-gold">Flagged</span>` : ""}
                          ${entry.confidence ? `<span class="badge-pill">${entry.confidence === "sure" ? "Confident: Sure" : "Not sure"}</span>` : ""}
                        </div>
                        ${
                          session.typeKey === "shortAnswer" && !ok
                            ? `<button type="button" class="btn btn-secondary btn-sm" data-action="self-mark-right" data-qid="${escapeHtml(q.id)}">I was right</button>`
                            : ""
                        }
                      </div>
                      <h4 class="review-prompt">${escapeHtml(q.prompt)}</h4>
                      <div class="review-line"><strong>Your Answer:</strong> ${escapeHtml(formatUserAnswer(session.typeKey, q, entry.userAnswer))}</div>
                      <div class="review-line"><strong>${session.typeKey === "shortAnswer" ? "Model Answer" : "Correct Answer"}:</strong> ${escapeHtml(formatCorrectAnswer(session.typeKey, q))}</div>
                      ${q.explanation ? `<div class="review-line"><strong>Explanation:</strong> ${escapeHtml(q.explanation)}</div>` : ""}
                      ${note ? `<div class="review-note"><strong>Your Note:</strong> ${escapeHtml(note)}</div>` : ""}
                    </article>
                  `;
                })
                .join("")
        }
      </div>
    </div>
  `;
}
