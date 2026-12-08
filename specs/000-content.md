# Content: starting data

Source for `src/shared/Data/*.luau`. Every value is a first guess for playtesting. When a spec implements a table,
the Data file becomes the source of truth and this file is just history. Each Data file gets a validation test.
Damage and health are in hit points; speed in attacks per second; reach and radius in studs; durations in seconds.

## Classes
| Class | Health L1 | Carry L1 | Weapon tags allowed | Armor tags allowed | Shields | Starting kit |
|---|---|---|---|---|---|---|
| Warrior | 100 | 16 | any | any | yes | longsword, wooden_shield, chain_mail, healing_potion |
| Cleric | 80 | 12 | Blunt | any | yes | mace, wooden_shield, chain_mail |
| Thief | 70 | 14 | Light | Leather | no | short_sword, leather_armor, healing_potion |
| Wizard | 50 | 10 | Dagger, Staff | none | no | dagger, apprentice_robe |

Shared: Health +10% of L1 base per level. Carry +1 every 2 levels (L3, L5, L7, L9).

## Abilities
Uses: a number = uses per Run (refilled in the Tavern); ∞ = unlimited, limited by its cooldown.

| Id | Class | Unlock level | Uses | Cooldown | Effect |
|---|---|---|---|---|---|
| power_attack | Warrior | 1 | ∞ | 6 | Next swing deals 2× damage and knocks back |
| second_wind | Warrior | 1 | 1 | — | Heal self 40% max health |
| cleave | Warrior | 3 | ∞ | 8 | Swing hits all enemies in a 120° arc in reach |
| battle_cry | Warrior | 5 | 2 | — | Party within 20 studs deals +25% damage for 10 s |
| arcane_bolt | Wizard | 1 | ∞ | 0.8 | Projectile, 6 damage, range 40 |
| magic_missile | Wizard | 1 | 3 | — | 3 homing bolts, 8 damage each, never miss |
| sleep | Wizard | 1 | 1 | — | Enemies in 10-stud radius at range ≤ 30 fall asleep 8 s (damage wakes them; no effect on undead) |
| shield | Wizard | 3 | 2 | — | Self: +60 armor for 15 s |
| fireball | Wizard | 5 | 1 | — | 40 damage in 8-stud radius at range ≤ 40 |
| backstab | Thief | 1 | ∞ (passive) | — | ×3 damage when hitting an enemy from behind or unaware |
| pick_lock | Thief | 1 | ∞ | — | Open a locked chest/door in 1.5 s, silently |
| detect_traps | Thief | 1 | ∞ (passive) | — | Hidden traps within 20 studs are outlined |
| hide_in_shadows | Thief | 3 | 2 | — | Invisible to enemies for 8 s or until attacking (that attack counts as backstab) |
| disarm_trap | Thief | 5 | ∞ | — | Disable a detected trap in 2 s |
| cure_wounds | Cleric | 1 | 2 | — | Heal self or ally 35 health |
| turn_undead | Cleric | 1 | 1 | — | Undead within 15 studs flee for 10 s; undead below 25% health are destroyed |
| bless | Cleric | 3 | 2 | — | Party within 20 studs: +15% damage and +20 armor for 20 s |
| hold_person | Cleric | 5 | 1 | — | One humanoid enemy (goblin, cultist, orc) can't act for 6 s |
| raise_dead | Cleric | 7 | 1 | — | Revive a Ghost within 10 studs at 50% health, no death penalty |

Levels 9 and 10 abilities: to be designed.

## Items
Rarity colours: Common white, Magic blue, Rare gold. Price = Merchant sell price; buy-back = 50%.

### Weapons (MainHand)
| Id | Name | Tags | Hands | Damage | Speed | Reach | Rarity | Price |
|---|---|---|---|---|---|---|---|---|
| dagger | Dagger | Light, Dagger | 1 | 5 | 1.6 | 4 | Common | 15 |
| staff | Quarterstaff | Blunt, Staff | 2 | 7 | 1.0 | 6 | Common | 20 |
| short_sword | Short Sword | Light | 1 | 7 | 1.3 | 5 | Common | 30 |
| mace | Mace | Blunt | 1 | 8 | 1.0 | 5 | Common | 30 |
| longsword | Longsword | Edged | 1 | 10 | 1.0 | 6 | Common | 50 |
| war_hammer | War Hammer | Blunt | 2 | 16 | 0.7 | 6 | Common | 80 |
| greataxe | Greataxe | Edged | 2 | 18 | 0.6 | 7 | Common | 90 |
| staff_of_embers | Staff of Embers | Blunt, Staff | 2 | 9 | 1.0 | 6 | Magic | 250 |
| keen_dagger | Keen Dagger | Light, Dagger | 1 | 7 | 1.8 | 4 | Magic | 200 |

