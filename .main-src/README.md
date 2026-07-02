# Snip

> A tiny URL shortener — one backend, two clients.

## The Idea

Snip is split into three independent layers, each living on its own git branch and
mounted here as a submodule:

| Layer        | Branch     | Submodule path | What it is                                  |
|--------------|------------|----------------|---------------------------------------------|
| **backend**  | `backend`  | `backend/`     | Single-file Bun HTTP server, in-memory store|
| **frontend** | `frontend` | `frontend/`    | Angular 19 SPA served from `dist/`          |
| **cli**      | `cli`      | `cli/`         | Zero-dependency Node.js terminal client     |

The backend exposes a small REST API. Both the frontend and the CLI are clients of
that same API — they share nothing else.

---

## API Contract

Base URL: `http://localhost:3000` (or `$SNIP_API` / `$BASE_URL`)

| Method | Path          | Body                  | Success                                              | Errors          |
|--------|---------------|-----------------------|------------------------------------------------------|-----------------|
| POST   | /api/links    | `{ "url": "https://…" }` | 201 `{ code, url, shortUrl, hits, createdAt }`    | 400 invalid URL |
| GET    | /api/links    | —                     | 200 array of link objects                            | —               |
| GET    | /:code        | —                     | 302 → original URL (increments `hits`)               | 404 unknown code|

### Link object shape

```json
{
  "code":      "aB3xY9",
  "url":       "https://example.com/very/long/path",
  "shortUrl":  "http://localhost:3000/aB3xY9",
  "hits":      4,
  "createdAt": "2024-01-15T10:30:00.000Z"
}
```

---

## Repository Layout

```
snip-demo/          ← superproject (main branch)
├── backend/        ← submodule → backend branch
│   └── server.js
├── frontend/       ← submodule → frontend branch
│   ├── angular.json
│   └── src/
├── cli/            ← submodule → cli branch
│   └── cli.js
├── .gitmodules
└── README.md
```

Each submodule is an independent branch of **this same repo**. The superproject stores
a commit pointer (SHA) for each submodule, not the files themselves.

---

## Cloning

A plain `git clone` leaves submodule folders **empty**. Always use:

```bash
git clone --recurse-submodules <REPO_URL>
```

If you already cloned without the flag:

```bash
git submodule update --init --recursive
```

---

## Running All Three Pieces

### 1 — Backend

```bash
cd backend
bun run server.js
# Listening on http://localhost:3000
```

Environment variables (all optional):

| Variable                | Default                        |
|-------------------------|--------------------------------|
| `PORT`                  | `3000`                         |
| `BASE_URL`              | `http://localhost:<PORT>`      |
| `RAILWAY_PUBLIC_DOMAIN` | used as `https://<domain>` if `BASE_URL` unset |
| `PUBLIC_DIR`            | static file folder (serve frontend `dist/`) |

### 2 — Frontend (dev)

```bash
cd frontend
npm install
npx ng serve
# Open http://localhost:4200
```

#### Frontend → Backend (production)

```bash
cd frontend
npx ng build          # output: dist/snip-frontend/browser/
```

Then point the backend at the build output:

```bash
cd backend
PUBLIC_DIR=../frontend/dist/snip-frontend/browser bun run server.js
```

### 3 — CLI

```bash
cd cli
node cli.js add https://example.com     # → short URL
node cli.js ls                          # → aligned table
node cli.js open aB3xY9                 # → opens in browser
```

Or install globally:

```bash
cd cli && npm link
snip add https://example.com
```

Set `SNIP_API` to point at a remote backend:

```bash
SNIP_API=https://your-deployment.up.railway.app snip ls
```

---

## Update Workflow

### Making changes inside a submodule

```bash
# Work inside the submodule
cd backend
# ... edit server.js ...
git add server.js
git commit -m "fix: handle empty body"
git push origin backend
```

### Bumping the pointer in the superproject

```bash
# Back in the superproject root
cd ..
git submodule update --remote backend   # fast-forwards the pointer to latest commit
git add backend
git commit -m "chore: bump backend submodule"
git push
```

### Pulling updates from the superproject (as a consumer)

```bash
git pull
git submodule update --recursive        # checks out the exact SHAs recorded
```

To always track the latest commit on each submodule branch instead:

```bash
git submodule update --remote --recursive
```
