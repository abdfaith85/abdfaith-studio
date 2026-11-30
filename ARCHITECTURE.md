# ARCHITECTURE.md — Abdfaith Studio

Short note on how the pieces fit together. v0.1 is a runnable skeleton, not a production system.

## Overview

```
┌─────────────────────────────┐
│  Browser (mobile-first)     │
│  index.html + styles.css    │
│  src/app.js  (UI + queue UI)│
│  src/templates.js (gallery) │
│  src/api.js  (fetch + demo) │
└──────────────┬──────────────┘
               │  REST / JSON
               ▼
┌─────────────────────────────┐
│  server/index.js (Express)  │
│  • serves static frontend   │
│  • GET  /api/templates      │
│  • POST /api/generate       │
│  • GET  /api/jobs/:id       │
│  • GET  /api/queue          │
│  • POST /api/remake/:id     │
│  • in-memory job queue      │
│  • credit check (concept)   │
└──────────────┬──────────────┘
               │  provider API (key from .env only)
               ▼
┌─────────────────────────────┐
│  External model provider    │
│  (image / video — not built │
│   here, configured in .env) │
│  or DEMO_MODE simulation    │
└─────────────────────────────┘
```

## Components

| File | Responsibility |
|---|---|
| `index.html` | The single screen: prompt box, template gallery, preview, queue. |
| `styles.css` | Mobile-first styling, one column on phones, two columns on desktop. |
| `src/templates.js` | Fetches `data/templates.json` (via the server), renders the gallery, fills the prompt box from a template's starter prompt. |
| `src/api.js` | Thin `fetch` wrapper for the API. If the server is unreachable, falls back to a local demo simulation so the flow can be tried offline. |
| `src/app.js` | Wires everything: template selection, kind/aspect/duration controls, submit, polling job status, rendering the preview, remake, queue list, credit balance display. |
| `data/templates.json` | The source of truth for templates: id, names (ar/en), category, starter prompt, aspect, duration, style, credit cost. |
| `server/index.js` | Express server. Serves the frontend, owns the job queue and the credit balance, and is the **only** place that talks to a provider — the browser never sees the API key. |

## Job lifecycle

```
queued → processing → ready
                  ↘ failed (error message kept on the job)
```

- Jobs live in memory (`Map`) in v0.1 — restarting the server clears them. A later version should persist them (SQLite / a database).
- The queue worker processes one job at a time, in submission order. That keeps the design simple and predictable for beginners.
- `POST /api/remake/:id` copies a finished job's template + prompt into a new job, so the user can edit and regenerate without re-typing.

## Credits (concept, no real payments)

- Each template declares `credits` (image = 1, short video = 5 by default in `.env.example`).
- The server keeps a simple daily balance in memory, starting at `FREE_DAILY_CREDITS`.
- `POST /api/generate` rejects with `402` when the balance is too low. No card, no payment provider, no checkout code exists in v0.1 — the paid tier is a product concept to be wired later through a real payment provider.

## Security notes

- The provider key lives only in `.env` on the server. It is never sent to the browser, never hardcoded, and `.env` is gitignored.
- User prompts are passed to the provider as-is; a later version should add length limits and content moderation before submission.
- No authentication in v0.1 — it is a local starter. Add auth before exposing the server publicly.

## What is deliberately NOT here

- No AI model is trained or bundled.
- No node-graph editor.
- No GPU code, no local inference.
- No copied UI, text, or branding from any existing tool.