### Off hand
| Id | Name | Tags | Armor | Rarity | Price |
|---|---|---|---|---|---|
| wooden_shield | Wooden Shield | Shield | 15 | Common | 25 |
| iron_shield | Iron Shield | Shield | 30 | Common | 70 |

### Armor
| Id | Name | Tags | Armor | Rarity | Price |
|---|---|---|---|---|---|
| apprentice_robe | Apprentice Robe | Cloth | 0 | Common | 5 |
| leather_armor | Leather Armor | Leather | 20 | Common | 40 |
| chain_mail | Chain Mail | Heavy | 40 | Common | 100 |
| plate_armor | Plate Armor | Heavy | 70 | Rare | 400 |

Cloth counts as "no armor", so Wizards can wear robes.

### Magic items (Magic slots ×3)
| Id | Name | Classes | Effect | Rarity | Price |
|---|---|---|---|---|---|
| ring_of_protection | Ring of Protection | any | +15 armor | Magic | 150 |
| amulet_of_vitality | Amulet of Vitality | any | +15% max health | Magic | 200 |
| pack_of_holding | Pack of Holding | any | +2 Carry | Rare | 500 |
| arcane_focus | Arcane Focus | Wizard | +1 use of magic_missile | Magic | 250 |
| holy_symbol | Holy Symbol | Cleric | turn_undead radius +5 | Magic | 200 |
| thieves_gloves | Thieves' Gloves | Thief | pick_lock in 0.5 s | Magic | 180 |

### Consumables
| Id | Name | Effect | Price |
|---|---|---|---|
| healing_potion | Healing Potion | Heal 30 over 2 s | 25 |
| phoenix_feather | Phoenix Feather | Revive a Ghost within 10 studs at 25% health (D-2: keeps items) | 400 (Rare, never in Merchant stock) |

### Treasure (auto-sold at Exit for its value; value counts as EXP)
| Id | Name | Value |
|---|---|---|
| copper_trinket | Copper Trinket | 5 |
| gold_ring | Gold Ring | 25 |
| gemstone | Gemstone | 50 |
| silver_idol | Silver Idol | 100 |

## Enemies
| Id | Name | Health | Damage | Speed | Reach | Armor | Move | Undead | Humanoid | Drops (chance: item) |
|---|---|---|---|---|---|---|---|---|---|---|
| giant_rat | Giant Rat | 8 | 2 | 1.5 | 3 | 0 | fast | no | no | 10%: gold 1–3 |
| wolf | Wolf | 20 | 5 | 1.2 | 4 | 5 | fast | no | no | — |
| goblin | Goblin | 20 | 5 | 1.0 | 5 | 10 | normal | no | yes | 40%: gold 2–8 · 5%: copper_trinket · 3%: dagger |
| goblin_archer | Goblin Archer | 15 | 4 | 0.7 | 35 (ranged) | 5 | normal | no | yes | 40%: gold 2–8 |
| goblin_chief | Goblin Chief | 90 | 12 | 0.8 | 6 | 30 | normal | no | yes | 100%: gold 30–60 · 25%: one Magic item |
| skeleton | Skeleton | 25 | 6 | 1.0 | 5 | 20 | normal | yes | no | 20%: gold 3–10 |
| zombie | Zombie | 45 | 9 | 0.6 | 5 | 0 | slow | yes | no | 10%: gemstone |
| cultist | Cultist | 30 | 7 (spell, ranged 30) | 0.8 | 30 | 10 | normal | no | yes | 50%: gold 5–15 · 10%: gold_ring |
| cult_priest | Cult Priest | 140 | 14 | 0.7 | 30 | 25 | normal | no | yes | 100%: gold 50–100 · 30%: one Magic item · 5%: one Rare item |

## Locations
| Id | Name | MinLevel | Rooms per Run | Enemies | Boss | Chest loot | Secondary Exit |
|---|---|---|---|---|---|---|---|
| goblin_cave | Goblin Cave | 1 | 6–9 | giant_rat, wolf, goblin, goblin_archer | goblin_chief | gold 10–40, treasure, Common gear, 5% Magic | 50% chance, past the boss |
| crypt | Crypt | 2 | 7–10 | skeleton, zombie, cultist | cult_priest | gold 20–60, treasure, Common gear, 10% Magic, 2% Rare | 50% chance |

## Merchant
- Stock: 6 random items (equipment and consumables, never treasure), restocked after each Run.
- Rarity weights by player level:

| Level | Common | Magic | Rare |
|---|---|---|---|
| 1–3 | 90 | 10 | 0 |
| 4–6 | 70 | 27 | 3 |
| 7–10 | 50 | 40 | 10 |
