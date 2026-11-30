/**
 * server/index.js — Abdfaith Studio server (Express).
 *
 * Serves the static frontend, owns a simple in-memory job queue, checks
 * the (concept-only) credit balance, and calls an external model provider
 * when configured. The provider API key comes ONLY from environment
 * variables — never hardcoded, never sent to the browser.
 *
 * DEMO_MODE=true (default): jobs are simulated with progress ticks and a
 * text preview, so the whole flow works with no key and no cost.
 * DEMO_MODE=false: the worker POSTs to PROVIDER_BASE_URL with the key
 * from PROVIDER_API_KEY. Adapt `callProvider()` to your provider's
 * request/response shape — the placeholder below follows the common
 * OpenAI-style /images/generations + /videos pattern.
 */
import express from 'express';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, '..');
const PORT = Number(process.env.PORT || 3000);
const DEMO_MODE = process.env.DEMO_MODE !== 'false';
const PROVIDER_API_KEY = process.env.PROVIDER_API_KEY || '';
const PROVIDER_BASE_URL = (process.env.PROVIDER_BASE_URL || '').replace(/\/$/, '');
const PROVIDER_MODEL_IMAGE = process.env.PROVIDER_MODEL_IMAGE || '';
const PROVIDER_MODEL_VIDEO = process.env.PROVIDER_MODEL_VIDEO || '';

const FREE_DAILY_CREDITS = Number(process.env.FREE_DAILY_CREDITS || 10);
const CREDITS_PER_IMAGE = Number(process.env.CREDITS_PER_IMAGE || 1);
const CREDITS_PER_VIDEO = Number(process.env.CREDITS_PER_VIDEO || 5);

const app = express();
app.use(express.json({ limit: '100kb' }));

// --- Templates (source of truth: data/templates.json) ---
const templatesPath = path.join(ROOT, 'data', 'templates.json');
const templatesData = JSON.parse(fs.readFileSync(templatesPath, 'utf8'));
const templates = templatesData.templates;
const templateById = new Map(templates.map((t) => [t.id, t]));

// --- Credits (concept only — in-memory, resets on restart, no payments) ---
let creditBalance = FREE_DAILY_CREDITS;
function costFor(kind) {
  return kind === 'video' ? CREDITS_PER_VIDEO : CREDITS_PER_IMAGE;
}

// --- Jobs: simple in-memory queue, processed one at a time ---
const jobs = new Map();
let jobCounter = 0;
let workerBusy = false;

function createJob({ prompt, templateId, kind, aspect, durationSeconds }) {
  const id = `job-${Date.now()}-${++jobCounter}`;
  const job = {
    id,
    prompt,
    templateId: templateId || null,
    kind,
    aspect,
    durationSeconds: durationSeconds || 0,
    status: 'queued',
    progress: 0,
    demo: DEMO_MODE,
    createdAt: new Date().toISOString(),
    result: null,
    error: null,
  };
  jobs.set(id, job);
  return job;
}

function publicJob(job) {
  return { ...job };
}

/** Call the configured provider. Replace the endpoint/shape for your provider. */
async function callProvider(job) {
  if (!PROVIDER_API_KEY || !PROVIDER_BASE_URL) {
    throw new Error('No provider configured: set PROVIDER_API_KEY and PROVIDER_BASE_URL in .env, or use DEMO_MODE=true.');
  }
  const isVideo = job.kind === 'video';
  const endpoint = isVideo ? '/videos/generations' : '/images/generations';
  const model = isVideo ? PROVIDER_MODEL_VIDEO : PROVIDER_MODEL_IMAGE;
  const res = await fetch(`${PROVIDER_BASE_URL}${endpoint}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${PROVIDER_API_KEY}`,
    },
    body: JSON.stringify({
      model,
      prompt: job.prompt,
      ...(isVideo ? { duration: job.durationSeconds, aspect_ratio: job.aspect } : { size: job.aspect }),
    }),
  });
  if (!res.ok) {
    const text = await res.text().catch(() => '');
    throw new Error(`Provider error (${res.status}): ${text.slice(0, 200)}`);
  }
  const data = await res.json();
  // Common shape: data.data[0].url — adapt if your provider differs.
  const url = data?.data?.[0]?.url || data?.url || null;
  return { url, label: 'اكتمل الإنشاء.', raw: data };
}

