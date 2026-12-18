# Voidwatch Rules Writing Standard

How to write rules text for the rulebook (pages 90 and 91), the rules dictionary (`vw_term`), and item and profile rules text.

This standard borrows from ASD-STE100 Simplified Technical English. A rule has one correct reading. The reader is a player at the table: often in a hurry, sometimes in a second language, and sometimes looking for a loophole.

Rule IDs (W1, S2, ...) are for edit notes, e.g. "S1: split sentence".

## 1. Words

| ID | Rule | Write | Not |
|---|---|---|---|
| W1 | **One word, one meaning.** Use a game term only for its defined meaning. Do not use a synonym for variety. | test | test / check / save |
| W2 | **The dictionary is the approved vocabulary.** If a word has a rules meaning, it must be in the dictionary (`vw_term`) or defined in the rulebook. If a rule needs a new term, add it to the dictionary first. | | |
| W3 | **Write dictionary terms in UPPERCASE** when the rule depends on the definition. The app links UPPERCASE terms to their popups. Use the canonical name, not an alias. | PINNED, BURN (X), FLYER | Pin, Burning, FLY |
| W4 | **Plain words for plain things.** Common nouns stay lowercase: model, round, activation, action, token, inch. | the model's activation | the model's Activation |
| W5 | **Approved verbs for permission.** *can* = is able to / is allowed to. *cannot* = is not allowed to. *may* = optional (the player chooses). *must* = required. Never *may not*: it reads as both "might not" and "is not allowed to". | cannot move through | may not move through |
| W6 | **No contractions.** | cannot, does not | can't, doesn't |
| W7 | **No phrasal verbs or idioms** when a single verb exists. | remove, place, stop | take off, put down, call off |
| W8 | **Keep articles** (a, an, the). They help non-native readers. | Roll against the TN. | Roll vs TN. |
| W9 | **No vague words.** Avoid *etc.*, *as normal*, *appropriate*, *relevant*, *simply*, *usually* in rules. Name the thing. | (BRUTAL, PEN) | (BRUTAL, PEN, etc.) |

### Fixed terms

These choices are made. Use them everywhere.

