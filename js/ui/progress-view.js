/**
 * js/ui/progress-view.js — "My Progress" Analytics Dashboard (Pure Inline SVG Charts),
 * Badges, Personal Records, Weekly Summary, Printable Certificate, & Attempt History.
 */
import { CONFIG } from "../config.js";
import { computeAnalytics, getCourseCompletion } from "../analytics.js";
import { icon } from "../icons.js";
import { escapeHtml, formatDateShort, formatDuration } from "./utils.js";

function renderLineChartSvg(points) {
  if (!points || points.length === 0) {
    return `<div class="empty-box">Complete at least one graded session to plot accuracy over time.</div>`;
  }
  const w = 520;
  const h = 180;
  const padL = 36;
  const padR = 16;
  const padT = 16;
  const padB = 28;
  const innerW = w - padL - padR;
  const innerH = h - padT - padB;

  const coords = points.map((pt, i) => {
    const x = points.length === 1 ? padL + innerW / 2 : padL + (i / (points.length - 1)) * innerW;
    const y = padT + innerH - (Math.max(0, Math.min(100, pt.percentage)) / 100) * innerH;
    return { x, y, ...pt };
  });

  const polylinePts = coords.map((c) => `${c.x.toFixed(1)},${c.y.toFixed(1)}`).join(" ");

  return `
    <svg class="analytics-svg" viewBox="0 0 ${w} ${h}" role="img" aria-label="Accuracy over time line chart">
      ${[0, 50, 100]
        .map((val) => {
          const y = padT + innerH - (val / 100) * innerH;
          return `
            <line x1="${padL}" y1="${y}" x2="${w - padR}" y2="${y}" class="chart-grid-line" />
            <text x="${padL - 6}" y="${y + 4}" text-anchor="end" class="chart-axis-text">${val}%</text>
          `;
        })
        .join("")}
      <polyline fill="none" class="chart-line-gold" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" points="${polylinePts}" />
      ${coords
        .map(
          (c) => `
          <circle cx="${c.x.toFixed(1)}" cy="${c.y.toFixed(1)}" r="4.5" class="chart-dot-navy">
            <title>${escapeHtml(c.title)}: ${c.percentage}%</title>
          </circle>
          <text x="${c.x.toFixed(1)}" y="${h - 8}" text-anchor="middle" class="chart-axis-text">${escapeHtml(c.label)}</text>
        `
        )
        .join("")}
    </svg>
  `;
}

function renderBarChartSvg(items, labelKey, valueKey, maxVal = 100, unit = "%") {
  if (!items || !items.length) {
    return `<div class="empty-box">No data recorded yet.</div>`;
  }
  const w = 480;
  const rowH = 34;
  const h = items.length * rowH + 12;
  const labelW = 108;
  const barMaxW = w - labelW - 58;

  return `
    <svg class="analytics-svg" viewBox="0 0 ${w} ${h}" role="img" aria-label="Performance bar chart">
      ${items
        .map((item, idx) => {
          const y = idx * rowH + 8;
          const val = Math.max(0, Number(item[valueKey]) || 0);
          const ratio = maxVal > 0 ? Math.min(1, val / maxVal) : 0;
          const bw = Math.max(val > 0 ? 4 : 0, ratio * barMaxW);
          return `
            <text x="${labelW - 8}" y="${y + 16}" text-anchor="end" class="chart-label-text">${escapeHtml(item[labelKey])}</text>
            <rect x="${labelW}" y="${y + 4}" width="${barMaxW}" height="16" rx="8" class="chart-bar-track" />
            <rect x="${labelW}" y="${y + 4}" width="${bw.toFixed(1)}" height="16" rx="8" class="chart-bar-gold" />
            <text x="${labelW + barMaxW + 8}" y="${y + 16}" class="chart-val-text">${val}${escapeHtml(unit)}</text>
          `;
        })
        .join("")}
    </svg>
  `;
}

function renderHeatmapSvg(days) {
  const cols = 12;
  const rows = 7;
  const cell = 16;
  const gap = 4;
  const w = cols * (cell + gap) + 8;
  const h = rows * (cell + gap) + 8;

  return `
    <svg class="heatmap-svg" viewBox="0 0 ${w} ${h}" role="img" aria-label="12-week study activity heatmap">
      ${days
        .map((d, idx) => {
          const col = Math.floor(idx / 7);
          const row = idx % 7;
          const x = col * (cell + gap) + 4;
          const y = row * (cell + gap) + 4;
          return `
            <rect x="${x}" y="${y}" width="${cell}" height="${cell}" rx="4" class="heat-lvl-${d.level}">
              <title>${escapeHtml(d.dateKey)}: ${d.questions} question${d.questions === 1 ? "" : "s"}</title>
            </rect>
          `;
        })
        .join("")}
    </svg>
  `;
}

