# Snip — Tiny URL Shortener (Backend)

A zero-dependency Bun server that shortens URLs with 6-char base62 codes.

## Start

```bash
bun run server.js
# or
bun start
```

## Environment Variables

| Variable               | Default                        | Description                        |
|------------------------|--------------------------------|------------------------------------|
| `PORT`                 | `3000`                         | Port to listen on                  |
| `BASE_URL`             | `http://localhost:<PORT>`      | Origin used in `shortUrl` values   |
| `RAILWAY_PUBLIC_DOMAIN`| —                              | Auto-used as `https://<domain>` if `BASE_URL` not set |
| `PUBLIC_DIR`           | —                              | Folder to serve static files from  |

## API

| Method | Path         | Body / Notes                              | Response                        |
|--------|--------------|-------------------------------------------|---------------------------------|
| POST   | /api/links   | `{ "url": "https://…" }`                  | 201 `{ code, url, shortUrl, hits, createdAt }` |
| GET    | /api/links   | —                                         | 200 array of all links          |
| GET    | /:code       | Redirects to original URL (hits++)        | 302 or 404                      |
