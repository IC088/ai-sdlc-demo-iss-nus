#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

REPO_URL="https://github.com/IC088/ai-sdlc-demo-iss-nus.git"

# 1. Orphan branch, clear working tree
git checkout --orphan cli 2>/dev/null || git checkout cli
git rm -rf . 2>/dev/null || true

# 2. Write files directly
cat > cli.js << 'ENDOFFILE'
#!/usr/bin/env node
'use strict';

const BASE = (process.env.SNIP_API || 'http://localhost:3000').replace(/\/$/, '');

function die(msg) {
  process.stderr.write('error: ' + msg + '\n');
  process.exit(1);
}

async function apiFetch(path, opts) {
  let res;
  try { res = await fetch(BASE + path, opts); }
  catch (e) { die('Cannot reach backend at ' + BASE + ' (' + e.message + ')'); }
  return res;
}

async function cmdAdd(url) {
  if (!url) die('Usage: snip add <url>');
  try {
    const u = new URL(url);
    if (u.protocol !== 'http:' && u.protocol !== 'https:') throw new Error();
  } catch { die('URL must start with http:// or https://'); }
  const res = await apiFetch('/api/links', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ url }),
  });
  if (!res.ok) {
    let msg = res.statusText;
    try { msg = (await res.json()).error || msg; } catch {}
    die('API error ' + res.status + ': ' + msg);
  }
  const link = await res.json();
  process.stdout.write(link.shortUrl + '\n');
}

async function cmdLs() {
  const res = await apiFetch('/api/links');
  if (!res.ok) die('API error ' + res.status + ': ' + res.statusText);
  const links = await res.json();
  if (!links.length) { process.stdout.write('No links yet.\n'); return; }
  const codeW = Math.max(4, ...links.map(l => l.code.length));
  const hitsW = Math.max(4, ...links.map(l => String(l.hits).length));
  const urlW  = Math.max(3, ...links.map(l => l.url.length));
  const row = (c, h, u) => c.padEnd(codeW) + '  ' + String(h).padStart(hitsW) + '  ' + u;
  process.stdout.write(row('CODE', 'HITS', 'URL') + '\n');
  process.stdout.write(row('-'.repeat(codeW), '-'.repeat(hitsW), '-'.repeat(urlW)) + '\n');
  for (const l of links) process.stdout.write(row(l.code, l.hits, l.url) + '\n');
}

async function cmdOpen(code) {
  if (!code) die('Usage: snip open <code>');
  const res = await apiFetch('/' + code, { redirect: 'manual' });
  if (res.status === 404) die('Unknown code: ' + code);
  if (res.status < 300 || res.status > 399) die('Unexpected status ' + res.status);
  const location = res.headers.get('location');
  if (!location) die('No Location header returned for code: ' + code);
  const { platform } = process;
  const opener =
    platform === 'win32'  ? ['cmd', ['/c', 'start', '', location]] :
    platform === 'darwin' ? ['open', [location]] :
                            ['xdg-open', [location]];
  const { spawn } = require('child_process');
  const child = spawn(opener[0], opener[1], { detached: true, stdio: 'ignore' });
  child.unref();
  process.stdout.write('Opening ' + location + '\n');
}

function usage() {
  process.stdout.write(
`Snip CLI — tiny URL shortener client

Usage:
  snip add <url>    Shorten a URL; prints the short link
  snip ls           List all links (code / hits / original URL)
  snip open <code>  Open a short code in your default browser

Config:
  SNIP_API env var  Backend base URL (default: http://localhost:3000)
`);
}

(async () => {
  const [,, cmd, arg] = process.argv;
  switch (cmd) {
    case 'add':  await cmdAdd(arg);  break;
    case 'ls':   await cmdLs();      break;
    case 'open': await cmdOpen(arg); break;
    default:     usage();
  }
})().catch(e => die(e.message));
ENDOFFILE

cat > package.json << 'EOF'
{
  "name": "snip-cli",
  "version": "1.0.0",
  "description": "Zero-dependency CLI for the Snip URL shortener",
  "main": "cli.js",
  "bin": { "snip": "./cli.js" },
  "scripts": { "start": "node cli.js" }
}
EOF

cat > snip << 'EOF'
#!/usr/bin/env bash
exec node "$(dirname "$0")/cli.js" "$@"
EOF

cat > snip.cmd << 'EOF'
@echo off
node "%~dp0cli.js" %*
EOF

cat > snip.ps1 << 'EOF'
node "$PSScriptRoot\cli.js" @args
EOF

cat > README.md << 'EOF'
# Snip CLI

Zero-dependency Node.js CLI for the Snip URL shortener.

## Usage

```bash
snip add <url>     # Shorten a URL
snip ls            # List all links
snip open <code>   # Open in browser
```

## Config

| Variable   | Default                 | Description      |
|------------|-------------------------|------------------|
| `SNIP_API` | `http://localhost:3000` | Backend base URL |
EOF

chmod +x snip cli.js

# 3. Commit and push
git add .
git commit -m "feat: Snip CLI (zero-dependency Node CommonJS)"
git remote add origin "$REPO_URL" 2>/dev/null || git remote set-url origin "$REPO_URL"
git push -u origin cli
```
