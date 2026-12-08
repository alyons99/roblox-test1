#!/usr/bin/env bash
# Builds test.project.json, uploads it as a new version of the TEST place, and runs
# scripts/engine-runner.luau in a headless server via Open Cloud Luau Execution.
# Never point this at your production place.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ROBLOX_API_KEY:?set in .env}" "${ROBLOX_UNIVERSE_ID:?}" "${ROBLOX_PLACE_ID:?}"
API=https://apis.roblox.com
H=(-H "x-api-key: $ROBLOX_API_KEY")

mkdir -p build
rojo build test.project.json -o build/test.rbxl >/dev/null

ver=$(curl -sfS "${H[@]}" -X POST \
  "$API/universes/v1/$ROBLOX_UNIVERSE_ID/places/$ROBLOX_PLACE_ID/versions?versionType=Saved" \
  -H "Content-Type: application/octet-stream" --data-binary @build/test.rbxl | jq -r .versionNumber)
echo "uploaded place version $ver"

task=$(jq -n --rawfile s scripts/engine-runner.luau '{script: $s}' | curl -sfS "${H[@]}" -X POST \
  "$API/cloud/v2/universes/$ROBLOX_UNIVERSE_ID/places/$ROBLOX_PLACE_ID/versions/$ver/luau-execution-session-tasks" \
  -H "Content-Type: application/json" --data @- | jq -r .path)

for _ in $(seq 1 60); do
  body=$(curl -sfS "${H[@]}" "$API/cloud/v2/$task")
  state=$(jq -r .state <<<"$body")
  case $state in COMPLETE|FAILED|CANCELLED) break ;; esac
  sleep 3
done

curl -sfS "${H[@]}" "$API/cloud/v2/$task/logs" \
  | jq -r '.luauExecutionSessionTaskLogs[]?.messages[]?' || true

if [[ $state != COMPLETE ]]; then
  echo "task $state: $(jq -c '.error // empty' <<<"$body")"
  exit 1
fi
