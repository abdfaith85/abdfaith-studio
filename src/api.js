/**
 * api.js — thin fetch wrapper for the Abdfaith Studio API.
 *
 * Talks to the Express server when it is running. When the server is
 * unreachable (e.g. the page was opened as a plain file), it falls back
 * to a local demo simulation so the whole prompt → preview flow can be
 * tried offline. Demo results are clearly labelled as demos.
 */

const API_BASE = '';

async function request(path, options = {}) {
  const res = await fetch(`${API_BASE}${path}`, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) {
    const err = new Error(data.error || `Request failed (${res.status})`);
    err.status = res.status;
    err.data = data;
    throw err;
  }
  return data;
}

/* ---------- Demo fallback (no server) ---------- */

let demoJobs = new Map();
let demoCredits = 10;

function demoGenerate({ prompt, templateId, kind, aspect, durationSeconds }) {
  const id = `demo-${Date.now()}`;
  const job = {
    id,
    prompt,
    templateId,
    kind,
    aspect,
    durationSeconds,
    status: 'queued',
    progress: 0,
    demo: true,
    createdAt: new Date().toISOString(),
  };
  demoJobs.set(id, job);
  // Simulate a queue: progress ticks until ready.
  const timer = setInterval(() => {
    const j = demoJobs.get(id);
    if (!j) return clearInterval(timer);
    j.progress = Math.min(100, j.progress + 20);
    j.status = j.progress >= 100 ? 'ready' : 'processing';
    if (j.status === 'ready') {
      j.result = {
        label: 'معاينة تجريبية — Demo preview',
        note: 'هذه معاينة نصية فقط. شغّل الخادم مع مفتاح مزوّد للحصول على صورة / فيديو حقيقي.',
      };
      clearInterval(timer);
    }
  }, 600);
  return job;
}

/* ---------- Public API ---------- */

export async function fetchTemplates() {
  try {
    const data = await request('/api/templates');
    return data.templates;
  } catch {
    // Offline fallback: load the JSON file directly.
    const res = await fetch('data/templates.json');
    const data = await res.json();
    return data.templates;
  }
}

export async function fetchCredits() {
  try {
    const data = await request('/api/credits');
    return data.credits;
  } catch {
    return { balance: demoCredits, freeDaily: 10, demo: true };
  }
}

export async function generateJob(payload) {
  try {
    const data = await request('/api/generate', {
      method: 'POST',
      body: JSON.stringify(payload),
    });
    return data.job;
  } catch (err) {
    if (err.status === 402) throw err; // not enough credits — a real answer, keep it
    // Server unreachable: demo mode.
    const cost = payload.kind === 'video' ? 5 : 1;
    if (demoCredits < cost) {
      const e = new Error('رصيدك التجريبي لا يكفي. أعد تحميل الصفحة لإعادة تعيينه.');
      e.status = 402;
      throw e;
    }
    demoCredits -= cost;
    return demoGenerate(payload);
  }
}

export async function fetchJob(id) {
  if (id.startsWith('demo-')) return demoJobs.get(id) || null;
  try {
    const data = await request(`/api/jobs/${id}`);
    return data.job;
  } catch {
    return demoJobs.get(id) || null;
  }
}

export async function fetchQueue() {
  try {
    const data = await request('/api/queue');
    return data.jobs;
  } catch {
    return [...demoJobs.values()].reverse();
  }
}

export async function remakeJob(id) {
  if (id.startsWith('demo-')) {
    const old = demoJobs.get(id);
    if (!old) throw new Error('المهمة غير موجودة.');
    return demoGenerate({
      prompt: old.prompt,
      templateId: old.templateId,
      kind: old.kind,
      aspect: old.aspect,
      durationSeconds: old.durationSeconds,
    });
  }
  const data = await request(`/api/remake/${id}`, { method: 'POST' });
  return data.job;
}
