# Voidwatch data model: v0.2

> **Built 2026-12-17.** The DDL is in `db/01_tables.sql` and is the authority where this page and the scripts differ. Run order and usage: `db/README.md`.

Prefix `VW_` on every table. Surrogate keys are `GENERATED AS IDENTITY`; every table also gets
audit columns (`created_by/at`, `updated_by/at`) and a `row_version` for optimistic locking.
Brainstorm topics that could still change a table are marked **(B#)**, using the numbers from `docs/decisions.md`.

## 1. Big-picture choices (for your review)

| Choice | Why |
|---|---|
| **One `VW_TERM` table for every rules word** (traits, keywords, conditions, actions, munition types, game concepts), with a `term_type` | Pop-ups, aliases, search and the rulebook glossary all work across every kind of term the same way. Type-specific details live in **subtype tables** (`VW_CONDITION`, `VW_ACTION`). This is supertype/subtype: no nullable "only for conditions" columns. |
| **Aliases map to a term, plus an optional fixed value** | `FLY` → FLYER; `ANTI-INF` → ANTI-(X) with value INFANTRY. Parsing and lookup become a table join. |
| **One `VW_ITEM` supertype** (weapon, armor, equipment, ability, munition), with subtype tables | One trait editor, one compatibility editor, one card renderer. Enemy weapons are items too. |
| **Trait values are typed**, not text: a number, a distance, or a reference to another term | `BRUTAL 1` = (BRUTAL, 1); `SWEEP 3"` = (SWEEP, 3, inches); `IMMUNITY (BURNED)` = (IMMUNITY → BURNED); `AURA (ACCURATE 1)` = AURA holding a child assignment (ACCURATE, 1). |
| **Stats are columns**, not key/value rows | Every profile has the same fixed set (SPD…AP), so columns are already in 3NF. Rows per stat (EAV) would make every query and form harder for no gain. A small `VW_ATTRIBUTE` lookup still exists for references (class bonus, CHANNEL (X), power attribute). |
| **Separate trait tables per owner** (`VW_UNIT_TRAIT`, `VW_ITEM_TRAIT`, `VW_CLASS_TRAIT`), same shape | Avoids a "polymorphic" foreign key (an ID that could point at one of several tables, which the database can't enforce). A view unions them for cards and reports. |
| **"No rows = unrestricted"** for compatibility tables | New classes/armor are open by default; restrictions are explicit. |
| **Game state is one row per model on the table** | Concurrent editing is safe: two players only conflict when they tap *the same model* at the same moment, and `row_version` catches that (refresh, re-tap). This makes the shared game (N10) realistic. |
| **Rulebook sections stored as Markdown** | Diffs cleanly in Git, renders in APEX (`APEX_MARKDOWN`), and converts to Word/RTF (pandoc) for Affinity. |

## 2. Diagram (core)

```mermaid
erDiagram
  VW_TERM ||--o{ VW_TERM_ALIAS : "known as"
  VW_TERM ||--o| VW_CONDITION : "subtype"
  VW_TERM ||--o| VW_ACTION : "subtype"
  VW_FACTION ||--o{ VW_UNIT : fields
  VW_UNIT ||--o{ VW_UNIT_WEAPON : carries
  VW_ITEM ||--o{ VW_UNIT_WEAPON : "is carried"
  VW_UNIT ||--o{ VW_UNIT_KEYWORD : has
  VW_UNIT ||--o{ VW_UNIT_TRAIT : has
  VW_ITEM ||--o{ VW_ITEM_TRAIT : has
  VW_CLASS ||--o{ VW_CLASS_TRAIT : has
  VW_TERM ||--o{ VW_ITEM_TRAIT : "trait"
  VW_ITEM ||--o| VW_WEAPON : subtype
  VW_ITEM ||--o| VW_ARMOR : subtype
  VW_ITEM ||--o| VW_ABILITY : subtype
  VW_ITEM ||--o{ VW_ITEM_ALLOWED_CLASS : "limited to"
  VW_CLASS ||--o{ VW_ITEM_ALLOWED_CLASS : ""
  VW_ITEM ||--o{ VW_ITEM_REQUIRED_ARMOR : "needs"
  VW_POWER ||--o{ VW_POWER_ACCESS : "available to"
  VW_FACTION ||--o{ VW_POWER_ACCESS : ""
  VW_SQUAD ||--o{ VW_KNIGHT : contains
  VW_KNIGHT ||--o{ VW_KNIGHT_ITEM : equips
  VW_GAME ||--o{ VW_GAME_MODEL : "on table"
  VW_GAME_MODEL ||--o{ VW_GAME_MODEL_CONDITION : suffers
  VW_BOOK_SECTION ||--o{ VW_BOOK_SECTION : "child of"
```

## 3. Tables

### Rules vocabulary
| Table | Key columns | Notes |
|---|---|---|
| `VW_TERM` | term_id, **code** (unique, e.g. `BRUTAL`), display_name, term_type (TRAIT / KEYWORD / CONDITION / ACTION / MUNITION_TYPE / CONCEPT), value_kind (NONE / NUMBER / DISTANCE / TERM_REF / TRAIT_REF / TEMPLATE), value_ref_type (which term_type a TERM_REF points to), definition (Markdown), status (ACTIVE / DRAFT / RETIRED), section_id | The dictionary. `ANTI-(X)` is code `ANTI`, value_kind TERM_REF → KEYWORD. |
| `VW_TERM_ALIAS` | alias_id, alias_text (unique, uppercase), term_id, fixed_value_term_id, fixed_num_value, alias_kind (PLURAL / VERB / LEGACY / ABBREV) | FLY, PIN, PINNED, ANTI-INF … |
| `VW_CONDITION` | term_id (PK/FK), stacks (Y/N), max_tokens, applied_by, effect, removed_by, track_in_play (Y/N), sort_order | **(B2)** overhaul may add columns (e.g. timing). |
| `VW_ACTION` | term_id (PK/FK), ap_cost, is_reaction | |
| `VW_ACTION_TAG` | action_term_id, tag_code | MOVEMENT, ATTACK, … (tags are terms too) |
| `VW_ATTRIBUTE` | attribute_code (SPD, BOD, MND, WIL, SIG, ARM, WND, AP), name, higher_is_better | Lookup for FKs |
| `VW_TEMPLATE` | template_code (B, S, L), name, description | For TEMPLATE (X) values |

### Catalog
| Table | Key columns | Notes |
|---|---|---|
| `VW_FACTION` | faction_id, code (VOIDWATCH, SWARM, …), name, is_player_side, status (ACTIVE / COMING_LATER) | Knights are the VOIDWATCH faction, which lets powers and items use one access model. |
| `VW_UNIT` | unit_id, faction_id, name, threat_cost, spd, bod, mnd, wil, sig, arm, wnd, ap (default 2) | Enemy profiles |
| `VW_UNIT_KEYWORD` | unit_id, keyword_term_id | 4NF: keywords are independent of weapons and traits |
| `VW_UNIT_TRAIT` | unit_trait_id, unit_id, term_id, num_value, ref_term_id, parent_id, seq | Same shape as `VW_ITEM_TRAIT` |
| `VW_UNIT_WEAPON` | unit_id, item_id, slot (PRIMARY / SECONDARY), seq | |
| `VW_ITEM` | item_id, item_type (WEAPON / ARMOR / EQUIPMENT / ABILITY / MUNITION), name, rules_text, faction_id (owner side), **base_item_id** (variant of), variant_label, status | HULKING TALONS variants (Q12) via base_item_id |
| `VW_ITEM_TRAIT` | item_trait_id, item_id, term_id, num_value, ref_term_id, **parent_id** (nested, e.g. AURA), seq | |
| `VW_WEAPON` | item_id (PK/FK), slot_code (PRIMARY / SECONDARY / MELEE) | **(B1)** combi-weapons may add composition tables |
| `VW_ARMOR` | item_id (PK/FK), spd, bod, mnd, wil, sig, arm, wounds_mod | |
| `VW_ABILITY` | item_id (PK/FK), ability_kind (BASELINE / ORDER) | **(B6)** |
| `VW_ITEM_MUNITION_TYPE` | item_id, munition_type_term_id | Missiles, venom mines **and** frag grenades (thrown equipment that is also launcher ammo) **(B1, B3)** |
| `VW_CLASS` | class_id, name, base_wounds, bonus_attribute_code | |
| `VW_CLASS_TRAIT` | same shape as the other trait tables | |
| `VW_ITEM_ALLOWED_CLASS` | item_id, class_id, armor_item_id (optional) | No rows = any class. If armor_item_id is set, the class can take the item only with that armor. Armor ↔ class compatibility lives here too. |
| `VW_ITEM_REQUIRED_ARMOR` | item_id, armor_item_id | No rows = any armor |
| `VW_POWER` | power_id, name, description, strain, sustain (Y/N), contested (Y/N), kind (POWER, SPELL, CREED, DIRECTIVE), universal (Y/N: every caster has it) | **(B8)** |
| `VW_POWER_ACCESS` | power_id, faction_id, attribute_code | One Psionic Lance: (VOIDWATCH, MND) + (SWARM, WIL) |

### Settings
| Table | Key columns | Notes |
|---|---|---|
| `VW_SETTING` | code, num_value, text_value, description | KNIGHT_AP=3, SQUAD_MIN=2, SQUAD_MAX=12, THREAT_PER_KNIGHT=4, free swaps … |
| `VW_LOADOUT_SLOT` | slot_code, name, min_count, max_count | PRIMARY 1, SECONDARY 1, MELEE 1, EQUIPMENT 2, ORDER 1 **(B1)** |
| `VW_SPAWN_RULE` | rule_id, cost_min, cost_max, qty_min, qty_max | **(B5)** |

### Players and games
| Table | Key columns | Notes |
|---|---|---|
| `VW_SQUAD` | squad_id, owner (APEX user), name, share_code | Shareable roster (N8) |
| `VW_KNIGHT` | knight_id, squad_id, callsign, class_id, armor_item_id, seq | |
| `VW_KNIGHT_ITEM` | knight_id, item_id, slot_code, seq | Build validation in a PL/SQL package |
| `VW_GAME` | game_id, **share_code** (short, unique), host, faction_id, threat_budget, knight_count, round_no, status (SETUP / LIVE / ENDED), result, notes | Shared session (N10) + playtest log (N7) |
| `VW_GAME_PLAYER` | game_id, username, role (HORDE / KNIGHTS / OBSERVER) | |
| `VW_GAME_MODEL` | game_model_id, game_id, knight_id **or** unit_id (check: exactly one), label, wounds, activation (READY / SPENT / DONE), overwatch_tokens, state (ACTIVE / DOWNED / CASUALTY), current weapon, swaps_used, row_version | One row per model: safe concurrent edits |
| `VW_GAME_MODEL_CONDITION` | game_model_id, condition_term_id, tokens | |
| `VW_GAME_EVENT` | event_id, game_id, round_no, game_model_id, event_type, detail, at | Feeds playtest stats (who went down, what killed them) |

### Rulebook, feedback, audit
| Table | Key columns | Notes |
|---|---|---|
| `VW_BOOK_SECTION` | section_id, parent_id, seq, slug, title, body_md, status (DRAFT / PUBLISHED) | Numbering generated (no hand-typed "Section 10"). Cross-references written as `{{sec:channeling}}`, rendered as links. |
| `VW_BOOK_RELEASE` | release_id, version_label, released_at, pdf_blob, notes | The served PDF (generated, or uploaded from Affinity) |
| `VW_COMMENT` | comment_id, created_by (author), target_type, target_id, kind, round_no, body, status (OPEN / RESOLVED / WONTFIX) | Playtest feedback: any player, about a game or in general (page 88). Comments on rules and units (N9) are not built yet. |
| `VW_CHANGE_LOG` | change_id, table_name, row_key, column_name, old_value, new_value, changed_by, changed_at | Filled by triggers; drives errata pages (N3) |

## 4. Things this design fixes for free
- PINNING-style gaps: the data health report (N4) is `SELECT` trait uses with no `VW_TERM` row.
  With a real foreign key, they can't exist at all.
- Appendix tables, keyword reference, STRAIN tables: views over the data, shown in the rulebook.
- Inch marks, plural/verb forms, abbreviations: display-time formatting + aliases.
- Rebalancing (squad size, threat per knight, cluster sizes, equipment cap): edit a settings row.
