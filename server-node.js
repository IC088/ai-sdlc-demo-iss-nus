// Node.js compatibility wrapper for server.js
// Run with: node server-node.js

const http = require('http');
const { URL } = require('url');

const PORT = parseInt(process.env.PORT ?? '3000');
const BASE_URL = process.env.BASE_URL
  ?? (process.env.RAILWAY_PUBLIC_DOMAIN ? `https://${process.env.RAILWAY_PUBLIC_DOMAIN}` : `http://localhost:${PORT}`);

const links = new Map();
const CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

function randomCode() {
  let s = '';
  for (let i = 0; i < 6; i++) s += CHARS[Math.floor(Math.random() * 62)];
  return s;
}

function cors(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
}

function json(res, data, status = 200) {
  cors(res);
  res.writeHead(status, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(data));
}

const server = http.createServer((req, res) => {
  const url = new URL(req.url, `http://localhost:${PORT}`);
  const { pathname } = url;
  const method = req.method.toUpperCase();

  cors(res);

  if (method === 'OPTIONS') { res.writeHead(204); res.end(); return; }

  if (method === 'POST' && pathname === '/api/links') {
    let body = '';
    req.on('data', c => body += c);
    req.on('end', () => {
      let parsed;
      try { parsed = JSON.parse(body); } catch { return json(res, { error: 'Invalid JSON' }, 400); }
      let u;
      try { u = new URL(parsed?.url); } catch { return json(res, { error: 'Invalid URL' }, 400); }
      if (u.protocol !== 'http:' && u.protocol !== 'https:') return json(res, { error: 'URL must use http or https' }, 400);
      let code;
      do { code = randomCode(); } while (links.has(code));
      const entry = { code, url: parsed.url, shortUrl: `${BASE_URL}/${code}`, hits: 0, createdAt: new Date().toISOString() };
      links.set(code, entry);
      json(res, entry, 201);
    });
    return;
  }

  if (method === 'GET' && pathname === '/api/links') {
    return json(res, [...links.values()]);
  }

  if (method === 'GET' && pathname.length > 1) {
    const code = pathname.slice(1);
    const entry = links.get(code);
    if (!entry) { cors(res); res.writeHead(404); res.end('Not Found'); return; }
    entry.hits++;
    cors(res);
    res.writeHead(302, { Location: entry.url });
    res.end();
    return;
  }

  cors(res); res.writeHead(404); res.end('Not Found');
});

server.listen(PORT, () => console.log(`Snip backend running on ${BASE_URL} (port ${PORT})`));
