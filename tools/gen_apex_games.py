"""Playtest pages for app 100. Called by tools/gen_apex_pages.py (run that, not this).

  80  Games          your games in progress, start one, join by code
  81  Game           the shared board, opened by share code (?p81_code=XXXXXX)
  82  New Game       title, enemy faction, optionally bring a squad
  83  Add Squad      modal: bring one of your squads to the game
  84  End Game       modal: result and playtest notes (host)
  85  Spawn          random encounter for a Threat Cost budget; add it to a game
  86  Dice           odds calculator for the standard roll
  87  Playtest Log   feedback from every player, and every ended game with results and notes
  88  Feedback       modal: add, change or delete one feedback entry (author or admin)

All game rules live in the database package vw_game_api (db/07_game.sql); feedback in vw_feedback_api
(db/55_playtest_feedback.sql).
"""
from gen_apex_pages import text_block, T_REGION_BLANK_NO_GRID
from gen_apex_squads import FormPage, src, T_REGION_BUTTONS

RELOAD_ON_DIALOG = "$(document).on('apexafterclosedialog', function () { location.reload(); });"
SHORT_LINK = 'https://optimusprimarch.github.io/project-blaster/game?p81_code='

# The code is what players read out, so it is the biggest thing at the top of the board.
JOIN_CODE_CSS = """
.vw-joincode { position: relative; gap: 4px 14px; }
.vw-joincode b { margin-left: 4px; font: 700 1.9rem/1.1 monospace; letter-spacing: .14em; color: #ff6a13; }
.vw-joincode input { flex: none; }"""

# The Powers panel on a model's card (vw_game_api.powers_html).
POWERS_CSS = """
.vw-tools .vw-pwb { border-color: #ff6a13; color: #ff6a13; font-weight: 700; }
.vw-pw { list-style: none; margin: 0 0 8px; padding: 0; }
.vw-pw > li { padding: 7px 0; border-top: 1px solid var(--ut-component-border-color, #e6e6e6); line-height: 1.4; }
.vw-pw-s { margin-left: 6px; color: #ff6a13; font-weight: 700; white-space: nowrap; }
.vw-pw-tn { margin: 0 0 6px; line-height: 1.5; }
.vw-pw-tn > b { margin-right: 6px; font-size: 1.15rem; }
.vw-pw-stop { margin: 0 0 6px; padding-left: 8px; border-left: 3px solid #b3261e; font-weight: 600; }"""

# Knights are blue, the Horde is red. The heading of the side you are looking at stays under the page header.
# Tints are see-through, so they work on a light and a dark theme.
SIDES_CSS = """
.vw-side { border-radius: 8px; }
.vw-side > .vw-h { position: sticky; top: var(--js-sticky-top, 48px); z-index: 5; margin: 0 0 10px; padding: 8px 12px;
  border-radius: 8px; color: #fff; }
.vw-side > .vw-h .vw-sub { color: inherit; opacity: 1; }
.vw-side-k { margin-top: 12px; }
.vw-side-k > .vw-h { background: #2d6cb5; }
.vw-side-h { margin-top: 48px; padding-bottom: 10px; background: rgba(179,38,30,.16); }
.vw-side-h > .vw-h { background: #b3261e; }
.vw-side-h > .vw-ggrid { padding: 0 8px; }
.vw-side-h .vw-gm:not(.is-active) { border-color: rgba(217,72,62,.55); border-left-color: #d9483e; }"""

# Your squads, plus a way in without a squad (0). It is a real value, so "no squad" is not taken for "not chosen yet".
JOIN_SQUADS_LOV = """
select d, r from (
  select s.name || ' (' || (select count(*) from vw_knight k where k.squad_id = s.squad_id) || ' knights)' d, s.squad_id r, 1 o
    from vw_squad s
   where s.owner = vw_game_api.me
  union all
  select 'No squad for now', 0, 2 from dual{when})
 order by o, d"""

# Offer the player's latest squad, unless they already chose one that still exists (or chose none).
DEFAULT_SQUAD = """
declare
  l_n number;
begin
  select count(*) into l_n from vw_squad where squad_id = :{item} and owner = vw_game_api.me;
  if l_n = 0 and nvl(:{item}, -1) <> 0 then
    :{item} := vw_game_api.default_squad;
  end if;
end;"""

ENEMY_FACTION_LOV = """
select f.name d, f.faction_id r
  from vw_faction f
 where f.is_player_side = 'N' and f.status = 'ACTIVE'
   and exists (select 1 from vw_unit u where u.faction_id = f.faction_id and u.status = 'ACTIVE')
 order by f.sort_order, f.name"""

FEEDBACK_KINDS = [('RULING', 'Rules question or ruling'), ('RULE', 'Rule change idea'),
                  ('BALANCE', 'Balance (unit, item, Threat Cost)'), ('APP', 'App problem'), ('OTHER', 'Something else')]
