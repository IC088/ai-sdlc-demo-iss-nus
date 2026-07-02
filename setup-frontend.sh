# filepath: c:\Users\test\Downloads\ai-sdlc-demo-iss-nus\snip-demo\setup-frontend.sh
#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

REPO_URL="https://github.com/IC088/ai-sdlc-demo-iss-nus.git"

# 1. Orphan branch, clear working tree (ignore error if already empty)
git checkout --orphan frontend 2>/dev/null || git checkout frontend
git rm -rf . 2>/dev/null || true

# 2. Scaffold Angular 19 app in current directory
npx --yes @angular/cli@19 new snip-frontend \
  --directory . \
  --skip-git \
  --routing=false \
  --style=css \
  --ssr=false

# 3. Copy in our custom source files
cp .frontend-src/link.service.ts        src/app/link.service.ts
cp .frontend-src/app.component.ts       src/app/app.component.ts
cp .frontend-src/app.component.html     src/app/app.component.html
cp .frontend-src/app.component.css      src/app/app.component.css
cp .frontend-src/app.config.ts          src/app/app.config.ts
cp .frontend-src/app.component.spec.ts  src/app/app.component.spec.ts
cp .frontend-src/styles.css             src/styles.css
cp .frontend-src/design.md             design.md

# 4. Verify build
npx ng build

# 5. Commit and push
git add .
git commit -m "feat: scaffold Snip frontend (Angular 19)"
git remote add origin "$REPO_URL" 2>/dev/null || git remote set-url origin "$REPO_URL"
git push -u origin frontend