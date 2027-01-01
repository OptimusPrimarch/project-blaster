# Voidwatch TacNET: app guide

How the companion app works, for explaining it at the table. App: https://optimusprimarch.github.io/project-blaster/ (sign in with Google; a new account can play at once).

## Menu

| Page | What it is for |
|---|---|
| Home | Start here: cards for My Squads, Games, Quick Reference and Rulebook. Every other page is in the menu. |
| Rulebook | The rules, one chapter at a time, with search. Tap an UPPERCASE term to see its definition. Tables become cards on phones. Admins see **Edit** beside each heading; a changed section shows an **Updated** badge for 30 days. |
| Quick Reference | Short cards for the rules used most: the round, actions, attacks, reactions, conditions and more. Tap a card to open it. Each card links to the full rule. |
| Rules Dictionary | Every term and its definition. |
| Armory, Classes and Armor, Powers, Threats | The catalog: weapons and items, knight classes and armor, powers (Spells, Creeds, Directives and the Horde's powers), enemy units. |
| My Squads | Build squads. Each knight has a class, armor, weapons, equipment, an ability and an Order. The builder blocks illegal picks. A squad has a share code. |
| Print | Tarot-style cards, lists and a rules sheet (with the powers of the printed models) for a squad, a game, a spawn or an enemy faction. |
| Games | Your games in progress. Start one, or type the 4-letter code from a friend's board, pick the squad you bring and tap **Join game**. |
| Spawn | Random enemy groups for a Threat Cost budget (knights × 4). From a game, it fills only the room left and adds the groups to the board. |
| Dice Calculator | Exact odds for 4d10 against a TN, with ADVANTAGE or DISADVANTAGE, against ARM. |
| Playtest Log | **Feedback** from every player (rulings, rule ideas, balance, app problems), then every ended game: rounds, knights lost, Threat Cost spawned, enemies slain, result, notes. Tap **Add feedback** to write an entry. |

## Running a game on the board

1. **Games → New game**: give it a title, pick the enemy faction and the squad you bring. Read out the 4-letter code at the top of the board. Other players open **Games**, type the code, pick their squad and tap **Join game**. The app offers your latest squad first. Pick **No squad for now** to join without one. (**Copy link** still works for players who are not beside you.)
2. Each player's squad is on the board as soon as they start or join. **Add squad** brings another one, or one you left out. **Spawn**: generate the Horde and add it.
3. The **turn tracker** (orange box at the top) runs the round:
   - **Smoke persistence** (start of a round): for each smoke template, tap **Roll d10**, or roll at the table and tap **Stays** or **Gone**. Smoke that stays has its TN drop by 1.
   - **Goes first**: Knights by default. Tap **Swap** before the first activation. After that the sides alternate.
   - **Next**: whose activation it is. For the Horde it names the group with the highest Threat Cost (on a tie, it lists each tied group) with an **Activate** button.
   - When one side has no activations left, the other side takes its remaining activations one after another.
4. On a model card:
   - **Activate** starts its activation: 3 AP for a knight, 2 for most enemies, 1 less if it reacted first. If another model is still activating, that model is finished first.
   - The activating model lists its **activation tests**: BURNED (BODY test), TARGETED, HACKED, JAMMED (MIND tests), each with its TN. Tap **Roll 4d10**, or roll at the table and tap **Passed** or **Failed**. A failed test applies its effect. BURNED is different: the same tap applies its 1 wound and removes 1 token for each success, so after a roll at the table, tap the number of successes. If the wound takes the model to 0 wounds, there is no test and the only button is **Take the wound**. The card also shows the rules of the model's other conditions.
   - **Done** ends the activation. PINNED, STUNNED and BLIND each lose 1 token.
   - **React**: spends an OVERWATCH token if the model has one; otherwise READY becomes SPENT. A HORDE model needs a token. A reaction against a STRIKE is free and needs no tap.
   - **Overwatch +N** takes the OVERWATCH action: 2 tokens for a knight, 3 with Order of the Vigilant, 1 for other models, none for a HORDE model without WATCHER. Unused tokens are removed when the model next activates.
   - **Damage** and **Heal**: tap one, tap **+1**, **+3**, **+5** and **+10** until the total is right (they add up), then tap **Submit**. The whole amount is one change, so one **Undo** reverses it. A knight at 0 wounds is DOWNED, and damage beyond that is lost. The board then removes its BURNED tokens. Damage while DOWNED makes it a casualty. The board then marks it **KIA** and names it under Knights. Healing a DOWNED knight brings it back with the wounds you enter (First Aid: 1). For enemies, the panel also has **Kill**, which slays the model at once.
   - **Models** (enemy groups): the button shows the wounds left on each model. Tap it for a list of the models, each with its own wounds, conditions, **Damage**, **Heal** and **Kill**. Damage goes to the model you choose; extra damage does not reach the next model.
   - **Weapons**: each weapon is a button with its slot and name. Tap it for the full profile. The tabs at the top switch between the model's weapons.
   - **Spells** (Warlock), **Creeds** (Zealot) or **Powers** (enemy casters). The button also shows the model's WILL or MIND. It opens every power the model can channel, with its STRAIN, SUSTAIN and effect, if the target can contest it, and what its gear adds (DAMPENER, IMBUED). Every caster has Voidlash. A STUNNED caster gets a warning.
   - **Directives** (Commander): the 6 Directives. Each costs 1 AP (COMMAND) and needs no roll. A model with only an aura or INSPIRING gear has an **Auras and effects** button instead.
   - **Conditions**: add or remove condition tokens (they stack). In a group, each model has its own: open **Models**. **Profile**: the model's stats, equipment and traits.
   - **↺** sets a model back to Ready, to fix a mistake.
5. **Undo** appears for 8 seconds after each tap (only for the player who tapped, and only if nobody has changed the board since).
6. When every model is done, the tracker shows the **end-of-round checklist** and **Start round N+1**. DOWNED knights who were not stabilized become casualties when the next round starts.
7. **Place smoke** (in the tracker) adds a smoke template with SMOKE X (default 7).
8. **Add feedback** (any player, at any time): write down a ruling, an idea or a problem. The app fills in the game and the round. Everyone can read it in the Playtest Log. You can change or delete your own; an admin can change any entry and mark it Done.
9. **End game** (host only): record the result and playtest notes. They go to the Playtest Log.

**Looking up a rule during a game:** open any page from the menu. Tap **Back to game** at the bottom right of that page to return to the board, at the model you were looking at. In more than one game, it returns to the board you opened last. The button goes away when the game is ended, or 24 hours after its last change; then open the game from **Games**.

Every phone in the game sees changes within 4 seconds. Any player in the game can change any model.

## Playing a mission

The missions are in the Rulebook, Section 15. Example for 6 Knights (Threat Cost budget 24, reinforcement limit 12):

1. Pick a mission and set up its markers and the Knights. Start the game on the board. Each player brings a squad when they join.
2. Open **Spawn** from the game. The budget is already 4 for each Knight. Tap **Generate**, then add the groups to the board.
3. From round 2, after you tap **Start round N**, open **Spawn** from the game again. Change the budget to the reinforcement limit and tap **Generate**. The app counts the enemies on the table and fills only the room left. If the app says that the table is at its budget, no reinforcements arrive.
4. Keep the reinforcement limit from the start of the game, even if Knights are lost.
5. The board does not track mission markers. Use a die for the beacon's charge and for the vault's successes.
