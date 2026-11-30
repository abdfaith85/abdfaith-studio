/**
 * templates.js — loads the template gallery and renders it.
 * Templates come from data/templates.json (via the server's /api/templates,
 * or directly as a file when offline). Nothing here is copied from any
 * other tool: every template in templates.json is original.
 */
import { fetchTemplates } from './api.js';

export async function loadTemplates() {
  const templates = await fetchTemplates();
  return templates;
}

export function renderTemplates(gridEl, templates, selectedId, onSelect) {
  gridEl.innerHTML = '';
  for (const t of templates) {
    const btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'template-card';
    btn.setAttribute('role', 'option');
    btn.setAttribute('aria-selected', String(t.id === selectedId));
    btn.dataset.templateId = t.id;

    const title = document.createElement('strong');
    title.textContent = t.nameAr;
    const desc = document.createElement('small');
    desc.textContent = t.descriptionAr;
    const meta = document.createElement('small');
    meta.className = 'cost';
    const kindLabel = t.kind === 'video' ? 'فيديو' : 'صورة';
    meta.textContent = `${kindLabel} · ${t.aspect} · ${t.credits} نقطة`;

    btn.append(title, desc, meta);
    btn.addEventListener('click', () => onSelect(t));
    gridEl.appendChild(btn);
  }
}

export function findTemplate(templates, id) {
  return templates.find((t) => t.id === id) || null;
}
