---
description: Implement a spec end-to-end until its acceptance criteria pass
argument-hint: <specs/NNN-name.md>
---
You are implementing the spec at `$ARGUMENTS`, autonomously, to its Definition of done.
Follow CLAUDE.md. Don't ask me questions you can resolve by reading code or by making a
conservative, recorded decision.

## Phase 1: Understand (no edits yet)
- Read the spec, CLAUDE.md, and every file the spec mentions or that you'll touch.
- Write the **Plan** section of the spec: the files to add or change, a table mapping each AC/AB to the test that
  will prove it (file + test name), the order of work, and the risks.
- If `Mode: plan-first`, stop after the plan and summarize it.
- Create a branch: `git switch -c feat/<spec-id>`. Set spec `Status: in-progress`.

## Phase 2: Tests first
- Write the tests for every [unit] and [engine] AC/AB. Run `scripts/verify.sh` and check they fail
  *for the expected reason* (not a typo or a load error).

## Phase 3: Implement in small vertical steps
- Keep one todo item per AC. After each meaningful change, run `scripts/verify.sh`.
- Read failures carefully; fix root causes. Don't touch lint/type config or weaken tests.
- Commit at each green checkpoint, with a message that references the AC ids.

## Phase 4: Engine verification
- If any AC is [engine], or you changed server/client code, run `scripts/verify.sh --engine`.
- If the Open Cloud env vars are missing, say so in Results. Don't mark those ACs passed.

## Phase 5: Self-review
- Use the `roblox-reviewer` subagent on `git diff main...HEAD` together with the spec. Fix every issue it rates
  blocking. Re-run verify.

## Phase 6: Report
- Fill **Results** (AC, evidence, status), **Decisions**, **Needs human playtest** (numbered steps,
  expected result, which device), and **Follow-ups**. Set Status to done or blocked.
- Final message: 5 lines max, with the status, anything blocked, and what the human must playtest.
