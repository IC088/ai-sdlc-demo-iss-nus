#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

REPO_URL="https://github.com/IC088/ai-sdlc-demo-iss-nus.git"

echo "==> Step 1: backend branch"
bash setup.sh

echo "==> Step 2: frontend branch"
bash setup-frontend.sh

echo "==> Step 3: cli branch"
bash setup-cli.sh

echo "==> Step 4: main branch (submodules + round-trip)"
bash setup-main.sh

echo ""
echo "All branches pushed to $REPO_URL"
