#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

REPO_URL="https://github.com/IC088/ai-sdlc-demo-iss-nus.git"
README_SRC="$(dirname "$0")/../main-src/README.md"

# 1. Orphan branch, clear working tree
git checkout --orphan main 2>/dev/null || true
git rm -rf . 2>/dev/null || true

# 2. Copy README from outside the repo
mkdir -p "$(dirname "$0")/../main-src"
cp "$README_SRC" README.md 2>/dev/null || true

# 3. Mount submodules
git submodule add -b backend  "$REPO_URL" backend
git submodule add -b frontend "$REPO_URL" frontend
git submodule add -b cli      "$REPO_URL" cli

# 4. Commit and push
git add .
git commit -m "Add backend, frontend, cli as submodules"
git remote add origin "$REPO_URL" 2>/dev/null || git remote set-url origin "$REPO_URL"
git push -u origin main

# 5. Round-trip verification
TMPCLONE="$(mktemp -d)"
echo ""
echo "── Round-trip clone into $TMPCLONE ──"
git clone --recurse-submodules "$REPO_URL" "$TMPCLONE/snip-verify"

echo ""
echo "Verifying key files:"
FAILED=""
for f in backend/server.js frontend/angular.json cli/cli.js; do
  if [ -f "$TMPCLONE/snip-verify/$f" ]; then
    echo "  ✓  $f"
  else
    echo "  ✗  $f  ← MISSING"
    FAILED=1
  fi
done

# 6. Delete temp clone
rm -rf "$TMPCLONE"
echo "Temp clone deleted."

[ -z "$FAILED" ] && echo "Round-trip OK." || { echo "Round-trip FAILED."; exit 1; }
