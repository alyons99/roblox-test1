# 001: Coin wallet

Status: done
Mode: autonomous

## Objective
Players have a coin balance that persists across sessions and is shown on screen.
Other features (shops, rewards) will spend and grant coins through one server API.

## Context
- New feature. `src/shared/Pure/Wallet.luau` exists as a starting point.
- Must work on mobile (UI scales).

## Acceptance criteria
- **AC-1** [unit] `Wallet.credit(balance, n)` returns balance + n for integer n > 0 and errors for n <= 0, non-integers, NaN.
- **AC-2** [unit] `Wallet.debit` fails without changing balance when funds are insufficient.
- **AC-3** [unit] Balance never exceeds `Config.MaxCoins` (it is clamped, not an error).
- **AC-4** [engine] `CurrencyService:Grant(player, n)` updates the player's `leaderstats.Coins` and in-memory profile. Use a fake player object in the headless test.
- **AC-5** [engine] `DataService` round-trips a profile through a DataStore with a test-only scope.
- **AC-6** [manual] A coin counter is visible top-right on PC and phone and updates within 0.2 s of a grant.

## Security / abuse cases
- **AB-1** No RemoteEvent lets the client change its own balance. Add a test that walks `Remotes` and asserts this.

## Non-goals
- Shops, purchases, Robux, leaderboards.

## Definition of done
- verify.sh and verify.sh --engine pass. Results table filled in.

---
## Plan

### Files
| File | Change |
|---|---|
| `src/shared/Config.luau` | Add `StartingCoins`, DataStore name/scope, retry counts and delays, and UI sizes. |
| `src/shared/Pure/Wallet.luau` | Keep the API. Add a pure `format(n)` for the counter label (thousands separators). |
| `src/shared/Pure/Profile.luau` (new) | `new()`, `fromData(unknown)` (sanitizes and clamps stored data), `toData(profile)`. Engine-free. |
| `src/server/Services/DataService.luau` (new) | The only DataStore user. `LoadData/SaveData(userId, profile, scope?)` with pcall, retries and `UpdateAsync`. Keeps the in-memory profile registry (`AttachProfile/GetProfile/OnProfileLoaded`). Loads on PlayerAdded; saves on PlayerRemoving and BindToClose. |
| `src/server/Services/CurrencyService.luau` (new) | The one server API: `Grant`, `Spend`, `Get`, `SetupPlayer` (creates `leaderstats.Coins`). Thin adapter over `Wallet`. |
| `src/client/main.client.luau` | Bootstraps `Controllers/*` (Init/Start), mirroring the server. |
| `src/client/Controllers/CoinCounter.luau` (new) | Top-right ScreenGui label bound to `leaderstats.Coins.Changed`. Scale-based size, safe-area insets. |
| `tests/unit/Wallet.spec.luau`, `tests/unit/Profile.spec.luau` | Unit tests. |
| `tests/engine/Wallet.spec.luau` (new) | AC-4, AC-5 and AB-1 engine tests. |

### AC → test
| ID | Test file | Test name |
|---|---|---|
| AC-1 | tests/unit/Wallet.spec.luau | `AC-1: credit adds positive integers`, `AC-1: credit rejects zero, negative, fractional, NaN, inf` |
| AC-2 | tests/unit/Wallet.spec.luau | `AC-2: debit with insufficient funds leaves balance unchanged`, `AC-2: debit with enough funds subtracts` |
| AC-3 | tests/unit/Wallet.spec.luau, tests/unit/Profile.spec.luau | `AC-3: credit clamps at MaxCoins`, `AC-3: loaded balance above MaxCoins is clamped` |
| AC-4 | tests/engine/Wallet.spec.luau | `AC-4: Grant updates leaderstats.Coins and profile` |
| AC-5 | tests/engine/Wallet.spec.luau | `AC-5: DataService round-trips a profile in a test scope` |
| AC-6 | manual | Needs human playtest |
| AB-1 | tests/engine/Wallet.spec.luau | `AB-1: no remote can change the client's balance` |

### Order
1. Unit tests (AC-1..3, Profile) → Pure `Profile`, `Wallet.format`.
2. Engine tests (AC-4, AC-5, AB-1) → Config, DataService, CurrencyService.
3. Client bootstrap and CoinCounter (AC-6).
4. `verify.sh --engine`, review, Results.

### Risks
- DataStore access inside an Open Cloud Luau Execution task may be unavailable or throttled. AC-5 would then be blocked, not faked.
- Unknown whether `main.server.luau` runs in the execution session. Engine tests must not depend on bootstrap order and must not double-Init (services guard against it).
- No session locking (two servers could race on one profile). That's out of scope for this spec and listed as a follow-up.

