# Voidwatch TacNET: Google Sheets + Apps Script → Oracle APEX

Plan for moving the app to an Oracle Always-Free Autonomous Database with APEX.
Written from the five Apps Script files (Code.gs, the data-fix script, Index.html,
JavaScript.html, Stylesheet.html) and the sheet export in this repo.

## 1. What the app is today

| Layer | What it does |
|---|---|
| **Server (Code.gs)** | `getMasterData` reads 11 tabs into one JSON catalog. `getBootData` returns the catalog plus the player's save. `saveUserState` saves per-player JSON to User Properties (9 KB cap), with a revision number so a stale device can't overwrite newer data. `createMissingTabs` is setup. |
| **Data fixes (.gs)** | One-time scripts that edit the sheet (renames, new rules, ID freezing). |
| **Client (JavaScript.html, about 1,500 lines)** | A single-page app with 5 screens: **Spawn** (random encounter by Threat Cost budget, plus TTS code), **Codex** (enemy cards), **Rules** (dictionary, nested trait pop-ups, auto-linking of ALL-CAPS terms), **Squads** (3 slots × 5 knights; builder enforces class/armor/weapon-slot/COMBO/equipment/Order rules), **Play** (wounds, conditions, activation, OVERWATCH, rounds). Offline-first: localStorage, then a background cloud save with a 3-way merge. |
| **Index / Stylesheet** | Page shell and dark mobile theme (Google Fonts plus chota CSS from unpkg). |

Nearly all the game logic is in the browser. The server only **reads the catalog** and
**stores one JSON blob per player**. This decides how the move to APEX should work.

## 2. Recommended architecture: hybrid

| Part | Built as | Why |
|---|---|---|
| **Player app** (Spawn/Codex/Rules/Squads/Play) | The existing JS/CSS, **reused almost unchanged**, served from one blank APEX page | Native APEX components can't match the mobile card UI, nested pop-ups or live builder preview without a full rewrite. |
| **Server calls** | 2 PL/SQL **AJAX Callback** processes on that page | `apex.server.process('NAME', …)` is APEX's built-in way for page JavaScript to run a PL/SQL block. It replaces `google.script.run`. |
| **Data maintenance** (today: editing the sheet) | Native APEX **Interactive Grid** pages on each reference table | Spreadsheet-like editing with validation. Foreign keys replace the `TRAITNAMES` dropdown. |
| **Data fixes** | Plain SQL `UPDATE`/`INSERT` scripts | No more `setTraitCell_`/validation workarounds. |
| **Login** | APEX **Social Sign-In → Google** (or plain APEX accounts) | Keeps "squads follow your Google account". |

### Function mapping

| Apps Script | Oracle / APEX |
|---|---|
| `doGet`, `include()` | APEX page; JS/CSS uploaded as **Static Application Files** |
| `getMasterData` / `getBootData` | PL/SQL package function that builds the same JSON with `JSON_OBJECT` / `JSON_ARRAYAGG` (key names must match what the client expects: `weapP`, `allowedClasses`, …) |
| `saveUserState` + `LockService` + revision check | `UPDATE vw_user_state SET state=…, rev=rev+1 WHERE username=:APP_USER AND rev=:base_rev`. If `SQL%ROWCOUNT = 0`, return `stale` plus the stored copy. Same logic, no 9 KB cap. |
| User Properties | Table `VW_USER_STATE` |
| Sheet tabs | Tables (section 3) |
| `createMissingTabs` | DDL script |
| Data-fix functions | SQL scripts |
| Missing-tab warning banner | Not needed (tables always exist) |

### Client changes (small)
- `hasServer()` → check for `apex.server`.
- The 2 `google.script.run…` calls → `apex.server.process('GET_BOOT_DATA', …)` / `apex.server.process('SAVE_USER_STATE', { x01: JSON, x02: baseRev }, …)`.
- "Google account" wording in the sync status.
- `RULES_DOC_URL`: keep the Google Doc link, or upload the rulebook PDF as a static file.

## 3. Data model (phase 1)

Keep the **existing IDs**: saved squads point at them. Load them as given; don't regenerate them.

| Table | Source tab | Notes |
|---|---|---|
| `VW_FACTION` | Ref_ThreatTypes | |
| `VW_NPC` | Master_NPCs | Real number columns for SPD…WND and AP (default 2). `stats` string becomes a virtual column or a view. Weapon cells stay `"NAME \| TRAITS"` text in phase 1. |
| `VW_RULE` | Rules_Dictionary | `name` unique |
| `VW_CONDITION` | Ref_Conditions | name + effect |
| `VW_CLASS` | Ref_Classes | |
| `VW_ARMOR` | Ref_Armor | |
| `VW_WEAPON` | Ref_Weapons | `slot` check constraint: PRIMARY/SECONDARY/MELEE |
| `VW_EQUIPMENT` | Ref_Equipment | |
| `VW_ABILITY` | Ref_Abilities | |
| `VW_CHANNEL_POWER` | Ref_Channel | |
| `VW_MUNITION` | Ref_Munitions | |
| `VW_ARMOR_CLASS`, `VW_WEAPON_CLASS`, `VW_WEAPON_ARMOR`, `VW_EQUIP_CLASS`, `VW_EQUIP_ARMOR`, `VW_ABILITY_CLASS` | the comma-separated `Allowed_*` cells | Junction tables. **No rows = unrestricted** (same as blank/"ALL" today). |
| `VW_USER_STATE` | User Properties | `username` PK, `rev`, `updated_at`, `state` (native `JSON` type on 23ai/26ai; `CLOB CHECK (state IS JSON)` on 19c) |

**Traits stay as text in phase 1.** The client matches traits loosely
(`BRUTAL 2` → `BRUTAL (X)`, `ANTI-BEAST` → `ANTI-(X)`, `MUNITIONS (VENOM MINE)`),
so foreign keys need a parsing step first.

**Phase 2 (optional):** `VW_ITEM_TRAIT(item, rule_id, value)` with real foreign keys; squads/knights
as tables instead of JSON (this also allows squad sharing and reports).

## 4. Open items

1. **The sheet export in the repo is old.** It predates the 2026-09-29/30 fixes: no `Ref_Munitions`,
   no `Master_NPCs` column O (AP), one-column `Ref_Conditions`, IDs still `=ROW()-1`.
   Load from a fresh export.
2. **Existing squads.** The new site is a different web address, so it can't read the old
   site's localStorage, and User Properties are only readable by each player. Options:
   a temporary "Export squads" code in the old app plus "Import" in the new one, or a fresh start.
3. `appsscript.json` and `docs/OUTSTANDING_RULES.md` (referenced in Code.gs) aren't in the repo.
4. **Always Free limits.** Oracle stops an Always-Free database after a period of inactivity
   (7 days at time of writing) and may later reclaim it. Check Oracle's current terms.
   An intermittently played game may need a manual restart from the OCI console.

## 5. Build order

1. Create the Always-Free Autonomous DB and an APEX workspace.
2. Run the DDL (section 3).
3. Load the fresh sheet export (a SQL load script generated from the .xlsx).
4. Build the PL/SQL package: `get_boot_data`, `save_user_state`.
5. Build the APEX app: blank player page, static files, 2 AJAX callbacks.
6. Port the client (section 2 changes) and test each screen against the old app.
7. Add admin Interactive Grid pages.
8. Set up login (Google Social Sign-In).
9. Migrate squads (item 2), then retire the Apps Script deployment.
