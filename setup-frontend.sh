#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

REPO_URL="https://github.com/IC088/ai-sdlc-demo-iss-nus.git"
SRC="$(dirname "$0")/../frontend-src"

# 1. Copy custom sources over the scaffolded boilerplate
cp "$SRC/link.service.ts"        src/app/link.service.ts
cp "$SRC/app.component.ts"       src/app/app.component.ts
cp "$SRC/app.component.html"     src/app/app.component.html
cp "$SRC/app.component.css"      src/app/app.component.css
cp "$SRC/app.config.ts"          src/app/app.config.ts
cp "$SRC/app.component.spec.ts"  src/app/app.component.spec.ts
cp "$SRC/styles.css"             src/styles.css
cp "$SRC/design.md"              design.md

# 2. Build check
npx ng build

# 3. Commit and push
git add .
git commit -m "feat: Snip frontend with dark design system (Angular 19)"
git remote add origin "$REPO_URL" 2>/dev/null || git remote set-url origin "$REPO_URL"
git push -u origin frontend
