/**
 * js/ui/course-tree.js — Same-Screen Accordion Course Browser & Clickable Breadcrumb
 * Hierarchy: Department -> Course (grouped by category) -> Chapter -> 5 Question Type Cards.
 */
import { QUESTION_TYPES } from "../config.js";
import { icon } from "../icons.js";
import { getChapterMastery, getCourseCompletion, getTypeMastery } from "../analytics.js";
import { findChapter, findCourse, findDepartment, getTypeMeta } from "../state.js";
import { escapeHtml, renderProgressRing } from "./utils.js";

function groupByCategory(courses) {
  const groups = [];
  const map = new Map();
  for (const c of courses || []) {
    const cat = c.category || "Core Courses";
    if (!map.has(cat)) {
      const grp = { category: cat, courses: [] };
      map.set(cat, grp);
      groups.push(grp);
    }
    map.get(cat).courses.push(c);
  }
  return groups;
}

export function renderBreadcrumbHtml(state) {
  const dept = state.openDeptId ? findDepartment(state.openDeptId) : null;
  const course = dept && state.openCourseId ? findCourse(dept.id, state.openCourseId) : null;
  const chapter = course && state.openChapterId ? findChapter(dept.id, course.id, state.openChapterId) : null;
  const typeMeta = state.selectedTypeKey ? getTypeMeta(state.selectedTypeKey) : null;

  const crumbs = [{ level: "home", label: "Home", current: !dept && state.activeTab === "home" }];
  if (dept) {
    crumbs.push({ level: "dept", label: dept.name, current: !course });
  }
  if (course) {
    crumbs.push({ level: "course", label: course.code || course.name, current: !chapter });
  }
  if (chapter) {
    crumbs.push({ level: "chapter", label: chapter.title, current: !typeMeta });
  }
  if (typeMeta) {
    crumbs.push({ level: "type", label: typeMeta.label, current: true });
  }

  return crumbs
    .map((c, idx) => {
      const sep = idx > 0 ? `<span class="crumb-sep" aria-hidden="true">&rsaquo;</span>` : "";
      return `${sep}<button type="button" class="crumb-btn${c.current ? " is-current" : ""}" data-nav="crumb" data-level="${escapeHtml(c.level)}"${c.current ? ' aria-current="page"' : ""}>${escapeHtml(c.label)}</button>`;
    })
    .join("");
}

