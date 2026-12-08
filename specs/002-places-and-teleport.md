# 002: Places, teleport and the Run transaction

Status: ready
Mode: plan-first   <!-- multi-place restructure: the human reviews the plan before any code -->

## Objective
The game becomes two places: the **Tavern** and the **Goblin Cave**. A solo player walks up to a poster in
the Tavern, teleports into a private copy of the Goblin Cave, picks up gold, and leaves through the exit
teleporter back to the Tavern, where the gold lands in their Bank. If they disconnect inside, they come back
exactly as they were when they entered. This is the skeleton every later location and feature hangs on.

## Context
- Read `specs/000-vision.md`: "Runs (the transaction model)", the glossary, and D-1 (separate places).
- Builds on 001: `DataService`, `CurrencyService`, `Pure/Profile`, `Pure/Wallet`, `Controllers/CoinCounter`.
  The 001 Coins balance **is** the Bank. Rename it in code and UI to `Bank`, migrating saved data.
- 001's Follow-ups require session locking before cross-server flows. Teleporting is exactly that flow.
- Places already exist (human-made):

| Experience | Tavern place ID | Goblin Cave place ID | Universe ID |
|---|---|---|---|
| Tavern (dev) | NEEDS-HUMAN | NEEDS-HUMAN | NEEDS-HUMAN |
| Tavern TEST | `.env` ROBLOX_PLACE_ID | `.env` ROBLOX_CAVE_PLACE_ID (new) | `.env` ROBLOX_UNIVERSE_ID |

## Components
| Module | Kind | Responsibility |
|---|---|---|
| `Pure/Profile` | Pure (change) | Schema v2: `Bank` (renamed from Coins) + `Run: RunState?` + `LastReceipt: Receipt?`; migration from v1 |
| `Pure/Run` | Pure (new) | Begin, add gold, commit, rollback; all decisions about Run state |
| `Pure/SessionLock` | Pure (new) | Decides whether a stored lock can be taken (free, ours, or stale) |
| `Shared/Places` | Shared (new) | Place IDs per experience, chosen by `game.GameId`; `Places.current(): PlaceName` |
| `Services/DataService` | Service (change) | Session lock in the `UpdateAsync` transform; load waits for a foreign lock; save releases it on leave; periodic autosave |
| `Services/RunManager` | Service (new) | Starts a Run (snapshot, then save, then teleport), handles arrival in a Location, commits at Exit, rolls back in the Tavern |
| `Services/TeleportGateway` | Service (new) | Wraps TeleportService: reserve a server, teleport with retries, report failure back to RunManager |
| Tavern: `Poster` | Place server (new) | ProximityPrompt "Enter Goblin Cave" on the Goblin Cave poster calls `RunManager:StartRun` |
| Goblin Cave: `Exit`, `GoldPile` | Place server (new) | Exit prompt calls `RunManager:Exit`; temporary gold piles grant Run gold (replaced by real loot in 007) |
| `Controllers/CoinCounter` | Controller (change) | Shows Bank in the Tavern and Run gold in a Location; label changes accordingly |
| `Controllers/ReceiptToast` | Controller (new) | On joining the Tavern with `LastReceipt`, shows "Banked N gold" for 4 s |

Public API
- `Run.begin(profile, location: string, now: number): Profile`  -- errors if a Run is already active
- `Run.addGold(profile, n: number): Profile`
- `Run.commit(profile): (Profile, Receipt)`  -- Bank += Run.Gold, Run = nil, LastReceipt set
- `Run.rollback(profile): Profile`  -- restores the snapshot, Run = nil, no receipt
- `SessionLock.canTake(stored: Lock?, me: string, now: number, staleAfter: number): boolean`
- `RunManager:StartRun(player: Player, location: "GoblinCave"): (boolean, string?)`
- `RunManager:Exit(player: Player)`
- `RunManager:GetRun(player: Instance): RunState?`  -- for tests

## Saved data (schema v2)
```
type RunState = {
    Location: string,        -- "GoblinCave"
    StartedAt: number,       -- os.time()
    Gold: number,            -- Run Wallet (gold sacks come in 004)
    Snapshot: { Bank: number },  -- grows as inventory/equipment/ability uses are added in later specs
}
type Receipt = { Gold: number, At: number }
type Profile = {
    Version: 2,
    Bank: number,
    Run: RunState?,
    LastReceipt: Receipt?,
}
-- stored record also carries Lock = { Owner: game.JobId, At: os.time() }? (not part of Profile)
```
Migration v1 to v2: `Coins` becomes `Bank`, `Run = nil`.

## Repo layout (change)
- One Rojo project per place: `tavern.project.json`, `goblin-cave.project.json`, each mapping `src/shared` and
  `src/server` (common services) plus `src/places/<place>/server` and `src/places/<place>/client`.
