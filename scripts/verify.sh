#!/usr/bin/env bash
# The single gate an agent (or CI) runs. Prints PASS/FAIL per step, with the
# tail of the output for failures. Exit code is nonzero if any step failed.
#   scripts/verify.sh            format, lint, typecheck, unit tests (fast)
#   scripts/verify.sh --engine   ...plus tests/engine in a real Roblox server
set -uo pipefail
cd "$(dirname "$0")/.."
ENGINE=0; [[ "${1:-}" == "--engine" ]] && ENGINE=1
fail=0

step() {
  local name=$1; shift
  local out
  if out=$("$@" 2>&1); then
    echo "PASS $name"
  else
    echo "FAIL $name"; echo "$out" | tail -n 60 | sed 's/^/  /'; fail=1
  fi
}

mkdir -p build
DEFS=build/globalTypes.d.luau
if [[ ! -s $DEFS ]]; then
  curl -sfSL -o "$DEFS" \
    https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.d.luau \
    || { echo "FAIL typedefs download"; fail=1; }
fi

mkdir -p Packages  # rojo needs the $path to exist even with no deps
if sed -n '/^\[dependencies\]/,$p' wally.toml | grep -qE '^[A-Za-z].*='; then
  [[ -n $(ls -A Packages) ]] || step wally wally install
fi
step sourcemap rojo sourcemap test.project.json --output sourcemap.json
step format    stylua --check src tests scripts/engine-runner.luau scripts/cloud-test.luau
step lint      selene src tests
step typecheck luau-lsp analyze --definitions="$DEFS" --sourcemap=sourcemap.json \
                 --ignore="Packages/**" --ignore="tests/unit/run.luau" src tests/engine
step unit      lune run tests/unit/run

if (( ENGINE )); then
  # Parse .env as data (never executed): tolerates spaces around "=", quotes, CRLF, comments.
  if [[ -f .env ]]; then
    while IFS= read -r line || [[ -n $line ]]; do
      line=${line%$'\r'}
      [[ $line =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*(.*)$ ]] || continue
      val=${BASH_REMATCH[2]%"${BASH_REMATCH[2]##*[![:space:]]}"}
      val=${val#\"}; val=${val%\"}; val=${val#\'}; val=${val%\'}
      export "${BASH_REMATCH[1]}=$val"
    done < .env
  fi
  step engine lune run scripts/cloud-test
fi

exit $fail
