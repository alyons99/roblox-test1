# Vision: <Working title>

The agent reads this before every spec. Data tables live in `specs/000-content.md`.
Every number here is a starting value: it goes in `Config.luau` or a Data file so it can be tuned after playtesting.

## One sentence
An online co-op dungeon crawler in the spirit of Diablo and old-school D&D: pick a class, set out from the
tavern into a dangerous location, grab treasure, and get out alive, because only gold you bring home makes you stronger.

## Core loop
Tavern → choose a location poster → party teleports into a new copy of the location → fight, loot, avoid traps →
leave through an exit teleporter → treasure auto-sold, gold banked, EXP awarded → level up, shop, stash → repeat

## Pillars
1. **Gold is progression.** EXP comes only from treasure brought out. Killing is a means, not an end.
2. **Risk what you carry.** Death costs what you carried and one level. The stash is safe.
3. **Classes need each other.** Thieves open locks and spot traps, clerics heal and turn undead, warriors take hits,
   and wizards deal burst damage with limited spells.
4. **Readable on a phone.** Stylized low-poly dark fantasy, big silhouettes, touch-first controls.

## Audience and platform
- Mobile first, as most Roblox players are on mobile. Every action works with touch, keyboard and mouse, and a gamepad.
- Real-time, third-person action, with WASD or the thumbstick to move. Attacks go where the character faces or aims.
- Tavern server: up to 12 players. Location: a party of 1 to 4.

## Glossary (use these names everywhere: code, tags, data, UI)
| Term | Meaning |
|---|---|
| Tavern | The hub place. Safe area with posters, Stash, Merchant. Full heal, spell/ability uses refilled. |
| Location | A dungeon place (Goblin Cave, Crypt...). Each run is a private copy (reserved server). |
| Run | One trip into a Location, from entry to exit, death or disconnect. |
| Poster | A tavern board that starts a Run for a Location; shows its MinLevel. |
| Party | 1–4 players entering a Location together from one Poster. |
| Exit | A teleporter in a Location that ends the Run successfully. Every Location has its entrance Exit; some have secondary Exits. |
| Class | Warrior, Wizard, Thief, Cleric. Sets Health, Carry, allowed gear, abilities. |
| Level / EXP | 1–10 (Config.MaxLevel). EXP is gained only at Exit, from Run gold. |
| Health | Hit points. Class base + Config.HealthPerLevelPct per level. |
| Carry | Number of inventory slots. Class base + 1 per Config.LevelsPerCarrySlot levels. |
| Slot | One inventory space. Equipped items and gold sacks use slots too. |
| Equipment | Items with an equip slot: MainHand, OffHand, Armor, Magic (3 slots). Visible on the avatar. |
| Treasure | Non-equipment worth gold only (gold ring, gem, idol). Auto-sold at Exit. |
| Consumable | Single-use item (Healing Potion). Uses a slot. |
| Gold Sack | Run-only gold in a slot, 1–100 gold each. 101 gold = 2 sacks (100 + 1). |
| Run Wallet | All gold sacks a player carries during a Run. Starts at 0 on entry. |
| Bank | The player's global gold balance. Used at the Merchant. Takes no slots. |
| Stash | Tavern storage, Config.StashSlots (40). Safe from death. Equipment and items only; gold lives in the Bank. |
| Merchant | Tavern shop. Per-player stock, restocked each time the player returns from a Run. |
| Receipt | Popup at Exit listing auto-sold treasure, banked gold and EXP gained. |
| Ghost | A dead player during a Run: can move and watch, can't interact. |
| Rarity | Common, Magic, Rare. Items are fixed (no random stats). |
| Uses | How often an ability can be used per Run: N per run, or Unlimited (cooldown only). Refilled in the Tavern. |

## Characters
- One character per player, one class, picked on first join. (Changing class later = future spec.)
- Starts at Level 1, 0 EXP, 0 gold, with the class starting kit.

| Class | Health (L1) | Carry (L1) | Can equip |
|---|---|---|---|
| Warrior | 100 | 16 | Everything |
| Cleric | 80 | 12 | Blunt weapons, any armor, shields |
| Thief | 70 | 14 | Light weapons, leather armor, no shields |
| Wizard | 50 | 10 | Daggers, staves, no armor, no shields |

Magic items may also have a class restriction (`Classes` field on the item).

### Levels
- EXP to reach level n: `Config.ExpBase * 2^(n-2)` (default ExpBase 200: L2 = 200, L3 = 400, L4 = 800...). EXP resets to 0 on level up (EXP counts progress within a level).
- Level 10 is the cap. New abilities unlock at set levels (see content).
- **Death:** level − 1 (min 1), EXP = 0, abilities above the new level are lost, everything carried
  (including equipped items and gold sacks) is lost forever. Stash and Bank are untouched.

## Runs (the transaction model)
A Run is all-or-nothing, saved by DataService:

| Event | Result |
|---|---|
| Enter | Snapshot of character (inventory, equipment, ability uses) saved. Run Wallet = 0. |
| Leave by Exit | Treasure auto-sold and gold sacks deposited to the Bank; EXP += that total; Receipt shown; snapshot discarded. |
| Death (finalized) | Death penalty applied; carried items gone; return to Tavern. |
| Disconnect / idle kick / crash | Run discarded: character restored to the entry snapshot. No EXP, no gains, no losses. |

- Accepted exploit: consumables and ability uses spent before a disconnect come back. This is minor.
- No run timer. Enemies don't respawn within a Run, so there's nothing to farm. A Location server shuts down when it's empty.
- Only gold that came from inside the Location counts; Bank gold can't be carried into a Run at all.