- Test projects build each place with `tests/engine`. Engine tests run in the TEST Tavern place;
  a smoke test also runs in the TEST Goblin Cave place.
- `scripts/cloud-test.luau` uploads and runs each place: (project, place ID env var) pairs.
- `scripts/verify.sh` typechecks every place's code (a sourcemap that covers all of them).
- New `scripts/publish.luau <tavern|goblin-cave|all>` builds and publishes to the **dev** experience with
  `versionType=Published`, using `ROBLOX_DEV_API_KEY`, `ROBLOX_DEV_UNIVERSE_ID` and the dev place IDs from `.env`.
  This is the only way to playtest teleports (Studio can't teleport).
- Update `CLAUDE.md` (layout table, commands), `README.md`, `.env.example`.

## Config (add)
| Name | Default |
|---|---|
| SessionLockStaleSeconds | 90 |
| SessionLockWaitSeconds | 15 (max wait for a foreign lock before kicking with "try again") |
| AutosaveSeconds | 60 |
| TeleportRetries | 3 |
| GoldPileValue | 10 |
| ReceiptToastSeconds | 4 |

## Flows
Enter: prompt → `Run.begin` (snapshot) → save + **release lock** → reserve server → teleport.
  Teleport fails after retries → `Run.rollback`, save, message "Couldn't reach the Goblin Cave".
Arrive in Location: load (lock) → Run must exist with a matching Location, else teleport to Tavern.
Exit: prompt → `Run.commit` → save + release lock → teleport to Tavern → ReceiptToast.
Disconnect in Location: PlayerRemoving saves the profile **with Run still set**. No rollback here.
Join Tavern with an active Run (disconnect, crash, idle kick): `Run.rollback` on load, save.
Studio Play: teleport unavailable. The poster says "Teleport only works in the published game" and does nothing.

## Acceptance criteria
- AC-1 [unit] `Run.begin` then `Run.addGold(25)` then `Run.commit` raises Bank by 25, clears Run, and sets LastReceipt.Gold = 25.
- AC-2 [unit] `Run.begin` then `Run.addGold(25)` then `Run.rollback` gives a profile identical to the one before `begin`.
- AC-3 [unit] `Run.begin` on a profile with an active Run errors; `commit`/`rollback` without a Run error.
- AC-4 [unit] `Profile.fromData` migrates a v1 record `{Version=1, Coins=40}` to `Bank = 40, Run = nil`; v2 round-trips unchanged, including an active Run.
- AC-5 [unit] `SessionLock.canTake`: true when no lock, when it's ours, or when older than SessionLockStaleSeconds; false otherwise.
- AC-6 [engine] DataService: with a foreign fresh lock written to the test store, loading waits and then fails after SessionLockWaitSeconds (shortened for the test); with a stale lock it succeeds and takes it.
- AC-7 [engine] Saving on leave clears the lock owner from the stored record.
- AC-8 [engine] Joining the Tavern with an active Run in the stored profile (stand-in player) rolls back: Bank equals the snapshot, Run is nil.
- AC-9 [engine] Smoke: the TEST Goblin Cave place boots with its services and has an Exit and at least one GoldPile.
- AC-10 [manual] In the published dev game: poster, then Goblin Cave (alone, in a private server), collect 2 gold piles (counter shows Run gold 20), Exit, Tavern counter shows Bank +20 and the toast says "Banked 20 gold".
- AC-11 [manual] Same as AC-10, but close the Roblox client inside the cave after collecting gold. Rejoin: Bank unchanged, no toast, gold piles not credited.
- AC-12 [manual] Two friends click the poster separately: each gets their own cave (they don't see each other).

## Abuse cases
- AB-1 Triggering the Exit prompt twice quickly commits once (Bank +20, not +40).
- AB-2 A player joining the Goblin Cave place directly (no Run) is sent to the Tavern and gains nothing.
- AB-3 A GoldPile can be collected only once, and only by a player with an active Run, within 10 studs.
- AB-4 Still no remote lets the client change Bank or Run gold (extend 001's AB-1 tripwire).

## Non-goals
Parties and MinLevel (008), real loot and gold sacks (004, 007), classes and EXP (003), death and ghosts (005),
tavern interior beyond a floor and one poster, Goblin Cave map beyond a floor, gold piles and an exit.

## Definition of done
- verify.sh and verify.sh --engine pass for both places.
- `scripts/publish.luau all` publishes the dev experience; AC-10 to AC-12 are listed under Needs human playtest.
- CLAUDE.md, README.md and .env.example updated for the multi-place layout.

---
## Plan
## Decisions
## Results
| AC | Evidence (test name / command) | Status |
|----|-------------------------------|--------|
## Needs human playtest
## Follow-ups
