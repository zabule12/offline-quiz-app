/**
 * js/ui/profile-editor.js — Profile, Accessibility & Preferences,
 * Instructor Mode PIN Gate, Content CRUD Editor, Image Attachment, JSON/CSV Import-Export,
 * Backup/Restore & Clear All Data.
 */
import { CONFIG, QUESTION_TYPES } from "../config.js";
import { icon } from "../icons.js";
import { getStorageBackendName } from "../storage.js";
import { escapeHtml } from "./utils.js";

const MATH_SYMBOLS = ["²", "³", "√", "∑", "≥", "≤", "≠", "±", "×", "÷", "π", "α", "θ", "Δ", "→"];

export function renderProfileAndSettingsHtml(state, editorState) {
  const profile = state.profile || {};
  const settings = state.settings || {};
  const depts = state.content?.departments || [];
  const backend = getStorageBackendName();

  // Resolve active editor selection
  const edDept = depts.find((d) => d.id === editorState.deptId) || depts[0] || null;
  const edCourses = edDept?.courses || [];
  const edCourse = edCourses.find((c) => c.id === editorState.courseId) || edCourses[0] || null;
  const edChapters = edCourse?.chapters || [];
  const edChapter = edChapters.find((ch) => ch.id === editorState.chapterId) || edChapters[0] || null;
  const edType = editorState.typeKey || "multipleChoice";
  const edQuestions = edChapter?.questions?.[edType] || [];

  return `
    <div class="profile-stack">
      <div class="section-head-row">
        <div>
          <span class="badge-pill">Storage: ${escapeHtml(backend)} &middot; v${escapeHtml(CONFIG.APP_VERSION)}</span>
          <h2 class="stage-heading">Profile, Settings &amp; Content Manager</h2>
        </div>
        ${
          state.instructorUnlocked
            ? `<button type="button" class="btn btn-gold btn-sm" data-action="lock-instructor">${icon("shield", { size: 15 })} Exit Instructor Mode</button>`
            : `<span class="badge-pill">Student Mode</span>`
        }
      </div>

      <div class="dashboard-two-col">
        <!-- Student Profile -->
        <section class="card">
          <h3 class="card-title">${icon("user", { size: 17 })} Student Profile</h3>
          <form class="stacked-form" data-form="save-profile">
            <label class="field-group">
              <span>Student Name</span>
              <input type="text" name="studentName" value="${escapeHtml(profile.studentName || "")}" required />
            </label>
            <label class="field-group">
              <span>Daily Question Goal</span>
              <input type="number" name="dailyGoal" min="5" max="200" value="${profile.dailyGoal || CONFIG.DEFAULT_DAILY_GOAL}" required />
            </label>
            <button type="submit" class="btn btn-primary">Save Profile</button>
          </form>
        </section>

        <!-- Accessibility & Preferences -->
        <section class="card">
          <h3 class="card-title">Accessibility &amp; Study Preferences</h3>
          <div class="settings-grid">
            <label class="field-group">
              <span>Theme</span>
              <select data-setting="theme">
                <option value="light"${settings.theme === "light" ? " selected" : ""}>Light (White &amp; Navy)</option>
                <option value="dark"${settings.theme === "dark" ? " selected" : ""}>Dark (Navy Dominant)</option>
              </select>
            </label>

            <label class="field-group">
              <span>Font Size</span>
              <select data-setting="fontSize">
                <option value="sm"${settings.fontSize === "sm" ? " selected" : ""}>Small (14px)</option>
                <option value="md"${settings.fontSize === "md" ? " selected" : ""}>Standard (16px)</option>
                <option value="lg"${settings.fontSize === "lg" ? " selected" : ""}>Large (18px)</option>
              </select>
            </label>

            <label class="field-group">
              <span>Language / Layout Direction</span>
              <select data-setting="language">
                <option value="en"${settings.language === "en" ? " selected" : ""}>English (LTR)</option>
                <option value="ar_rtl_demo"${settings.language === "ar_rtl_demo" ? " selected" : ""}>RTL Layout Preview</option>
              </select>
            </label>

            <label class="field-group">
              <span>Default Exam Timer (min)</span>
              <input type="number" min="1" max="120" value="${settings.examTimerMinutes || 15}" data-setting-num="examTimerMinutes" />
            </label>
          </div>

          <div class="toggle-chips-row">
            <label class="check-pill">
              <input type="checkbox"${settings.dyslexicFont ? " checked" : ""} data-setting-check="dyslexicFont" />
              <span>Dyslexia-friendly font &amp; spacing</span>
            </label>
            <label class="check-pill">
              <input type="checkbox"${settings.reducedMotion ? " checked" : ""} data-setting-check="reducedMotion" />
              <span>Reduced motion</span>
            </label>
            <label class="check-pill">
              <input type="checkbox"${settings.soundEnabled ? " checked" : ""} data-setting-check="soundEnabled" />
              <span>Audio feedback tones</span>
            </label>
            <label class="check-pill">
              <input type="checkbox"${settings.shuffleQuestions ? " checked" : ""} data-setting-check="shuffleQuestions" />
              <span>Shuffle questions by default</span>
            </label>
            <label class="check-pill">
              <input type="checkbox"${settings.shuffleOptions ? " checked" : ""} data-setting-check="shuffleOptions" />
              <span>Shuffle MC options by default</span>
            </label>
          </div>
        </section>
      </div>

      <!-- Data Backup, Import/Export & Reset -->
      <section class="card">
        <h3 class="card-title">${icon("download", { size: 17 })} Portable Content Packs &amp; Full Backup</h3>
        <div class="action-bar-row">
          <button type="button" class="btn btn-primary btn-sm" data-action="export-content-pack">${icon("download", { size: 15 })} Export Content Pack (.json)</button>
          <button type="button" class="btn btn-secondary btn-sm" data-action="export-full-backup">${icon("download", { size: 15 })} Backup All User Data (.json)</button>
          <button type="button" class="btn btn-secondary btn-sm" data-action="download-csv-template">${icon("download", { size: 15 })} Download CSV Template</button>
        </div>

        <div class="dashboard-two-col" style="margin-top:14px;">
          <label class="field-group">
            <span>Import Content Pack (.json) — safe ID merge</span>
            <input type="file" accept=".json,application/json" data-import="json-pack" />
          </label>
          <label class="field-group">
            <span>Restore Full User Backup (.json)</span>
            <input type="file" accept=".json,application/json" data-import="full-backup" />
          </label>
        </div>

        <div class="danger-zone">
          <div>
            <strong>Danger Zone</strong>
            <div class="muted-text">Reset all attempts, SRS schedules, notes, custom questions, and settings back to factory seed data.</div>
          </div>
          <button type="button" class="btn btn-secondary btn-sm" data-action="clear-all-data">${icon("trash", { size: 15 })} Clear All Data</button>
        </div>
      </section>

      <!-- Instructor Mode Gate or Content Editor -->
      ${
        !state.instructorUnlocked
          ? `<section class="card">
              <h3 class="card-title">${icon("shield", { size: 17 })} Instructor Content Authoring Mode</h3>
              <p class="muted-text">Unlock Instructor Mode to create, edit, or delete departments, courses, chapters, and questions of all 5 types (plus bulk CSV import &amp; local image attachments). Default PIN: <code>${escapeHtml(CONFIG.DEFAULT_INSTRUCTOR_PIN)}</code></p>
              <form class="inline-form" data-form="unlock-instructor">
                <input type="password" name="pin" placeholder="Enter Instructor PIN" aria-label="Instructor PIN" required />
                <button type="submit" class="btn btn-gold btn-sm">Unlock Instructor Mode</button>
              </form>
            </section>`
          : renderInstructorEditorHtml(edDept, edCourses, edCourse, edChapters, edChapter, edType, edQuestions, editorState)
      }
    </div>
  `;
}