FEEDBACK_STATUSES = [('OPEN', 'Open'), ('RESOLVED', 'Done'), ('WONTFIX', 'No change')]


def static_lov(pairs):
    return ('select d, r from (\n'
            + ' union all\n'.join(f"  select '{d}' d, '{r}' r, {i} s from dual" for i, (r, d) in enumerate(pairs, 1))
            + ')\n order by s')


def label_case(column, pairs):
    return f"case {column} " + ' '.join(f"when '{r}' then '{d}'" for r, d in pairs) + ' end'


DICE_CSS = """
.vw-dice-form { display: flex; flex-wrap: wrap; gap: 12px 20px; margin-bottom: 12px; }
.vw-dice-form label { display: flex; flex-direction: column; gap: 4px; font-weight: 600; font-size: .9rem; }
.vw-dice-form select { min-width: 160px; min-height: 40px; }
#vw-dice-sum p { margin: 4px 0; }
.vw-dice-table { border-collapse: collapse; width: 100%; max-width: 600px; margin-top: 10px; font-variant-numeric: tabular-nums; }
.vw-dice-table th, .vw-dice-table td { white-space: nowrap; padding: 5px 8px; text-align: left; border-top: 1px solid var(--ut-component-border-color, #ddd); }
.vw-dice-table thead th { font-size: .8rem; opacity: .75; border-top: 0; }
.vw-dice-table tr.is-need { background: rgba(255, 106, 19, .16); }
.vw-barcell { width: 45%; }
.vw-bar { display: block; height: 10px; border-radius: 5px; background: #ff6a13; }"""


def options(values, default):
    return ''.join(f'<option value="{v}"{" selected" if v == default else ""}>{label}</option>' for v, label in values)


DICE_HTML = f"""
<div class="vw-dice">
<div class="vw-dice-form">
<label>Target number (TN)<select id="vw-tn" class="apex-item-select">{options([(i, str(i)) for i in range(1, 11)], 5)}</select></label>
<label>Dice<select id="vw-mod" class="apex-item-select">{options(
    [(-3, 'Disadvantage 3'), (-2, 'Disadvantage 2'), (-1, 'Disadvantage 1'), (0, 'Standard (4d10)'),
     (1, 'Advantage 1'), (2, 'Advantage 2'), (3, 'Advantage 3')], 0)}</select></label>
<label>Target ARM<select id="vw-arm" class="apex-item-select">{options([(i, str(i)) for i in range(0, 7)], 0)}</select></label>
<label>Successes needed<select id="vw-need" class="apex-item-select">{options([(0, 'Any')] + [(i, str(i)) for i in range(1, 9)], 0)}</select></label>
</div>
<div id="vw-dice-sum" aria-live="polite"></div>
<table class="vw-dice-table">
<thead><tr><th scope="col">Successes</th><th scope="col">At least</th><th scope="col">Exactly</th><th scope="col"><span class="u-VisuallyHidden">Chart</span></th></tr></thead>
<tbody id="vw-dice-rows"></tbody>
</table>
<p class="vw-hint">Standard roll: 4d10. A die under the TN is 1 success; a die equal to the TN is a critical, 2 successes.
Advantage rolls extra dice and drops the worst; disadvantage drops the best. Each success left after ARM is 1 wound (melee and ranged alike).</p>
</div>"""


