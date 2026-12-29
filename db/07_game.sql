-- Spawn generator and shared game tracker (playtest build): activation flow, prompts, turn and round tracker.
-- Run after 06_squad.sql. Safe to re-run: the column adds skip what is already there.
--
-- A game is joined with its share code. Each row of VW_GAME_MODEL is one knight, or one
-- enemy group (models = how many of that profile are still standing). CONTROLLER = 'HORDE' marks an enemy; do not
-- use KNIGHT_ID or UNIT_ID for the side, because they become null when the knight or unit is deleted. Every change bumps
-- VW_GAME.ROW_VERSION (audit trigger), which the board polls to know when to redraw.
set define off

declare
  procedure add_col (p_table varchar2, p_col varchar2, p_def varchar2) is
    l_n pls_integer;
  begin
    select count(*) into l_n from user_tab_columns where table_name = p_table and column_name = p_col;
    if l_n = 0 then
      execute immediate 'alter table ' || p_table || ' add (' || p_col || ' ' || p_def || ')';
    end if;
  end add_col;
begin
  add_col('VW_GAME', 'TITLE', 'varchar2(80)');
  add_col('VW_GAME_MODEL', 'MODELS', 'number(3) default 1 not null');
  add_col('VW_GAME_MODEL', 'MODELS_MAX', 'number(3) default 1 not null');
  add_col('VW_GAME_MODEL', 'AP', 'number(1)');
  add_col('VW_GAME_MODEL', 'SQUAD_NAME', 'varchar2(100)');
  -- Round in which the model last gained OVERWATCH tokens: unused ones expire at its next activation (rulebook 3.3).
  add_col('VW_GAME_MODEL', 'OW_ROUND', 'number(3)');
  -- Activation flow: AP for the activation in progress (1 less if the model reacted first), and the
  -- activation prompts (BURNED, HACKED, ...) already resolved in it, as ",BURNED,HACKED,".
  add_col('VW_GAME_MODEL', 'ACT_AP', 'number(2)');
  add_col('VW_GAME_MODEL', 'PROMPTS_DONE', 'varchar2(400)');
  -- Turn tracker: which side activates first this round, and which side activated last.
  add_col('VW_GAME', 'FIRST_SIDE', 'varchar2(7) default ''KNIGHTS'' not null');
  add_col('VW_GAME', 'LAST_SIDE', 'varchar2(7)');
  -- Conditions that the board resolves for the player (data, not code):
  -- ACTIVATION_TEST: the test made when the model activates (BODY or MIND).
  -- FAIL_EFFECT: WOUNDS (1 wound per token, ignores ARM) or condition codes to add ("BLIND,PINNED").
  -- REMOVE_ON: after the test, remove 1 token on a PASS only, or EITHER way.
  -- END_TICK: Y = remove 1 token when the model's activation ends.
  add_col('VW_CONDITION', 'ACTIVATION_TEST', 'varchar2(4)');
  add_col('VW_CONDITION', 'FAIL_EFFECT', 'varchar2(100)');
  add_col('VW_CONDITION', 'REMOVE_ON', 'varchar2(6)');
  add_col('VW_CONDITION', 'END_TICK', 'char(1) default ''N'' not null');
end;
/

-- Constraints added once; the activation check now allows ACTIVE (the model activating now).
declare
  procedure add_ck (p_table varchar2, p_name varchar2, p_check varchar2) is
    l_n pls_integer;
  begin
    select count(*) into l_n from user_constraints where constraint_name = p_name;
    if l_n = 0 then
      execute immediate 'alter table ' || p_table || ' add constraint ' || p_name || ' check (' || p_check || ')';
    end if;
  end add_ck;
begin
  for c in (select 1 from user_tab_columns where table_name = 'VW_GAME_MODEL' and column_name = 'ACTIVATION' and data_length < 6) loop
    execute immediate 'alter table vw_game_model modify (activation varchar2(6))';
  end loop;
  for c in (select 1 from user_constraints where constraint_name = 'VW_GAME_MODEL_ACT_CK'
               and search_condition_vc not like '%ACTIVE%') loop
    execute immediate 'alter table vw_game_model drop constraint vw_game_model_act_ck';
  end loop;
  add_ck('VW_GAME_MODEL', 'VW_GAME_MODEL_ACT_CK', 'activation in (''READY'',''SPENT'',''ACTIVE'',''DONE'')');
  add_ck('VW_GAME', 'VW_GAME_FIRST_CK', 'first_side in (''KNIGHTS'',''HORDE'')');
  add_ck('VW_GAME', 'VW_GAME_LAST_CK', 'last_side in (''KNIGHTS'',''HORDE'')');
  add_ck('VW_CONDITION', 'VW_CONDITION_TEST_CK', 'activation_test in (''BODY'',''MIND'')');
  add_ck('VW_CONDITION', 'VW_CONDITION_REMOVE_CK', 'remove_on in (''PASS'',''EITHER'')');
  add_ck('VW_CONDITION', 'VW_CONDITION_TICK_CK', 'end_tick in (''Y'',''N'')');
end;
/

-- How the board resolves each condition (rulebook 10). Matches the removed_by text of each condition.
merge into vw_condition c
using (select t.term_id, v.test, v.fail, v.rem, v.tick
         from (select 'BURNED' code, 'BODY' test, 'WOUNDS' fail, 'EITHER' rem, 'N' tick from dual union all
               select 'TARGETED', 'MIND', null, 'PASS', 'N' from dual union all
               select 'HACKED',   'MIND', 'BLIND,PINNED', 'PASS', 'N' from dual union all
               select 'JAMMED',   'MIND', 'BLIND,STUNNED', 'PASS', 'N' from dual union all
               select 'PINNED',   null, null, null, 'Y' from dual union all
               select 'STUNNED',  null, null, null, 'Y' from dual union all
               select 'BLIND',    null, null, null, 'Y' from dual) v
         join vw_term t on t.code = v.code and t.term_type = 'CONDITION') s
   on (c.term_id = s.term_id)
 when matched then update set c.activation_test = s.test, c.fail_effect = s.fail, c.remove_on = s.rem, c.end_tick = s.tick
  where decode(c.activation_test, s.test, 0, 1) + decode(c.fail_effect, s.fail, 0, 1)
      + decode(c.remove_on, s.rem, 0, 1) + decode(c.end_tick, s.tick, 0, 1) > 0;
commit;

-- Smoke templates on the table (rulebook 4.5). TN is the current persistence TN: it starts at X (SMOKE X)
-- and drops by 1 each round the smoke stays. CHECKED_ROUND: the round whose start roll was made.
create table if not exists vw_game_smoke (
  smoke_id      number generated by default on null as identity constraint vw_game_smoke_pk primary key,
  game_id       number not null constraint vw_game_smoke_game_fk references vw_game on delete cascade,
  label         varchar2(60) not null,
  tn            number(2) not null constraint vw_game_smoke_tn_ck check (tn between 0 and 10),
  placed_round  number(3) not null,
  checked_round number(3)
);
create index if not exists vw_game_smoke_game_ix on vw_game_smoke (game_id);
comment on table vw_game_smoke is 'Smoke templates on a game table, with the current persistence TN (rulebook 4.5).';

declare
  l_n pls_integer;
begin
  select count(*) into l_n from user_constraints where constraint_name = 'VW_GAME_MODEL_MODELS_CK';
  if l_n = 0 then
    execute immediate 'alter table vw_game_model add constraint vw_game_model_models_ck check (models between 0 and models_max)';
  end if;
end;
/

-- Undo: a snapshot of the board taken just before each tap, kept for a short time.
create table if not exists vw_game_undo (
  undo_id        number generated by default on null as identity constraint vw_game_undo_pk primary key,
  game_id        number not null constraint vw_game_undo_game_fk references vw_game on delete cascade,
  username       varchar2(255) not null,
  label          varchar2(200) not null,
  created_at     timestamp default systimestamp not null,
  event_mark     number not null,
  version_after  number,
  snapshot       clob not null constraint vw_game_undo_json_ck check (snapshot is json)
);
comment on table vw_game_undo is 'Board snapshot taken before a tap, so the player who tapped can undo it for a short time. Only the latest per game is kept.';

comment on column vw_game.threat_budget is 'Total Threat Cost spawned into the game so far.';
comment on column vw_game_model.models is 'Enemy groups: models of this profile still standing. Knights: always 1.';
comment on column vw_game_model.wounds is 'Wounds left on the model (for a group: on the front, wounded model).';

create or replace package vw_game_api as

  -- Signed-in user (APP_USER), and 1 when a unit deploys hidden (STEALTH, AMBUSH, BURROW). Public so SQL can call them.
  function me return varchar2;
  function is_hidden_unit (p_unit_id in number) return number;

  -- Spawn ----------------------------------------------------------------------
  -- Random encounter for a Threat Cost budget: "unit_id:qty,unit_id:qty".
  -- Each profile appears at most once; group sizes come from VW_SPAWN_RULE.
  -- p_exclude: unit ids already on the table ("12,40"); they are not picked again.
  function  spawn_roll (p_faction_id in number, p_budget in number, p_exclude in varchar2 default null) return varchar2;
  -- With p_game_id the summary shows what is already on that game's table.
  procedure print_spawn (p_result in varchar2, p_faction_id in number, p_budget in number, p_game_id in number default null);
  function  unit_card (p_unit_id in number, p_qty in number default 1) return clob;

  -- Games ----------------------------------------------------------------------
  function  game_id_for (p_share_code in varchar2) return number;
  -- What is on a game's table now: knights not yet casualties, Threat Cost of enemies still standing
  -- (cost x models left), and the unit ids of those enemies.
  function  knights_in_play (p_game_id in number) return number;
  function  threat_in_play (p_game_id in number) return number;
  function  units_in_play (p_game_id in number) return varchar2;
  function  is_player (p_game_id in number) return varchar2;
  function  is_host (p_game_id in number) return varchar2;
  function  create_game (p_title in varchar2, p_faction_id in number) return varchar2;  -- share code
  procedure join_game (p_game_id in number);
  procedure add_squad (p_game_id in number, p_squad_id in number);
  -- Join and bring a squad in one step. No squad (null or 0) only joins. A player who already has knights on this
  -- board brings nothing more, so typing the code again does not double the squad (use add_squad for a second one).
  procedure join_with_squad (p_game_id in number, p_squad_id in number);
  -- The squad to offer first: my most recently changed squad that has knights; 0 when there is none.
  function  default_squad return number;
  procedure add_spawn (p_game_id in number, p_result in varchar2);
  -- p_from_round: the round the player saw when they asked. If the game has moved on, nothing changes (two players
  -- confirming at once must not skip a round). Null skips the check.
  procedure new_round (p_game_id in number, p_from_round in number default null);
  procedure end_game (p_game_id in number, p_result in varchar2, p_notes in varchar2);
  procedure delete_game (p_game_id in number);

  -- Tokens the OVERWATCH action gives this model: KNIGHT_OVERWATCH_TOKENS (2) or UNIT_OVERWATCH_TOKENS (1),
  -- or what the knight's Order says ("gains 3 tokens when it takes the OVERWATCH action": Order of the Vigilant).
  -- 0 for a HORDE model without WATCHER (rulebook 13.1).
  function overwatch_gain (p_model_id in number) return number;

  -- One tap on a model. p_action: WOUND, MODELS, OW (p_value +1/-1), OWACT (take the OVERWATCH action),
  -- ACTIVATE (start its activation; any other model still activating is finished first),
  -- REACT (spend an OVERWATCH token, else READY becomes SPENT), DONE (end the activation: end-of-activation
  -- tokens tick down), RESET (back to READY, a correction),
  -- PROMPT (activation test for condition p_cond: p_value 1 passed, 0 failed, 2 roll 4d10 here),
  -- COND (p_value +1/-1, p_cond = condition term_id), KILL (enemy: the front model is slain), REMOVE.
  procedure act (p_model_id in number, p_action in varchar2, p_value in number default null, p_cond in number default null);
  -- One tap on the game itself. p_action: FIRST (swap the side that goes first), SMOKE_ADD (p_value = X of SMOKE X),
  -- SMOKE_ROLL (roll 1d10 for smoke p_id), SMOKE_KEEP (it stays: TN drops by 1), SMOKE_GONE (remove smoke p_id).
  procedure game_act (p_game_id in number, p_action in varchar2, p_value in number default null, p_id in number default null);
  -- Put the board back as it was before the tap that made p_undo_id. Only for the player who tapped,
  -- within two minutes, and only if nobody has changed the board since.
  procedure undo (p_undo_id in number);

  -- HTML
  procedure print_board (p_game_id in number);
  -- AJAX: {"v":<version>} when the board is unchanged since p_known, else {"v":..,"html":".."}.
  -- After a tap it also carries "undo":{"id":..,"label":".."}.
  procedure print_board_json (p_game_id in number, p_known in number default null);
  procedure print_my_games;