function renderInstructorEditorHtml(edDept, edCourses, edCourse, edChapters, edChapter, edType, edQuestions, editorState) {
  return `
    <section class="card card-accent">
      <div class="section-head-row">
        <h3 class="card-title">${icon("shield", { size: 17 })} Instructor Content Studio</h3>
        <form class="inline-form" data-form="change-pin">
          <input type="password" name="newPin" placeholder="New PIN (4+ chars)" minlength="4" aria-label="New Instructor PIN" required />
          <button type="submit" class="btn btn-secondary btn-sm">Update PIN</button>
        </form>
      </div>

      <!-- Target Selector -->
      <div class="settings-grid">
        <label class="field-group">
          <span>Department</span>
          <select data-editor="dept">
            ${edDept ? "" : '<option value="">None</option>'}
            ${editorState.allDepts.map((d) => `<option value="${escapeHtml(d.id)}"${edDept && d.id === edDept.id ? " selected" : ""}>${escapeHtml(d.name)}</option>`).join("")}
          </select>
        </label>
        <label class="field-group">
          <span>Course</span>
          <select data-editor="course">
            ${edCourses.length ? "" : '<option value="">No courses</option>'}
            ${edCourses.map((c) => `<option value="${escapeHtml(c.id)}"${edCourse && c.id === edCourse.id ? " selected" : ""}>${escapeHtml(c.code)}: ${escapeHtml(c.name)}</option>`).join("")}
          </select>
        </label>
        <label class="field-group">
          <span>Chapter</span>
          <select data-editor="chapter">
            ${edChapters.length ? "" : '<option value="">No chapters</option>'}
            ${edChapters.map((ch) => `<option value="${escapeHtml(ch.id)}"${edChapter && ch.id === edChapter.id ? " selected" : ""}>${escapeHtml(ch.title)}</option>`).join("")}
          </select>
        </label>
        <label class="field-group">
          <span>Question Type</span>
          <select data-editor="type">
            ${QUESTION_TYPES.map((t) => `<option value="${escapeHtml(t.key)}"${edType === t.key ? " selected" : ""}>${escapeHtml(t.label)}</option>`).join("")}
          </select>
        </label>
      </div>

      <!-- Quick Structure Creators -->
      <div class="dashboard-two-col" style="margin-top:14px;">
        <form class="stacked-form mini-panel" data-form="add-department">
          <strong>Add Department</strong>
          <input type="text" name="name" placeholder="Department name (e.g. Physics)" required />
          <input type="text" name="description" placeholder="Short description" />
          <button type="submit" class="btn btn-secondary btn-sm">${icon("plus", { size: 14 })} Create Department</button>
        </form>

        <form class="stacked-form mini-panel" data-form="add-course">
          <strong>Add Course to ${escapeHtml(edDept?.name || "Selected Dept")}</strong>
          <div class="inline-form">
            <input type="text" name="code" placeholder="Code (e.g. CS-410)" required />
            <input type="text" name="category" placeholder="Category (e.g. Systems)" />
          </div>
          <input type="text" name="name" placeholder="Course name" required />
          <button type="submit" class="btn btn-secondary btn-sm" ${edDept ? "" : "disabled"}>${icon("plus", { size: 14 })} Create Course</button>
        </form>

        <form class="stacked-form mini-panel" data-form="add-chapter">
          <strong>Add Chapter to ${escapeHtml(edCourse?.code || "Selected Course")}</strong>
          <input type="text" name="title" placeholder="Chapter title (e.g. Chapter 4: Networks)" required />
          <input type="text" name="description" placeholder="Chapter summary" />
          <button type="submit" class="btn btn-secondary btn-sm" ${edCourse ? "" : "disabled"}>${icon("plus", { size: 14 })} Create Chapter</button>
        </form>

        <div class="stacked-form mini-panel">
          <strong>Bulk Import CSV into ${escapeHtml(edChapter?.title || "Selected Chapter")}</strong>
          <p class="muted-text">Uses the CSV template format (supports all 5 question types).</p>
          <input type="file" accept=".csv,text/csv" data-import="csv-questions" ${edChapter ? "" : "disabled"} />
        </div>
      </div>

      <!-- Edit / Delete current containers -->
      <div class="action-bar-row" style="margin-top:12px;">
        ${edDept ? `<button type="button" class="btn btn-secondary btn-sm" data-action="edit-dept" data-id="${escapeHtml(edDept.id)}">Edit Dept</button>` : ""}
        ${edDept ? `<button type="button" class="btn btn-secondary btn-sm" data-action="delete-dept" data-id="${escapeHtml(edDept.id)}">Delete Dept</button>` : ""}
        ${edCourse ? `<button type="button" class="btn btn-secondary btn-sm" data-action="edit-course" data-id="${escapeHtml(edCourse.id)}">Edit Course</button>` : ""}
        ${edCourse ? `<button type="button" class="btn btn-secondary btn-sm" data-action="delete-course" data-id="${escapeHtml(edCourse.id)}">Delete Course</button>` : ""}
        ${edChapter ? `<button type="button" class="btn btn-secondary btn-sm" data-action="edit-chapter" data-id="${escapeHtml(edChapter.id)}">Edit Chapter</button>` : ""}
        ${edChapter ? `<button type="button" class="btn btn-secondary btn-sm" data-action="delete-chapter" data-id="${escapeHtml(edChapter.id)}">Delete Chapter</button>` : ""}
      </div>

      ${renderContainerEditFormHtml(editorState, edDept, edCourse, edChapter)}

      <!-- Question Authoring Form -->
      <hr class="divider" />
      <div class="section-head-row">
        <h4 class="sub-heading" style="margin:0;">${editorState.editingQuestion ? "Edit Question" : `Add Question to ${escapeHtml(edChapter?.title || "Chapter")}`} (${escapeHtml(QUESTION_TYPES.find((t) => t.key === edType)?.label || edType)})</h4>
        ${editorState.editingQuestion ? `<button type="button" class="btn btn-secondary btn-sm" data-action="cancel-edit-question">Cancel Edit</button>` : ""}
      </div>

      <div class="math-bar" aria-label="Insert math symbol into prompt">
        <span class="muted-text">Math symbols:</span>
        ${MATH_SYMBOLS.map((sym) => `<button type="button" class="math-chip" data-action="insert-math" data-sym="${escapeHtml(sym)}">${escapeHtml(sym)}</button>`).join("")}
      </div>

      <form class="stacked-form" data-form="add-question">
        ${editorState.editingQuestion ? `<input type="hidden" name="editingQuestionId" value="${escapeHtml(editorState.editingQuestion.id)}" />` : ""}
        <label class="field-group">
          <span>Question Prompt</span>
          <textarea id="editor-prompt-input" name="prompt" class="text-area" required placeholder="Enter the question statement...">${escapeHtml(editorState.editingQuestion?.prompt || "")}</textarea>
        </label>

        ${renderQuestionTypeSpecificFields(edType, editorState.editingQuestion)}

        <div class="settings-grid">
          <label class="field-group">
            <span>Difficulty</span>
            <select name="difficulty">
              <option value="easy"${editorState.editingQuestion?.difficulty === "easy" ? " selected" : ""}>Easy</option>
              <option value="medium"${!editorState.editingQuestion || editorState.editingQuestion?.difficulty === "medium" ? " selected" : ""}>Medium</option>
              <option value="hard"${editorState.editingQuestion?.difficulty === "hard" ? " selected" : ""}>Hard</option>
            </select>
          </label>
          <label class="field-group">
            <span>Tags (comma-separated)</span>
            <input type="text" name="tags" value="${escapeHtml((editorState.editingQuestion?.tags || []).join(", "))}" placeholder="e.g. graphs, exam-prep" />
          </label>
          <label class="field-group">
            <span>Exam Year / Source (optional)</span>
            <input type="text" name="examSource" value="${escapeHtml(editorState.editingQuestion?.examSource || "")}" placeholder="e.g. Final Exam 2025" />
          </label>
          <label class="field-group">
            <span>Local Image Attachment (optional)</span>
            <input type="file" name="imageFile" accept="image/*" />
          </label>
        </div>

        <label class="field-group">
          <span>Hint (optional, for Practice mode)</span>
          <input type="text" name="hint" value="${escapeHtml(editorState.editingQuestion?.hint || "")}" placeholder="Short clue without giving away the answer..." />
        </label>

        <label class="field-group">
          <span>Explanation</span>
          <textarea name="explanation" class="text-area" required placeholder="Explain why the correct answer is right...">${escapeHtml(editorState.editingQuestion?.explanation || "")}</textarea>
        </label>

        <div class="btn-group">
          <button type="submit" class="btn btn-gold" ${edChapter ? "" : "disabled"}>${icon("plus", { size: 16 })} ${editorState.editingQuestion ? "Update Question" : "Save Question"}</button>
          <button type="button" class="btn btn-secondary" data-action="preview-editor-question">Preview Question</button>
        </div>
      </form>

      ${editorState.previewHtml ? `<div class="mini-panel" style="margin-top:14px;">${editorState.previewHtml}</div>` : ""}

      <!-- Existing Questions in Selected Chapter & Type -->
      <h4 class="sub-heading" style="margin-top:20px;">Existing Questions (${edQuestions.length})</h4>
      <div class="recent-list">
        ${edQuestions
          .map(
            (q, i) => `
          <div class="countdown-row">
            <div>
              <strong>Q${i + 1}:</strong> ${escapeHtml(q.prompt)}
              <div class="muted-text">${escapeHtml(q.difficulty || "medium")} ${q.imageData ? "&middot; [Image attached]" : ""}</div>
            </div>
            <div class="btn-group">
              <button type="button" class="btn btn-secondary btn-sm" data-action="edit-question" data-qid="${escapeHtml(q.id)}">Edit</button>
              <button type="button" class="btn btn-secondary btn-sm" data-action="delete-question" data-qid="${escapeHtml(q.id)}" aria-label="Delete question">${icon("trash", { size: 14 })}</button>
            </div>
          </div>`
          )
          .join("")}
      </div>
    </section>
  `;
}

