/**
 * js/ui/dashboard.js — ExamReady Home Dashboard & Instant Search View
 */
import { CONFIG, QUESTION_TYPES } from "../config.js";
import { computeAnalytics, getCourseCompletion } from "../analytics.js";
import { icon } from "../icons.js";
import { countDueQuestions, detectWeakTopicSuggestion } from "../srs.js";
import { findChapter, findCourseById, getTypeMeta, searchContent } from "../state.js";
import { escapeHtml, formatDateShort, renderProgressRing } from "./utils.js";

export function renderSearchViewHtml(state) {
  const query = state.searchQuery || "";
  const matches = searchContent(query);

  return `
    <section class="panel-section">
      <div class="section-head-row">
        <div>
          <span class="badge-pill">Local Offline Search</span>
          <h2 class="section-title">Results for &ldquo;${escapeHtml(query)}&rdquo;</h2>
        </div>
        <button type="button" class="btn btn-secondary btn-sm" data-action="clear-search">Close Search</button>
      </div>
      ${
        !matches.length
          ? `<div class="empty-box"><p>No matching departments, courses, chapters, or questions found.</p></div>`
          : `<div class="search-results-list">
              ${matches
                .map(
                  (m) => `
                <button type="button" class="search-result-card"
                  data-action="jump-search"
                  data-dept="${escapeHtml(m.deptId || "")}"
                  data-course="${escapeHtml(m.courseId || "")}"
                  data-chapter="${escapeHtml(m.chapterId || "")}"
                  data-type="${escapeHtml(m.typeKey || "")}">
                  <span class="badge-pill">${escapeHtml(m.kind)}</span>
                  <span class="search-result-title">${escapeHtml(m.title)}</span>
                  <span class="search-result-sub">${escapeHtml(m.subtitle)}</span>
                </button>`
                )
                .join("")}
            </div>`
      }
    </section>
  `;
}