| Use | For | Do not use |
|---|---|---|
| **test** | Any roll against a TN that is not an attack: "make a BODY test" | check, save, skill check, attribute check |
| **success** | A die that scores. A critical scores 2. | |
| **hit** | A success on an attack roll. Only for attacks. | |
| **critical** | A die equal to the TN (2 successes) | crit, perfect roll |
| **contest** | Two models roll at the same time and compare successes (Section 7.4) | opposed roll, contested roll |
| **friendly** / **enemy** | Relative to the model or player doing the action | allied, ally, opponent's (for models) |
| **model** | One miniature on the table | unit (except in the app's game screens) |
| **Knight** | A model with the KNIGHT keyword | Void Knight, knight |
| **token** | Something placed by a model to track a state: READY, SPENT, OVERWATCH, conditions | marker (for model states) |
| **marker** | Something placed on the table, not on a model: impact marker, camo marker | token (for table positions) |
| **template** | A shape that decides which models are affected: TEMPLATE (B), smoke template | |
| **CASUALTY** | A model removed from play | slain, killed, dead |
| **SHROUD** | The condition a hidden model has | Stealth (as a condition) |
| **STEALTH** | The trait that lets a model gain SHROUD | |
| **SUSTAIN** | Keeping a channeled power active | maintain |

## 2. Sentences

| ID | Rule |
|---|---|
| S1 | **Maximum 20 words** in a procedure or rule sentence. Maximum 25 in flavor or design notes. Split long sentences. |
| S2 | **One instruction per sentence.** |
| S3 | **Condition first, then result.** "If the dodger scores more successes, it moves first." The reader must know *when* before *what*. |
| S4 | **Imperative for player steps.** "Roll 4d10." "Place the impact marker." |
| S5 | **Third person, present tense for model rules.** "The model moves up to its SPEED." Do not use *you* for a model. Use *you* only for the player, and only in setup and procedure steps. |
| S6 | **Active voice.** Name who does it. "The attacker subtracts ARM" or "Subtract ARM", not "ARM is subtracted". |
| S7 | **No em dashes to join clauses.** Use a period or a colon. Em dashes hide a second sentence. |
| S8 | **No -ing forms that hide the actor.** "When a model dodges", not "When dodging". |
| S9 | **Do not repeat a rule.** State it once, in its home section. Elsewhere, give a short summary and a cross-reference. Duplicated rules drift apart. |

## 3. Paragraphs and structure

| ID | Rule |
|---|---|
| P1 | **One topic per paragraph.** Maximum 6 sentences. |
| P2 | **Steps go in a numbered list.** Use a numbered list when order matters, bullets when it does not. |
| P3 | **Requirements go in a bullet list** after "The model must:" or "All of these must be true:". |
| P4 | **Bold run-in labels** for named sub-rules: `**FIRST AID.** Text...`. Use UPPERCASE in the label. |
| P5 | **Examples** start with `**Example:**` and come after the rule. An example never adds a rule. |
| P6 | **Notes.** Use a blockquote with a label. Do not leave author notes in rules text. |
| P7 | **Tables** for reference data (stats, tokens, tags). Every cell is a fragment or a full sentence, not both in one column. |

Note labels (P6):

```
> **Design note:** Why the rule exists. Not a rule.
> **Playtest note:** Temporary rule or open question. Remove before release.
```

## 4. Numbers, units and dice

| ID | Rule | Write | Not |
|---|---|---|---|
| N1 | **Digits for all game numbers.** Words only for "one or more" style phrases. | 1 wound, 2 tokens | one wound, two tokens |
| N2 | **Inches with the inch mark, no space.** | 1", within 8" | one inch, 1 inch, an inch |
| N3 | **Feet for table sizes** with a multiplication sign. | 3' × 3' | 3x3 |
| N4 | **Dice as NdS.** | 4d10, 1d5 | 4 dice, 4D10 |
| N5 | **AP with a space.** | 1 AP | 1AP |
| N6 | **Keyword values without brackets in running text.** The dictionary shows `(X)`. To change a value, write "+1". | PEN 1; "increase its PEN by 1" | PEN (+1), PEN (1) |
| N7 | **Comparisons in words in rules,** symbols only in the Quick Reference and tables. | equal to or less than | ≤ |
| N8 | **Ranges with an en dash** in tables. | 5–6 | 5-6 |
| N9 | **Fractions as words.** | half its SPEED | 1/2 its SPEED |

## 5. Cross-references

| ID | Rule |
|---|---|
| X1 | Write "Section 6.3" or "Section 7: Reactions". Check the number after any reordering, because the app does not update it. |
| X2 | Refer to dictionary terms by their UPPERCASE name. The popup is the cross-reference. |
| X3 | Do not name a specific Order, item or faction in a core rule. Use "unless a rule says otherwise". Put the exception on the Order or item. |

## 6. Voice

- **Neutral and exact in rules.** No jokes, no hype, no "simply" or "just".
- **Flavor is allowed in section intros, design notes and examples.** Keep it to one sentence. Mark it with a design note if it explains intent.
- **Speak to players, not to the designer.** No "I", no TODO.
- **Use names from our own setting.** Do not use other games' names or trademarks (for example Terminator or Chaplain) in examples.

## 7. Dictionary entries

| ID | Rule |
|---|---|
| D1 | Start with what it **is** if that is not obvious: "Action (1 AP).", "Munition type." |
| D2 | Then the **effect**, as a full sentence. End every definition with a period. |
| D3 | Then **limits and timing:** when it happens, how long it lasts, and whether it stacks. |
| D4 | Maximum 3 sentences when possible. Long rules go in the rulebook; the entry summarizes them and names the section. |
| D5 | Every keyword has a definition, even if it is only "Profile keyword. Other rules refer to it (for example ANTI-(X))." |
| D6 | The entry and the rulebook must agree. If they disagree, the rulebook section wins until the entry is fixed. |

## 8. Checklist before you publish an edit

1. Does every game term match the dictionary name (W3)?
2. Does any sentence go over 20 words (S1), or give more than one instruction (S2)?
3. Is every *may* a real choice (W5)?
4. Is the rule stated in only one place (S9)?
5. Are the section numbers correct (X1)?
6. Did the dictionary entry change too (D6)?