export function renderProgressViewHtml(state, selectedCertCourseId = null) {
  const a = computeAnalytics(state.content, state.attempts);
  const studentName = state.profile?.studentName || "Student";

  const certCourses = [];
  for (const d of state.content?.departments || []) {
    for (const c of d.courses || []) {
      const comp = getCourseCompletion(c, state.attempts);
      if (comp.certificateEligible) {
        certCourses.push({ dept: d, course: c, comp });
      }
    }
  }
  const activeCert = certCourses.find((x) => x.course.id === selectedCertCourseId) || certCourses[0] || null;

  return `
    <div class="progress-stack">
      <div class="section-head-row">
        <div>
          <span class="badge-pill badge-gold">Offline Analytics</span>
          <h2 class="stage-heading">My Learning Progress</h2>
        </div>
      </div>

      <!-- Personal Records & Weekly Summary -->
      <div class="dashboard-two-col">
        <section class="card">
          <h3 class="card-title">${icon("award", { size: 17 })} Personal Records</h3>
          <div class="stats-strip">
            <div class="mini-stat">
              <span class="mini-stat-label">Best Score</span>
              <span class="mini-stat-val">${a.bestScore}%</span>
            </div>
            <div class="mini-stat">
              <span class="mini-stat-label">Fastest Quiz</span>
              <span class="mini-stat-val">${a.fastestQuizSec !== null ? formatDuration(a.fastestQuizSec) : "—"}</span>
            </div>
            <div class="mini-stat">
              <span class="mini-stat-label">Longest Streak</span>
              <span class="mini-stat-val">${a.longestStreak}d</span>
            </div>
            <div class="mini-stat">
              <span class="mini-stat-label">Total Qs</span>
              <span class="mini-stat-val">${a.totalQuestions}</span>
            </div>
          </div>
        </section>

        <section class="card">
          <h3 class="card-title">${icon("chart", { size: 17 })} Weekly Summary (Last 7 Days)</h3>
          <div class="stats-strip">
            <div class="mini-stat">
              <span class="mini-stat-label">Questions</span>
              <span class="mini-stat-val">${a.weeklySummary.questions}</span>
            </div>
            <div class="mini-stat">
              <span class="mini-stat-label">Weekly Accuracy</span>
              <span class="mini-stat-val">${a.weeklySummary.accuracy}%</span>
            </div>
            <div class="mini-stat">
              <span class="mini-stat-label">Avg Sec / Q</span>
              <span class="mini-stat-val">${a.avgSecPerQuestion}s</span>
            </div>
          </div>
          <p class="muted-text">Best: <strong>${escapeHtml(a.weeklySummary.bestSubject)}</strong> &middot; Weakest: <strong>${escapeHtml(a.weeklySummary.weakestSubject)}</strong></p>
        </section>
      </div>

      <!-- Accuracy Over Time & Activity Heatmap -->
      <div class="dashboard-two-col">
        <section class="card">
          <h3 class="card-title">Accuracy Over Time</h3>
          ${renderLineChartSvg(a.timeline)}
        </section>

        <section class="card">
          <div class="section-head-row">
            <h3 class="card-title">Activity Heatmap (12 Weeks)</h3>
            <span class="muted-text">Gold intensity = daily volume</span>
          </div>
          <div class="heatmap-wrap">${renderHeatmapSvg(a.heatmapDays)}</div>
        </section>
      </div>

      <!-- Course Performance, Type Performance & Study Time -->
      <div class="dashboard-two-col">
        <section class="card">
          <h3 class="card-title">Performance by Course</h3>
          ${renderBarChartSvg(a.byCourse, "code", "avg", 100, "%")}
        </section>

        <section class="card">
          <h3 class="card-title">Performance by Question Type</h3>
          ${renderBarChartSvg(a.byType, "label", "avg", 100, "%")}
        </section>
      </div>

      <div class="dashboard-two-col">
        <section class="card">
          <h3 class="card-title">Study Time (Minutes / Day)</h3>
          ${renderBarChartSvg(
            a.studyTimeDays,
            "label",
            "minutes",
            Math.max(15, ...a.studyTimeDays.map((d) => d.minutes)),
            "m"
          )}
        </section>

        <section class="card">
          <h3 class="card-title">Strongest &amp; Weakest Chapters</h3>
          ${
            !a.strongestChapters.length
              ? `<div class="empty-box">Complete chapter quizzes to rank strengths and weak areas.</div>`
              : `<div class="rankings-grid">
                  <div>
                    <div class="mini-stat-label">Strongest</div>
                    ${a.strongestChapters.map((c) => `<div class="rank-row"><span>${escapeHtml(c.title)}</span><strong>${c.avg}%</strong></div>`).join("")}
                  </div>
                  <div>
                    <div class="mini-stat-label">Needs Review</div>
                    ${a.weakestChapters.map((c) => `<div class="rank-row"><span>${escapeHtml(c.title)}</span><strong>${c.avg}%</strong></div>`).join("")}
                  </div>
                </div>`
          }
        </section>
      </div>

      <!-- Badges Shelf -->
      <section class="card">
        <h3 class="card-title">${icon("award", { size: 17 })} Achievements</h3>
        <div class="badges-grid">
          ${a.badges
            .map(
              (b) => `
            <div class="badge-tile${b.unlocked ? " is-unlocked" : ""}">
              <span class="badge-emblem">${icon("award", { size: 22, filled: b.unlocked })}</span>
              <div>
                <strong>${escapeHtml(b.title)}</strong>
                <div class="muted-text">${escapeHtml(b.description)}</div>
              </div>
            </div>`
            )
            .join("")}
        </div>
      </section>

      <!-- Printable Certificate of Completion -->
      <section class="card">
        <div class="section-head-row">
          <div>
            <h3 class="card-title">${icon("cap", { size: 18 })} Certificate of Completion</h3>
            <p class="muted-text">Earned when at least 50% of a course's question sets are completed with &ge; ${CONFIG.CERTIFICATE_PASS_PERCENT}% average best score.</p>
          </div>
          ${
            activeCert
              ? `<button type="button" class="btn btn-gold btn-sm" data-action="print-certificate">Print Certificate</button>`
              : ""
          }
        </div>
        ${
          !certCourses.length
            ? `<div class="empty-box">Keep practicing! Complete at least half of any course with &ge; ${CONFIG.CERTIFICATE_PASS_PERCENT}% average best score to unlock a printable gold-bordered certificate.</div>`
            : `
              <div class="field-group" style="max-width:340px;margin-bottom:14px;">
                <label>Earned Course Certificate</label>
                <select data-action="select-cert-course">
                  ${certCourses.map((x) => `<option value="${escapeHtml(x.course.id)}"${activeCert && x.course.id === activeCert.course.id ? " selected" : ""}>${escapeHtml(x.course.code)}: ${escapeHtml(x.course.name)} (${x.comp.avgBestPct}%)</option>`).join("")}
                </select>
              </div>
              <div id="print-certificate-root" class="certificate-frame">
                <div class="certificate-inner">
                  <div class="cert-brand">${icon("cap", { size: 28 })} ${escapeHtml(CONFIG.APP_NAME)} Academic Certificate</div>
                  <h3>Certificate of Completion</h3>
                  <p>This certifies that</p>
                  <div class="cert-student">${escapeHtml(studentName)}</div>
                  <p>has achieved mastery-level performance in</p>
                  <div class="cert-course">${escapeHtml(activeCert.course.code)} &mdash; ${escapeHtml(activeCert.course.name)}</div>
                  <div class="cert-stats">Average Score: <strong>${activeCert.comp.avgBestPct}%</strong> &middot; Coverage: <strong>${activeCert.comp.completionPct}%</strong></div>
                  <div class="cert-date">Issued offline on ${new Date().toLocaleDateString()}</div>
                </div>
              </div>
            `
        }
      </section>

      <!-- Full Attempt History -->
      <section class="card">
        <h3 class="card-title">Full Attempt History (${(state.attempts || []).length})</h3>
        ${
          !(state.attempts || []).length
            ? `<div class="empty-box">No attempts recorded yet.</div>`
            : `<div class="recent-list">
                ${(state.attempts || [])
                  .map(
                    (att) => `
                  <button type="button" class="recent-item-btn" data-action="open-attempt-review" data-attempt-id="${escapeHtml(att.id)}">
                    <div>
                      <div class="recent-item-title">${escapeHtml(att.chapterTitle || "Session")} &middot; ${escapeHtml(att.typeLabel || att.typeKey)}</div>
                      <div class="muted-text">${escapeHtml(att.courseCode || "")} &middot; ${escapeHtml(att.mode || "practice")} &middot; ${formatDateShort(att.completedAt)}</div>
                    </div>
                    <span class="score-pill">${att.correct}/${att.total} (${att.percentage}%)</span>
                  </button>`
                  )
                  .join("")}
              </div>`
        }
      </section>
    </div>
  `;
}
