# Roblox agentic template

Copy this folder for each new game. Fill in `CLAUDE.md`'s title, then follow the loop below.

## One-time setup (your machine)
```bash
# install rokit (https://github.com/rojo-rbx/rokit), then pin tools:
rokit add rojo-rbx/rojo && rokit add UpliftGames/wally && rokit add JohnnyMorganz/StyLua
rokit add Kampfkarren/selene && rokit add JohnnyMorganz/luau-lsp && rokit add lune-org/lune
git init && git add -A && git commit -m "scaffold"
scripts/verify.sh
```
For engine tests: make a private TEST experience, create an Open Cloud API key scoped to it, and copy
`.env.example` to `.env`.

## Loop
```
/spec players earn coins for collecting orbs     -> writes specs/00N-*.md, you edit or approve
/build specs/00N-orbs.md                         -> autonomous: plan, tests, code, verify, review, report
```
Headless: `claude -p "/build specs/002-orbs.md" --permission-mode acceptEdits`
