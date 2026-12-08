# 001: Coin wallet

Status: ready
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
