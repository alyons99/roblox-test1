---
description: Turn a rough feature idea into a ready spec (no code changes)
argument-hint: <idea in a sentence or two>
---
Turn this idea into a spec: $ARGUMENTS

1. Read CLAUDE.md, `specs/TEMPLATE.md`, existing specs, and the relevant code.
2. Make the next numbered file `specs/NNN-<slug>.md` from the template.
3. Write acceptance criteria that are observable and tagged unit/engine/manual. Push logic
   into [unit] wherever the Pure/adapter split allows. Add abuse cases for every new remote.
4. List non-goals aggressively, to keep scope tight.
5. Put open questions under **Decisions** as `NEEDS-HUMAN: ...`, then show me the spec. Don't implement anything.