export function renderCourseTreeHtml(state) {
  const depts = state.content?.departments || [];
  if (!depts.length) {
    return `
      <div class="empty-box">
        <p><strong>No departments available yet.</strong></p>
        <p>Switch to Profile &rsaquo; Instructor Mode to add departments or import a JSON content pack.</p>
      </div>
    `;
  }

  const pinnedSet = new Set(state.profile?.pinnedCourseIds || []);

  return depts
    .map((dept) => {
      const isDeptOpen = state.openDeptId === dept.id;
      const courses = dept.courses || [];
      const deptIcon = icon(dept.icon || "book", { size: 18 });
      const groups = groupByCategory(courses);

      const coursesHtml = !courses.length
        ? `<div class="empty-box">No courses added to this department yet.</div>`
        : groups
            .map((grp) => {
              const itemsHtml = grp.courses
                .map((course) => {
                  const isCourseOpen = isDeptOpen && state.openCourseId === course.id;
                  const isPinned = pinnedSet.has(course.id);
                  const completion = getCourseCompletion(course, state.attempts);
                  const chapters = course.chapters || [];

                  const chaptersHtml = !chapters.length
                    ? `<div class="empty-box">No chapters in this course yet.</div>`
                    : chapters
                        .map((ch) => {
                          const isChapterOpen = isCourseOpen && state.openChapterId === ch.id;
                          const chMastery = getChapterMastery(state.attempts, ch.id);

                          const typesHtml = QUESTION_TYPES.map((t) => {
                            const count = (ch.questions?.[t.key] || []).length;
                            const isSelected = isChapterOpen && state.selectedTypeKey === t.key;
                            const tMastery = getTypeMastery(state.attempts, ch.id, t.key);
                            const bestStr = tMastery.best !== null ? `Best: ${tMastery.best}%` : "Not attempted";

                            return `
                              <button type="button"
                                class="type-card-btn${isSelected ? " is-active" : ""}"
                                data-nav="select-type"
                                data-dept="${escapeHtml(dept.id)}"
                                data-course="${escapeHtml(course.id)}"
                                data-chapter="${escapeHtml(ch.id)}"
                                data-type="${escapeHtml(t.key)}"
                                aria-pressed="${isSelected ? "true" : "false"}">
                                <span class="type-card-main">
                                  <span class="type-icon-wrap">${icon(t.icon, { size: 16 })}</span>
                                  <span class="type-text-col">
                                    <span class="type-title">${escapeHtml(t.label)}</span>
                                    <span class="type-sub">${escapeHtml(bestStr)} &middot; <span class="mastery-tag tier-${tMastery.tier}">${escapeHtml(tMastery.label)}</span></span>
                                  </span>
                                </span>
                                <span class="count-pill">${count} Q${count === 1 ? "" : "s"}</span>
                              </button>
                            `;
                          }).join("");

                          return `
                            <div class="acc-chapter${isChapterOpen ? " is-open" : ""}">
                              <button type="button"
                                class="acc-trigger acc-chapter-trigger"
                                data-nav="toggle-chapter"
                                data-dept="${escapeHtml(dept.id)}"
                                data-course="${escapeHtml(course.id)}"
                                data-chapter="${escapeHtml(ch.id)}"
                                aria-expanded="${isChapterOpen ? "true" : "false"}">
                                <span class="acc-trigger-info">
                                  <span class="chapter-name">${escapeHtml(ch.title)}</span>
                                  <span class="chapter-meta">
                                    <span class="mastery-dot tier-${chMastery.tier}" aria-hidden="true"></span>
                                    ${escapeHtml(chMastery.label)}
                                  </span>
                                </span>
                                ${icon("chevron", { size: 16, className: "chevron-svg" })}
                              </button>
                              <div class="acc-panel">
                                <div class="acc-panel-inner">
                                  <div class="types-stack" role="group" aria-label="Question types for ${escapeHtml(ch.title)}">
                                    ${typesHtml}
                                  </div>
                                </div>
                              </div>
                            </div>
                          `;
                        })
                        .join("");

                  return `
                    <div class="acc-course${isCourseOpen ? " is-open" : ""}">
                      <div class="acc-course-header">
                        <button type="button"
                          class="acc-trigger acc-course-trigger"
                          data-nav="toggle-course"
                          data-dept="${escapeHtml(dept.id)}"
                          data-course="${escapeHtml(course.id)}"
                          aria-expanded="${isCourseOpen ? "true" : "false"}">
                          <span class="acc-course-ring">${renderProgressRing(completion.completionPct, { size: 38, stroke: 3.5 })}</span>
                          <span class="acc-trigger-info">
                            <span class="course-code-pill">${escapeHtml(course.code || "COURSE")}</span>
                            <span class="course-name">${escapeHtml(course.name)}</span>
                            <span class="course-meta">${chapters.length} chapter${chapters.length === 1 ? "" : "s"} &middot; ${completion.avgBestPct ? `Avg ${completion.avgBestPct}%` : "New"}</span>
                          </span>
                          ${icon("chevron", { size: 16, className: "chevron-svg" })}
                        </button>
                        <button type="button"
                          class="pin-btn${isPinned ? " is-pinned" : ""}"
                          data-action="toggle-pin"
                          data-course="${escapeHtml(course.id)}"
                          aria-label="${isPinned ? "Unpin" : "Pin"} ${escapeHtml(course.name)}"
                          title="${isPinned ? "Pinned course" : "Pin course"}">
                          ${icon("star", { size: 16, filled: isPinned })}
                        </button>
                      </div>
                      <div class="acc-panel">
                        <div class="acc-panel-inner">
                          <div class="chapters-stack">${chaptersHtml}</div>
                        </div>
                      </div>
                    </div>
                  `;
                })
                .join("");

              return `<div class="course-cat-label">${escapeHtml(grp.category)}</div>${itemsHtml}`;
            })
            .join("");

      return `
        <article class="acc-dept${isDeptOpen ? " is-open" : ""}">
          <button type="button"
            class="acc-trigger acc-dept-trigger"
            data-nav="toggle-dept"
            data-dept="${escapeHtml(dept.id)}"
            aria-expanded="${isDeptOpen ? "true" : "false"}">
            <span class="dept-icon-box">${deptIcon}</span>
            <span class="acc-trigger-info">
              <span class="dept-name">${escapeHtml(dept.name)}</span>
              <span class="dept-desc">${courses.length} course${courses.length === 1 ? "" : "s"} &middot; ${escapeHtml(dept.description || "")}</span>
            </span>
            ${icon("chevron", { size: 18, className: "chevron-svg" })}
          </button>
          <div class="acc-panel">
            <div class="acc-panel-inner">
              <div class="courses-stack">${coursesHtml}</div>
            </div>
          </div>
        </article>
      `;
    })
    .join("");
}