def game_pages():
    css = src('vw-squad.css') + '\n' + src('vw-game.css')
    out = []

    # 80 Games -----------------------------------------------------------------
    p = FormPage(80, 'Games', 'GAMES', title='Games', css=css,
                 help_text='Games you are playing. Start a game, or type the code from a friend\'s board to join theirs.')
    p.page()
    r = p.region('Your Games', 10, plsql='vw_game_api.print_my_games;', static_id='your-games')
    p.button(r, 'NEW_GAME', 'New game', 10, action='REDIRECT_PAGE', hot=True, icon='fa-plus',
             url='f?p=&APP_ID.:82:&APP_SESSION.::&DEBUG.:82::')
    p.button(r, 'PLAYTEST_LOG', 'Playtest log', 10, action='REDIRECT_PAGE', position='PREVIOUS', icon='fa-list-alt',
             url='f?p=&APP_ID.:87:&APP_SESSION.::&DEBUG.:::')
    j = p.region('Join a Game', 20, static_id='join-game')
    p.text(j, 'P80_CODE', 'Game code (large, at the top of your friend\'s board)', 12, submit_on_enter=True,
           tag_attrs='autocapitalize="characters" autocomplete="off" autocorrect="off" spellcheck="false" '
                     'enterkeyhint="go" style="text-transform:uppercase"')
    p.select(j, 'P80_SQUAD_ID', 'Bring your squad', JOIN_SQUADS_LOV.format(when=''), null_text=None)
    p.button(j, 'JOIN', 'Join game', 10, hot=True, icon='fa-sign-in')
    p.process('Default squad', 5, DEFAULT_SQUAD.format(item='P80_SQUAD_ID'), point='BEFORE_HEADER')
    # Join straight away, so nobody has to tap Join again on the board. An ended game opens to read only.
    p.process('Join with code', 10, """
declare
  l_id     number := vw_game_api.game_id_for(:P80_CODE);
  l_status vw_game.status%type;
begin
  if trim(:P80_CODE) is null then
    raise_application_error(-20300, 'Type the game code first. It is at the top of your friend''s board.');
  elsif l_id is null then
    raise_application_error(-20300, 'No game has the code ' || upper(trim(:P80_CODE)) || '. Check it on your friend''s board.');
  end if;
  select share_code, status into :P80_CODE, l_status from vw_game where game_id = l_id;
  if l_status <> 'ENDED' then
    vw_game_api.join_with_squad(l_id, :P80_SQUAD_ID);
  end if;
end;""", when_requests='JOIN,P80_CODE')
    p.branch(10, 'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.:80,81:P81_CODE:&P80_CODE.')
    out.append(p)

    # 81 Game board -------------------------------------------------------------
    p = FormPage(81, 'Game', 'GAME', title='&P81_TITLE.', protection='N', css=css + JOIN_CODE_CSS + POWERS_CSS + SIDES_CSS,
                 js=src('vw-game.js'), js_onload='vwGame.init();\n' + RELOAD_ON_DIALOG,
                 help_text='The shared board. Everyone in the game sees the same models; tap to change wounds, '
                           'activation, Overwatch tokens and conditions. The board updates by itself every few seconds.')
    p.page()
    share = p.region('Share', 5, template=T_REGION_BLANK_NO_GRID, static_id='share', plsql=f"""
if :P81_GAME_ID is not null then
  htp.p('<div class="vw-share vw-joincode"><span>Game code <b>' || apex_escape.html(:P81_CODE) || '</b></span>'
     || '<span class="vw-sub">To join: open Games on the other phone and type this code.</span>'
     || '<input type="text" id="vw-game-link" class="u-VisuallyHidden" readonly tabindex="-1" aria-hidden="true" value="{SHORT_LINK}'
     || apex_escape.html_attribute(:P81_CODE) || '">'
     || '<button type="button" class="t-Button t-Button--small" onclick="vwCopyText(''vw-game-link'', this)">Copy link</button></div>');
end if;""")
    btns = p.region('Board', 10, title='&P81_TITLE.', static_id='board',
                 plsql='if :P81_GAME_ID is null then\n  htp.p(\'<p>No game matches that code. It may have been deleted.</p>\');\n'
                       'else\n  vw_game_api.print_board(:P81_GAME_ID);\nend if;')
    for it, prot in (('P81_CODE', False), ('P81_GAME_ID', True), ('P81_TITLE', True), ('P81_CAN_PLAY', True),
                     ('P81_CAN_JOIN', True), ('P81_IS_HOST', True)):
        p.hidden(share, it, protected=prot)

    def when(item):
        return dict(cond_item=item, cond_value='Y', cond_type='VAL_OF_ITEM_IN_COND_EQ_COND2')

    # For players who come by link: the dialog asks which squad they bring, then joins.
    p.button(btns, 'JOIN', 'Join game', 10, action='REDIRECT_PAGE', hot=True, icon='fa-sign-in',
             url='f?p=&APP_ID.:83:&APP_SESSION.::&DEBUG.:83:P83_GAME_ID:&P81_GAME_ID.', **when('P81_CAN_JOIN'))
    p.button(btns, 'ADD_SQUAD', 'Add squad', 20, action='REDIRECT_PAGE', icon='fa-flag',
             url='f?p=&APP_ID.:83:&APP_SESSION.::&DEBUG.:83:P83_GAME_ID:&P81_GAME_ID.', **when('P81_CAN_PLAY'))
    p.button(btns, 'SPAWN', 'Spawn', 30, action='REDIRECT_PAGE', icon='fa-random',
             url='f?p=&APP_ID.:85:&APP_SESSION.::&DEBUG.:85:P85_GAME_ID:&P81_GAME_ID.', **when('P81_CAN_PLAY'))
    # New round runs over AJAX (vwGame.newRound asks first) so it can be undone like a tap.
    p.button(btns, 'NEW_ROUND', 'New round', 40, hot=True, icon='fa-refresh', action='REDIRECT_URL',
             url='javascript:vwGame.newRound();', **when('P81_CAN_PLAY'))
    p.button(btns, 'PRINT', 'Print', 45, action='REDIRECT_PAGE', icon='fa-print',
             url='f?p=&APP_ID.:75:&APP_SESSION.::&DEBUG.:75:P75_GAME:&P81_CODE.')
    p.button(btns, 'FEEDBACK', 'Add feedback', 47, action='REDIRECT_PAGE', icon='fa-comment-o',
             url='f?p=&APP_ID.:88:&APP_SESSION.::&DEBUG.:88:P88_GAME_ID:&P81_GAME_ID.',
             cond_item='P81_GAME_ID', cond_type='ITEM_IS_NOT_NULL')
    p.button(btns, 'END_GAME', 'End game', 50, action='REDIRECT_PAGE', icon='fa-flag-checkered',
             url='f?p=&APP_ID.:84:&APP_SESSION.::&DEBUG.:84:P84_GAME_ID:&P81_GAME_ID.', **when('P81_IS_HOST'))
    delete = p.button(btns, 'DELETE_GAME', 'Delete game', 60, danger=True,
                      confirm='Delete this game for everyone? Its log is deleted too. To keep it in the playtest log, use End game instead.',
                      **when('P81_IS_HOST'))
    p.button(btns, 'MY_GAMES', 'Games', 5, action='REDIRECT_PAGE', position='PREVIOUS',
             url='f?p=&APP_ID.:80:&APP_SESSION.::&DEBUG.:::')
    p.process('Load game', 10, """
declare
  l_status vw_game.status%type;
begin
  :P81_GAME_ID := vw_game_api.game_id_for(:P81_CODE);
  if :P81_GAME_ID is null then
    :P81_TITLE := 'Game not found';
    :P81_CAN_PLAY := 'N'; :P81_CAN_JOIN := 'N'; :P81_IS_HOST := 'N';
  else
    select share_code, title, status into :P81_CODE, :P81_TITLE, l_status from vw_game where game_id = :P81_GAME_ID;
    :P81_IS_HOST  := case when l_status <> 'ENDED' then vw_game_api.is_host(:P81_GAME_ID) else 'N' end;
    :P81_CAN_PLAY := case when l_status <> 'ENDED' and vw_game_api.is_player(:P81_GAME_ID) = 'Y' then 'Y' else 'N' end;
    :P81_CAN_JOIN := case when l_status <> 'ENDED' and vw_game_api.is_player(:P81_GAME_ID) = 'N' then 'Y' else 'N' end;
  end if;
end;""", point='BEFORE_HEADER', error_text=False)
    p.process('Delete game', 30, 'vw_game_api.delete_game(:P81_GAME_ID);', when_requests='DELETE_GAME',
              success='Game deleted.')
    p.branch(10, 'f?p=&APP_ID.:80:&APP_SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#', delete)
    p.branch(20, 'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.::P81_CODE:&P81_CODE.&success_msg=#SUCCESS_MSG#')
    p.process('ACT', 10, """
begin
  vw_game_api.act(to_number(apex_application.g_x01), apex_application.g_x02,
                  to_number(apex_application.g_x03), to_number(apex_application.g_x04), to_number(apex_application.g_x05));
  vw_game_api.print_board_json(:P81_GAME_ID, null);
exception when others then
  rollback;
  htp.prn('{"error":' || apex_json.stringify(regexp_replace(sqlerrm, '^ORA-[0-9]+: ')) || '}');
end;""", point='ON_DEMAND', error_text=False)
    p.process('ROUND', 30, """
begin
  vw_game_api.new_round(:P81_GAME_ID, to_number(apex_application.g_x01));
  vw_game_api.print_board_json(:P81_GAME_ID, null);
exception when others then
  rollback;
  htp.prn('{"error":' || apex_json.stringify(regexp_replace(sqlerrm, '^ORA-[0-9]+: ')) || '}');
end;""", point='ON_DEMAND', error_text=False)
    p.process('UNDO', 40, """
begin
  vw_game_api.undo(to_number(apex_application.g_x01));
  vw_game_api.print_board_json(:P81_GAME_ID, null);
exception when others then
  rollback;
  htp.prn('{"error":' || apex_json.stringify(regexp_replace(sqlerrm, '^ORA-[0-9]+: ')) || '}');
end;""", point='ON_DEMAND', error_text=False)
    # Game-level taps (who goes first, smoke): vwGame sends x01 = smoke id, x02 = action, x03 = value.
    p.process('GACT', 15, """
begin
  vw_game_api.game_act(:P81_GAME_ID, apex_application.g_x02,
                       to_number(apex_application.g_x03), to_number(apex_application.g_x01));
  vw_game_api.print_board_json(:P81_GAME_ID, null);
exception when others then
  rollback;
  htp.prn('{"error":' || apex_json.stringify(regexp_replace(sqlerrm, '^ORA-[0-9]+: ')) || '}');
end;""", point='ON_DEMAND', error_text=False)
    p.process('BOARD', 20, 'vw_game_api.print_board_json(:P81_GAME_ID, to_number(apex_application.g_x01));',
              point='ON_DEMAND', error_text=False)
    out.append(p)

    # 82 New game ----------------------------------------------------------------
    p = FormPage(82, 'New Game', 'NEW-GAME', title='New Game',
                 help_text='Start a game. Friends join with the 4-letter code at the top of the board.')
    p.page()
    f = p.region('New Game', 10, static_id='new-game')
    p.text(f, 'P82_TITLE', 'Game name', 80, required=True)
    p.select(f, 'P82_FACTION_ID', 'Enemy faction', ENEMY_FACTION_LOV, required=True, null_text='- Pick a faction -')
    p.select(f, 'P82_SQUAD_ID', 'Bring your squad', JOIN_SQUADS_LOV.format(when=''), null_text=None)
    p.hidden(f, 'P82_CODE')
    p.button(f, 'CANCEL', 'Cancel', 10, action='REDIRECT_PAGE', position='PREVIOUS',
             url='f?p=&APP_ID.:80:&APP_SESSION.::&DEBUG.:::')
    create = p.button(f, 'CREATE', 'Start game', 20, hot=True)
    p.process('Defaults', 10, """
:P82_TITLE := nvl(:P82_TITLE, 'Game ' || to_char(sysdate, 'DD Mon'));
:P82_FACTION_ID := nvl(:P82_FACTION_ID, vw_catalog.faction_id('SWARM'));""", point='BEFORE_HEADER')
    p.process('Default squad', 20, DEFAULT_SQUAD.format(item='P82_SQUAD_ID'), point='BEFORE_HEADER')
    p.process('Create game', 10, """
:P82_CODE := vw_game_api.create_game(:P82_TITLE, :P82_FACTION_ID);
vw_game_api.join_with_squad(vw_game_api.game_id_for(:P82_CODE), :P82_SQUAD_ID);""", when_requests='CREATE')
    p.branch(10, 'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.:81:P81_CODE:&P82_CODE.', create)
    out.append(p)

    # 83 Add squad dialog --------------------------------------------------------
    p = FormPage(83, 'Add Squad', 'ADD-SQUAD', title='Bring a Squad', modal=True, width='560',
                 help_text='Bring one of your squads. To bring a friend\'s squad, open its share link and copy it to your squads first.')
    p.page()
    f = p.region('Squad', 10, template=T_REGION_BLANK_NO_GRID, static_id='squad-pick')
    b = p.region('Buttons', 20, template=T_REGION_BUTTONS, point='REGION_POSITION_03', static_id='buttons')
    p.hidden(f, 'P83_GAME_ID')
    p.hidden(f, 'P83_JOINING')
    p.select(f, 'P83_SQUAD_ID', 'Bring your squad', JOIN_SQUADS_LOV.format(when=" where :P83_JOINING = 'Y'"),
             required=True, null_text='- Pick a squad -')
    p.process('Joining or adding', 10, """
:P83_JOINING := case when vw_game_api.is_player(:P83_GAME_ID) = 'Y' then 'N' else 'Y' end;
if :P83_JOINING = 'Y' then
  :P83_SQUAD_ID := nvl(:P83_SQUAD_ID, vw_game_api.default_squad);
end if;""", point='BEFORE_HEADER')
    p.cancel_button(b)
    p.button(b, 'JOIN', 'Join game', 20, hot=True, cond_item='P83_JOINING', cond_value='Y', cond_type='VAL_OF_ITEM_IN_COND_EQ_COND2')
    p.button(b, 'ADD', 'Add to game', 30, hot=True, cond_item='P83_JOINING', cond_value='N', cond_type='VAL_OF_ITEM_IN_COND_EQ_COND2')
    p.process('Add squad', 10, 'vw_game_api.add_squad(:P83_GAME_ID, :P83_SQUAD_ID);', when_requests='ADD', success='Squad added to the game.')
    p.process('Join game', 15, 'vw_game_api.join_with_squad(:P83_GAME_ID, :P83_SQUAD_ID);', when_requests='JOIN', success='You joined the game.')
    p.close_dialog(20, 'ADD,JOIN')
    out.append(p)

    # 84 End game dialog ---------------------------------------------------------
    p = FormPage(84, 'End Game', 'END-GAME', title='End Game', modal=True, width='640',
                 help_text='Record the result and anything worth remembering. The game moves to the playtest log.')
    p.page()
    f = p.region('Result', 10, template=T_REGION_BLANK_NO_GRID, static_id='result')
    b = p.region('Buttons', 20, template=T_REGION_BUTTONS, point='REGION_POSITION_03', static_id='buttons')
    p.hidden(f, 'P84_GAME_ID')
    p.select(f, 'P84_RESULT', 'Result', """
select d, r from (
  select 'Knights win' d, 'KNIGHTS' r, 1 s from dual union all
  select 'Horde wins', 'HORDE', 2 from dual union all
  select 'Draw', 'DRAW', 3 from dual union all
  select 'Abandoned', 'ABANDONED', 4 from dual)
 order by s""", required=True, null_text='- Pick a result -')
    p.textarea(f, 'P84_NOTES', 'Playtest notes')
    p.cancel_button(b)
    p.button(b, 'SAVE', 'End game', 20, hot=True)
    p.process('Check host', 10, """
if vw_game_api.is_host(:P84_GAME_ID) = 'N' then
  raise_application_error(-20300, 'Only the host can end the game.');
end if;""", point='BEFORE_HEADER')
    p.process('End game', 10, 'vw_game_api.end_game(:P84_GAME_ID, :P84_RESULT, :P84_NOTES);', when_requests='SAVE',
              success='Game ended. It is now in the Playtest Log.')
    p.close_dialog(20, 'SAVE')
    out.append(p)

    # 85 Spawn ------------------------------------------------------------------
    p = FormPage(85, 'Spawn', 'SPAWN', title='Spawn', css=css, js=src('vw-game.js'), js_onload="""
$('#P85_KNIGHTS').on('change', function () {
  var n = parseInt(this.value, 10);
  if (n > 0) { apex.item('P85_BUDGET').setValue(n * Number(apex.item('P85_TPK').getValue())); }
});
$('#P85_GAME_ID').on('change', function () { apex.page.submit('GAME'); });""",
                 help_text='Random threats for a Threat Cost budget (4 per knight by default). Each profile appears once; '
                           'cheap units come in groups. With a game picked, the knights and faction come from that game '
                           'and the spawn only fills the room left: threats already on the table count against the '
                           'budget and are not picked again.')
    p.page()
    f = p.region('Spawn Settings', 10, static_id='spawn-settings', span=4)
    res = p.region('Spawned Threats', 20, static_id='spawn-result', new_row=False, span=8,
                   plsql='vw_game_api.print_spawn(:P85_RESULT, :P85_FACTION_ID, to_number(:P85_BUDGET), :P85_GAME_ID);')
    p.select(f, 'P85_FACTION_ID', 'Enemy faction', ENEMY_FACTION_LOV, required=True, null_text='- Pick a faction -')
    p.text(f, 'P85_KNIGHTS', 'Knights on the table', 2, required=True, tag_attrs='inputmode="numeric"')
    p.text(f, 'P85_BUDGET', 'Threat Cost budget', 3, required=True, tag_attrs='inputmode="numeric"')
    p.select(f, 'P85_GAME_ID', 'Game', """
select g.title || ' (' || g.share_code || ')' d, g.game_id r
  from vw_game g
 where g.status <> 'ENDED'
   and exists (select 1 from vw_game_player p where p.game_id = g.game_id and p.username = vw_game_api.me)
 order by g.started_at desc""", null_text='- No game, just show me -')
    p.hidden(f, 'P85_RESULT')
    p.hidden(f, 'P85_TPK')
    p.hidden(f, 'P85_GAME_CODE')
    gen = p.button(f, 'GENERATE', 'Generate', 10, hot=True, icon='fa-random')
    add = p.button(res, 'ADD_TO_GAME', 'Add to game', 10, icon='fa-plus',
                   cond_item='P85_RESULT', cond_type='ITEM_IS_NOT_NULL')
    p.button(f, 'BACK_TO_GAME', 'Back to game', 10, action='REDIRECT_PAGE', position='PREVIOUS',
             url='f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.::P81_CODE:&P85_GAME_CODE.',
             cond_item='P85_GAME_CODE', cond_type='ITEM_IS_NOT_NULL')
    p.process('Defaults', 10, """
declare
  l_n number;
begin
  select num_value into :P85_TPK from vw_setting where code = 'THREAT_PER_KNIGHT';
  if :P85_GAME_ID is not null then
    -- A game sets the faction, and the knight count from its table (editable).
    select share_code, faction_id into :P85_GAME_CODE, :P85_FACTION_ID
      from vw_game where game_id = :P85_GAME_ID;
    if :P85_KNIGHTS is null then
      l_n := vw_game_api.knights_in_play(:P85_GAME_ID);
      if l_n > 0 then :P85_KNIGHTS := l_n; end if;
    end if;
  else
    :P85_GAME_CODE := null;
  end if;
  :P85_FACTION_ID := nvl(:P85_FACTION_ID, vw_catalog.faction_id('SWARM'));
  :P85_KNIGHTS    := nvl(:P85_KNIGHTS, 3);
  :P85_BUDGET     := nvl(:P85_BUDGET, to_number(:P85_KNIGHTS) * to_number(:P85_TPK));
end;""", point='BEFORE_HEADER')
    p.process('Game changed', 5, """
:P85_KNIGHTS := null; :P85_BUDGET := null; :P85_RESULT := null; :P85_FACTION_ID := null;""", when_requests='GAME')
    p.process('Generate', 10, """
declare
  l_room number;
begin
  if not regexp_like(:P85_BUDGET, '^[0-9]{1,3}$') or to_number(:P85_BUDGET) = 0 then
    raise_application_error(-20300, 'Threat Cost budget must be a whole number from 1 to 999.');
  end if;
  if :P85_GAME_ID is null then
    :P85_RESULT := vw_game_api.spawn_roll(:P85_FACTION_ID, to_number(:P85_BUDGET));
    if :P85_RESULT is null then
      raise_application_error(-20300, 'Nothing in that faction fits a budget of ' || :P85_BUDGET || '.');
    end if;
  else
    -- Top up: only the room left, and only profiles not already on the table.
    l_room := to_number(:P85_BUDGET) - vw_game_api.threat_in_play(:P85_GAME_ID);
    if l_room <= 0 then
      :P85_RESULT := null;
      raise_application_error(-20300, 'The table is already at its budget (' || vw_game_api.threat_in_play(:P85_GAME_ID)
        || ' of ' || :P85_BUDGET || ' Threat Cost). Kill something first, or raise the budget.');
    end if;
    :P85_RESULT := vw_game_api.spawn_roll(:P85_FACTION_ID, l_room, vw_game_api.units_in_play(:P85_GAME_ID));
    if :P85_RESULT is null then
      raise_application_error(-20300, 'No profile that is not already on the table fits the ' || l_room
        || ' Threat Cost left.');
    end if;
  end if;
end;""", when_requests='GENERATE')
    p.process('Add to game', 20, """
if :P85_GAME_ID is null then
  raise_application_error(-20300, 'Pick a game to add the threats to.');
end if;
vw_game_api.add_spawn(:P85_GAME_ID, :P85_RESULT);
select share_code into :P85_GAME_CODE from vw_game where game_id = :P85_GAME_ID;
:P85_RESULT := null;""", when_requests='ADD_TO_GAME', success='Threats added to the board.')
    p.branch(10, 'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.::P81_CODE:&P85_GAME_CODE.&success_msg=#SUCCESS_MSG#', add)
    p.branch(20, 'f?p=&APP_ID.:85:&APP_SESSION.::&DEBUG.:::', gen)
    p.branch(30, 'f?p=&APP_ID.:85:&APP_SESSION.::&DEBUG.:::')
    out.append(p)

    # 86 Dice calculator -------------------------------------------------------
    p = FormPage(86, 'Dice Calculator', 'DICE', title='Dice Calculator', css=DICE_CSS,
                 js=src('vw-dice.js'), js_onload='vwDice.init();',
                 help_text='Exact odds for the standard roll, with advantage or disadvantage, against a target ARM.')
    p.page()
    p.region('Dice', 10, html=DICE_HTML, static_id='dice')
    out.append(p)

    # 87 Playtest log ------------------------------------------------------------
    p = FormPage(87, 'Playtest Log', 'PLAYTESTS', title='Playtest Log', js_onload=RELOAD_ON_DIALOG,
                 help_text='Feedback from every player, then every ended game: who played, what was spawned, what fell, '
                           'and the notes. Anyone can add feedback. You can change or delete your own.')
    p.page()
    # No search bar here: APEX does not say that 2 Smart Filters bars work on one page, and the games have one.
    # The dialog link names the document as its trigger, so the close event reaches RELOAD_ON_DIALOG.
    r = p.smart_report('Feedback', f"""
select c.comment_id,
       c.body,
       {label_case('c.kind', FEEDBACK_KINDS)} kind,
       {label_case('c.status', FEEDBACK_STATUSES)} status,
       case when c.target_type = 'GAME' then nvl(g.title, 'Deleted game')
            || case when c.round_no is not null then ', round ' || c.round_no end end game,
       nvl((select pl.display_name from vw_player pl where pl.username = c.created_by), 'Unknown player') author,
       to_char(c.created_at, 'YYYY-MM-DD') added,
       case when vw_feedback_api.can_edit(c.comment_id) = 'Y' then
         '<a href="' || apex_escape.html_attribute(apex_page.get_url(p_page => 88, p_clear_cache => '88',
            p_items => 'P88_COMMENT_ID', p_values => c.comment_id, p_triggering_element => 'document'))
         || '">Edit</a>' end edit_link
  from vw_comment c
  left join vw_game g on g.game_id = c.target_id and c.target_type = 'GAME'
 where c.target_type in ('GAME', 'GENERAL')""",
         [('COMMENT_ID', 'No.', 'num'), ('BODY', 'Feedback', 'long'), ('KIND', 'About', 'text'),
          ('STATUS', 'Status', 'text'), ('GAME', 'Game', 'text'), ('AUTHOR', 'From', 'text'), ('ADDED', 'Added', 'text'),
          ('EDIT_LINK', 'Change', 'html')],
         seq=0, header=True, rows=15, no_data='No feedback yet. Tap Add feedback to write the first one.',
         sort=[('COMMENT_ID', 'DESC')])
    p.button(r, 'ADD_FEEDBACK', 'Add feedback', 10, action='REDIRECT_PAGE', hot=True, icon='fa-plus',
             url='f?p=&APP_ID.:88:&APP_SESSION.::&DEBUG.:88::')
    p.smart_report('Ended Games', """
select g.game_id, g.title, to_char(g.started_at, 'YYYY-MM-DD') played,
       nvl((select pl.display_name from vw_player pl where pl.username = g.host), regexp_replace(g.host, '@.*$')) host,
       f.name faction, g.round_no rounds,
       (select count(*) from vw_game_model m where m.game_id = g.game_id and m.controller <> 'HORDE') knights,
       (select count(*) from vw_game_model m where m.game_id = g.game_id and m.controller <> 'HORDE' and m.state = 'CASUALTY') knights_lost,
       g.threat_budget threat_spawned,
       (select nvl(sum(m.models_max - m.models), 0) from vw_game_model m where m.game_id = g.game_id and m.controller = 'HORDE') enemies_slain,
       initcap(g.result) result,
       dbms_lob.substr(g.notes, 4000, 1) notes,
       '<a href="' || apex_escape.html_attribute(apex_page.get_url(p_page => 81, p_items => 'P81_CODE', p_values => g.share_code))
       || '">Open</a>' game_link
  from vw_game g
  left join vw_faction f on f.faction_id = g.faction_id
 where g.status = 'ENDED'""",
         [('GAME_ID', 'Id', 'hidden'), ('TITLE', 'Game', 'text'), ('PLAYED', 'Played', 'text'),
          ('HOST', 'Host', 'text'), ('FACTION', 'Enemy', 'text'), ('ROUNDS', 'Rounds', 'num'),
          ('KNIGHTS', 'Knights', 'num'), ('KNIGHTS_LOST', 'Knights Lost', 'num'),
          ('THREAT_SPAWNED', 'Threat Spawned', 'num'), ('ENEMIES_SLAIN', 'Enemies Slain', 'num'),
          ('RESULT', 'Result', 'text'), ('NOTES', 'Notes', 'long'), ('GAME_LINK', 'Board', 'html')],
         search=['TITLE', 'HOST', 'NOTES'],
         filters=[('RESULT', 'Result', 'text'), ('FACTION', 'Enemy', 'text'), ('HOST', 'Host', 'text')],
         placeholder='Search games and notes', no_data='No games found.', header=True,
         sort=[('PLAYED', 'DESC')])
    out.append(p)

    # 88 Feedback dialog ---------------------------------------------------------
    p = FormPage(88, 'Playtest Feedback', 'PLAYTEST-FEEDBACK', title='Playtest Feedback', modal=True, width='640',
                 help_text='Write down a ruling, an idea or a problem. Every player can read it in the Playtest Log.')
    p.page()
    f = p.region('Feedback', 10, template=T_REGION_BLANK_NO_GRID, static_id='feedback-form')
    b = p.region('Buttons', 20, template=T_REGION_BUTTONS, point='REGION_POSITION_03', static_id='buttons')
    p.hidden(f, 'P88_COMMENT_ID')
    p.select(f, 'P88_KIND', 'What is it about?', static_lov(FEEDBACK_KINDS), required=True, null_text='- Pick one -')
    p.textarea(f, 'P88_BODY', 'Feedback', maxlen=2000, height=6, required=True)
    p.select(f, 'P88_GAME_ID', 'Game', """
select g.title || ' (' || to_char(g.started_at, 'DD Mon') || ')' d, g.game_id r
  from vw_game g
 where g.status = 'ENDED'
    or vw_game_api.is_player(g.game_id) = 'Y'
    or g.game_id = :P88_GAME_ID
 order by g.started_at desc""", null_text='- No game in particular -')
    p.select(f, 'P88_STATUS', 'Status (admin)', static_lov(FEEDBACK_STATUSES), null_text='- Keep as it is -',
             when="vw_feedback_api.is_admin = 'Y' and :P88_COMMENT_ID is not null")
    p.cancel_button(b)
    p.button(b, 'DELETE', 'Delete', 20, position='PREVIOUS', danger=True, confirm='Delete this feedback?',
             cond_item='P88_COMMENT_ID', cond_type='ITEM_IS_NOT_NULL')
    p.button(b, 'SAVE', 'Save', 30, hot=True)
    p.process('Load feedback', 10, """
if :P88_COMMENT_ID is not null then
  if vw_feedback_api.can_edit(:P88_COMMENT_ID) = 'N' then
    raise_application_error(-20300, 'Only the person who wrote this feedback, or an admin, can change it.');
  end if;
  select kind, body, case when target_type = 'GAME' then target_id end, status
    into :P88_KIND, :P88_BODY, :P88_GAME_ID, :P88_STATUS
    from vw_comment where comment_id = :P88_COMMENT_ID;
end if;""", point='BEFORE_HEADER')
    p.process('Save feedback', 10, """
declare
  l_id number := :P88_COMMENT_ID;
begin
  vw_feedback_api.save_feedback(l_id, :P88_KIND, :P88_BODY, :P88_GAME_ID, :P88_STATUS);
end;""", when_requests='SAVE', success='Feedback saved.')
    p.process('Delete feedback', 20, 'vw_feedback_api.delete_feedback(:P88_COMMENT_ID);', when_requests='DELETE',
              success='Feedback deleted.')
    p.close_dialog(30, 'SAVE,DELETE')
    out.append(p)
    return out
