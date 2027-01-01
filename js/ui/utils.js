/**
 * js/ui/utils.js — Shared HTML Escaping & SVG Completion Ring Helpers
 */

export function escapeHtml(value) {
  if (value === null || value === undefined) return "";
  return String(value)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

/**
 * Renders a small crisp SVG ring in Gold/Navy for daily goals and course completion.
 */
export function renderProgressRing(percentage, { size = 44, stroke = 4, label = null } = {}) {
  const pct = Math.max(0, Math.min(100, Math.round(percentage || 0)));
  const r = (size - stroke) / 2;
  const circ = 2 * Math.PI * r;
  const offset = circ - (pct / 100) * circ;
  const text = label !== null ? label : `${pct}%`;

  return `
    <div class="er-ring" style="width:${size}px;height:${size}px" aria-label="${pct}% complete">
      <svg width="${size}" height="${size}" viewBox="0 0 ${size} ${size}">
        <circle class="er-ring-track" cx="${size / 2}" cy="${size / 2}" r="${r}" stroke-width="${stroke}" fill="none"/>
        <circle class="er-ring-fill" cx="${size / 2}" cy="${size / 2}" r="${r}" stroke-width="${stroke}" fill="none"
          stroke-dasharray="${circ.toFixed(2)}" stroke-dashoffset="${offset.toFixed(2)}"
          transform="rotate(-90 ${size / 2} ${size / 2})"/>
      </svg>
      <span class="er-ring-text">${escapeHtml(text)}</span>
    </div>
  `;
}

export function formatDuration(seconds) {
  const s = Math.max(0, Math.round(seconds || 0));
  const mins = Math.floor(s / 60);
  const rem = s % 60;
  return `${String(mins).padStart(2, "0")}:${String(rem).padStart(2, "0")}`;
}

export function formatDateShort(isoStr) {
  if (!isoStr) return "";
  try {
    return new Date(isoStr).toLocaleDateString(undefined, { month: "short", day: "numeric" });
  } catch {
    return "";
  }
}
