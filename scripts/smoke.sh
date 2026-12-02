#!/usr/bin/env bash
set -Eeuo pipefail
URL="${1:-http://localhost:8080}"
URL="${URL%/}"
fetch(){ curl -fsS --retry 10 --retry-delay 5 --retry-all-errors --max-time 15 "$1"; }
fetch "$URL/" | grep -q 'World Time Studio'
fetch "$URL/health" | jq -e '.status=="ok"' >/dev/null
fetch "$URL/api/time" | jq -e '[.cities[].zone] == ["America/New_York","Europe/London","Africa/Lagos","Asia/Tokyo"]' >/dev/null
fetch "$URL/api/profile" | jq -e '.name and (.photoUrl=="/api/profile/photo")' >/dev/null
fetch "$URL/api/profile/photo" >/dev/null
printf 'All smoke checks passed: %s\n' "$URL"