export function renderDashboardHtml(state, inProgress) {
  const profile = state.profile || {};
  const studentName = profile.studentName || "Student";
  const dailyGoal = profile.dailyGoal || CONFIG.DEFAULT_DAILY_GOAL;
  const analytics = computeAnalytics(state.content, state.attempts);
  const goalPct = Math.min(100, Math.round((analytics.todayQuestions / dailyGoal) * 100));
  const dueCount = countDueQuestions(state.content, state.srs);
  const weakSuggestion = detectWeakTopicSuggestion(state.content, state.attempts);

  // Determine Continue Card context
  let continueCardHtml = "";
  if (inProgress && inProgress.chapterId && inProgress.typeKey) {
    const typeMeta = getTypeMeta(inProgress.typeKey);
    const total = (inProgress.questions || []).length || 1;
    const answered = Object.keys(inProgress.answers || {}).length;
    const pct = Math.round((answered / total) * 100);
    continueCardHtml = `
      <div class="card card-accent continue-card">
        <div class="continue-top">
          <div>
            <span class="badge-pill badge-gold">In-Progress Session Saved</span>
            <h3 class="card-title">${escapeHtml(inProgress.chapterTitle || "Saved Quiz")} &middot; ${escapeHtml(typeMeta?.label || inProgress.typeKey)}</h3>
            <p class="card-sub">${answered} of ${total} questions answered (${inProgress.mode || "practice"} mode)</p>
          </div>
          <button type="button" class="btn btn-gold" data-action="resume-inprogress">Resume Session</button>
        </div>
        <div class="progress-track"><div class="progress-fill" style="width:${pct}%"></div></div>
      </div>
    `;
  } else {
    const lastPos = profile.lastPosition || {};
    const ch =
      lastPos.openDeptId && lastPos.openCourseId && lastPos.openChapterId
        ? findChapter(lastPos.openDeptId, lastPos.openCourseId, lastPos.openChapterId)
        : null;
    if (ch) {
      const tKey = lastPos.selectedTypeKey || "multipleChoice";
      const typeMeta = getTypeMeta(tKey);
      continueCardHtml = `
        <div class="card continue-card">
          <div class="continue-top">
            <div>
              <span class="badge-pill">Continue Studying</span>
              <h3 class="card-title">${escapeHtml(ch.title)}</h3>
              <p class="card-sub">Next suggested format: ${escapeHtml(typeMeta?.label || "Multiple Choice")}</p>
            </div>
            <button type="button" class="btn btn-primary"
              data-nav="select-type"
              data-dept="${escapeHtml(lastPos.openDeptId)}"
              data-course="${escapeHtml(lastPos.openCourseId)}"
              data-chapter="${escapeHtml(lastPos.openChapterId)}"
              data-type="${escapeHtml(tKey)}">
              Open Module
            </button>
          </div>
        </div>
      `;
    }
  }

  // Exam Countdowns
  const countdowns = Array.isArray(profile.examCountdowns) ? profile.examCountdowns : [];
  const todayMidnight = new Date();
  todayMidnight.setHours(0, 0, 0, 0);

  const countdownHtml = countdowns.length
    ? countdowns
        .map((cd) => {
          const found = findCourseById(cd.courseId);
          const examMs = new Date(`${cd.examDate}T00:00:00`).getTime();
          const daysLeft = Math.max(0, Math.ceil((examMs - todayMidnight.getTime()) / 86400000));
          const comp = found ? getCourseCompletion(found.course, state.attempts) : { totalSlots: 10, completedSlots: 0 };
          const remainingQs = Math.max(10, (comp.totalSlots - comp.completedSlots) * 6);
          const suggestedDaily = daysLeft > 0 ? Math.max(5, Math.ceil(remainingQs / daysLeft)) : remainingQs;

          return `
            <div class="countdown-row">
              <div>
                <strong>${escapeHtml(found ? `${found.course.code}: ${found.course.name}` : cd.title || "Upcoming Exam")}</strong>
                <div class="muted-text">Exam: ${escapeHtml(cd.examDate)} &middot; Suggested target: <strong>${suggestedDaily} Qs/day</strong></div>
              </div>
              <div class="countdown-actions">
                <span class="badge-pill badge-gold">${daysLeft} day${daysLeft === 1 ? "" : "s"} left</span>
                <button type="button" class="icon-btn" data-action="remove-countdown" data-id="${escapeHtml(cd.id)}" aria-label="Remove countdown">${icon("x", { size: 15 })}</button>
              </div>
            </div>
          `;
        })
        .join("")
    : `<p class="muted-text">No exam dates added yet. Add a target exam below to calculate your recommended daily question pace.</p>`;

  const allCourses = [];
  for (const d of state.content?.departments || []) {
    for (const c of d.courses || []) allCourses.push({ dept: d, course: c });
  }

  // Pinned Courses
  const pinnedIds = new Set(profile.pinnedCourseIds || []);
  const pinnedCourses = allCourses.filter(({ course }) => pinnedIds.has(course.id));

  const pinnedHtml = pinnedCourses.length
    ? `<div class="pinned-grid">
        ${pinnedCourses
          .map(({ dept, course }) => {
            const comp = getCourseCompletion(course, state.attempts);
            return `
              <button type="button" class="pinned-card"
                data-action="jump-course"
                data-dept="${escapeHtml(dept.id)}"
                data-course="${escapeHtml(course.id)}">
                ${renderProgressRing(comp.completionPct, { size: 46, stroke: 4 })}
                <div class="pinned-card-body">
                  <span class="course-code-pill">${escapeHtml(course.code)}</span>
                  <div class="pinned-title">${escapeHtml(course.name)}</div>
                  <div class="muted-text">${comp.completedSlots}/${comp.totalSlots} sets &middot; Avg ${comp.avgBestPct}%</div>
                </div>
              </button>
            `;
          })
          .join("")}
      </div>`
    : `<p class="muted-text">Star any course in the sidebar to pin it here for instant access.</p>`;

  // Recent Results
  const recent = (state.attempts || []).slice(0, 5);
  const recentHtml = recent.length
    ? `<div class="recent-list">
        ${recent
          .map(
            (att) => `
          <button type="button" class="recent-item-btn" data-action="open-attempt-review" data-attempt-id="${escapeHtml(att.id)}">
            <div>
              <div class="recent-item-title">${escapeHtml(att.chapterTitle || "Mixed Practice")} &middot; ${escapeHtml(att.typeLabel || att.typeKey)}</div>
              <div class="muted-text">${escapeHtml(att.courseCode || "")} &middot; ${escapeHtml(att.mode || "practice")} &middot; ${formatDateShort(att.completedAt)}</div>
            </div>
            <span class="score-pill">${att.correct}/${att.total} (${att.percentage}%)</span>
          </button>`
          )
          .join("")}
      </div>`
    : `<p class="muted-text">Complete any practice set or exam simulation to see your results history here.</p>`;

  return `
    <div class="dashboard-stack">
      <!-- Greeting + Daily Goal + Streak Hero -->
      <section class="hero-grid">
        <div class="card hero-welcome">
          <div class="hero-eyebrow">${icon("cap", { size: 18 })} ${escapeHtml(CONFIG.APP_NAME)} Academic Workspace</div>
          <h2 class="hero-heading">Welcome back, ${escapeHtml(studentName)}</h2>
          <p class="muted-text">All courses, analytics, and spaced repetition run 100% offline on this device. ${dueCount > 0 ? `<strong>${dueCount}</strong> question${dueCount === 1 ? "" : "s"} currently due for SRS review.` : "Pick a topic from the course tree or launch a quick study session."}</p>
        </div>

        <div class="card hero-stat-card">
          ${renderProgressRing(goalPct, { size: 68, stroke: 6, label: `${analytics.todayQuestions}/${dailyGoal}` })}
          <div>
            <div class="stat-kicker">Daily Goal</div>
            <div class="stat-big">${analytics.todayQuestions} / ${dailyGoal} Qs</div>
            <div class="muted-text">${goalPct >= 100 ? "Daily target achieved!" : `${Math.max(0, dailyGoal - analytics.todayQuestions)} remaining today`}</div>
          </div>
        </div>

        <div class="card hero-stat-card">
          <div class="streak-flame-box">${icon("flame", { size: 28, filled: analytics.currentStreak > 0 })}</div>
          <div>
            <div class="stat-kicker">Study Streak</div>
            <div class="stat-big">${analytics.currentStreak} day${analytics.currentStreak === 1 ? "" : "s"}</div>
            <div class="muted-text">Best: ${analytics.longestStreak} day${analytics.longestStreak === 1 ? "" : "s"}</div>
          </div>
        </div>
      </section>

      ${
        weakSuggestion
          ? `<div class="smart-prompt-banner" role="status">
              <div class="smart-prompt-text">${icon("lightbulb", { size: 18 })} <span>${escapeHtml(weakSuggestion.message)}</span></div>
              <button type="button" class="btn btn-gold btn-sm"
                data-nav="select-type"
                data-dept="${escapeHtml(weakSuggestion.deptId)}"
                data-course="${escapeHtml(weakSuggestion.courseId)}"
                data-chapter="${escapeHtml(weakSuggestion.chapterId)}"
                data-type="${escapeHtml(weakSuggestion.typeKey)}">
                Practice Now
              </button>
            </div>`
          : ""
      }

      ${continueCardHtml}

      <!-- Quick Actions -->
      <section class="card">
        <div class="section-head-row">
          <h3 class="card-title">Quick Study Launch</h3>
          <span class="muted-text">Single question type per session</span>
        </div>
        <div class="quick-actions-grid">
          <button type="button" class="quick-action-btn" data-action="quick-weak-spots">
            <span class="qa-icon">${icon("layers", { size: 20 })}</span>
            <span>
              <strong>Practice Weak Spots</strong>
              <small>${dueCount} SRS due/missed</small>
            </span>
          </button>
          <button type="button" class="quick-action-btn" data-action="quick-random">
            <span class="qa-icon">${icon("shuffle", { size: 20 })}</span>
            <span>
              <strong>Random Quiz</strong>
              <small>Surprise chapter &amp; type</small>
            </span>
          </button>
          <button type="button" class="quick-action-btn" data-action="quick-mock-exam">
            <span class="qa-icon">${icon("clock", { size: 20 })}</span>
            <span>
              <strong>Mock Exam</strong>
              <small>Timed simulation</small>
            </span>
          </button>
          <button type="button" class="quick-action-btn quick-action-gold" data-action="quick-daily-challenge">
            <span class="qa-icon">${icon("award", { size: 20 })}</span>
            <span>
              <strong>Daily Challenge</strong>
              <small>${CONFIG.DAILY_CHALLENGE_COUNT} curated questions</small>
            </span>
          </button>
        </div>
      </section>

      <!-- Pinned Courses & Exam Countdown -->
      <div class="dashboard-two-col">
        <section class="card">
          <div class="section-head-row">
            <h3 class="card-title">${icon("star", { size: 17, filled: true })} Pinned Courses</h3>
          </div>
          ${pinnedHtml}
        </section>

        <section class="card">
          <div class="section-head-row">
            <h3 class="card-title">${icon("clock", { size: 17 })} Exam Countdown</h3>
          </div>
          <div class="countdown-list">${countdownHtml}</div>
          <form class="inline-form" data-form="add-countdown">
            <select name="courseId" aria-label="Select course for exam countdown" required>
              ${allCourses.map(({ course }) => `<option value="${escapeHtml(course.id)}">${escapeHtml(course.code)}: ${escapeHtml(course.name)}</option>`).join("")}
            </select>
            <input type="date" name="examDate" aria-label="Exam date" required />
            <button type="submit" class="btn btn-primary btn-sm">Add Date</button>
          </form>
        </section>
      </div>

      <!-- Recent Results -->
      <section class="card">
        <div class="section-head-row">
          <h3 class="card-title">Recent Results</h3>
          ${(state.attempts || []).length ? `<button type="button" class="btn btn-secondary btn-sm" data-action="go-progress">View Full Analytics</button>` : ""}
        </div>
        ${recentHtml}
      </section>
    </div>
  `;
}
