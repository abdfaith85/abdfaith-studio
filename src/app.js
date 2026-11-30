/**
 * app.js — wires the one-screen studio together:
 * prompt box → template gallery → generate → preview → remake, plus
 * the simple queue list and the credit balance.
 */
import { fetchCredits, fetchJob, fetchQueue, generateJob, remakeJob } from './api.js';
import { findTemplate, loadTemplates, renderTemplates } from './templates.js';

const $ = (id) => document.getElementById(id);

const promptInput = $('promptInput');
const promptCount = $('promptCount');
const kindSelect = $('kindSelect');
const aspectSelect = $('aspectSelect');
const durationSelect = $('durationSelect');
const templateGrid = $('templateGrid');
const generateBtn = $('generateBtn');
const formError = $('formError');
const previewBox = $('previewBox');
const previewActions = $('previewActions');
const remakeBtn = $('remakeBtn');
const downloadBtn = $('downloadBtn');
const queueList = $('queueList');
const creditsValue = $('creditsValue');

let templates = [];
let selectedTemplate = null;
let currentJob = null;
let pollTimer = null;

const STATUS_AR = {
  queued: 'بانتظار…',
  processing: 'قيد المعالجة…',
  ready: 'جاهز ✓',
  failed: 'فشل ✗',
};

function showError(message) {
  formError.textContent = message;
  formError.hidden = !message;
}

function renderPreview(job) {
  previewBox.innerHTML = '';
  const title = document.createElement('h3');
  const template = job.templateId ? findTemplate(templates, job.templateId) : null;
  title.textContent = template ? template.nameAr : (job.kind === 'video' ? 'فيديو قصير' : 'صورة');
  if (job.demo) title.textContent += ' (تجريبي)';

  const status = document.createElement('p');
  status.className = `status ${job.status}`;
  status.textContent = `الحالة: ${STATUS_AR[job.status] || job.status}`;

  const bar = document.createElement('div');
  bar.className = 'progress';
  const fill = document.createElement('div');
  fill.style.width = `${job.progress || 0}%`;
  bar.appendChild(fill);

  const promptText = document.createElement('p');
  promptText.className = 'prompt-text';
  promptText.textContent = job.prompt;

  previewBox.append(title, status, bar, promptText);

  if (job.status === 'ready' && job.result) {
    const note = document.createElement('p');
    note.textContent = job.result.label || 'اكتمل الإنشاء.';
    previewBox.appendChild(note);
    if (job.result.url) {
      const media = job.kind === 'video'
        ? document.createElement('video')
        : document.createElement('img');
      media.src = job.result.url;
      if (media.tagName === 'VIDEO') media.controls = true;
      media.style.maxWidth = '100%';
      media.style.borderRadius = '10px';
      previewBox.appendChild(media);
    }
    if (job.result.note) {
      const n = document.createElement('p');
      n.className = 'hint';
      n.textContent = job.result.note;
      previewBox.appendChild(n);
    }
  }
  if (job.status === 'failed' && job.error) {
    const e = document.createElement('p');
    e.className = 'error';
    e.textContent = job.error;
    previewBox.appendChild(e);
  }
  previewActions.hidden = job.status !== 'ready';
}

function renderQueue(jobs) {
  queueList.innerHTML = '';
  if (!jobs.length) {
    const li = document.createElement('li');
    li.className = 'queue-empty';
    li.textContent = 'لا توجد مهام بعد.';
    queueList.appendChild(li);
    return;
  }
  for (const job of jobs.slice(0, 8)) {
    const li = document.createElement('li');
    const name = document.createElement('span');
    const template = job.templateId ? findTemplate(templates, job.templateId) : null;
    name.textContent = template ? template.nameAr : job.prompt.slice(0, 30);
    const state = document.createElement('small');
    state.textContent = `${STATUS_AR[job.status] || job.status} · ${job.progress || 0}%`;
    li.append(name, state);
    queueList.appendChild(li);
  }
}

async function refreshCredits() {
  try {
    const c = await fetchCredits();
    creditsValue.textContent = String(c.balance);
  } catch {
    creditsValue.textContent = '—';
  }
}

async function refreshQueue() {
  try {
    renderQueue(await fetchQueue());
  } catch { /* queue is best-effort */ }
}

function startPolling(jobId) {
  clearInterval(pollTimer);
  pollTimer = setInterval(async () => {
    const job = await fetchJob(jobId);
    if (!job) return;
    currentJob = job;
    renderPreview(job);
    await refreshQueue();
    if (job.status === 'ready' || job.status === 'failed') {
      clearInterval(pollTimer);
      await refreshCredits();
    }
  }, 1200);
}

function selectTemplate(template) {
  selectedTemplate = template;
  promptInput.value = template.starterPromptAr;
  promptCount.textContent = String(promptInput.value.length);
  kindSelect.value = template.kind;
  aspectSelect.value = template.aspect;
  if (template.durationSeconds) durationSelect.value = String(template.durationSeconds);
  renderTemplates(templateGrid, templates, template.id, selectTemplate);
  showError('');
}

async function onGenerate() {
  const prompt = promptInput.value.trim();
  if (prompt.length < 10) {
    showError('اكتب وصفًا أطول قليلًا — ١٠ أحرف على الأقل — حتى تكون النتيجة واضحة.');
    promptInput.focus();
    return;
  }
  generateBtn.disabled = true;
  generateBtn.textContent = 'جارٍ الإنشاء…';
  showError('');
  try {
    const job = await generateJob({
      prompt,
      templateId: selectedTemplate ? selectedTemplate.id : null,
      kind: kindSelect.value,
      aspect: aspectSelect.value,
      durationSeconds: kindSelect.value === 'video' ? Number(durationSelect.value) : 0,
    });
    currentJob = job;
    renderPreview(job);
    await refreshQueue();
    await refreshCredits();
    startPolling(job.id);
  } catch (err) {
    showError(err.message || 'حدث خطأ أثناء الإنشاء. حاول مرة أخرى.');
  } finally {
    generateBtn.disabled = false;
    generateBtn.textContent = '✦ إنشاء المعاينة';
  }
}

async function onRemake() {
  if (!currentJob) return;
  remakeBtn.disabled = true;
  try {
    const job = await remakeJob(currentJob.id);
    // Keep the current prompt text if the user edited it after generating.
    job.prompt = promptInput.value.trim() || job.prompt;
    currentJob = job;
    renderPreview(job);
    await refreshQueue();
    startPolling(job.id);
  } catch (err) {
    showError(err.message || 'تعذّرت إعادة الصياغة.');
  } finally {
    remakeBtn.disabled = false;
  }
}

function onDownload() {
  if (!currentJob) return;
  const blob = new Blob([JSON.stringify(currentJob, null, 2)], { type: 'application/json' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = `${currentJob.id}.json`;
  a.click();
  URL.revokeObjectURL(url);
}

async function init() {
  promptInput.addEventListener('input', () => {
    promptCount.textContent = String(promptInput.value.length);
  });
  generateBtn.addEventListener('click', onGenerate);
  remakeBtn.addEventListener('click', onRemake);
  downloadBtn.addEventListener('click', onDownload);

  try {
    templates = await loadTemplates();
    renderTemplates(templateGrid, templates, null, selectTemplate);
  } catch {
    templateGrid.innerHTML = '<p class="loading">تعذّر تحميل القوالب. تأكد من تشغيل الخادم (npm start).</p>';
  }
  await refreshCredits();
  await refreshQueue();
  setInterval(refreshQueue, 10000);
}

init();