function renderContainerEditFormHtml(editorState, edDept, edCourse, edChapter) {
  const mode = editorState.editingContainer;
  if (!mode) return "";

  if (mode === "dept" && edDept) {
    return `
      <form class="stacked-form mini-panel" data-form="update-department" style="margin-top:12px;">
        <strong>Edit Department</strong>
        <input type="text" name="name" value="${escapeHtml(edDept.name)}" required />
        <input type="text" name="description" value="${escapeHtml(edDept.description || "")}" placeholder="Description" />
        <div class="btn-group">
          <button type="submit" class="btn btn-gold btn-sm">Save Department</button>
          <button type="button" class="btn btn-secondary btn-sm" data-action="cancel-edit-container">Cancel</button>
        </div>
      </form>
    `;
  }
  if (mode === "course" && edCourse) {
    return `
      <form class="stacked-form mini-panel" data-form="update-course" style="margin-top:12px;">
        <strong>Edit Course</strong>
        <div class="inline-form">
          <input type="text" name="code" value="${escapeHtml(edCourse.code || "")}" required />
          <input type="text" name="category" value="${escapeHtml(edCourse.category || "")}" placeholder="Category" />
        </div>
        <input type="text" name="name" value="${escapeHtml(edCourse.name)}" required />
        <div class="btn-group">
          <button type="submit" class="btn btn-gold btn-sm">Save Course</button>
          <button type="button" class="btn btn-secondary btn-sm" data-action="cancel-edit-container">Cancel</button>
        </div>
      </form>
    `;
  }
  if (mode === "chapter" && edChapter) {
    return `
      <form class="stacked-form mini-panel" data-form="update-chapter" style="margin-top:12px;">
        <strong>Edit Chapter</strong>
        <input type="text" name="title" value="${escapeHtml(edChapter.title)}" required />
        <input type="text" name="description" value="${escapeHtml(edChapter.description || "")}" placeholder="Description" />
        <div class="btn-group">
          <button type="submit" class="btn btn-gold btn-sm">Save Chapter</button>
          <button type="button" class="btn btn-secondary btn-sm" data-action="cancel-edit-container">Cancel</button>
        </div>
      </form>
    `;
  }
  return "";
}