end vw_game_api;
/

create or replace package body vw_game_api as

  -- Join codes are 4 letters, easy to read out and type on a phone. No vowels (no accidental words) and no Y.
  -- Older games keep their 6-character codes: any code in VW_GAME.SHARE_CODE works.
  c_codeset constant varchar2(20) := 'BCDFGHJKLMNPQRSTVWXZ';
  c_codelen constant pls_integer  := 4;
  g_undo_id    number;          -- set by snapshot(), sent back to the board once by print_board_json
  g_undo_label varchar2(200);

  function me return varchar2 is
  begin
    return coalesce(sys_context('APEX$SESSION', 'APP_USER'), user);
  end me;

  function setting (p_code in varchar2) return number is
    l number;
  begin
    select num_value into l from vw_setting where code = p_code;
    return l;
  exception when no_data_found then return null;
  end setting;

  procedure fail (p_msg in varchar2) is
  begin
    raise_application_error(-20300, p_msg);
  end fail;

  procedure print_clob (p in clob) is
    l_off number := 1;
  begin
    while l_off <= nvl(dbms_lob.getlength(p), 0) loop
      htp.prn(dbms_lob.substr(p, 8000, l_off));
      l_off := l_off + 8000;
    end loop;
  end print_clob;

  function display_name (p_user in varchar2) return varchar2 is
    l varchar2(255);
  begin
    select display_name into l from vw_player where username = p_user;
    return l;
  exception when no_data_found then
    return regexp_replace(p_user, '@.*$');
  end display_name;

  procedure log_event (p_game_id number, p_type varchar2, p_detail varchar2, p_model_id number default null) is
    l_round number;
  begin
    select round_no into l_round from vw_game where game_id = p_game_id;
    insert into vw_game_event (game_id, round_no, game_model_id, event_type, detail)
    values (p_game_id, l_round, p_model_id, p_type, substr(p_detail, 1, 4000));
  end log_event;

  -- Call first in every change, before reading the board: changes to one game run one after another. Without it,
  -- two taps at once could take their undo snapshots from the same board, and an undo would erase the other tap.
  procedure lock_game (p_game_id number) is
    l_id number;
  begin
    select game_id into l_id from vw_game where game_id = p_game_id for update;
  exception when no_data_found then null;  -- the caller reports a missing game
  end lock_game;

  -- Any change: bump the game's row_version (audit trigger) so every open board redraws.
  procedure touch (p_game_id number) is
  begin
    update vw_game set status = status where game_id = p_game_id;
  end touch;

  ------------------------------------------------------------------------------
  -- Undo
  ------------------------------------------------------------------------------
  -- Call before changing the board: saves every model, its conditions and the round.
  procedure snapshot (p_game_id number, p_label varchar2) is
    l_json clob;
    l_mark number;
  begin
    select json_object(
             'round' value g.round_no, 'budget' value g.threat_budget,
             'models' value (select json_arrayagg(json_object(
                 'id' value m.game_model_id, 'knight' value m.knight_id, 'unit' value m.unit_id,
                 'controller' value m.controller, 'label' value m.label, 'wounds' value m.wounds,
                 'wounds_max' value m.wounds_max, 'activation' value m.activation, 'ow' value m.overwatch_tokens, 'owr' value m.ow_round,
                 'state' value m.state, 'weapon' value m.current_weapon_item_id, 'swaps' value m.swaps_used,
                 'seq' value m.seq, 'models' value m.models, 'models_max' value m.models_max, 'ap' value m.ap,
                 'squad' value m.squad_name, 'aap' value m.act_ap, 'pd' value m.prompts_done,
                 'conds' value (select json_arrayagg(json_object('t' value c.condition_term_id, 'n' value c.tokens) returning clob)
                                  from vw_game_model_condition c where c.game_model_id = m.game_model_id)
                 absent on null returning clob) returning clob)
               from vw_game_model m where m.game_id = g.game_id),
             'first' value g.first_side, 'last' value g.last_side,
             'smokes' value (select json_arrayagg(json_object('id' value s.smoke_id, 'label' value s.label, 'tn' value s.tn,
                                 'pr' value s.placed_round, 'cr' value s.checked_round) returning clob)
                               from vw_game_smoke s where s.game_id = g.game_id)
             absent on null returning clob)
      into l_json
      from vw_game g where g.game_id = p_game_id;
    select nvl(max(event_id), 0) into l_mark from vw_game_event where game_id = p_game_id;
    delete from vw_game_undo where game_id = p_game_id;
    insert into vw_game_undo (game_id, username, label, event_mark, snapshot)
    values (p_game_id, me, substr(p_label, 1, 200), l_mark, l_json)
    returning undo_id into g_undo_id;
    g_undo_label := substr(p_label, 1, 200);
  end snapshot;

  -- Call after the change (after touch): the undo is only valid while the board stays at this version.
  procedure snapshot_done (p_game_id number) is
  begin
    if g_undo_id is not null then
      update vw_game_undo set version_after = (select row_version from vw_game where game_id = p_game_id)
       where undo_id = g_undo_id;
    end if;
  end snapshot_done;

  ------------------------------------------------------------------------------
  -- Spawn
  ------------------------------------------------------------------------------
  procedure qty_range (p_cost number, p_min out number, p_max out number) is
  begin
    select qty_min, qty_max into p_min, p_max from (
      select qty_min, qty_max from vw_spawn_rule
       where p_cost >= cost_min and (cost_max is null or p_cost <= cost_max)
       order by cost_min desc)
     where rownum = 1;
  exception when no_data_found then
    p_min := 1; p_max := 1;
  end qty_range;

  function spawn_roll (p_faction_id in number, p_budget in number, p_exclude in varchar2 default null) return varchar2 is
    type t_ids is table of number;
    l_pool    t_ids;
    l_cost    t_ids;
    l_used    apex_t_varchar2 := apex_t_varchar2();
    l_out     varchar2(4000);
    l_spent   number := 0;
    l_elig    t_ids;
    l_pick    pls_integer;
    l_min     number;
    l_max     number;
    l_qty     number;
  begin
    if nvl(p_budget, 0) <= 0 then return null; end if;
    select unit_id, threat_cost bulk collect into l_pool, l_cost
      from vw_unit
     where faction_id = p_faction_id and status = 'ACTIVE' and threat_cost > 0
       and unit_id not in (select to_number(column_value) from table(apex_string.split(p_exclude, ',')) where column_value is not null);
    for guard in 1 .. 1000 loop
      -- Eligible: not used yet, and the smallest group of it still fits the budget.
      l_elig := t_ids();
      for i in 1 .. l_pool.count loop
        qty_range(l_cost(i), l_min, l_max);
        if l_cost(i) * l_min <= p_budget - l_spent and to_char(l_pool(i)) not member of l_used then
          l_elig.extend; l_elig(l_elig.count) := i;
        end if;
      end loop;
      exit when l_elig.count = 0;
      l_pick := l_elig(trunc(dbms_random.value(1, l_elig.count + 1)));
      qty_range(l_cost(l_pick), l_min, l_max);
      l_qty := least(trunc(dbms_random.value(l_min, l_max + 1)), trunc((p_budget - l_spent) / l_cost(l_pick)));
      l_used.extend; l_used(l_used.count) := to_char(l_pool(l_pick));
      l_out := l_out || case when l_out is not null then ',' end || l_pool(l_pick) || ':' || l_qty;
      l_spent := l_spent + l_qty * l_cost(l_pick);
    end loop;
    return l_out;
  end spawn_roll;

  function unit_card (p_unit_id in number, p_qty in number default 1) return clob is
    u vw_unit_v%rowtype;
  begin
    select * into u from vw_unit_v where unit_id = p_unit_id;
    return '<article class="vw-kcard vw-ucard">'
        || '<header><h3>' || vw_fmt.esc(u.name)
        || case when p_qty > 1 then ' <span class="vw-qty">&times;' || p_qty || '</span>' end || '</h3>'
        || '<span class="vw-sub">Threat Cost ' || u.threat_cost
        || case when p_qty > 1 then ' each &middot; ' || u.threat_cost * p_qty || ' total' end || '</span></header>'
        || '<table class="vw-stats"><tr><th>SPD</th><th>BOD</th><th>MND</th><th>WIL</th><th>SIG</th>'
        || '<th>ARM</th><th>WND</th><th>AP</th></tr><tr><td>' || u.spd || '</td><td>' || u.bod || '</td><td>'
        || u.mnd || '</td><td>' || u.wil || '</td><td>' || u.sig || '</td><td>' || u.arm || '</td><td>'
        || u.wnd || '</td><td>' || u.ap || '</td></tr></table>'
        || '<ul class="vw-gear">'
        || case when u.primary_weapon_html is not null then '<li><span class="vw-slot">Primary</span> ' || u.primary_weapon_html || '</li>' end
        || case when u.secondary_weapon_html is not null then '<li><span class="vw-slot">Secondary</span> ' || u.secondary_weapon_html || '</li>' end
        || case when u.traits_html is not null then '<li><span class="vw-slot">Traits</span> ' || u.traits_html || '</li>' end
        || case when u.keywords_html is not null then '<li><span class="vw-slot">Keywords</span> ' || u.keywords_html || '</li>' end
        || '</ul></article>';
  exception when no_data_found then
    return '<p class="vw-hint">Unit no longer in the rules data.</p>';
  end unit_card;

  function is_hidden_unit (p_unit_id in number) return number is
    l_n number;
  begin
    select count(*) into l_n
      from vw_unit_trait ut join vw_term t on t.term_id = ut.term_id
     where ut.unit_id = p_unit_id and t.code in ('STEALTH', 'AMBUSH', 'BURROW');
    return case when l_n > 0 then 1 else 0 end;
  end is_hidden_unit;

  -- "VW1:" + base64(JSON) for the (future) Tabletop Simulator importer, as in the old app:
  -- {v:1, f:<faction>, b:<budget>, m:[{n:<unit name>, q:<qty>, s:<1 = deploy hidden>}]}
  function tts_code (p_result varchar2, p_faction_id number, p_budget number) return varchar2 is
    l_json varchar2(32767);
    l_fac  varchar2(20);
  begin
    select code into l_fac from vw_faction where faction_id = p_faction_id;
    select json_object('v' value 1, 'f' value l_fac, 'b' value p_budget,
             'm' value json_arrayagg(json_object('n' value u.name, 'q' value to_number(regexp_substr(r.column_value, '[^:]+$')),
                                                 's' value is_hidden_unit(u.unit_id)) order by u.threat_cost desc, u.name)
             returning varchar2(32767))
      into l_json
      from table(apex_string.split(p_result, ',')) r
      join vw_unit u on u.unit_id = to_number(regexp_substr(r.column_value, '^[^:]+'));
    return 'VW1:' || replace(replace(utl_raw.cast_to_varchar2(utl_encode.base64_encode(utl_raw.cast_to_raw(l_json))),
                                     chr(13)), chr(10));
  end tts_code;

  procedure print_spawn (p_result in varchar2, p_faction_id in number, p_budget in number, p_game_id in number default null) is
    l_onboard number := case when p_game_id is not null then threat_in_play(p_game_id) end;
    l_spent  number := 0;
    l_models number := 0;
    l_groups number := 0;
    l_fac    vw_faction%rowtype;
  begin
    if p_faction_id is null then
      htp.p('<p class="vw-hint">Pick a faction.</p>');
      return;
    end if;
    select * into l_fac from vw_faction where faction_id = p_faction_id;
    if l_fac.status = 'COMING_LATER' then
      htp.p('<p class="vw-hint">' || vw_fmt.esc(l_fac.name) || ' threats are coming later.</p>');
      return;
    end if;
    if p_game_id is not null then
      htp.p('<p class="vw-spawn-sum">Table budget <b>' || p_budget || '</b> &middot; already on the table <b>'
         || l_onboard || '</b> &middot; room for <b>' || greatest(p_budget - l_onboard, 0) || '</b></p>');
    end if;
    if p_result is null then
      htp.p('<p class="vw-hint">'
         || case when p_game_id is not null and p_budget - l_onboard <= 0
                 then 'The table is at its budget. Kill threats, or raise the budget, to spawn more.'
                 when p_game_id is not null
                 then 'Press <b>Generate</b> to fill the room left in the budget with threats that are not on the table yet.'
                 else 'Set the knight count and press <b>Generate</b>. The budget is ' || setting('THREAT_PER_KNIGHT')
                   || ' Threat Cost per knight unless you change it. Pick a game to top up its table instead.' end
         || '</p>');
      return;
    end if;
    for r in (select u.unit_id, u.threat_cost, to_number(regexp_substr(s.column_value, '[^:]+$')) qty
                from table(apex_string.split(p_result, ',')) s
                join vw_unit u on u.unit_id = to_number(regexp_substr(s.column_value, '^[^:]+'))) loop
      l_spent := l_spent + r.threat_cost * r.qty;
      l_models := l_models + r.qty;
      l_groups := l_groups + 1;
    end loop;
    htp.p('<p class="vw-spawn-sum">' || case when p_game_id is not null then 'This spawn: ' end || '<b>' || l_spent || '</b> of '
       || case when p_game_id is not null then greatest(p_budget - l_onboard, 0) else p_budget end || ' Threat Cost &middot; <b>'
       || l_models || '</b> models in <b>' || l_groups || '</b> groups</p><div class="vw-kgrid">');
    for r in (select u.unit_id, to_number(regexp_substr(s.column_value, '[^:]+$')) qty
                from table(apex_string.split(p_result, ',')) s
                join vw_unit u on u.unit_id = to_number(regexp_substr(s.column_value, '^[^:]+'))
               order by u.threat_cost desc, u.name) loop
      print_clob(unit_card(r.unit_id, r.qty));
    end loop;
    htp.p('</div><div class="vw-share"><label for="vw-tts">TTS deploy code</label>'
       || '<input type="text" id="vw-tts" readonly value="' || apex_escape.html_attribute(tts_code(p_result, p_faction_id, p_budget))
       || '" onclick="this.select()"><button type="button" class="t-Button t-Button--small" '
       || 'onclick="vwCopyText(''vw-tts'', this)">Copy</button></div>'
       || '<p><a class="t-Button t-Button--small t-Button--iconLeft" href="'
       || apex_escape.html_attribute(apex_page.get_url(p_page => 75, p_items => 'P75_UNITS',
                                                       p_values => translate(p_result, ':,', 'x-')))  -- URL-safe; page 75 reads it back
       || '"><span class="t-Icon fa fa-print" aria-hidden="true"></span>Print these as cards</a></p>');
  end print_spawn;

  ------------------------------------------------------------------------------
  -- Games
  ------------------------------------------------------------------------------
  function game_id_for (p_share_code in varchar2) return number is
    l number;
  begin
    select game_id into l from vw_game where share_code = regexp_replace(upper(p_share_code), '[^A-Z0-9]');  -- typed "bk tr" or "bk-tr" works
    return l;
  exception when no_data_found then return null;
  end game_id_for;

  function knights_in_play (p_game_id in number) return number is
    l number;
  begin
    select count(*) into l from vw_game_model
     where game_id = p_game_id and controller <> 'HORDE' and state <> 'CASUALTY';
    return l;
  end knights_in_play;

  function threat_in_play (p_game_id in number) return number is
    l number;
  begin
    select nvl(sum(u.threat_cost * gm.models), 0) into l
      from vw_game_model gm join vw_unit u on u.unit_id = gm.unit_id
     where gm.game_id = p_game_id and gm.state <> 'CASUALTY';
    return l;
  end threat_in_play;

  function units_in_play (p_game_id in number) return varchar2 is
    l varchar2(4000);
  begin
    select listagg(distinct unit_id, ',') into l from vw_game_model
     where game_id = p_game_id and controller = 'HORDE' and unit_id is not null and state <> 'CASUALTY';
    return l;
  end units_in_play;

  function is_player (p_game_id in number) return varchar2 is
    l_n number;
  begin
    select count(*) into l_n from vw_game_player where game_id = p_game_id and username = me;
    return case when l_n > 0 then 'Y' else 'N' end;
  end is_player;

  function is_host (p_game_id in number) return varchar2 is
    l_n number;
  begin
    select count(*) into l_n from vw_game where game_id = p_game_id and host = me;
    return case when l_n > 0 or apex_authorization.is_authorized('Administration Rights') then 'Y' else 'N' end;
  end is_host;

  procedure assert_player (p_game_id number) is
    l_status vw_game.status%type;
  begin
    select status into l_status from vw_game where game_id = p_game_id;
    if l_status = 'ENDED' then fail('This game has ended.'); end if;
    if is_player(p_game_id) = 'N' then fail('Join the game first.'); end if;
  exception when no_data_found then fail('Game not found.');
  end assert_player;

  function new_share_code return varchar2 is
    l_code varchar2(8);
    l_n    number;
  begin
    loop
      l_code := null;
      for i in 1 .. c_codelen loop
        l_code := l_code || substr(c_codeset, trunc(dbms_random.value(1, length(c_codeset) + 1)), 1);
      end loop;
      select count(*) into l_n from vw_game where share_code = l_code;
      exit when l_n = 0;
    end loop;
    return l_code;
  end new_share_code;

  function create_game (p_title in varchar2, p_faction_id in number) return varchar2 is
    l_code varchar2(8) := new_share_code;
    l_id   number;
  begin
    insert into vw_game (share_code, host, faction_id, threat_budget, title, status, started_at)
    values (l_code, me, p_faction_id, 0,
            nvl(trim(p_title), 'Game ' || to_char(sysdate, 'DD Mon')), 'LIVE', systimestamp)
    returning game_id into l_id;
    insert into vw_game_player (game_id, username, role) values (l_id, me, 'KNIGHTS');
    log_event(l_id, 'START', display_name(me) || ' started the game.');
    return l_code;
  end create_game;

  procedure join_game (p_game_id in number) is
    l_status vw_game.status%type;
  begin
    select status into l_status from vw_game where game_id = p_game_id;
    if l_status = 'ENDED' then fail('This game has ended.'); end if;
    if is_player(p_game_id) = 'N' then
      insert into vw_game_player (game_id, username, role) values (p_game_id, me, 'KNIGHTS');
      log_event(p_game_id, 'JOIN', display_name(me) || ' joined.');
      touch(p_game_id);
    end if;
  end join_game;

  procedure add_squad (p_game_id in number, p_squad_id in number) is
    l_squad vw_squad%rowtype;
    l_seq   number;
    l_n     number := 0;
  begin
    lock_game(p_game_id);
    join_game(p_game_id);
    select * into l_squad from vw_squad where squad_id = p_squad_id;
    if l_squad.owner <> me then fail('You can only bring your own squads. Copy a shared squad to your squads first.'); end if;
    select nvl(max(seq), 0) into l_seq from vw_game_model where game_id = p_game_id and controller <> 'HORDE';
    for k in (select * from vw_knight_v where squad_id = p_squad_id order by seq, knight_id) loop
      l_seq := l_seq + 10;
      l_n := l_n + 1;
      insert into vw_game_model (game_id, knight_id, controller, label, wounds, wounds_max, ap, seq, squad_name)
      values (p_game_id, k.knight_id, me, k.callsign, k.wounds, k.wounds, k.ap, l_seq, l_squad.name);
    end loop;
    if l_n = 0 then fail('That squad has no knights yet.'); end if;
    log_event(p_game_id, 'SQUAD', display_name(me) || ' brought ' || l_squad.name || ' (' || l_n || ' knights).');
    touch(p_game_id);
  exception when no_data_found then fail('Squad not found.');
  end add_squad;

  procedure join_with_squad (p_game_id in number, p_squad_id in number) is
    l_n number;
  begin
    lock_game(p_game_id);
    join_game(p_game_id);
    select count(*) into l_n from vw_game_model where game_id = p_game_id and controller = me;
    if nvl(p_squad_id, 0) <> 0 and l_n = 0 then
      add_squad(p_game_id, p_squad_id);
    end if;
  end join_with_squad;

  function default_squad return number is
    l number;
  begin
    select max(s.squad_id) keep (dense_rank last order by greatest(s.updated_at,
             (select max(k.updated_at) from vw_knight k where k.squad_id = s.squad_id)))
      into l
      from vw_squad s
     where s.owner = me and exists (select 1 from vw_knight k where k.squad_id = s.squad_id);
    return nvl(l, 0);
  end default_squad;

  procedure add_spawn (p_game_id in number, p_result in varchar2) is
    l_spent  number := 0;
    l_detail varchar2(4000);
    l_seq    number;
  begin
    lock_game(p_game_id);
    assert_player(p_game_id);
    if p_result is null then fail('Generate a spawn first.'); end if;
    select nvl(max(seq), 0) into l_seq from vw_game_model where game_id = p_game_id and controller = 'HORDE';
    for r in (select u.unit_id, u.name, u.wnd, u.ap, u.threat_cost, to_number(regexp_substr(s.column_value, '[^:]+$')) qty
                from table(apex_string.split(p_result, ',')) s
                join vw_unit u on u.unit_id = to_number(regexp_substr(s.column_value, '^[^:]+'))
               order by u.threat_cost desc, u.name) loop
      l_seq := l_seq + 10;
      insert into vw_game_model (game_id, unit_id, controller, label, wounds, wounds_max, ap, models, models_max, seq)
      values (p_game_id, r.unit_id, 'HORDE', r.name, r.wnd, r.wnd, r.ap, r.qty, r.qty, l_seq);
      l_spent := l_spent + r.threat_cost * r.qty;
      l_detail := l_detail || case when l_detail is not null then ', ' end || r.name || case when r.qty > 1 then ' x' || r.qty end;
    end loop;
    update vw_game set threat_budget = nvl(threat_budget, 0) + l_spent where game_id = p_game_id;
    log_event(p_game_id, 'SPAWN', 'Spawned ' || l_spent || ' Threat Cost: ' || l_detail || '.');
  end add_spawn;

  procedure new_round (p_game_id in number, p_from_round in number default null) is
    l_round number;
  begin
    lock_game(p_game_id);
    assert_player(p_game_id);
    select round_no into l_round from vw_game where game_id = p_game_id;
    if p_from_round <> l_round then
      fail('Another player already started round ' || l_round || '.');
    end if;
    snapshot(p_game_id, 'Started round ' || (l_round + 1));
    -- Rulebook 6.5: Downed models that were not stabilized become Casualties at the end of the round.
    for m in (select game_model_id, label from vw_game_model where game_id = p_game_id and state = 'DOWNED') loop
      update vw_game_model set state = 'CASUALTY' where game_model_id = m.game_model_id;
      log_event(p_game_id, 'CASUALTY', m.label || ' was not stabilized and is a casualty.', m.game_model_id);
    end loop;
    update vw_game_model set activation = 'READY', act_ap = null, prompts_done = null
     where game_id = p_game_id and state <> 'CASUALTY';
    update vw_game set round_no = round_no + 1, last_side = null where game_id = p_game_id;
    log_event(p_game_id, 'ROUND', 'Round started.');
    snapshot_done(p_game_id);
  end new_round;

  procedure end_game (p_game_id in number, p_result in varchar2, p_notes in varchar2) is
  begin
    if is_host(p_game_id) = 'N' then fail('Only the host can end the game.'); end if;
    update vw_game set status = 'ENDED', result = p_result, notes = p_notes, ended_at = systimestamp
     where game_id = p_game_id;
    log_event(p_game_id, 'END', 'Game ended: ' || initcap(p_result) || '.');
  end end_game;

  procedure delete_game (p_game_id in number) is
  begin
    if is_host(p_game_id) = 'N' then fail('Only the host can delete the game.'); end if;
    delete from vw_game where game_id = p_game_id;
  end delete_game;

  -- The unit has the HORDE keyword, on its own profile or from its faction.
  function is_horde_unit (p_unit_id number) return boolean is
    l_n number;
  begin
    select count(*) into l_n
      from (select keyword_term_id from vw_unit_keyword where unit_id = p_unit_id
            union
            select fk.keyword_term_id from vw_faction_keyword fk join vw_unit u on u.faction_id = fk.faction_id
             where u.unit_id = p_unit_id) k
      join vw_term t on t.term_id = k.keyword_term_id
     where t.code = 'HORDE';
    return l_n > 0;
  end is_horde_unit;

  function overwatch_gain (p_model_id in number) return number is
    l_knight number;
    l_unit   number;
    l_side   vw_game_model.controller%type;
    l_n      number;
  begin
    select knight_id, unit_id, controller into l_knight, l_unit, l_side from vw_game_model where game_model_id = p_model_id;
    if l_side = 'HORDE' then
      -- Rulebook 13.1: HORDE models cannot take OVERWATCH unless they have WATCHER (old name WATCHFUL).
      if is_horde_unit(l_unit) then
        select count(*) into l_n from vw_unit_trait ut join vw_term w on w.term_id = ut.term_id
         where ut.unit_id = l_unit and w.code = 'WATCHER';
        if l_n = 0 then return 0; end if;
      end if;
      return nvl(setting('UNIT_OVERWATCH_TOKENS'), 1);
    end if;
    -- An item that changes the count says so in its rules text (data, not code).
    select max(to_number(regexp_substr(i.rules_text, '([0-9]+) tokens when it takes the OVERWATCH action', 1, 1, 'i', 1)))
      into l_n
      from vw_knight_item ki join vw_item i on i.item_id = ki.item_id
     where ki.knight_id = l_knight
       and regexp_like(i.rules_text, '[0-9]+ tokens when it takes the OVERWATCH action', 'i');
    return coalesce(l_n, setting('KNIGHT_OVERWATCH_TOKENS'), 2);
  exception when no_data_found then
    return 0;
  end overwatch_gain;

  -- Add (p_delta 1) or remove (-1) one token of a condition on a model.
  procedure add_cond (p_model_id number, p_cond number, p_delta number) is
  begin
    if p_delta > 0 then
      merge into vw_game_model_condition c
      using (select p_model_id game_model_id, p_cond condition_term_id from dual) s
         on (c.game_model_id = s.game_model_id and c.condition_term_id = s.condition_term_id)
       when matched then update set c.tokens = c.tokens + 1
       when not matched then insert (game_model_id, condition_term_id, tokens) values (s.game_model_id, s.condition_term_id, 1);
    else
      update vw_game_model_condition set tokens = tokens - 1
       where game_model_id = p_model_id and condition_term_id = p_cond and tokens > 1;
      if sql%rowcount = 0 then
        delete from vw_game_model_condition where game_model_id = p_model_id and condition_term_id = p_cond;
      end if;
    end if;
  end add_cond;

  -- End of a model's activation (rulebook 10): remove one token of each condition that ticks down then.
  procedure end_tick (p_game_id number, p_model_id number, p_label varchar2) is
    l_list varchar2(400);
  begin
    for c in (select gc.condition_term_id, t.code from vw_game_model_condition gc
                join vw_condition cd on cd.term_id = gc.condition_term_id
                join vw_term t on t.term_id = gc.condition_term_id
               where gc.game_model_id = p_model_id and cd.end_tick = 'Y' order by cd.sort_order) loop
      add_cond(p_model_id, c.condition_term_id, -1);
      l_list := l_list || case when l_list is not null then ', ' end || c.code;
    end loop;
    if l_list is not null then
      log_event(p_game_id, 'CONDITION', p_label || ': one token removed at the end of activation (' || l_list || ').', p_model_id);
    end if;
  end end_tick;

  -- Finish the activation of every model of the game still activating, except p_except.
  procedure finish_others (p_game_id number, p_except number) is
  begin
    for o in (select game_model_id, label from vw_game_model
               where game_id = p_game_id and activation = 'ACTIVE' and game_model_id <> p_except) loop
      update vw_game_model set activation = 'DONE', act_ap = null, prompts_done = null where game_model_id = o.game_model_id;
      log_event(p_game_id, 'DONE', o.label || ' finished its activation.', o.game_model_id);
      end_tick(p_game_id, o.game_model_id, o.label);
    end loop;
  end finish_others;

  -- Roll p_dice d10 against p_tn (rulebook 2.1): below the TN = 1 success, equal = critical (2 successes).
  procedure roll_test (p_dice number, p_tn number, p_successes out number, p_text out varchar2) is
    l_d number;
  begin
    p_successes := 0;
    for i in 1 .. p_dice loop
      l_d := trunc(dbms_random.value(1, 11));
      p_successes := p_successes + case when l_d < p_tn then 1 when l_d = p_tn then 2 else 0 end;
      p_text := p_text || case when i > 1 then ', ' end || l_d;
    end loop;
  end roll_test;

  -- A model's BODY, MIND or WILL: the TN of an attribute test (rulebook 2.2).
  function attr_value (m vw_game_model%rowtype, p_attr varchar2) return number is
    l number;
  begin
    if m.knight_id is not null then
      select max(case p_attr when 'BODY' then bod when 'MIND' then mnd when 'WILL' then wil end)
        into l from vw_knight_v where knight_id = m.knight_id;
      -- BODY +(X) counts for every BODY test. MIND +(X) and WILL +(X) count only for tests made with their item.
      if p_attr = 'BODY' then
        select l + nvl(sum(it.num_value), 0) into l
          from vw_knight_item ki
          join vw_item_trait it on it.item_id = ki.item_id and it.parent_id is null
          join vw_term t on t.term_id = it.term_id and t.code = 'BODY +(X)'
         where ki.knight_id = m.knight_id;
      end if;
    else
      select max(case p_attr when 'BODY' then bod when 'MIND' then mnd when 'WILL' then wil end)
        into l from vw_unit where unit_id = m.unit_id;
    end if;
    return l;
  end attr_value;

  procedure act (p_model_id in number, p_action in varchar2, p_value in number default null, p_cond in number default null) is
    m       vw_game_model%rowtype;
    l_delta number := sign(nvl(p_value, 1));
    l_n     number;
    l_round number;
    l_ap    number;
    -- Activation prompt (PROMPT)
    l_code  vw_term.code%type;
    l_test  vw_condition.activation_test%type;
    l_fail  vw_condition.fail_effect%type;
    l_rem   vw_condition.remove_on%type;
    l_tok   number;
    l_tn    number;
    l_pass  boolean;
    l_rolls varchar2(100);
    l_msg   varchar2(1000);
    -- Rulebook 3.3: unused OVERWATCH tokens are removed at the start of the model's next activation.
    -- This runs when the model activates (ACTIVATE, or DONE without ACTIVATE), and when it takes OVERWATCH.
    procedure expire_overwatch is
    begin
      if m.overwatch_tokens > 0 and nvl(m.ow_round, 0) < l_round then
        log_event(m.game_id, 'OVERWATCH', m.label || ': ' || m.overwatch_tokens || ' unused Overwatch '
                    || case when m.overwatch_tokens = 1 then 'token' else 'tokens' end || ' removed.', p_model_id);
        m.overwatch_tokens := 0;
      end if;
    end expire_overwatch;
  begin
    select game_id into l_n from vw_game_model where game_model_id = p_model_id;
    lock_game(l_n);
    select * into m from vw_game_model where game_model_id = p_model_id for update;
    select round_no into l_round from vw_game where game_id = m.game_id;
    assert_player(m.game_id);
    l_ap := nvl(m.ap, setting('UNIT_DEFAULT_AP'));
    snapshot(m.game_id, case p_action
      when 'WOUND'  then case when l_delta < 0 then 'Wound on ' else 'Healed ' end
      when 'MODELS' then case when l_delta < 0 then 'Removed a model from ' else 'Added a model to ' end
      when 'KILL'   then 'Killed one '
      when 'ACTIVATE' then 'Activated '
      when 'REACT'  then 'Reaction by '
      when 'DONE'   then 'Activation done: '
      when 'RESET'  then 'Set back to Ready: '
      when 'PROMPT' then 'Activation test for '
      when 'OW'     then case when l_delta < 0 then 'Spent Overwatch on ' else 'Overwatch token on ' end
      when 'OWACT'  then 'Overwatch action by '
      when 'COND'   then case when l_delta < 0 then 'Removed a condition from ' else 'Condition on ' end
      when 'REMOVE' then 'Removed '
      else p_action || ' ' end || m.label);

    if p_action = 'WOUND' and m.controller <> 'HORDE' then
      -- Knights: 0 wounds = DOWNED; damage while Downed = CASUALTY; healing a Downed knight is First Aid.
      if l_delta < 0 then
        if m.state = 'ACTIVE' then
          m.wounds := m.wounds - 1;
          if m.wounds = 0 then
            m.state := 'DOWNED';
            log_event(m.game_id, 'DOWNED', m.label || ' is downed.', p_model_id);
          end if;
        elsif m.state = 'DOWNED' then
          m.state := 'CASUALTY';
          log_event(m.game_id, 'CASUALTY', m.label || ' is a casualty.', p_model_id);
        end if;
      else
        if m.state = 'CASUALTY' then
          m.state := 'DOWNED';    -- undo a mistaken tap
          log_event(m.game_id, 'UNDO', m.label || ' is back to downed.', p_model_id);
        elsif m.state = 'DOWNED' then
          m.state := 'ACTIVE';
          m.wounds := 1;
          if m.activation = 'READY' then m.activation := 'SPENT'; end if;  -- rulebook 6.5
          log_event(m.game_id, 'REVIVED', m.label || ' is back up with 1 wound.', p_model_id);
        else
          m.wounds := least(m.wounds + 1, m.wounds_max);
        end if;
      end if;

    elsif p_action = 'WOUND' then
      -- Enemy groups: when the front model runs out of wounds it is slain and the next one steps up.
      if l_delta < 0 and m.state <> 'CASUALTY' then
        m.wounds := m.wounds - 1;
        if m.wounds = 0 then
          m.models := m.models - 1;
          if m.models = 0 then
            m.state := 'CASUALTY';
            log_event(m.game_id, 'SLAIN', m.label || ' slain' || case when m.models_max > 1 then ' (whole group)' end || '.', p_model_id);
          else
            m.wounds := m.wounds_max;
            log_event(m.game_id, 'SLAIN', 'One ' || m.label || ' slain, ' || m.models || ' left.', p_model_id);
          end if;
        end if;
      elsif l_delta > 0 then
        if m.state = 'CASUALTY' then
          m.state := 'ACTIVE'; m.models := 1; m.wounds := 1;
          log_event(m.game_id, 'UNDO', m.label || ' is back.', p_model_id);
        else
          m.wounds := least(m.wounds + 1, m.wounds_max);
        end if;
      end if;

    elsif p_action = 'MODELS' and m.controller = 'HORDE' then
      if l_delta < 0 and m.state <> 'CASUALTY' then
        m.models := m.models - 1;
        if m.models = 0 then m.state := 'CASUALTY'; m.wounds := 0; end if;
        log_event(m.game_id, 'SLAIN', case when m.models = 0 then 'Last ' || m.label || ' slain.'
                                           else 'One ' || m.label || ' slain, ' || m.models || ' left.' end, p_model_id);
      elsif l_delta > 0 and m.models < m.models_max then
        if m.state = 'CASUALTY' then m.state := 'ACTIVE'; m.wounds := m.wounds_max; end if;
        m.models := m.models + 1;
      end if;

    elsif p_action = 'KILL' and m.controller = 'HORDE' then
      -- One tap kills the front model, however many wounds it had left; the next one steps up.
      if m.state <> 'CASUALTY' then
        m.models := m.models - 1;
        if m.models = 0 then
          m.state := 'CASUALTY'; m.wounds := 0;
          log_event(m.game_id, 'SLAIN', case when m.models_max > 1 then 'Last ' end || m.label || ' slain.', p_model_id);
        else
          m.wounds := m.wounds_max;
          log_event(m.game_id, 'SLAIN', 'One ' || m.label || ' slain, ' || m.models || ' left.', p_model_id);
        end if;
      end if;

    elsif p_action = 'ACTIVATE' then
      -- Rulebook 0 and 3.1: one model activates at a time and spends its AP; a SPENT model has 1 AP less.
      if m.state <> 'ACTIVE' then
        fail(m.label || ' is ' || lower(m.state) || ', so it cannot activate.');
      elsif m.activation not in ('READY', 'SPENT') then
        fail(m.label || ' has already activated this round.');
      end if;
      finish_others(m.game_id, p_model_id);
      expire_overwatch;
      m.act_ap := greatest(l_ap - case when m.activation = 'SPENT' then 1 else 0 end, 0);
      m.activation := 'ACTIVE';
      m.prompts_done := null;
      update vw_game set last_side = case when m.controller <> 'HORDE' then 'KNIGHTS' else 'HORDE' end
       where game_id = m.game_id;
      log_event(m.game_id, 'ACTIVATE', m.label || ' activates (' || m.act_ap || ' AP).', p_model_id);

    elsif p_action = 'REACT' then
      -- Rulebook 7.2: a model with an OVERWATCH token must spend it; otherwise a READY model becomes SPENT.
      -- A reaction against a STRIKE is free and is not tapped.
      if m.state <> 'ACTIVE' then
        fail(m.label || ' is ' || lower(m.state) || ', so it cannot react.');
      elsif m.overwatch_tokens > 0 then
        m.overwatch_tokens := m.overwatch_tokens - 1;
        log_event(m.game_id, 'REACT', m.label || ' reacts: 1 Overwatch token spent (' || m.overwatch_tokens || ' left).', p_model_id);
      elsif m.unit_id is not null and is_horde_unit(m.unit_id) then
        fail(m.label || ' is a HORDE model: it reacts only against a STRIKE (free, no tap needed) or with an Overwatch token.');
      elsif m.activation = 'READY' then
        m.activation := 'SPENT';
        log_event(m.game_id, 'REACT', m.label || ' reacts: Ready becomes Spent (1 AP less in its activation).', p_model_id);
      else
        fail(m.label || ' cannot react: it is not Ready and has no Overwatch tokens.');
      end if;

    elsif p_action = 'DONE' then
      if m.activation = 'DONE' then
        fail(m.label || ' has already activated this round.');
      elsif m.activation in ('READY', 'SPENT') then
        -- Done without an Activate tap: the activation happened at the table.
        finish_others(m.game_id, p_model_id);
        expire_overwatch;
        update vw_game set last_side = case when m.controller <> 'HORDE' then 'KNIGHTS' else 'HORDE' end
         where game_id = m.game_id;
      end if;
      m.activation := 'DONE';
      m.act_ap := null;
      m.prompts_done := null;
      log_event(m.game_id, 'DONE', m.label || ' finished its activation.', p_model_id);
      end_tick(m.game_id, p_model_id, m.label);

    elsif p_action = 'RESET' then
      m.activation := 'READY';
      m.act_ap := null;
      m.prompts_done := null;
      log_event(m.game_id, 'RESET', m.label || ' set back to Ready.', p_model_id);

    elsif p_action = 'PROMPT' then
      -- Activation tests (rulebook 10): BURNED (BODY), TARGETED, HACKED, JAMMED (MIND).
      if m.activation <> 'ACTIVE' then
        fail('Make activation tests when ' || m.label || ' activates.');
      end if;
      select max(code) into l_code from vw_term where term_id = p_cond;
      if instr(nvl(m.prompts_done, ','), ',' || l_code || ',') > 0 then
        fail('The ' || l_code || ' test is already done for this activation.');
      end if;
      begin
        select t.code, cd.activation_test, cd.fail_effect, cd.remove_on, gc.tokens
          into l_code, l_test, l_fail, l_rem, l_tok
          from vw_game_model_condition gc
          join vw_condition cd on cd.term_id = gc.condition_term_id
          join vw_term t on t.term_id = gc.condition_term_id
         where gc.game_model_id = p_model_id and gc.condition_term_id = p_cond and cd.activation_test is not null;
      exception when no_data_found then
        fail(m.label || ' has no token for that test.');
      end;
      if p_value = 2 then
        l_tn := attr_value(m, l_test);
        if l_tn is null then
          fail(m.label || ' has no ' || l_test || ' value here (deleted from its squad?). Roll at the table, then tap Passed or Failed.');
        end if;
        roll_test(4, l_tn, l_n, l_rolls);
        l_pass := l_n >= 1;
        l_msg := m.label || ': ' || l_test || ' test for ' || l_code || ', rolled ' || l_rolls || ' vs TN ' || l_tn || ': '
              || l_n || case when l_n = 1 then ' success' else ' successes' end || ', ';
      else
        l_pass := p_value = 1;
        l_msg := m.label || ': ' || l_test || ' test for ' || l_code || ' ';
      end if;
      l_msg := l_msg || case when l_pass then 'passed' else 'failed' end;
      if not l_pass and l_fail = 'WOUNDS' then
        -- 1 wound per token, ignores ARM.
        l_msg := l_msg || ': ' || l_tok || case when l_tok = 1 then ' wound' else ' wounds' end || ' (ignores ARM)';
        if m.controller <> 'HORDE' then
          m.wounds := greatest(m.wounds - l_tok, 0);
          if m.wounds = 0 then
            m.state := 'DOWNED';
            l_msg := l_msg || ', downed';
          end if;
        else
          m.wounds := m.wounds - l_tok;
          if m.wounds <= 0 then
            m.models := m.models - 1;
            if m.models = 0 then
              m.state := 'CASUALTY'; m.wounds := 0;
              l_msg := l_msg || ', slain';
            else
              m.wounds := m.wounds_max;
              l_msg := l_msg || ', one slain (' || m.models || ' left)';
            end if;
          end if;
        end if;
      elsif not l_pass and l_fail is not null then
        for f in (select t.term_id, t.code from table(apex_string.split(l_fail, ',')) x
                    join vw_term t on t.code = x.column_value and t.term_type = 'CONDITION') loop
          add_cond(p_model_id, f.term_id, 1);
        end loop;
        l_msg := l_msg || ': now ' || replace(l_fail, ',', ' and ');
      end if;
      if l_pass or l_rem = 'EITHER' then
        add_cond(p_model_id, p_cond, -1);
        l_msg := l_msg || '; 1 ' || l_code || ' token removed';
      end if;
      m.prompts_done := nvl(m.prompts_done, ',') || l_code || ',';
      log_event(m.game_id, 'TEST', l_msg || '.', p_model_id);

    elsif p_action = 'OW' then
      m.overwatch_tokens := greatest(0, m.overwatch_tokens + l_delta);
      if l_delta > 0 then m.ow_round := l_round; end if;

    elsif p_action = 'OWACT' then
      -- The OVERWATCH action: a Knight places 2 tokens (3 with Order of the Vigilant), any other model 1.
      l_n := overwatch_gain(p_model_id);
      if l_n = 0 then
        fail(m.label || ' is a HORDE model without WATCHER, so it cannot take Overwatch.');
      end if;
      expire_overwatch;
      m.overwatch_tokens := m.overwatch_tokens + l_n;
      m.ow_round := l_round;
      log_event(m.game_id, 'OVERWATCH', m.label || ' takes Overwatch: +' || l_n || case when l_n = 1 then ' token' else ' tokens' end
                  || ' (' || m.overwatch_tokens || ' held).', p_model_id);

    elsif p_action = 'COND' then
      add_cond(p_model_id, p_cond, l_delta);

    elsif p_action = 'REMOVE' then
      log_event(m.game_id, 'REMOVED', m.label || ' removed from the board.', null);
      delete from vw_game_model where game_model_id = p_model_id;
      touch(m.game_id);
      snapshot_done(m.game_id);
      return;

    else
      fail('Unknown action ' || p_action);
    end if;

    -- A model downed or slain during its activation stops activating.
    if m.state <> 'ACTIVE' and m.activation = 'ACTIVE' then
      m.activation := 'DONE'; m.act_ap := null; m.prompts_done := null;
    end if;
    update vw_game_model
       set wounds = m.wounds, state = m.state, activation = m.activation, models = m.models,
           overwatch_tokens = m.overwatch_tokens, ow_round = m.ow_round, act_ap = m.act_ap, prompts_done = m.prompts_done
     where game_model_id = p_model_id;
    touch(m.game_id);
    snapshot_done(m.game_id);
  exception when no_data_found then fail('That model is no longer on the board.');
  end act;

  procedure undo (p_undo_id in number) is
    u        vw_game_undo%rowtype;
    l_ver    number;
    l_status vw_game.status%type;
  begin
    begin
      select * into u from vw_game_undo where undo_id = p_undo_id;
    exception when no_data_found then
      fail('Nothing to undo: it was already undone, or the board has moved on.');
    end;
    select row_version, status into l_ver, l_status from vw_game where game_id = u.game_id for update;
    assert_player(u.game_id);
    if u.username <> me then fail('Only the player who made that change can undo it.'); end if;
    if u.created_at < systimestamp - interval '2' minute then fail('Too late to undo. Fix it by hand.'); end if;
    if u.version_after is null or u.version_after <> l_ver then
      fail('Someone changed the board since, so it can''t be undone. Fix it by hand.');
    end if;

    -- Models: delete any that did not exist before, put the rest back as they were.
    delete from vw_game_model
     where game_id = u.game_id
       and game_model_id not in (select id from json_table(u.snapshot, '$.models[*]' columns (id number path '$.id')));
    for r in (select * from json_table(u.snapshot, '$.models[*]' columns (
                id number path '$.id', knight number path '$.knight', unit number path '$.unit',
                controller varchar2(255) path '$.controller', label varchar2(100) path '$.label',
                wounds number path '$.wounds', wounds_max number path '$.wounds_max',
                activation varchar2(6) path '$.activation', ow number path '$.ow', owr number path '$.owr', state varchar2(10) path '$.state',
                weapon number path '$.weapon', swaps number path '$.swaps', seq number path '$.seq',
                models number path '$.models', models_max number path '$.models_max', ap number path '$.ap',
                squad varchar2(100) path '$.squad', aap number path '$.aap', pd varchar2(400) path '$.pd'))) loop
      update vw_game_model
         set wounds = r.wounds, activation = r.activation, overwatch_tokens = r.ow, ow_round = r.owr, state = r.state,
             models = r.models, current_weapon_item_id = r.weapon, swaps_used = r.swaps, act_ap = r.aap, prompts_done = r.pd
       where game_model_id = r.id;
      if sql%rowcount = 0 then
        insert into vw_game_model (game_model_id, game_id, knight_id, unit_id, controller, label, wounds, wounds_max,
                                   activation, overwatch_tokens, ow_round, state, current_weapon_item_id, swaps_used, seq,
                                   models, models_max, ap, squad_name, act_ap, prompts_done)
        values (r.id, u.game_id, r.knight, r.unit, r.controller, r.label, r.wounds, r.wounds_max,
                r.activation, r.ow, r.owr, r.state, r.weapon, r.swaps, r.seq, r.models, r.models_max, r.ap, r.squad,
                r.aap, r.pd);
      end if;
    end loop;

    -- Smoke templates
    delete from vw_game_smoke where game_id = u.game_id;
    insert into vw_game_smoke (smoke_id, game_id, label, tn, placed_round, checked_round)
    select j.id, u.game_id, j.label, j.tn, j.pr, j.cr
      from json_table(u.snapshot, '$.smokes[*]' columns (id number path '$.id', label varchar2(60) path '$.label',
             tn number path '$.tn', pr number path '$.pr', cr number path '$.cr')) j;

    -- Conditions
    delete from vw_game_model_condition
     where game_model_id in (select game_model_id from vw_game_model where game_id = u.game_id);
    insert into vw_game_model_condition (game_model_id, condition_term_id, tokens)
    select j.id, j.t, j.n
      from json_table(u.snapshot, '$.models[*]' columns (
             id number path '$.id',
             nested path '$.conds[*]' columns (t number path '$.t', n number path '$.n'))) j
     where j.t is not null;

    update vw_game g
       set round_no = json_value(u.snapshot, '$.round' returning number),
           threat_budget = json_value(u.snapshot, '$.budget' returning number),
           first_side = nvl(json_value(u.snapshot, '$.first'), 'KNIGHTS'),
           last_side = json_value(u.snapshot, '$.last')
     where g.game_id = u.game_id;
    delete from vw_game_event where game_id = u.game_id and event_id > u.event_mark;
    log_event(u.game_id, 'UNDO', 'Undone: ' || u.label || '.');
    delete from vw_game_undo where undo_id = u.undo_id;
    touch(u.game_id);
  end undo;

  procedure game_act (p_game_id in number, p_action in varchar2, p_value in number default null, p_id in number default null) is
    g      vw_game%rowtype;
    sm     vw_game_smoke%rowtype;
    l_roll number;
    l_lbl  varchar2(60);
  begin
    select * into g from vw_game where game_id = p_game_id for update;
    assert_player(p_game_id);
    if g.status = 'ENDED' then fail('This game has ended.'); end if;
    if p_action in ('SMOKE_ROLL', 'SMOKE_KEEP', 'SMOKE_GONE') then
      begin
        select * into sm from vw_game_smoke where smoke_id = p_id and game_id = p_game_id;
      exception when no_data_found then
        fail('That smoke is no longer on the table.');
      end;
    end if;
    snapshot(p_game_id, case p_action
      when 'FIRST'      then 'Changed who goes first'
      when 'SMOKE_ADD'  then 'Placed smoke'
      when 'SMOKE_ROLL' then 'Rolled for ' || sm.label
      when 'SMOKE_KEEP' then sm.label || ' stays'
      when 'SMOKE_GONE' then 'Removed ' || sm.label
      else p_action end);

    if p_action = 'FIRST' then
      if g.last_side is not null then fail('A model has already activated this round.'); end if;
      update vw_game set first_side = case first_side when 'KNIGHTS' then 'HORDE' else 'KNIGHTS' end
       where game_id = p_game_id;
      log_event(p_game_id, 'FIRST', case g.first_side when 'KNIGHTS' then 'The Horde goes' else 'The Knights go' end
                  || ' first this round.');

    elsif p_action = 'SMOKE_ADD' then
      -- Labels A, B, C...: the first letter not in use on this table.
      select min(l.c) into l_lbl
        from (select chr(64 + level) c from dual connect by level <= 26) l
       where not exists (select 1 from vw_game_smoke s where s.game_id = p_game_id and s.label = 'Smoke ' || l.c);
      insert into vw_game_smoke (game_id, label, tn, placed_round, checked_round)
      values (p_game_id, 'Smoke ' || nvl(l_lbl, 'Z'), least(greatest(nvl(p_value, 7), 1), 10), g.round_no, g.round_no);
      log_event(p_game_id, 'SMOKE', 'Smoke ' || nvl(l_lbl, 'Z') || ' placed (SMOKE ' || least(greatest(nvl(p_value, 7), 1), 10) || ').');

    elsif p_action in ('SMOKE_ROLL', 'SMOKE_KEEP') then
      -- Rulebook 4.5: at the start of the round, 1d10 equal to or less than the current TN = the smoke stays,
      -- and its TN drops by 1. Otherwise remove it.
      if nvl(sm.checked_round, 0) >= g.round_no then fail(sm.label || ' was already checked this round.'); end if;
      if p_action = 'SMOKE_ROLL' then
        l_roll := trunc(dbms_random.value(1, 11));
      end if;
      if p_action = 'SMOKE_KEEP' or l_roll <= sm.tn then
        update vw_game_smoke set tn = greatest(tn - 1, 0), checked_round = g.round_no where smoke_id = sm.smoke_id;
        log_event(p_game_id, 'SMOKE', sm.label || case when l_roll is not null then ': rolled ' || l_roll || ' vs TN ' || sm.tn end
                    || ', stays (TN now ' || greatest(sm.tn - 1, 0) || ').');
      else
        delete from vw_game_smoke where smoke_id = sm.smoke_id;
        log_event(p_game_id, 'SMOKE', sm.label || ': rolled ' || l_roll || ' vs TN ' || sm.tn || ', removed.');
      end if;

    elsif p_action = 'SMOKE_GONE' then
      delete from vw_game_smoke where smoke_id = sm.smoke_id;
      log_event(p_game_id, 'SMOKE', sm.label || ' removed.');

    else
      fail('Unknown action ' || p_action);
    end if;
    touch(p_game_id);
    snapshot_done(p_game_id);
  exception when no_data_found then fail('No game matches that code. It may have been deleted.');
  end game_act;

  ------------------------------------------------------------------------------
  -- Board HTML
  ------------------------------------------------------------------------------
  -- A tap on a model (data-act). p_id: the model, for a button outside its card (the turn tracker).
  function btn (p_act varchar2, p_val number, p_label varchar2, p_title varchar2, p_cond number default null,
                p_class varchar2 default null, p_id number default null) return varchar2 is
  begin
    return '<button type="button" class="vw-b' || case when p_class is not null then ' ' || p_class end
        || '" data-act="' || p_act || '"' || case when p_val is not null then ' data-val="' || p_val || '"' end
        || case when p_cond is not null then ' data-cond="' || p_cond || '"' end
        || case when p_id is not null then ' data-id="' || p_id || '"' end
        || ' title="' || p_title || '" aria-label="' || p_title || '">' || p_label || '</button>';
  end btn;

  -- A tap on the game (data-gact): first side, smoke.
  function gbtn (p_act varchar2, p_label varchar2, p_title varchar2, p_id number default null,
                 p_class varchar2 default null) return varchar2 is
  begin
    return '<button type="button" class="vw-b' || case when p_class is not null then ' ' || p_class end
        || '" data-gact="' || p_act || '"' || case when p_id is not null then ' data-id="' || p_id || '"' end
        || ' title="' || p_title || '" aria-label="' || p_title || '">' || p_label || '</button>';
  end gbtn;

  -- What a failed activation test does, in words.
  function fail_text (p_effect varchar2, p_tokens number) return varchar2 is
  begin
    return case when p_effect = 'WOUNDS' then p_tokens || case when p_tokens = 1 then ' wound' else ' wounds' end || ', ignores ARM'
                when p_effect is not null then 'it becomes ' || replace(p_effect, ',', ' and ')
                else 'the token stays' end;
  end fail_text;

  -- The model activating now: its activation tests and the rules of the conditions it has.
  function prompts_html (m vw_game_model%rowtype, p_edit boolean) return varchar2 is
    l    varchar2(32767);
    l_tn number;
  begin
    for c in (select cd.term_id, t.code, t.definition, gc.tokens, cd.activation_test, cd.fail_effect, cd.remove_on, cd.end_tick
                from vw_game_model_condition gc
                join vw_condition cd on cd.term_id = gc.condition_term_id
                join vw_term t on t.term_id = gc.condition_term_id
               where gc.game_model_id = m.game_model_id order by cd.sort_order) loop
      if c.activation_test is not null then
        if instr(nvl(m.prompts_done, ','), ',' || c.code || ',') > 0 then
          l := l || '<li class="vw-prompt is-done">' || vw_fmt.chip(c.code) || ' ' || initcap(c.activation_test) || ' test done.</li>';
        else
          l_tn := attr_value(m, c.activation_test);
          l := l || '<li class="vw-prompt">' || vw_fmt.chip(c.code, c.code || case when c.tokens > 1 then ' x' || c.tokens end)
            || ' <b>' || c.activation_test || ' test, TN ' || nvl(to_char(l_tn), '?') || '.</b> Fail: '
            || fail_text(c.fail_effect, c.tokens) || '. Remove 1 token '
            || case c.remove_on when 'EITHER' then 'either way.' else 'if it passes.' end
            || case when p_edit then '<span class="vw-pbtns">'
                 || btn('PROMPT', 2, 'Roll 4d10', 'Roll the ' || c.activation_test || ' test here', c.term_id, 'vw-roll')
                 || btn('PROMPT', 1, 'Passed', 'You rolled it: the test passed', c.term_id)
                 || btn('PROMPT', 0, 'Failed', 'You rolled it: the test failed', c.term_id, 'vw-neg') || '</span>' end
            || '</li>';
        end if;
      else
        l := l || '<li>' || vw_fmt.chip(c.code) || ' ' || vw_fmt.esc(dbms_lob.substr(c.definition, 600, 1))
          || case when c.end_tick = 'Y' then ' <i>Remove 1 token at Done.</i>' end || '</li>';
      end if;
    end loop;
    return case when l is not null then '<ul class="vw-prompts">' || l || '</ul>' end;
  end prompts_html;

  -- Powers panel: what this model can channel now, so nobody has to leave the board to look it up. A model can channel a
  -- power when its CHANNEL (X) attribute is one the power allows for its side (vw_power_access). Then the things that
  -- change how it channels or that it commands: DAMPENER, IMBUED, INSPIRING (X) and AURA (X), from its class, unit or gear.
  -- p_label returns the button text, with the channeling TN. Null when the model has none of these.
  function powers_html (m vw_game_model%rowtype, p_label out varchar2) return clob is
    l       clob;
    l_class number;
    l_fac   number;
    l_tn    number;
    l_tns   varchar2(200);
    l_n     number;
  begin
    if m.knight_id is not null then
      select max(class_id) into l_class from vw_knight where knight_id = m.knight_id;
      l_fac := vw_catalog.faction_id('VOIDWATCH');
    elsif m.unit_id is not null then
      select max(faction_id) into l_fac from vw_unit where unit_id = m.unit_id;
    end if;

    for a in (select distinct t.ref_attribute_code code, at.name, at.sort_order
                from vw_trait_base_v t
                join vw_term tm on tm.term_id = t.term_id and tm.code = 'CHANNEL (X)'
                join vw_attribute at on at.attribute_code = t.ref_attribute_code
               where t.parent_id is null
                 and (   (t.owner_type = 'CLASS' and t.owner_id = l_class)
                      or (t.owner_type = 'UNIT' and t.owner_id = m.unit_id)
                      or (t.owner_type = 'ITEM' and t.owner_id in (select item_id from vw_knight_item where knight_id = m.knight_id)))
               order by at.sort_order) loop
      l_tn := attr_value(m, a.name);
      l_tns := l_tns || case when l_tns is not null then ', ' end || a.name || ' ' || nvl(to_char(l_tn), '?');
      l := l || ('<p class="vw-pw-tn"><b>' || a.name || ' ' || nvl(to_char(l_tn), '?') || '</b> <span class="vw-sub">'
        || vw_fmt.chip('CHANNEL') || ' 1 AP: roll 4d10. Under ' || nvl(to_char(l_tn), '?') || ' = 1 success, exactly '
        || nvl(to_char(l_tn), '?') || ' = 2. Reach the ' || vw_fmt.chip('STRAIN (X)', 'STRAIN') || '.</span></p><ul class="vw-pw">');
      for p in (select pw.name, pw.strain, pw.sustain, pw.description
                  from vw_power pw
                  join vw_power_access pa on pa.power_id = pw.power_id
                 where pa.faction_id = l_fac and pa.attribute_code = a.code and pw.status = 'ACTIVE'
                 order by pw.strain nulls first, pw.name) loop
        l := l || ('<li><b>' || vw_fmt.esc(p.name) || '</b> <span class="vw-pw-s">Strain ' || nvl(to_char(p.strain), '-') || '</span>'
          || case when p.sustain = 'Y' then ' ' || vw_fmt.chip('SUSTAIN') end
          || '<div class="vw-rtext">' || vw_fmt.esc(p.description) || '</div></li>');
      end loop;
      l := l || '</ul>';
    end loop;
    if l_tns is not null then
      select count(*) into l_n from vw_game_model_condition gc join vw_term t on t.term_id = gc.condition_term_id
       where gc.game_model_id = m.game_model_id and t.code = 'STUNNED';
      if l_n > 0 then
        l := '<p class="vw-pw-stop">' || vw_fmt.chip('STUNNED') || ' Cannot channel during its activation.</p>' || l;
      end if;
    end if;

    l_n := 0;
    for t in (select tv.code, tv.label, tv.definition,
                     case when tv.owner_type = 'ITEM' then (select i.name from vw_item i where i.item_id = tv.owner_id) end item_name
                from vw_trait_v tv
               where tv.parent_id is null
                 and tv.code in ('DAMPENER', 'IMBUED', 'INSPIRING (X)', 'AURA (X)')
                 and (   (tv.owner_type = 'CLASS' and tv.owner_id = l_class)
                      or (tv.owner_type = 'UNIT' and tv.owner_id = m.unit_id)
                      or (tv.owner_type = 'ITEM' and tv.owner_id in (select item_id from vw_knight_item where knight_id = m.knight_id)))
               order by tv.code, 4) loop
      l_n := l_n + 1;
      l := l || (case when l_n = 1 then '<ul class="vw-pw">' end || '<li>' || vw_fmt.chip(t.code, t.label)
        || case when t.item_name is not null then ' <span class="vw-sub">' || vw_fmt.esc(t.item_name) || '</span>' end
        || '<div class="vw-rtext">' || vw_fmt.esc(dbms_lob.substr(t.definition, 1000, 1)) || '</div></li>');
    end loop;
    if l_n > 0 then l := l || '</ul>'; end if;

    p_label := case when l_tns is not null then 'Powers &middot; ' || l_tns when l_n > 0 then 'Auras and effects' end;
    return l;
  end powers_html;

  function model_card (m vw_game_model%rowtype, p_edit boolean) return clob is
    l      clob;
    l_owg  number := case when p_edit then overwatch_gain(m.game_model_id) end;  -- 0: cannot take Overwatch
    l_ap   number := nvl(m.ap, setting('UNIT_DEFAULT_AP'));
    l_chips varchar2(4000);
    l_tag  varchar2(400);
    l_act  varchar2(200);
    l_cost number;
    l_horde boolean;
    l_powers clob;
    l_pw_label varchar2(200);
  begin
    if m.unit_id is not null then
      select max(threat_cost) into l_cost from vw_unit where unit_id = m.unit_id;
    end if;
    for c in (select t.code, gc.tokens from vw_game_model_condition gc
                join vw_condition cd on cd.term_id = gc.condition_term_id
                join vw_term t on t.term_id = gc.condition_term_id
               where gc.game_model_id = m.game_model_id order by cd.sort_order) loop
      l_chips := l_chips || vw_fmt.chip(c.code, c.code || case when c.tokens > 1 then ' x' || c.tokens end) || ' ';
    end loop;
    if m.controller <> 'HORDE' then
      l_tag := vw_fmt.esc(m.squad_name) || ' &middot; ' || vw_fmt.esc(display_name(m.controller));
    else
      l_tag := 'Threat Cost ' || l_cost || case when m.models_max > 1 then ' &middot; group of ' || m.models_max end;
    end if;
    l_act := case m.activation when 'READY' then 'Ready &middot; ' || l_ap || ' AP'
                               when 'SPENT' then 'Spent &middot; ' || greatest(l_ap - 1, 0) || ' AP'
                               when 'ACTIVE' then 'Activating &middot; ' || m.act_ap || ' AP'
                               else 'Done' end;
    l_horde := m.unit_id is not null and is_horde_unit(m.unit_id);

    l := '<article class="vw-gm vw-st-' || lower(m.state)
      || case when m.activation = 'ACTIVE' and m.state = 'ACTIVE' then ' is-active' end
      || '" data-id="' || m.game_model_id || '">'
      || '<header><h3>' || vw_fmt.esc(m.label)
      || case when m.models_max > 1 and m.state <> 'CASUALTY' then ' <span class="vw-qty">&times;' || m.models || '</span>' end
      || '</h3><span class="vw-sub">' || l_tag || '</span>'
      || case m.state when 'DOWNED' then '<span class="vw-flag">Downed</span>'
                      when 'CASUALTY' then case when m.controller <> 'HORDE' then '<span class="vw-flag vw-kia" title="Killed in action: a CASUALTY, out of this game">KIA</span>'
                                                 else '<span class="vw-flag">Slain</span>' end end
      || '</header>';

    -- Wounds (and models, for groups)
    l := l || ('<div class="vw-row"><span class="vw-ctr"><span class="vw-lbl">Wounds</span>'
      || case when p_edit then btn('WOUND', -1, '&minus;', 'Take a wound', p_class => 'vw-neg') end
      || '<b class="vw-num">' || m.wounds || '/' || m.wounds_max || '</b>'
      || case when p_edit then btn('WOUND', 1, '+', 'Heal a wound') end || '</span>'
      || case when p_edit and m.controller = 'HORDE' and m.state <> 'CASUALTY'
              then btn('KILL', null, 'Kill', 'Kill one ' || vw_fmt.esc(m.label) || ' (any wounds left)', p_class => 'vw-kill') end);
    if m.models_max > 1 then
      l := l || ('<span class="vw-ctr"><span class="vw-lbl">Models</span>'
        || case when p_edit then btn('MODELS', -1, '&minus;', 'Remove a model', p_class => 'vw-neg') end
        || '<b class="vw-num">' || m.models || '/' || m.models_max || '</b>'
        || case when p_edit then btn('MODELS', 1, '+', 'Add a model back') end || '</span>');
    end if;
    l := l || ('</div>');

    if m.state = 'ACTIVE' then
      -- Activation: Activate / Done, React, and a correction back to Ready.
      l := l || ('<div class="vw-row"><span class="vw-act vw-act-' || lower(m.activation) || '">' || l_act || '</span>'
        || case when p_edit and m.activation in ('READY', 'SPENT') then
                  btn('ACTIVATE', null, 'Activate', 'Start this model''s activation', p_class => 'vw-go')
                when p_edit and m.activation = 'ACTIVE' then
                  btn('DONE', null, 'Done', 'End the activation (PINNED, STUNNED and BLIND lose 1 token)', p_class => 'vw-go')
           end
        || case when p_edit and m.activation <> 'ACTIVE' and m.overwatch_tokens > 0 then
                  btn('REACT', null, 'React', 'React: spend 1 Overwatch token. (A reaction against a STRIKE is free: no tap.)')
                when p_edit and m.activation = 'READY' and not l_horde then
                  btn('REACT', null, 'React', 'React: Ready becomes Spent, 1 AP less in its activation. (A reaction against a STRIKE is free: no tap.)')
           end
        || case when p_edit and m.activation <> 'READY' then
                  btn('RESET', null, '&#8634;', 'Set back to Ready (to fix a mistake)', p_class => 'vw-reset')
           end
        || '</div>');
    elsif m.state = 'DOWNED' then
      l := l || ('<p class="vw-hint">Downed: cannot activate or react. First Aid (heal) brings it back with 1 wound.</p>');
    end if;

    if m.state <> 'CASUALTY' then
      l := l || ('<div class="vw-row">'
        || '<span class="vw-ctr"><span class="vw-lbl">' || vw_fmt.chip('OVERWATCH') || '</span>'
        || case when p_edit then btn('OW', -1, '&minus;', 'Remove an Overwatch token (to fix a mistake)', p_class => 'vw-neg') end
        || '<b class="vw-num">' || m.overwatch_tokens || '</b>'
        || case when p_edit then btn('OW', 1, '+', 'Gain one Overwatch token (for example a free token in PvP)') end
        || '</span>'
        || case when p_edit and l_owg > 0 then btn('OWACT', null, 'Overwatch +' || l_owg,
                  'Take the OVERWATCH action: place ' || l_owg || ' token(s)', p_class => 'vw-owact') end
        || '</div>');
    end if;

    if m.activation = 'ACTIVE' and m.state = 'ACTIVE' then
      l := l || (prompts_html(m, p_edit));
    elsif l_chips is not null then
      l := l || ('<div class="vw-chips">' || l_chips || '</div>');
    end if;

    if m.state <> 'CASUALTY' then
      l_powers := powers_html(m, l_pw_label);
    end if;
    l := l || ('<div class="vw-row vw-tools">'
      || case when l_pw_label is not null then '<button type="button" class="vw-b vw-tog vw-pwb" data-toggle="powers">' || l_pw_label || '</button>' end
      || case when p_edit and m.state <> 'CASUALTY' then '<button type="button" class="vw-b vw-tog" data-toggle="cond">Conditions</button>' end
      || '<button type="button" class="vw-b vw-tog" data-toggle="profile">Profile</button>'
      || case when p_edit and m.state = 'CASUALTY' then btn('REMOVE', null, 'Remove', 'Remove from the board') end
      || '</div>');

    if p_edit and m.state <> 'CASUALTY' then
      l := l || ('<div class="vw-panel" data-panel="cond">');
      for c in (select cd.term_id, t.code, nvl(gc.tokens, 0) tokens
                  from vw_condition cd
                  join vw_term t on t.term_id = cd.term_id
                  left join vw_game_model_condition gc on gc.condition_term_id = cd.term_id and gc.game_model_id = m.game_model_id
                 where cd.track_in_play = 'Y' and t.status = 'ACTIVE'
                 order by cd.sort_order) loop
        l := l || ('<div class="vw-crow">' || vw_fmt.chip(c.code)
          || '<span>' || btn('COND', -1, '&minus;', 'Remove a ' || c.code || ' token', c.term_id, 'vw-neg')
          || '<b class="vw-num">' || c.tokens || '</b>'
          || btn('COND', 1, '+', 'Add a ' || c.code || ' token', c.term_id) || '</span></div>');
      end loop;
      l := l || ('</div>');
    end if;

    if l_pw_label is not null then
      l := l || '<div class="vw-panel" data-panel="powers">' || l_powers || '</div>';
    end if;

    l := l || ('<div class="vw-panel" data-panel="profile">');
    if m.knight_id is not null then
      l := l || (vw_squad_api.knight_card_html(m.knight_id));
    elsif m.unit_id is not null then
      l := l || (unit_card(m.unit_id, 1));
    end if;
    l := l || ('</div></article>');
    return l;
  end model_card;

  -- Turn and round tracker, above the models: smoke rolls at the start of the round, the model activating now,
  -- whose activation is next (rulebook 0 and 13.2), and the end-of-round checklist.
  function round_html (g vw_game%rowtype, p_edit boolean, p_k_left number, p_h_left number,
                       p_k_all number, p_h_all number) return clob is
    l        clob;
    l_next   varchar2(7);
    l_top    number;
    l_n      number;
    l_names  varchar2(4000);
    l_smoke  varchar2(32767);
    l_check  varchar2(32767);
    l_side   varchar2(20);
    function side_name (p varchar2) return varchar2 is
    begin
      return case p when 'KNIGHTS' then 'Knights' else 'Horde' end;
    end side_name;
  begin
    -- Smoke: the start-of-round rolls first, then the templates on the table.
    for s in (select * from vw_game_smoke where game_id = g.game_id order by label) loop
      if nvl(s.checked_round, 0) < g.round_no then
        l_check := l_check || '<li>' || vw_fmt.esc(s.label) || ': roll 1d10, it stays on <b>' || s.tn || ' or less</b>.'
          || case when p_edit then '<span class="vw-pbtns">'
               || gbtn('SMOKE_ROLL', 'Roll d10', 'Roll for ' || s.label || ' here', s.smoke_id, 'vw-roll')
               || gbtn('SMOKE_KEEP', 'Stays', 'You rolled it: ' || s.label || ' stays, its TN drops by 1', s.smoke_id)
               || gbtn('SMOKE_GONE', 'Gone', 'You rolled it: remove ' || s.label, s.smoke_id, 'vw-neg') || '</span>' end
          || '</li>';
      else
        l_smoke := l_smoke || '<span class="vw-smk">' || vw_fmt.esc(s.label) || ' <b>TN ' || s.tn || '</b>'
          || case when p_edit then gbtn('SMOKE_GONE', '&times;', 'Remove ' || s.label, s.smoke_id, 'vw-neg vw-x') end
          || '</span>';
      end if;
    end loop;

    l := '<section class="vw-turn" aria-label="Turn tracker">';
    if l_check is not null then
      l := l || ('<h3 class="vw-th">Start of round ' || g.round_no || ': smoke persistence</h3><ul class="vw-prompts">'
        || l_check || '</ul>');
    end if;

    -- The model activating now.
    for a in (select * from vw_game_model where game_id = g.game_id and activation = 'ACTIVE' and state = 'ACTIVE') loop
      l := l || ('<div class="vw-trow"><span><span class="vw-lbl">Activating</span> <b>' || vw_fmt.esc(a.label) || '</b> &middot; '
        || a.act_ap || ' AP</span>'
        || case when p_edit then btn('DONE', null, 'Done', 'End the activation of ' || vw_fmt.esc(a.label), p_class => 'vw-go', p_id => a.game_model_id) end
        || '</div>');
    end loop;

    if p_k_left + p_h_left = 0 and p_k_all + p_h_all > 0 then
      select count(*) into l_n from vw_game_model where game_id = g.game_id and activation = 'ACTIVE' and state = 'ACTIVE';
      if l_n = 0 then
        -- End of the round (rulebook 0, 4.5, 6.5).
        select count(*), listagg(label, ', ') within group (order by seq) into l_n, l_names
          from vw_game_model where game_id = g.game_id and state = 'DOWNED';
        l := l || ('<div class="vw-trow"><b>Round ' || g.round_no || ' is over.</b></div><ul class="vw-prompts">'
          || case when l_n > 0 then '<li>Not stabilized: <b>' || vw_fmt.esc(l_names) || '</b> become'
                  || case when l_n = 1 then 's a casualty' else ' casualties' end || ' when the next round starts. Use First Aid now if you can.</li>' end
          || case when l_smoke is not null then '<li>Smoke on the table gets a persistence roll at the start of the next round.</li>' end
          || '<li>Every model becomes Ready.</li></ul>'
          || case when p_edit then '<button type="button" class="vw-b vw-go" data-js="round">Start round ' || (g.round_no + 1) || '</button>' end);
      end if;
    elsif p_k_all + p_h_all > 0 then
      -- Whose activation is next: the sides alternate; a side with none left passes (rulebook 0, 13.2).
      l_next := case when g.last_side is null then g.first_side when g.last_side = 'KNIGHTS' then 'HORDE' else 'KNIGHTS' end;
      if l_next = 'KNIGHTS' and p_k_left = 0 then l_next := 'HORDE'; end if;
      if l_next = 'HORDE' and p_h_left = 0 then l_next := 'KNIGHTS'; end if;
      l_side := side_name(l_next);
      l := l || ('<div class="vw-trow"><span><span class="vw-lbl">Next</span> <b>' || l_side || '</b>');
      if l_next = 'KNIGHTS' then
        l := l || (': the players choose a knight (' || p_k_left || ' left).</span>');
      else
        -- Highest Threat Cost first; on a tie the players choose.
        select max(u.threat_cost) into l_top
          from vw_game_model gm join vw_unit u on u.unit_id = gm.unit_id
         where gm.game_id = g.game_id and gm.controller = 'HORDE' and gm.state = 'ACTIVE' and gm.activation in ('READY', 'SPENT');
        select count(*) into l_n
          from vw_game_model gm join vw_unit u on u.unit_id = gm.unit_id
         where gm.game_id = g.game_id and gm.controller = 'HORDE' and gm.state = 'ACTIVE' and gm.activation in ('READY', 'SPENT')
           and u.threat_cost = l_top;
        l := l || (case when l_n > 1 then ': tie at Threat Cost ' || l_top || ', the players choose.' else ':' end || '</span>');
        for h in (select gm.game_model_id, gm.label from vw_game_model gm join vw_unit u on u.unit_id = gm.unit_id
                   where gm.game_id = g.game_id and gm.controller = 'HORDE' and gm.state = 'ACTIVE'
                     and gm.activation in ('READY', 'SPENT') and u.threat_cost = l_top
                   order by gm.seq, gm.game_model_id) loop
          l := l || ('<b>' || vw_fmt.esc(h.label) || '</b>'
            || case when p_edit then btn('ACTIVATE', null, 'Activate', 'Activate ' || vw_fmt.esc(h.label), p_class => 'vw-go', p_id => h.game_model_id) end);
        end loop;
      end if;
      l := l || ('</div>');

      -- Who goes first, until a model activates. Uneven activations (PvE): no free tokens.
      if g.last_side is null then
        l := l || ('<div class="vw-trow vw-sub"><span>' || side_name(g.first_side) || ' go first this round. The side with fewer models chooses.</span>'
          || case when p_edit then gbtn('FIRST', 'Swap', 'Let the other side go first') end || '</div>');
      end if;
      if p_k_left = 0 and p_h_left > 1 then
        l := l || ('<div class="vw-trow vw-sub">The Knights have no activations left: the Horde makes its '
          || p_h_left || ' remaining activations one after another.</div>');
      elsif p_h_left = 0 and p_k_left > 1 and p_h_all > 0 then
        l := l || ('<div class="vw-trow vw-sub">The Horde has no activations left: the Knights make their '
          || p_k_left || ' remaining activations one after another.</div>');
      end if;
    end if;

    -- Smoke templates on the table, and a way to place one.
    if l_smoke is not null or p_edit then
      l := l || ('<div class="vw-trow"><span class="vw-lbl">' || vw_fmt.chip('SMOKE (X)', 'Smoke') || '</span> '
        || nvl(l_smoke, '<span class="vw-sub">none</span>')
        || case when p_edit then '<span class="vw-smk-add"><label for="vw-smoke-x" class="vw-sub">SMOKE</label>'
             || '<input type="number" id="vw-smoke-x" min="1" max="10" value="7" inputmode="numeric">'
             || gbtn('SMOKE_ADD', 'Place smoke', 'Place a smoke template with this SMOKE X') || '</span>' end
        || '</div>');
    end if;
    l := l || ('</section>');
    return l;
  end round_html;

  function board_html (p_game_id in number) return clob is
    g        vw_game%rowtype;
    l        clob;
    l_edit   boolean;
    l_k_left number;  l_k_all number;
    l_h_left number;  l_h_all number;
    l_cost   number;
    l_fallen number := 0;
    l_kia    varchar2(32767);
    l_fac    varchar2(100);
  begin
    select * into g from vw_game where game_id = p_game_id;
    l_edit := g.status <> 'ENDED' and is_player(p_game_id) = 'Y';
    select nvl(max(name), '-') into l_fac from vw_faction where faction_id = g.faction_id;

    -- Left to activate: READY or SPENT, and not Downed (a Downed model cannot activate).
    select count(case when activation in ('READY', 'SPENT') then 1 end), count(*)
      into l_k_left, l_k_all
      from vw_game_model where game_id = p_game_id and controller <> 'HORDE' and state = 'ACTIVE';
    select count(case when activation in ('READY', 'SPENT') then 1 end), count(*)
      into l_h_left, l_h_all
      from vw_game_model where game_id = p_game_id and controller = 'HORDE' and state = 'ACTIVE';

    l := '<div class="vw-gbar"><span class="vw-round" data-round="' || g.round_no || '">Round ' || g.round_no || '</span>'
      || '<span>Knights to activate <b>' || l_k_left || '</b>/' || l_k_all || '</span>'
      || '<span>Horde groups to activate <b>' || l_h_left || '</b>/' || l_h_all || '</span>'
      || '<span>' || vw_fmt.esc(l_fac) || ' on the table <b>' || threat_in_play(p_game_id) || '</b>/'
      || knights_in_play(p_game_id) * setting('THREAT_PER_KNIGHT') || ' Threat Cost</span>'
      || case when g.status = 'ENDED' then '<span class="vw-flag">Ended: ' || initcap(g.result) || '</span>' end
      || '</div>';
    if g.status <> 'ENDED' then
      l := l || (round_html(g, l_edit, l_k_left, l_h_left, l_k_all, l_h_all));
    end if;

    l := l || ('<h2 class="vw-h">Knights</h2><div class="vw-ggrid">');
    for m in (select * from vw_game_model where game_id = p_game_id and controller <> 'HORDE' and state <> 'CASUALTY'
               order by seq, game_model_id) loop
      l := l || model_card(m, l_edit);
    end loop;
    l := l || ('</div>');
    -- Knights out of the game (CASUALTY in the rules) are named here, because their cards are in the closed list below.
    for m in (select label, squad_name, controller from vw_game_model
               where game_id = p_game_id and controller <> 'HORDE' and state = 'CASUALTY' order by seq, game_model_id) loop
      l_kia := l_kia || '<li><span class="vw-flag vw-kia">KIA</span> <b>' || vw_fmt.esc(m.label) || '</b> <span class="vw-sub">'
        || vw_fmt.esc(m.squad_name) || ' &middot; ' || vw_fmt.esc(display_name(m.controller)) || '</span></li>';
    end loop;
    if l_kia is not null then
      l := l || ('<ul class="vw-kialist" aria-label="Knights killed in action">' || l_kia || '</ul>');
    end if;
    select count(*) into l_cost from vw_game_model where game_id = p_game_id and controller <> 'HORDE';
    if l_cost = 0 then
      l := l || ('<p class="vw-hint">No knights yet. Use <b>Add squad</b> to bring one of your squads.</p>');
    end if;

    l := l || ('<h2 class="vw-h">Horde <span class="vw-sub">activates from highest Threat Cost to lowest</span></h2><div class="vw-ggrid">');
    for m in (select gm.* from vw_game_model gm
               where gm.game_id = p_game_id and gm.controller = 'HORDE' and gm.state <> 'CASUALTY'
               order by (select u.threat_cost from vw_unit u where u.unit_id = gm.unit_id) desc nulls last, gm.seq, gm.game_model_id) loop
      l := l || model_card(m, l_edit);
    end loop;
    l := l || ('</div>');

    select count(*) into l_fallen from vw_game_model where game_id = p_game_id and state = 'CASUALTY';
    if l_fallen > 0 then
      l := l || ('<details class="vw-fallen"><summary>KIA and slain (' || l_fallen || ')</summary><div class="vw-ggrid">');
      for m in (select gm.* from vw_game_model gm
                 where gm.game_id = p_game_id and gm.state = 'CASUALTY'
                 order by case when gm.controller <> 'HORDE' then 0 else 1 end, gm.seq) loop
        l := l || model_card(m, l_edit);
      end loop;
      l := l || ('</div></details>');
    end if;

    l := l || ('<details class="vw-log"' || case when g.status = 'ENDED' then ' open' end || '><summary>Game log</summary><ol>');
    for e in (select round_no, event_type, detail from vw_game_event where game_id = p_game_id order by event_id desc) loop
      l := l || ('<li><span class="vw-sub">R' || e.round_no || '</span> ' || vw_fmt.esc(e.detail) || '</li>');
    end loop;
    l := l || ('</ol></details>');
    if g.notes is not null then
      l := l || ('<h2 class="vw-h">Playtest notes</h2><p class="vw-notes">' || vw_fmt.esc(dbms_lob.substr(g.notes, 4000, 1)) || '</p>');
    end if;
    return l;
  end board_html;

  procedure print_board (p_game_id in number) is
    l_v number;
  begin
    select row_version into l_v from vw_game where game_id = p_game_id;
    htp.p('<div id="vw-board" data-version="' || l_v || '" aria-live="polite">');
    print_clob(board_html(p_game_id));
    htp.p('</div>');
  exception when no_data_found then
    htp.p('<p>No game matches that code. It may have been deleted.</p>');
  end print_board;

  procedure print_board_json (p_game_id in number, p_known in number default null) is
    l_v number;
    l_n number;
  begin
    select row_version into l_v from vw_game where game_id = p_game_id;
    apex_json.initialize_clob_output;
    apex_json.open_object;
    apex_json.write('v', l_v);
    if p_known is null or p_known <> l_v then
      apex_json.write('html', board_html(p_game_id));
    end if;
    -- Database sessions are pooled, so check the undo really is this player's latest tap on this game.
    if g_undo_id is not null then
      select count(*) into l_n from vw_game_undo
       where undo_id = g_undo_id and game_id = p_game_id and username = me and version_after = l_v;
      if l_n > 0 then
        apex_json.open_object('undo');
        apex_json.write('id', g_undo_id);
        apex_json.write('label', g_undo_label);
        apex_json.close_object;
      end if;
      g_undo_id := null; g_undo_label := null;
    end if;
    apex_json.close_object;
    print_clob(apex_json.get_clob_output);
    apex_json.free_output;
  exception when no_data_found then
    htp.prn('{"gone":true}');
  end print_board_json;

  procedure print_my_games is
    l_n number := 0;
  begin
    htp.p('<div class="vw-sgrid">');
    for g in (select g.*, (select count(*) from vw_game_model m where m.game_id = g.game_id and m.controller <> 'HORDE') knights,
                     (select count(*) from vw_game_player p where p.game_id = g.game_id) players
                from vw_game g
               where g.status <> 'ENDED'
                 and exists (select 1 from vw_game_player p where p.game_id = g.game_id and p.username = me)
               order by g.started_at desc) loop
      l_n := l_n + 1;
      htp.p('<a class="vw-scard" href="' || apex_escape.html_attribute(
               apex_page.get_url(p_page => 81, p_items => 'P81_CODE', p_values => g.share_code)) || '">'
         || '<h3>' || vw_fmt.esc(g.title) || '</h3>'
         || '<p class="vw-sub">Code <b>' || g.share_code || '</b> &middot; Round ' || g.round_no
         || ' &middot; ' || g.knights || ' knights &middot; ' || g.players || ' players &middot; host '
         || vw_fmt.esc(display_name(g.host)) || '</p></a>');
    end loop;
    htp.p('</div>');
    if l_n = 0 then
      htp.p('<p class="vw-hint">No games in progress. Start one, or join a friend''s game with its code.</p>');
    end if;
  end print_my_games;

end vw_game_api;
/
