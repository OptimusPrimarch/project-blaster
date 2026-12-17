-- Spawn generator and shared game tracker (playtest build).
-- Run after 06_squad.sql. Safe to re-run: the column adds skip what is already there.
--
-- A game is joined with its share code. Each row of VW_GAME_MODEL is one knight, or one
-- enemy group (models = how many of that profile are still standing). Every change bumps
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
end;
/

declare
  l_n pls_integer;
begin
  select count(*) into l_n from user_constraints where constraint_name = 'VW_GAME_MODEL_MODELS_CK';
  if l_n = 0 then
    execute immediate 'alter table vw_game_model add constraint vw_game_model_models_ck check (models between 0 and models_max)';
  end if;
end;
/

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
  function  spawn_roll (p_faction_id in number, p_budget in number) return varchar2;
  procedure print_spawn (p_result in varchar2, p_faction_id in number, p_budget in number);
  function  unit_card (p_unit_id in number, p_qty in number default 1) return clob;

  -- Games ----------------------------------------------------------------------
  function  game_id_for (p_share_code in varchar2) return number;
  function  is_player (p_game_id in number) return varchar2;
  function  is_host (p_game_id in number) return varchar2;
  function  create_game (p_title in varchar2, p_faction_id in number) return varchar2;  -- share code
  procedure join_game (p_game_id in number);
  procedure add_squad (p_game_id in number, p_squad_id in number);
  procedure add_spawn (p_game_id in number, p_result in varchar2);
  procedure new_round (p_game_id in number);
  procedure end_game (p_game_id in number, p_result in varchar2, p_notes in varchar2);
  procedure delete_game (p_game_id in number);

  -- One tap on the board. p_action: WOUND, MODELS, OW (p_value +1/-1), ACT (cycle READY > SPENT > DONE),
  -- COND (p_value +1/-1, p_cond = condition term_id), REMOVE.
  procedure act (p_model_id in number, p_action in varchar2, p_value in number default null, p_cond in number default null);

  -- HTML
  procedure print_board (p_game_id in number);
  -- AJAX: {"v":<version>} when the board is unchanged since p_known, else {"v":..,"html":".."}.
  procedure print_board_json (p_game_id in number, p_known in number default null);
  procedure print_my_games;

end vw_game_api;
/

