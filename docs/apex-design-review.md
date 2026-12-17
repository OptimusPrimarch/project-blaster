# Voidwatch on APEX: design review

> **Answered 2026-12-17.** Decisions are recorded in `docs/decisions.md`; the resulting draft schema is `docs/data-model.md`.

Review of the fixed sheet (`Voidwatch Threats Sheet.xlsx`), the Apps Script app, and the core rulebook,
ahead of a full native APEX rebuild. Answer by number (e.g. "Q3: Appendix A is current").

- **Part A** are database corrections I recommend making; mostly structural, little to decide.
- **Part B** are rule and data conflicts only you can settle.
- **Part C** is the feature list to prioritize.
- **Part D** is what I need from your new workspace.

---

## Part A: Structure corrections (sheet habits → database)

The sheet stored relationships as text and the app's JavaScript recovered them with string matching.
A database can hold them directly, which removes most of the "fix" scripts and lookup tricks.

| # | Today (sheet) | Proposed (database) | What it removes |
|---|---|---|---|
| A1 | Traits are comma text with the value inside: `BRUTAL 1, SWEEP 3"` | **`TRAIT`** table (the rules dictionary) with a value type (none / number / inches / keyword / template), plus an **item ↔ trait** link table holding the value (`BRUTAL`, `1`) | The fuzzy lookup (`normalizeForLookup`), the inch-mark fix script, the dropdown-removal workaround, typo'd traits (`ANTI-INF`). Inches are shown automatically from the value type. |
| A2 | Synonyms fixed by find-and-replace (`FLY`→`FLYER`, `IMMUNE`→`IMMUNITY`) | **`TRAIT_ALIAS`** table | Future rename scripts |
| A3 | 5 near-identical tabs: Armor, Weapons, Equipment, Abilities, Munitions | One **`ITEM`** table with an `item_type` column, plus type-specific columns (slot, wounds mod) | One trait editor, one compatibility editor, one pop-up card style for everything |
| A4 | Enemy weapons are text in the unit row: `WARRIOR TALONS \| BRUTAL 1, PEN 1` (repeated ~15 times) | Enemy weapons become `ITEM` rows; a **unit ↔ weapon** link table (primary / secondary) | Repeated text, drift between copies (see Q12) |
| A5 | Faction found by searching KEYWORDS for `SWARM` | `UNIT.faction_id` foreign key | Keyword string matching for Spawn and Codex |
| A6 | Keywords are comma text | **`KEYWORD`** table plus a unit ↔ keyword link | Lets ANTI-(X), power access and "hidden in TTS" use real keyword IDs |
| A7 | Allowed classes/armor as `1,2,3,…,11` | Link tables; **no rows = unrestricted** | 20 rows list all 11 classes by hand, so a 12th class would silently be locked out of them |
| A8 | Power STRAIN written into the description (`STRAIN 3. …`); SUSTAIN mixed into the keyword list | `POWER.strain` (number), `POWER.sustain` (Y/N) columns | The strain-prefix script; text parsing |
| A9 | Power access = keyword list must contain the caster's attribute and faction; Psionic Lance exists twice to work around this | **`POWER_ACCESS`** link table (power, side or faction, attribute) | The duplicate Lance row; one power can serve several sides |
| A10 | Order abilities detected because the name starts with "Order" | `ABILITY.kind` = BASELINE / ORDER | Name-based logic |
| A11 | Class `Stats` column holds `BOD`/`MND`/`WIL` = which stat gets +1 | `CLASS.bonus_attribute` with a check constraint | Ambiguous column name |
| A12 | Armor stats as text `SPD:8 \| BOD:5 \| …` | Number columns | String parsing for stat lines |
| A13 | Munition type is free text; equipment counts as launcher ammo if a trait matches the type | **`MUNITION_TYPE`** table; `MUNITIONS (X)` trait value points to it; grenades link to their type | Trait-name matching |
| A14 | Loadout limits hard-coded in JavaScript (3 weapon slots + COMBO partner, 2 equipment, 1 Order, 5 knights, Knight AP 3) | **`GAME_SETTING`** / loadout rule rows, enforced in PL/SQL | Code changes to rebalance |
| A15 | Spawn cluster sizes hard-coded (TC1 → 2-5, TC2 → 2-3, TC3+ → 1) | **`SPAWN_RULE`** rows (cost range → qty range) | Code changes to tune Spawn |
| A16 | Conditions: name only (9 of 10 have no text) | `CONDITION` with effect / applied by / removed by / stacks (Y/N) / max tokens, loaded from rulebook §10 | Empty pop-ups for conditions |
| A17 | Rulebook §8.2 Keyword Reference duplicates the dictionary, and they disagree (Q5-Q9) | Rulebook keyword reference is **generated from `TRAIT`** | Two sources of truth |
| A18 | Rulebook cross-references are hand-typed and several are wrong ("See Section 10: Channeling" → it's 11; Reactions cited as 6 → 7; Attacks as 5 → 6; Smoke as 4.4 → 4.5) | Rulebook sections in a table; references by section ID, numbers generated | All wrong cross-references |
| A19 | Appendix A armor table typed by hand and no longer matches the data (Q1) | Appendix tables **generated from `ITEM`/`CLASS`** | Rulebook vs data drift |

---

## Part B: Questions only you can answer

### Knights
- **Q1. Knight stats: rulebook or data?** Appendix A says every Knight has BODY 6 / MIND 6 / WILL 6, and armor sets only SPD/SIG/ARM/W (W = 1 / 3 / 3 / 5). The data gives each armor its own BOD/MND/WIL (Recon MND 7, Breacher BOD 7), and wounds = class base (4-6) + armor mod (2-4), so Knights have **6-10 wounds**, not 1-5.
- **Q2. Who gets the +1 attribute?** Appendix A: "Orders may further modify one attribute." The data/app gives it to the **class** (Gunfighter +1 BOD). Orders don't modify attributes.
- **Q3. Squad size.** Appendix A: "A strike team consists of three Void Knights." The app allows up to **5**; PT#1 used 6.
- **Q4. Hands / CUMBERSOME.** CUMBERSOME "occupies one hand… requires two hands to attack" and COMBO "ignores CUMBERSOME", but the builder doesn't track hands; it uses 3 fixed slots. Should the DB model hands, or keep slots and redefine CUMBERSOME?

### Rules that disagree (dictionary vs rulebook §8.2 / §6)
- **Q5. BRUTAL (X).** Dictionary: add X *only if ARM is 0 after hits*. Rulebook: add X after ARM, always.
- **Q6. GUIDED.** Dictionary: vs TARGETED, ignore disadvantage, no LoS needed. Rulebook: +ADVANTAGE 1 per ally with LoS.
- **Q7. Melee vs ARM.** Rulebook §6.3: melee bypasses all ARM. PT#1 notes: "melee doesn't ignore ARM anymore." BLIND's text assumes it still does.
- **Q8. Stacking conditions.** Rulebook §10: "a model cannot hold two Pin tokens"; only BURN stacks. But STUN (X) / BURN (X) values exist, and the Play page lets every condition stack. Which conditions stack, and to how many?
- **Q9. Names.** Rulebook uses PIN / STUN / BURN / BLIND / FLY / BURNING (X) / WATCHFUL; the data uses PINNED / STUNNED / BURNED / FLYER / BURN (X) / WATCHER. And Stealth: data now splits STEALTH (trait) from SHROUD (condition), but the rulebook still says "Stealth" for the hidden state. One name each; I'll apply it everywhere, rulebook included.
- **Q10. OVERWATCH count.** OVERWATCH places **one** token, but Order of the Vigilant says "3 tokens… instead of 2".
- **Q11. Rulebook-only keywords:** ENGULF, REACH, STAGGER, SMOKE (X) persistence, HACKED / JAMMED (and the Hackable keyword). Keep (add to the dictionary) or cut?

### Data issues
- **Q12. HULKING TALONS** has 3 trait sets: `ANTI-INFANTRY, STUN 1` (4 units), `BRUTAL 3, STUN 1` (Siege Warlock, Siege Cannon), `ANTI-INF, STUN 1` (Armored Devourer). One weapon, or name the variant (e.g. "SIEGE TALONS")?
- **Q13. PINNING** is used (Suppression Cannon, Psionic Maw) but has **no dictionary entry**. Rulebook has PINNING (X). Use that text?
- **Q14. BRUTE VOLLEYER's** weapon has bare `SCATTER`, with no TN. What X?
- **Q15. Bolster** lists both MIND and WILL. Rulebook §11.6: "the power's entry specifies which attribute it uses." Usable by both, or pick one?
- **Q16. CUSTOM AMMO** rule text hard-codes "ACCURATE 2, BURN 2, or PEN 1", which duplicates the 3 munition rows. OK to reword it to "choose a CUSTOM AMMO profile" so the list comes from data?
- **Q17. LEAPER NIGHTMARE** is PSIONIC but has no CHANNEL trait (every other PSIONIC unit channels). Intended?
- **Q18. Placeholder factions** (ROBOT, ORC, ELF, TRAITOR, INFECTED) have no units. Keep them visible as "coming later", or hide until they have units?

---

## Part C: Features

### C1. Core (what the app does today), rebuilt natively
| Module | Notes |
|---|---|
| **Codex** | Unit cards, filter by faction / cost / keyword. Faceted search (APEX built-in filter panel). |
| **Spawn** | Encounter generator in PL/SQL using `SPAWN_RULE`; TTS deploy code kept. |
| **Rules** | Dictionary with search; pop-up definitions everywhere. |
| **Squads** | Builder with filtered pick lists, live card preview, server-side validation. |
| **Play** | Wounds, conditions, activation, OVERWATCH, rounds; each tap saves one row. |
| **Admin** | Spreadsheet-like editing (Interactive Grids) for all reference data. |

**Keeping it fast:** the trait dictionary loads into the page once per session; pop-ups open in the browser with no server call (same speed as today). Builder/Play updates refresh only the changed region, never the whole page. APEX can also install as a phone app (PWA), so it opens full-screen from the home screen.

### C2. New, because there's a real database
| # | Feature | Effort |
|---|---|---|
| N1 | **Rulebook in APEX**: chapters/sections in tabs or a side menu, search, every keyword links to its pop-up, appendix tables generated from data | Medium |
| N2 | **PDF of the rulebook**: print-friendly page → browser "Save as PDF" (no setup); server-side PDF later if wanted | Low |
| N3 | **Change log / errata**: every data edit is recorded (who, when, old → new); an auto "What changed since <date>" page for playtesters | Low |
| N4 | **Data health report**: traits used but undefined (today: PINNING), rules never used, units with no faction, items no class can take | Low |
| N5 | **Dice calculator**: odds of N+ successes for 4d10 vs TN with ADVANTAGE / DISADVANTAGE / ANTI-X; STRAIN success rates (rulebook §11.2's table would come from it) | Low |
| N6 | **Balance view**: threat cost vs stats per unit, chart and outliers | Medium |
| N7 | **Playtest log**: record a game (squad, budget, faction, result, notes) → per-unit / per-item stats over time. Replaces "Notes from PT#1". | Medium |
| N8 | **Printable squad roster** (cards) and shareable squad link | Low-Medium |
| N9 | **Roles**: you = admin/editor, players = read + own squads | Low |
| N10 | **Shared live game**: horde player and knight players see the same Play board | High (later) |
| N11 | **Campaigns**: knight XP, injuries, unlocks between games | High (later) |

---

## Part D: What I need once your workspace is up

1. **Database version**: 19c, 23ai or 26ai (OCI console → database details). 23ai+ has a native JSON type and `BOOLEAN` columns, which simplify the scripts.
2. **APEX version**: shown at the bottom of the APEX workspace page.
3. **Workspace and schema name**, so the scripts use the right owner.
4. Your answers to Part B (any you skip, I'll take the **data's** current behavior as correct and note it).
5. Your top picks from C2.

Then, in order: DDL script → data load script (from the fixed .xlsx) → rulebook load script (from the .docx) → APEX app.
