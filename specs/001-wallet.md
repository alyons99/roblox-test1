# 001: Coin wallet

Status: in-progress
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
