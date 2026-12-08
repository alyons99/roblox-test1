# Agent context: <GAME NAME>

Roblox experience built with a file-based toolchain. **This repo is the source of truth.**
Studio is only a viewer and playtest host. Never tell the human to edit scripts in Studio.

## Toolchain (pinned in rokit.toml)
rojo (sync/build), wally (packages), stylua (format), selene (lint),
luau-lsp (type check), lune (runs engine-free Luau for unit tests).

## Layout
| Path | Maps to | Rules |
|---|---|---|
| `src/shared/Pure/` | ReplicatedStorage.Shared.Pure | **Engine-free logic.** No `game`, `Instance`, `task`, `workspace`. Plain data in, plain data out. Relative string requires only (`require("./X")`). Unit tested in Lune. Most game rules live here. |
| `src/shared/` | ReplicatedStorage.Shared | Shared modules that touch Roblox APIs (Remotes, config, types). |
| `src/server/` | ServerScriptService.Server | `main.server.luau` bootstraps `Services/*` (each has `Init()` then `Start()`). |
| `src/client/` | StarterPlayerScripts.Client | `main.client.luau` bootstraps `Controllers/*`. |
| `tests/unit/` | (not in place) | `*.spec.luau`, run by Lune, cover `src/shared/Pure`. |
| `tests/engine/` | ServerScriptService.EngineTests (test.project.json only) | `*.spec.luau`, run inside a real headless Roblox server via Open Cloud. |
| `specs/` | | One spec per objective. See `specs/TEMPLATE.md`. |
| `Packages/`, `sourcemap.json`, `build/` | | Generated. Never edit. |

## Architecture rules (non-negotiable)
- **Server authoritative.** The client sends *intent* through RemoteEvents/RemoteFunctions declared in `src/shared/Remotes.luau`. The server validates every argument (type, range, rate limit, ownership, distance) before acting. The client never decides currency, damage, inventory, or rewards.
- **Pure core with thin adapters.** Put rules in `Pure/` as functions over plain tables. Server/client code only connects Roblox events to Pure functions and applies the results to Instances. This split is what lets you test without the engine.
- `--!strict` at the top of every file. If you use `any`, add a comment saying why.
- Persistence goes through `src/server/Services/DataService.luau` only. Use `UpdateAsync`, pcall plus retries, and save on PlayerRemoving and BindToClose. Nothing else calls DataStoreService.
- Use `task.wait/spawn/delay`, not `wait/spawn/delay`. No deprecated APIs (selene enforces this).
- Every `:Connect` that isn't for the lifetime of the server is disconnected (PlayerRemoving, Destroying), or is owned by a cleanup object.
- Tunable numbers live in `src/shared/Config.luau`, not inline.

## Commands
- `scripts/verify.sh`: **the gate.** Checks format, lint, typecheck and unit tests, in seconds. It must pass before you report done.
- `scripts/verify.sh --engine`: also builds `test.project.json`, uploads it to the TEST place and runs `tests/engine` in a real server. Takes about 30 to 90 seconds. Run it at the end of a spec, or when the change touches engine behavior.
- `rojo serve`: live-sync to Studio, for the human.
- `stylua src tests`: format. A hook also runs it after each edit.

## Working agreement
1. Work from a spec in `specs/`. If something is ambiguous, pick the conservative option, record it under **Decisions** in the spec and keep going. Stop to ask only for irreversible actions or items marked `NEEDS-HUMAN`.
2. Each acceptance criterion (AC) gets an automated test whose name starts with its id (`"AC-3: ..."`), unless the spec marks it `manual`.
3. Loop: write the test, implement, run verify, read the failures, fix. Don't end a turn while verify is failing (a Stop hook enforces this).
4. Don't weaken tests, delete assertions, add `--!nocheck`, or relax selene/luau config to get green. If a test is wrong, say why in Decisions and then fix it.
5. If the same failure survives 3 attempts, step back, change approach, and write down why.
6. Anything you can't verify (game feel, visuals, UI layout, animation, physics tuning) goes in the spec's **Needs human playtest** list, with exact steps and the expected result.
7. Keep the diff scoped to the spec. Put unrelated problems you notice under **Follow-ups**.