## Decisions
- **Fake player = a `Folder`.** Services key per-player state by `Instance`, not `Player`, so AC-4 can run in the headless server, which has no Players. `UserId` is read only in the PlayerAdded/PlayerRemoving handlers, which always get real Players.
- **`Grant` with invalid n errors** (it's a programmer error and matches `Wallet.credit`). **`Grant` with no loaded profile returns nil**, and `Spend` returns false, so callers racing the profile load don't crash.
- **Failed load → kick the player on live servers.** Letting them play on a blank profile would overwrite their real data on save. A player who was never loaded is never saved.
- **Studio fallback (added after the first playtest):** in Studio, a failed load (usually because "Studio access to API services" is off) gives a **temporary** profile instead of a kick. It is never saved, and the server warns in Output. The choice lives in `Profile.onLoadFailure(isStudio)` and is unit tested.
- **Floor in the project files (added after the first playtest):** `default.project.json` and `test.project.json` declare a `Workspace.Baseplate` and a `SpawnLocation`, because the built test place had no floor and players fell into the void. Rojo leaves other Workspace content alone. Covered by `smoke: place has a floor and a spawn`.
- **No session locking. `SaveData` is a blind `UpdateAsync` write.** That's conservative for spec scope: two servers holding one profile could race, and the last write wins. See Follow-ups.
- **Detach before saving.** This stops PlayerRemoving and BindToClose from both saving one player, and BindToClose waits for saves that are already in flight.
- **AB-1 approach:**
  - All remotes must be declared in `Remotes.luau` and sit in the `Remotes` folder. The test scans ReplicatedStorage, Workspace, ReplicatedFirst, StarterGui, StarterPlayer and StarterPack.
  - Remote names must not look like currency names.
  - Each remote must be listed in the test's `REVIEWED_SAFE_REMOTES`. Adding any remote fails AB-1 until a person classifies it, on purpose.
  - Today there are no remotes, and balance reaches the client only through server-owned `leaderstats`.
- AC-1 to AC-3 already passed against the starter `Wallet.luau`. Tests were extended (inf, exact debit, invalid debit, clamp at cap) rather than the code changed. `Wallet.format` was added for the UI.
- The AC-5 test writes a fixed key `u_-1` in scope `engine-tests` and doesn't delete it, so storage doesn't grow between runs.
- The empty `.gitkeep` files in `Services/` and `Controllers/` were removed now that those folders have modules.

## Results
| AC | Evidence (test name / command) | Status |
|----|-------------------------------|--------|
| AC-1 | `tests/unit/Wallet.spec.luau`: `AC-1: credit adds positive integers`, `AC-1: credit rejects zero, negative, fractional, NaN, inf` (`scripts/verify.sh`, unit: 12 passed) | pass |
| AC-2 | `AC-2: debit with insufficient funds leaves balance unchanged`, `AC-2: debit with enough funds subtracts`, `AC-2: debit rejects invalid amounts` | pass |
| AC-3 | `AC-3: credit clamps at MaxCoins instead of erroring` (Wallet.spec), `AC-3: loaded balance above MaxCoins is clamped` (Profile.spec) | pass |
| AC-4 | `tests/engine/Wallet.spec.luau`: `AC-4: Grant updates leaderstats.Coins and profile` (goes through the real Start → OnProfileLoaded → SetupPlayer wiring), `AC-4: Grant without a loaded profile returns nil and creates nothing` (`scripts/verify.sh --engine`, engine: 5 passed, 0 failed) | pass |
| AC-5 | `AC-5: DataService round-trips a profile in a test scope` (real DataStore, scope `engine-tests`) | pass |
| AC-6 | manual, see Needs human playtest | needs playtest |
| AB-1 | `AB-1: no remote can change the client's balance`. It passes trivially today because no remotes exist, and it fails as a tripwire when an unreviewed remote is added. | pass |

## Needs human playtest
AC-6, coin counter visible and live. Run `rojo serve`, connect from Studio, then:
1. **PC:** press Play. Expected: a dark rounded pill top-right shows `🪙 0` (or your saved balance), clear of the Roblox top bar, and the text is readable.
2. **Live update:** with Play running, switch to the Server view and run in the command bar:
   `require(game.ServerScriptService.Server.Services.CurrencyService):Grant(game.Players:GetPlayers()[1], 1234)`
   Expected: the counter changes to the new value with thousands separators, with no visible delay (well under 0.2 s).
3. **Phone:** Test → Device emulator → pick an iPhone with a notch (portrait and landscape) and a small Android phone. Expected: the counter stays top-right, isn't covered by the notch or core UI buttons, isn't clipped, and the text isn't tiny (minimum 120×36 px).
4. **Studio fallback:** with Studio API access **off**, press Play. Expected: after about 3 s, a yellow "TEMPORARY profile" warning appears in Output, you are not kicked, and the counter shows `🪙 0`.
5. **Persistence:** after step 2, stop and press Play again. Expected: the balance is still there. This needs "Enable Studio Access to API Services" turned on in Game Settings → Security.
6. **Emoji:** confirm 🪙 renders on PC and on the phone emulator. If it doesn't, swap it for an image in a follow-up.

## Follow-ups
- **Session locking / stale-write guard:** add a lock or a save counter checked in the `UpdateAsync` transform so a stale server can't overwrite newer data. That's needed before real money-like flows such as shops.
- **Periodic autosave:** today data saves only on leave and shutdown, so a server crash loses the session's changes.
- **Read `Version` in `Profile.fromData`** once a second schema version exists (a migration hook).
- `main.server.luau` doesn't require `Remotes`. Once the first remote is added, require it from the server bootstrap so the folder exists before clients wait on it.
