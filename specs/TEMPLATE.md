# <ID>: <Feature name>

Status: draft | ready | in-progress | done | blocked
Mode: autonomous | plan-first   <!-- plan-first = stop after writing Plan -->

## Objective
One paragraph: what the player can do afterwards, and why it matters.

## Context
- Related code: `src/...`
- Prior specs: `specs/...`
- Constraints: performance budget, mobile support, max players, etc.

## Acceptance criteria
<!-- Each must be observable. Tag how it is verified: unit | engine | manual -->
- **AC-1** [unit] Given ..., when ..., then ...
- **AC-2** [engine] Given ..., when ..., then ...
- **AC-3** [manual] Given ..., when ..., then ... (describe what "looks right" means)

## Security / abuse cases
<!-- What a malicious client will try. Each becomes a test. -->
- **AB-1** Client fires `X` with a negative amount: rejected, no state change.

## Non-goals
- Explicitly out of scope, so the agent does not gold-plate.

## Definition of done
- `scripts/verify.sh` passes, and so does `scripts/verify.sh --engine` if any AC is [engine]
- Results table filled in; manual checks listed under "Needs human playtest"

---
<!-- Sections below are written by the agent -->
## Plan
## Decisions
## Results
| AC | Evidence (test name / command) | Status |
|----|-------------------------------|--------|
## Needs human playtest
## Follow-ups
