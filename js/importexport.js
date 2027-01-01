/**
 * js/importexport.js — Content Pack JSON Validation & Safe Merge,
 * CSV Bulk Question Importer & Template Generator, and Local File Download Helpers.
 */
import { QUESTION_TYPES } from "./config.js";

const VALID_TYPE_KEYS = new Set(QUESTION_TYPES.map((t) => t.key));

export function validateContentPack(pack) {
  if (!pack || typeof pack !== "object") {
    return { valid: false, error: "File does not contain a valid JSON object." };
  }
  const depts = Array.isArray(pack.departments) ? pack.departments : null;
  if (!depts || !depts.length) {
    return { valid: false, error: "JSON must include a non-empty 'departments' array." };
  }

  for (let i = 0; i < depts.length; i++) {
    const d = depts[i];
    if (!d.id || !d.name) {
      return { valid: false, error: `Department #${i + 1} is missing 'id' or 'name'.` };
    }
    if (!Array.isArray(d.courses)) {
      return { valid: false, error: `Department '${d.name}' is missing 'courses' array.` };
    }
    for (const c of d.courses) {
      if (!c.id || !c.name) {
        return { valid: false, error: `Course inside '${d.name}' is missing 'id' or 'name'.` };
      }
      if (!Array.isArray(c.chapters)) {
        return { valid: false, error: `Course '${c.name}' is missing 'chapters' array.` };
      }
      for (const ch of c.chapters) {
        if (!ch.id || !ch.title || !ch.questions || typeof ch.questions !== "object") {
          return { valid: false, error: `Chapter '${ch.title || ch.id}' has invalid structure.` };
        }
        for (const [typeKey, qList] of Object.entries(ch.questions)) {
          if (!VALID_TYPE_KEYS.has(typeKey)) continue;
          if (!Array.isArray(qList)) {
            return { valid: false, error: `Chapter '${ch.title}' field '${typeKey}' must be an array.` };
          }
          for (const q of qList) {
            if (!q.id || !q.prompt) {
              return { valid: false, error: `A question in '${ch.title}' (${typeKey}) is missing 'id' or 'prompt'.` };
            }
          }
        }
      }
    }
  }

  return { valid: true };
}

/**
 * Safely merges imported pack into existing content tree without creating duplicate IDs.
 */
export function mergeContentPack(existingContent, importedPack) {
  const next = structuredClone(existingContent || { schemaVersion: 2, departments: [] });
  let addedQuestions = 0;
  let updatedQuestions = 0;
  let addedCourses = 0;
  let addedChapters = 0;

  for (const inDept of importedPack.departments || []) {
    let targetDept = next.departments.find((d) => d.id === inDept.id);
    if (!targetDept) {
      targetDept = {
        id: inDept.id,
        name: inDept.name,
        description: inDept.description || "",
        icon: inDept.icon || "book",
        courses: []
      };
      next.departments.push(targetDept);
    } else {
      targetDept.name = inDept.name || targetDept.name;
      targetDept.description = inDept.description ?? targetDept.description;
    }

    for (const inCourse of inDept.courses || []) {
      let targetCourse = targetDept.courses.find((c) => c.id === inCourse.id);
      if (!targetCourse) {
        targetCourse = {
          id: inCourse.id,
          code: inCourse.code || inCourse.id.toUpperCase(),
          category: inCourse.category || "Imported Courses",
          name: inCourse.name,
          description: inCourse.description || "",
          chapters: []
        };
        targetDept.courses.push(targetCourse);
        addedCourses++;
      } else {
        targetCourse.name = inCourse.name || targetCourse.name;
        targetCourse.code = inCourse.code || targetCourse.code;
        targetCourse.category = inCourse.category || targetCourse.category;
      }

      for (const inCh of inCourse.chapters || []) {
        let targetCh = targetCourse.chapters.find((ch) => ch.id === inCh.id);
        if (!targetCh) {
          targetCh = {
            id: inCh.id,
            title: inCh.title,
            description: inCh.description || "",
            questions: { multipleChoice: [], trueFalse: [], matching: [], fillBlank: [], shortAnswer: [] }
          };
          targetCourse.chapters.push(targetCh);
          addedChapters++;
        }

        for (const t of QUESTION_TYPES) {
          const list = inCh.questions?.[t.key] || [];
          targetCh.questions[t.key] = targetCh.questions[t.key] || [];
          for (const inQ of list) {
            const normalizedQ = {
              ...structuredClone(inQ),
              difficulty: inQ.difficulty || "medium",
              tags: Array.isArray(inQ.tags) ? inQ.tags : [],
              updatedAt: inQ.updatedAt || new Date().toISOString()
            };
            const existingIdx = targetCh.questions[t.key].findIndex((q) => q.id === normalizedQ.id);
            if (existingIdx === -1) {
              targetCh.questions[t.key].push(normalizedQ);
              addedQuestions++;
            } else {
              targetCh.questions[t.key][existingIdx] = normalizedQ;
              updatedQuestions++;
            }
          }
        }
      }
    }
  }

  next.updatedAt = new Date().toISOString();
  return {
    content: next,
    summary: { addedCourses, addedChapters, addedQuestions, updatedQuestions }
  };
}