## Combat
- Real-time. Weapons have Damage, Speed (attacks/s) and Reach (studs). Abilities and spells are listed in content.
- **Armor:** damage taken = `damage * K / (K + armor)`, K = Config.ArmorK (100). Min 1 damage per hit.
  Each point of armor adds the same effective health, so armor can't stack to invulnerability.
- No natural healing in a Location; only abilities and consumables. Full heal in the Tavern.
- No PvP and no friendly fire.

### Death and ghosts
- At 0 health a player becomes a Ghost: same movement as living players (no flying through walls), can't interact, attack or loot.
- Their carried items stay with them (locked) while they're a Ghost.
- The Ghost may return to the Tavern at any time; that finalizes the death.
- A Cleric (Raise Dead, higher level) or a revive item can bring a Ghost back with all items and no penalty.
- If every party member is dead or gone, all remaining Ghosts are finalized and the Location closes.

## Inventory and loot
- Equipment slots: MainHand, OffHand, Armor, Magic ×3. Equipped items count against Carry.
- Two-handed weapons use MainHand and block OffHand.
- Loot is physical in the world (drops, chests, environment). First come, first served, **except**: a player can't pick up
  equipment their class can't equip if another player in the Location can equip it. If nobody present can use it, anyone may take it.
- Enemies sometimes drop gold or items (drop tables per enemy in content).

## Locations
- Built from hand-made rooms (built in Studio, saved in the repo) assembled in random order each Run, so it's different every time.
- Contain enemies, treasure chests, environmental gold and items, traps and simple puzzles.
- MinLevel per Location: at least one party member must meet it.
- Obstacles:
  - **Locked chests and doors:** a Thief picks them (fast, silent); anyone can bash them (slow, loud: alerts nearby enemies).
  - **Portcullis:** hold or spam the action button to raise it (loud, alerts enemies). Once fully raised, it stays up
    Config.PortcullisOpenSeconds (5 s), then slams shut.
  - **Pit traps:** hidden; Thieves see them outlined. Damage plus a fall to a lower area or a respawn point (per room design).
  - **Puzzles:** lever sequences, pressure plates.

## Tavern
- Explorable interior with Posters, Stash, Merchant. Safe: no combat.
- Merchant: per-player random stock, weighted by the player's level, restocked after each Run.
  Buys back equipment at Config.SellRatio (50%). Treasure is never sold here; it's auto-sold at Exit for its full value.

## Style
Stylized low-poly dark fantasy. Readable silhouettes and colour-coded rarity (Common white, Magic blue, Rare gold).
Warm, cosy tavern; cold, dark locations lit by torches.

## Hard limits
- No monetization for now. If added later: cosmetics only. Never sell gear, EXP, slots or revives.
- Server authoritative for everything that matters: damage, loot, gold, EXP, inventory.
- Performance: 60 fps on a mid-range phone (iPhone 11 class); a Location stays under Config.MaxActiveEnemies (30) awake enemies.

## Architecture notes (for the agent)
- Multiple places in one experience: Tavern (start place) and one place per Location. Parties move by TeleportService
  to a reserved server. One Rojo project per place, sharing `src/shared`.
- The character profile (DataService) is the single source of truth across places; the Run snapshot lives in it.

## Roadmap
Each spec is playable on its own. Build in order, play each one before writing the next.

| Spec | Delivers |
|---|---|
| 001 Wallet ✓ | Bank balance + counter (rework the counter to show the Bank in the Tavern and the Run Wallet in Locations) |
| 002 Places & teleport | Tavern + Goblin Cave place, solo teleport in/out, Run snapshot, disconnect rollback |
| 003 Character | Class select, Health, Carry, Levels/EXP, death penalty, profile schema v2 |
| 004 Inventory & equipment | Slots, gold sacks, equip rules, items visible on avatar, item data |
| 005 Combat core | Weapon attacks, armor formula, one enemy (goblin) with simple AI, death → ghost |
| 006 Abilities | Data-driven abilities, uses per run, tavern refill, class starting abilities |
| 007 Goblin Cave v1 | Room assembly, enemies, chests, drops, exits, Receipt + EXP at Exit |
| 008 Parties | Poster pads, party of 4, MinLevel check, loot pickup rule |
| 009 Tavern services | Stash, Merchant with random stock |
| 010 Locks & traps | Lockpicking, bashing, locked doors, portcullis, pit traps, lever puzzle |
| 011 Revive | Cleric Raise Dead, revive items |
| 012 Crypt | Undead enemies, cultists, Turn Undead pays off |
| 013 Polish | VFX, sound, mobile UI pass, onboarding |

Later Locations: Orc Camp, Wizard Tower, Lizardmen Swamp, Yuan-Ti Temple, Dragon's Lair.

## Decisions to review
These were set to defaults during design; change any of them before the spec that uses them.
- D-1 Hosting: Locations are separate places with reserved servers (not copies inside the Tavern server).
- D-2 A Ghost keeps their items locked until revived or finalized; the party can't loot a fallen player.
- D-3 If a death leaves a player with no usable weapon in inventory or Stash, they get their class's Common starting weapon free.
- D-4 EXP resets to 0 on each level-up, and the thresholds are per level (not cumulative).
- D-5 Treasure (gold ring, gems) gives EXP equal to its sale value at Exit; equipment sold to the Merchant gives none.
- D-6 Wandering monsters (pressure on long runs) are a possible later spec, not in v1.
