#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

git checkout --orphan frontend
git rm -rf .

npx @angular/cli@19 ng new snip-frontend \
  --directory . \
  --skip-git \
  --routing=false \
  --style=css \
  --ssr=false

cp .frontend-src/link.service.ts        src/app/link.service.ts
cp .frontend-src/app.component.ts       src/app/app.component.ts
cp .frontend-src/app.component.html     src/app/app.component.html
cp .frontend-src/app.component.css      src/app/app.component.css
cp .frontend-src/app.config.ts          src/app/app.config.ts
cp .frontend-src/app.component.spec.ts  src/app/app.component.spec.ts

npx ng build

git add .
git commit -m "feat: scaffold Snip frontend (Angular 19)"
git remote add origin https://github.com/IC088/ai-sdlc-demo-iss-nus.git
git push -u origin frontend
