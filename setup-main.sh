#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

REPO_URL="https://github.com/IC088/ai-sdlc-demo-iss-nus.git"

# ── 1. Orphan branch, clear working tree ─────────────────────────────────────
git checkout --orphan main
git rm -rf .

# ── 2. Copy in README before submodule adds ──────────────────────────────────
cp .main-src/README.md README.md

# ── 3. Mount submodules ───────────────────────────────────────────────────────
git submodule add -b backend  "$REPO_URL" backend
git submodule add -b frontend "$REPO_URL" frontend
git submodule add -b cli      "$REPO_URL" cli

# ── 4. Commit & push ─────────────────────────────────────────────────────────
git add .
git commit -m "Add backend, frontend, cli as submodules"
git remote add origin "$REPO_URL"
git push -u origin main

# ── 5. Round-trip verification ────────────────────────────────────────────────
TMPDIR="$(mktemp -d)"
echo ""
echo "── Round-trip clone into $TMPDIR ──"
git clone --recurse-submodules "$REPO_URL" "$TMPDIR/snip-verify"

echo ""
echo "Verifying key files exist:"
FAILED=""
for f in backend/server.js frontend/angular.json cli/cli.js; do
  if [ -f "$TMPDIR/snip-verify/$f" ]; then
    echo "  ✓  $f"
  else
    echo "  ✗  $f  ← MISSING"
    FAILED=1
  fi
done

# ── 6. Clean up temp clone ────────────────────────────────────────────────────
rm -rf "$TMPDIR"
echo ""
echo "Temp clone deleted."

[ -z "$FAILED" ] && echo "Round-trip OK." || { echo "Round-trip FAILED."; exit 1; }
