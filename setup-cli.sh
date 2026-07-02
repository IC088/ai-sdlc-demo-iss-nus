#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

git checkout --orphan cli
git rm -rf .

cp -r .cli-src/. .

git add .
git commit -m "feat: Snip CLI (zero-dependency Node CommonJS)"
git remote add origin https://github.com/IC088/ai-sdlc-demo-iss-nus.git
git push -u origin cli