create or replace package body vw_game_api as

  c_codeset constant varchar2(32) := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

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

  -- Any change: bump the game's row_version (audit trigger) so every open board redraws.
  procedure touch (p_game_id number) is
  begin
    update vw_game set status = status where game_id = p_game_id;
  end touch;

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

  function spawn_roll (p_faction_id in number, p_budget in number) return varchar2 is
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
     where faction_id = p_faction_id and status = 'ACTIVE' and threat_cost > 0;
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

  procedure print_spawn (p_result in varchar2, p_faction_id in number, p_budget in number) is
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
    if p_result is null then
      htp.p('<p class="vw-hint">Set the knight count and press <b>Generate</b>. The budget is '
         || setting('THREAT_PER_KNIGHT') || ' Threat Cost per knight unless you change it'
         || ' (lower it if threats are already on the table).</p>');
      return;
    end if;
    for r in (select u.unit_id, u.threat_cost, to_number(regexp_substr(s.column_value, '[^:]+$')) qty
                from table(apex_string.split(p_result, ',')) s
                join vw_unit u on u.unit_id = to_number(regexp_substr(s.column_value, '^[^:]+'))) loop
      l_spent := l_spent + r.threat_cost * r.qty;
      l_models := l_models + r.qty;
      l_groups := l_groups + 1;
    end loop;
    htp.p('<p class="vw-spawn-sum"><b>' || l_spent || '</b> of ' || p_budget || ' Threat Cost &middot; <b>'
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
       || 'onclick="vwCopyText(''vw-tts'', this)">Copy</button></div>');
  end print_spawn;

  ------------------------------------------------------------------------------
  -- Games
  ------------------------------------------------------------------------------
  function game_id_for (p_share_code in varchar2) return number is
    l number;
  begin
    select game_id into l from vw_game where share_code = upper(trim(p_share_code));
    return l;
  exception when no_data_found then return null;
  end game_id_for;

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
      for i in 1 .. 6 loop
        l_code := l_code || substr(c_codeset, trunc(dbms_random.value(1, 33)), 1);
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
    join_game(p_game_id);
    select * into l_squad from vw_squad where squad_id = p_squad_id;
    if l_squad.owner <> me then fail('You can only bring your own squads. Copy a shared squad to your squads first.'); end if;
    select nvl(max(seq), 0) into l_seq from vw_game_model where game_id = p_game_id and knight_id is not null;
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

  procedure add_spawn (p_game_id in number, p_result in varchar2) is
    l_spent  number := 0;
    l_detail varchar2(4000);
    l_seq    number;
  begin
    assert_player(p_game_id);
    if p_result is null then fail('Generate a spawn first.'); end if;
    select nvl(max(seq), 0) into l_seq from vw_game_model where game_id = p_game_id and unit_id is not null;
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

  procedure new_round (p_game_id in number) is
  begin
    assert_player(p_game_id);
    -- Rulebook 6.5: Downed models that were not stabilized become Casualties at the end of the round.
    for m in (select game_model_id, label from vw_game_model where game_id = p_game_id and state = 'DOWNED') loop
      update vw_game_model set state = 'CASUALTY' where game_model_id = m.game_model_id;
      log_event(p_game_id, 'CASUALTY', m.label || ' was not stabilized and is a casualty.', m.game_model_id);
    end loop;
    update vw_game_model set activation = 'READY' where game_id = p_game_id and state <> 'CASUALTY';
    update vw_game set round_no = round_no + 1 where game_id = p_game_id;
    log_event(p_game_id, 'ROUND', 'Round started.');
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

  procedure act (p_model_id in number, p_action in varchar2, p_value in number default null, p_cond in number default null) is
    m       vw_game_model%rowtype;
    l_delta number := sign(nvl(p_value, 1));
    l_n     number;
  begin
    select * into m from vw_game_model where game_model_id = p_model_id for update;
    assert_player(m.game_id);

    if p_action = 'WOUND' and m.knight_id is not null then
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

    elsif p_action = 'MODELS' and m.unit_id is not null then
      if l_delta < 0 and m.state <> 'CASUALTY' then
        m.models := m.models - 1;
        if m.models = 0 then m.state := 'CASUALTY'; m.wounds := 0; end if;
        log_event(m.game_id, 'SLAIN', case when m.models = 0 then 'Last ' || m.label || ' slain.'
                                           else 'One ' || m.label || ' slain, ' || m.models || ' left.' end, p_model_id);
      elsif l_delta > 0 and m.models < m.models_max then
        if m.state = 'CASUALTY' then m.state := 'ACTIVE'; m.wounds := m.wounds_max; end if;
        m.models := m.models + 1;
      end if;

    elsif p_action = 'ACT' then
      m.activation := case m.activation when 'READY' then 'SPENT' when 'SPENT' then 'DONE' else 'READY' end;

    elsif p_action = 'OW' then
      m.overwatch_tokens := greatest(0, m.overwatch_tokens + l_delta);

    elsif p_action = 'COND' then
      if l_delta > 0 then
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

    elsif p_action = 'REMOVE' then
      log_event(m.game_id, 'REMOVED', m.label || ' removed from the board.', null);
      delete from vw_game_model where game_model_id = p_model_id;
      touch(m.game_id);
      return;

    else
      fail('Unknown action ' || p_action);
    end if;

    update vw_game_model
       set wounds = m.wounds, state = m.state, activation = m.activation, models = m.models,
           overwatch_tokens = m.overwatch_tokens
     where game_model_id = p_model_id;
    touch(m.game_id);
  exception when no_data_found then fail('That model is no longer on the board.');
  end act;

  ------------------------------------------------------------------------------
  -- Board HTML
  ------------------------------------------------------------------------------
  function btn (p_act varchar2, p_val number, p_label varchar2, p_title varchar2, p_cond number default null,
                p_class varchar2 default null) return varchar2 is
  begin
    return '<button type="button" class="vw-b' || case when p_class is not null then ' ' || p_class end
        || '" data-act="' || p_act || '"' || case when p_val is not null then ' data-val="' || p_val || '"' end
        || case when p_cond is not null then ' data-cond="' || p_cond || '"' end
        || ' title="' || p_title || '" aria-label="' || p_title || '">' || p_label || '</button>';
  end btn;

  function model_card (m vw_game_model%rowtype, p_edit boolean) return clob is
    l      clob;
    l_ap   number := nvl(m.ap, setting('UNIT_DEFAULT_AP'));
    l_chips varchar2(4000);
    l_tag  varchar2(400);
    l_act  varchar2(200);
    l_cost number;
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
    if m.knight_id is not null then
      l_tag := vw_fmt.esc(m.squad_name) || ' &middot; ' || vw_fmt.esc(display_name(m.controller));
    else
      l_tag := 'Threat Cost ' || l_cost || case when m.models_max > 1 then ' &middot; group of ' || m.models_max end;
    end if;
    l_act := case m.activation when 'READY' then 'Ready &middot; ' || l_ap || ' AP'
                               when 'SPENT' then 'Spent &middot; ' || (l_ap - 1) || ' AP'
                               else 'Done' end;

    l := '<article class="vw-gm vw-st-' || lower(m.state) || '" data-id="' || m.game_model_id || '">'
      || '<header><h3>' || vw_fmt.esc(m.label)
      || case when m.models_max > 1 and m.state <> 'CASUALTY' then ' <span class="vw-qty">&times;' || m.models || '</span>' end
      || '</h3><span class="vw-sub">' || l_tag || '</span>'
      || case m.state when 'DOWNED' then '<span class="vw-flag">Downed</span>'
                      when 'CASUALTY' then '<span class="vw-flag">' || case when m.knight_id is not null then 'Casualty' else 'Slain' end || '</span>' end
      || '</header>';

    -- Wounds (and models, for groups)
    l := l || ('<div class="vw-row"><span class="vw-ctr"><span class="vw-lbl">Wounds</span>'
      || case when p_edit then btn('WOUND', -1, '&minus;', 'Take a wound', p_class => 'vw-neg') end
      || '<b class="vw-num">' || m.wounds || '/' || m.wounds_max || '</b>'
      || case when p_edit then btn('WOUND', 1, '+', 'Heal a wound') end || '</span>');
    if m.models_max > 1 then
      l := l || ('<span class="vw-ctr"><span class="vw-lbl">Models</span>'
        || case when p_edit then btn('MODELS', -1, '&minus;', 'Remove a model', p_class => 'vw-neg') end
        || '<b class="vw-num">' || m.models || '/' || m.models_max || '</b>'
        || case when p_edit then btn('MODELS', 1, '+', 'Add a model back') end || '</span>');
    end if;
    l := l || ('</div>');

    if m.state <> 'CASUALTY' then
      l := l || ('<div class="vw-row">'
        || case when p_edit then btn('ACT', null, l_act, 'Tap: Ready, Spent (reacted before activating, 1 less AP), Done', p_class => 'vw-act vw-act-' || lower(m.activation))
                else '<span class="vw-act vw-act-' || lower(m.activation) || '">' || l_act || '</span>' end
        || '<span class="vw-ctr"><span class="vw-lbl">' || vw_fmt.chip('OVERWATCH') || '</span>'
        || case when p_edit then btn('OW', -1, '&minus;', 'Spend an Overwatch token', p_class => 'vw-neg') end
        || '<b class="vw-num">' || m.overwatch_tokens || '</b>'
        || case when p_edit then btn('OW', 1, '+', 'Gain an Overwatch token') end
        || '</span></div>');
    end if;

    if l_chips is not null then
      l := l || ('<div class="vw-chips">' || l_chips || '</div>');
    end if;

    l := l || ('<div class="vw-row vw-tools">'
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

    l := l || ('<div class="vw-panel" data-panel="profile">');
    if m.knight_id is not null then
      l := l || (vw_squad_api.knight_card_html(m.knight_id));
    elsif m.unit_id is not null then
      l := l || (unit_card(m.unit_id, 1));
    end if;
    l := l || ('</div></article>');
    return l;
  end model_card;

  function board_html (p_game_id in number) return clob is
    g        vw_game%rowtype;
    l        clob;
    l_edit   boolean;
    l_k_left number;  l_k_all number;
    l_h_left number;  l_h_all number;
    l_cost   number;
    l_fallen number := 0;
    l_fac    varchar2(100);
  begin
    select * into g from vw_game where game_id = p_game_id;
    l_edit := g.status <> 'ENDED' and is_player(p_game_id) = 'Y';
    select nvl(max(name), '-') into l_fac from vw_faction where faction_id = g.faction_id;

    select count(case when activation <> 'DONE' then 1 end), count(*)
      into l_k_left, l_k_all
      from vw_game_model where game_id = p_game_id and knight_id is not null and state = 'ACTIVE';
    select count(case when activation <> 'DONE' then 1 end), count(*)
      into l_h_left, l_h_all
      from vw_game_model where game_id = p_game_id and knight_id is null and state = 'ACTIVE';

    l := '<div class="vw-gbar"><span class="vw-round">Round ' || g.round_no || '</span>'
      || '<span>Knights to activate <b>' || l_k_left || '</b>/' || l_k_all || '</span>'
      || '<span>Horde groups to activate <b>' || l_h_left || '</b>/' || l_h_all || '</span>'
      || '<span>' || vw_fmt.esc(l_fac) || ' &middot; ' || nvl(g.threat_budget, 0) || ' Threat Cost spawned</span>'
      || case when g.status = 'ENDED' then '<span class="vw-flag">Ended: ' || initcap(g.result) || '</span>' end
      || '</div>';
    if l_k_all > 0 and l_h_all > 0 and l_k_all <> l_h_all then
      l := l || ('<p class="vw-hint">Uneven activations (' || l_k_all || ' knights vs ' || l_h_all || ' horde groups): the '
        || case when l_k_all < l_h_all then 'knights get ' else 'horde gets ' end || abs(l_k_all - l_h_all)
        || ' free ' || vw_fmt.chip('OVERWATCH') || ' token(s) this round, assigned at the end of their activations.</p>');
    end if;

    l := l || ('<h2 class="vw-h">Knights</h2><div class="vw-ggrid">');
    for m in (select * from vw_game_model where game_id = p_game_id and knight_id is not null and state <> 'CASUALTY'
               order by seq, game_model_id) loop
      l := l || model_card(m, l_edit);
    end loop;
    l := l || ('</div>');
    select count(*) into l_cost from vw_game_model where game_id = p_game_id and knight_id is not null;
    if l_cost = 0 then
      l := l || ('<p class="vw-hint">No knights yet. Use <b>Add squad</b> to bring one of your squads.</p>');
    end if;

    l := l || ('<h2 class="vw-h">Horde <span class="vw-sub">activates from highest Threat Cost to lowest</span></h2><div class="vw-ggrid">');
    for m in (select gm.* from vw_game_model gm
               where gm.game_id = p_game_id and gm.knight_id is null and gm.state <> 'CASUALTY'
               order by (select u.threat_cost from vw_unit u where u.unit_id = gm.unit_id) desc nulls last, gm.seq, gm.game_model_id) loop
      l := l || model_card(m, l_edit);
    end loop;
    l := l || ('</div>');

    select count(*) into l_fallen from vw_game_model where game_id = p_game_id and state = 'CASUALTY';
    if l_fallen > 0 then
      l := l || ('<details class="vw-fallen"><summary>Casualties and slain (' || l_fallen || ')</summary><div class="vw-ggrid">');
      for m in (select gm.* from vw_game_model gm
                 where gm.game_id = p_game_id and gm.state = 'CASUALTY'
                 order by case when gm.knight_id is not null then 0 else 1 end, gm.seq) loop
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
  begin
    select row_version into l_v from vw_game where game_id = p_game_id;
    apex_json.initialize_clob_output;
    apex_json.open_object;
    apex_json.write('v', l_v);
    if p_known is null or p_known <> l_v then
      apex_json.write('html', board_html(p_game_id));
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
    for g in (select g.*, (select count(*) from vw_game_model m where m.game_id = g.game_id and m.knight_id is not null) knights,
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
