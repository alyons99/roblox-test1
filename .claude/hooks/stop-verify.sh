#!/usr/bin/env bash
# Stop hook: if src/ or tests/ have uncommitted changes, run the fast gate.
# On failure, exit 2 so the failure is fed back to Claude and it keeps working.
# Gives up after MAX attempts so a hopeless state can't loop forever.
MAX=5
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
cat >/dev/null  # consume hook input
counter=.claude/.verify-attempts

if ! git status --porcelain -- src tests 2>/dev/null | grep -q .; then
  rm -f "$counter"; exit 0
fi
if out=$(scripts/verify.sh 2>&1); then
  rm -f "$counter"; exit 0
fi
n=$(( $(cat "$counter" 2>/dev/null || echo 0) + 1 ))
echo "$n" >"$counter"
if (( n > MAX )); then
  rm -f "$counter"; exit 0   # let it stop; the agent must report the blocker
fi
{
  echo "scripts/verify.sh is failing (stop attempt $n/$MAX). Fix it before finishing."
  echo "If it really can't be fixed, record the blocker in the spec's Decisions section."
  echo "$out" | grep -v '^PASS' | tail -n 80
} >&2
exit 2
