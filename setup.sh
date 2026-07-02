#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"

git init -b backend
git add .
git commit -m "feat: initial Snip backend"
git remote add origin https://github.com/IC088/ai-sdlc-demo-iss-nus.git
git push -u origin backend
