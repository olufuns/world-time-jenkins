#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
for svc in time profile frontend; do node --test "services/$svc/server.test.mjs"; done
node --check services/frontend/public/app.js