export function generateCsvTemplate() {
  return [
    "type,prompt,optA,optB,optC,optD,answer,explanation,difficulty,tags,hint",
    'multipleChoice,"What is the worst-case search complexity of a balanced BST?","O(1)","O(log n)","O(n)","O(n^2)","1","Balanced BST height stays logarithmic.","medium","trees;complexity","Consider tree height."',
    'trueFalse,"A stack removes the oldest inserted item first.",,,,,false,"Stacks enforce LIFO, removing the newest item first.","easy","stacks","Think of a stack of plates."',
    'matching,"Match each financial term to its category.",,,,,Assets=Resource owned|Revenue=Earned inflow|Liability=Debt owed,"Assets, liabilities, and revenues appear on distinct statements.","medium","accounting","Separate what you own from what you owe."',
    'fillBlank,"Two keys producing the same hash index create a ___. ",,,,,"collision|hash collision","Multiple keys hashing to one slot collide.","easy","hashing","Think about slot sharing."',
    'shortAnswer,"Why is unit testing important before refactoring?",,,,,regression;behavior;safety|Unit tests verify existing behavior stays intact so refactoring does not introduce regressions.,"Unit tests act as a fast safety net against regressions.","hard","testing;qa","Mention behavior verification and regressions."'
  ].join("\n");
}

function parseCsvRows(text) {
  const rows = [];
  let row = [];
  let cell = "";
  let inQuotes = false;

  for (let i = 0; i < text.length; i++) {
    const ch = text[i];
    const next = text[i + 1];
    if (ch === '"') {
      if (inQuotes && next === '"') {
        cell += '"';
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (ch === "," && !inQuotes) {
      row.push(cell);
      cell = "";
    } else if ((ch === "\n" || ch === "\r") && !inQuotes) {
      if (ch === "\r" && next === "\n") i++;
      row.push(cell);
      if (row.some((c) => c.trim() !== "")) {
        rows.push(row);
      }
      row = [];
      cell = "";
    } else {
      cell += ch;
    }
  }
  row.push(cell);
  if (row.some((c) => c.trim() !== "")) {
    rows.push(row);
  }
  return rows;
}

export function parseQuestionsCsv(csvText) {
  const rows = parseCsvRows(String(csvText || ""));
  if (rows.length < 2) {
    throw new Error("CSV must include a header row and at least one question row.");
  }

  const headers = rows[0].map((h) => h.trim().toLowerCase());
  const col = (name) => headers.indexOf(name);
  if (col("type") === -1 || col("prompt") === -1 || col("answer") === -1) {
    throw new Error("CSV header must include at least 'type', 'prompt', and 'answer'.");
  }

  const imported = [];
  for (let r = 1; r < rows.length; r++) {
    const cells = rows[r];
    const get = (name) => {
      const idx = col(name);
      return idx >= 0 && cells[idx] !== undefined ? cells[idx].trim() : "";
    };

    const typeKey = get("type");
    const prompt = get("prompt");
    const answerRaw = get("answer");
    if (!VALID_TYPE_KEYS.has(typeKey) || !prompt || !answerRaw) {
      continue;
    }

    const baseQ = {
      id: `csv-${Date.now()}-${r}-${Math.random().toString(36).slice(2, 6)}`,
      prompt,
      explanation: get("explanation") || "Imported from CSV study pack.",
      difficulty: ["easy", "medium", "hard"].includes(get("difficulty").toLowerCase())
        ? get("difficulty").toLowerCase()
        : "medium",
      tags: get("tags")
        ? get("tags").split(";").map((s) => s.trim()).filter(Boolean)
        : [],
      hint: get("hint") || "",
      updatedAt: new Date().toISOString()
    };

    if (typeKey === "multipleChoice") {
      const options = [get("opta"), get("optb"), get("optc"), get("optd")].filter(Boolean);
      const ansIdx = Math.max(0, Math.min(options.length - 1, Number.parseInt(answerRaw, 10) || 0));
      if (options.length < 2) continue;
      imported.push({ typeKey, question: { ...baseQ, options, answerIndex: ansIdx } });
    } else if (typeKey === "trueFalse") {
      const ansBool = answerRaw.toLowerCase() === "true" || answerRaw === "1";
      imported.push({ typeKey, question: { ...baseQ, answer: ansBool } });
    } else if (typeKey === "matching") {
      const pairs = answerRaw
        .split("|")
        .map((pairStr) => pairStr.split("="))
        .filter((parts) => parts.length === 2 && parts[0].trim() && parts[1].trim())
        .map(([left, right]) => ({ left: left.trim(), right: right.trim() }));
      if (pairs.length < 2) continue;
      imported.push({ typeKey, question: { ...baseQ, pairs } });
    } else if (typeKey === "fillBlank") {
      const accepted = answerRaw.split("|").map((s) => s.trim()).filter(Boolean);
      if (!accepted.length) continue;
      imported.push({ typeKey, question: { ...baseQ, accepted } });
    } else if (typeKey === "shortAnswer") {
      const [kwPart, modelPart] = answerRaw.split("|");
      const keywords = (kwPart || "")
        .split(";")
        .map((s) => s.trim())
        .filter(Boolean);
      if (!keywords.length) continue;
      imported.push({
        typeKey,
        question: {
          ...baseQ,
          keywords,
          modelAnswer: (modelPart || keywords.join(", ")).trim()
        }
      });
    }
  }

  if (!imported.length) {
    throw new Error("No valid questions could be parsed from this CSV.");
  }
  return imported;
}

export function triggerFileDownload(filename, contentStr, mimeType = "application/json") {
  const blob = new Blob([contentStr], { type: mimeType });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}