function renderQuestionTypeSpecificFields(typeKey, editingQ = null) {
  switch (typeKey) {
    case "multipleChoice": {
      const opts = editingQ?.options || ["", "", "", ""];
      const ansIdx = typeof editingQ?.answerIndex === "number" ? editingQ.answerIndex : 0;
      return `
        <div class="settings-grid">
          <label class="field-group"><span>Option A</span><input type="text" name="opt0" value="${escapeHtml(opts[0] || "")}" required /></label>
          <label class="field-group"><span>Option B</span><input type="text" name="opt1" value="${escapeHtml(opts[1] || "")}" required /></label>
          <label class="field-group"><span>Option C</span><input type="text" name="opt2" value="${escapeHtml(opts[2] || "")}" required /></label>
          <label class="field-group"><span>Option D</span><input type="text" name="opt3" value="${escapeHtml(opts[3] || "")}" required /></label>
        </div>
        <label class="field-group">
          <span>Correct Option</span>
          <select name="answerIndex">
            <option value="0"${ansIdx === 0 ? " selected" : ""}>Option A</option>
            <option value="1"${ansIdx === 1 ? " selected" : ""}>Option B</option>
            <option value="2"${ansIdx === 2 ? " selected" : ""}>Option C</option>
            <option value="3"${ansIdx === 3 ? " selected" : ""}>Option D</option>
          </select>
        </label>
      `;
    }
    case "trueFalse": {
      const isFalse = editingQ && editingQ.answer === false;
      return `
        <label class="field-group">
          <span>Correct Statement Value</span>
          <select name="tfAnswer">
            <option value="true"${!isFalse ? " selected" : ""}>True</option>
            <option value="false"${isFalse ? " selected" : ""}>False</option>
          </select>
        </label>
      `;
    }
    case "matching": {
      const lines = (editingQ?.pairs || []).map((p) => `${p.left} = ${p.right}`).join("\n");
      return `
        <label class="field-group">
          <span>Matching Pairs (one pair per line as <code>Left = Right</code>, minimum 2)</span>
          <textarea name="matchingLines" class="text-area" required placeholder="FIFO = Queue&#10;LIFO = Stack&#10;O(1) = Array Index">${escapeHtml(lines)}</textarea>
        </label>
      `;
    }
    case "fillBlank":
      return `
        <div class="settings-grid">
          <label class="field-group">
            <span>Accepted Answers (pipe-separated: <code>ans1 | ans2</code>)</span>
            <input type="text" name="acceptedList" value="${escapeHtml((editingQ?.accepted || []).join(" | "))}" required placeholder="e.g. stack | call stack" />
          </label>
          <label class="field-group">
            <span>Numeric Tolerance (optional, e.g. 0.01)</span>
            <input type="number" step="any" name="tolerance" value="${editingQ && typeof editingQ.tolerance === "number" ? editingQ.tolerance : ""}" placeholder="Leave blank for exact text" />
          </label>
        </div>
      `;
    case "shortAnswer":
      return `
        <div class="settings-grid">
          <label class="field-group">
            <span>Required Keywords (comma-separated)</span>
            <input type="text" name="keywords" value="${escapeHtml((editingQ?.keywords || []).join(", "))}" required placeholder="e.g. stack, LIFO, push" />
          </label>
          <label class="field-group">
            <span>Model Answer</span>
            <input type="text" name="modelAnswer" value="${escapeHtml(editingQ?.modelAnswer || "")}" required placeholder="Concise ideal grading answer..." />
          </label>
        </div>
      `;
    default:
      return "";
  }
}