async function runWorker() {
  if (workerBusy) return;
  const next = [...jobs.values()].find((j) => j.status === 'queued');
  if (!next) return;
  workerBusy = true;
  next.status = 'processing';
  try {
    if (DEMO_MODE) {
      // Simulated generation: progress ticks, then a text preview.
      for (const p of [25, 50, 75, 100]) {
        await new Promise((r) => setTimeout(r, 700));
        next.progress = p;
      }
      next.result = {
        label: 'معاينة تجريبية — Demo preview',
        note: 'هذه معاينة نصية فقط. عطّل الوضع التجريبي وأضف مفتاح مزوّد للحصول على صورة / فيديو حقيقي.',
      };
    } else {
      next.progress = 30;
      const result = await callProvider(next);
      next.progress = 100;
      next.result = result;
    }
    next.status = 'ready';
  } catch (err) {
    next.status = 'failed';
    next.error = err.message || 'Generation failed.';
  } finally {
    workerBusy = false;
    // Pick up the next queued job, if any.
    setImmediate(runWorker);
  }
}

// --- API routes ---
app.get('/api/templates', (_req, res) => {
  res.json({ version: templatesData.version, templates });
});

app.get('/api/credits', (_req, res) => {
  res.json({ credits: { balance: creditBalance, freeDaily: FREE_DAILY_CREDITS, demo: DEMO_MODE } });
});

app.get('/api/queue', (_req, res) => {
  const list = [...jobs.values()].sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  res.json({ jobs: list.map(publicJob) });
});

app.get('/api/jobs/:id', (req, res) => {
  const job = jobs.get(req.params.id);
  if (!job) return res.status(404).json({ error: 'Job not found.' });
  res.json({ job: publicJob(job) });
});

app.post('/api/generate', (req, res) => {
  const { prompt, templateId, kind, aspect, durationSeconds } = req.body || {};
  if (typeof prompt !== 'string' || prompt.trim().length < 10) {
    return res.status(400).json({ error: 'Prompt must be at least 10 characters.' });
  }
  if (prompt.length > 500) {
    return res.status(400).json({ error: 'Prompt must be 500 characters or fewer.' });
  }
  if (templateId && !templateById.has(templateId)) {
    return res.status(400).json({ error: 'Unknown template.' });
  }
  const cleanKind = kind === 'video' ? 'video' : 'image';
  const cost = costFor(cleanKind);
  if (creditBalance < cost) {
    return res.status(402).json({ error: 'Not enough credits for this generation.', credits: { balance: creditBalance, cost } });
  }
  creditBalance -= cost;
  const job = createJob({
    prompt: prompt.trim(),
    templateId: templateId || null,
    kind: cleanKind,
    aspect: typeof aspect === 'string' ? aspect : '1:1',
    durationSeconds: Number(durationSeconds) || 0,
  });
  runWorker();
  res.status(201).json({ job: publicJob(job), credits: { balance: creditBalance } });
});

app.post('/api/remake/:id', (req, res) => {
  const old = jobs.get(req.params.id);
  if (!old) return res.status(404).json({ error: 'Job not found.' });
  if (old.status !== 'ready') {
    return res.status(400).json({ error: 'Only a finished job can be remade.' });
  }
  const cost = costFor(old.kind);
  if (creditBalance < cost) {
    return res.status(402).json({ error: 'Not enough credits for this generation.', credits: { balance: creditBalance, cost } });
  }
  creditBalance -= cost;
  const job = createJob({
    prompt: old.prompt,
    templateId: old.templateId,
    kind: old.kind,
    aspect: old.aspect,
    durationSeconds: old.durationSeconds,
  });
  runWorker();
  res.status(201).json({ job: publicJob(job), credits: { balance: creditBalance } });
});

// --- Static frontend (root of the project) ---
app.use(express.static(ROOT));
app.get('/', (_req, res) => res.sendFile(path.join(ROOT, 'index.html')));

app.listen(PORT, () => {
  console.log(`Abdfaith Studio running at http://localhost:${PORT}`);
  console.log(`Mode: ${DEMO_MODE ? 'DEMO (no provider call)' : 'provider: ' + (PROVIDER_BASE_URL || '(not set)')}`);
  console.log(`Templates: ${templates.length} · Free daily credits: ${FREE_DAILY_CREDITS}`);
});
