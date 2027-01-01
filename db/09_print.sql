-- Printing (page 75): knight and threat cards at tarot size, compact lists, and a sheet of the rules they use.
-- Run after 06_squad.sql, 07_game.sql and 08_book.sql.
--
-- What to print (one of):  a squad (share code), a game (share code: its knights and enemies),
--                          a faction's threat profiles (code, or ALL), or a spawn result ("12x3-15x1": unit x models).
-- How:                     CARDS = 70 x 120 mm (tarot), four to a sheet with cut lines; LIST = one compact table.
set define off

create or replace package vw_print_api as

  procedure print_sheet (p_squad in varchar2, p_game in varchar2, p_faction in varchar2, p_units in varchar2,
                         p_layout in varchar2);
  -- The screen-only bar: Cards or List, rules sheet on or off, Print.
  procedure print_toolbar (p_squad in varchar2, p_game in varchar2, p_faction in varchar2, p_units in varchar2,
                           p_layout in varchar2);

end vw_print_api;
/

create or replace package body vw_print_api as

  -- One thing to print: a knight (K) or a threat profile (U) with how many models.
  type t_entry is record (kind varchar2(1), id number, qty number, note varchar2(200));
  type t_entries is table of t_entry index by pls_integer;
  c_stat_heads constant varchar2(200) :=
    '<th>SPD</th><th>BOD</th><th>MND</th><th>WIL</th><th>SIG</th><th>ARM</th><th>WND</th><th>AP</th>';

  procedure out (p_html in clob, p_buf in out nocopy clob) is
  begin
    if p_html is not null then dbms_lob.append(p_buf, p_html); end if;
  end out;

  procedure print_clob (p in clob) is
    l_off number := 1;
  begin
    while l_off <= nvl(dbms_lob.getlength(p), 0) loop
      htp.prn(dbms_lob.substr(p, 8000, l_off));
      l_off := l_off + 8000;
    end loop;
  end print_clob;

  -- Tick boxes: one per wound.
  function boxes (p_n in number) return varchar2 is
    l varchar2(4000);
  begin
    for i in 1 .. least(nvl(p_n, 0), 30) loop
      l := l || '<span class="vw-box"></span>';
    end loop;
    return l;
  end boxes;

  function stats_row (p_spd number, p_bod number, p_mnd number, p_wil number, p_sig number,
                      p_arm number, p_wnd number, p_ap number) return varchar2 is
  begin
    return '<td>' || p_spd || '</td><td>' || p_bod || '</td><td>' || p_mnd || '</td><td>' || p_wil || '</td><td>'
        || p_sig || '</td><td>' || p_arm || '</td><td>' || p_wnd || '</td><td>' || p_ap || '</td>';
  end stats_row;

  ------------------------------------------------------------------------------
  -- Cards: the app's own card, sized for print, with wound boxes and a footer.
  ------------------------------------------------------------------------------
  function knight_tcard (p_knight_id in number, p_note in varchar2) return clob is
    k vw_knight_v%rowtype;
  begin
    select * into k from vw_knight_v where knight_id = p_knight_id;
    return '<div class="vw-tc vw-tc-k"><div class="vw-tc-body">'
        || vw_squad_api.knight_card_html(p_knight_id)
        || '<div class="vw-track"><span class="vw-slot">Wounds</span> ' || boxes(k.wounds) || '</div>'
        || '</div><div class="vw-tc-foot">' || vw_fmt.esc(p_note) || '</div></div>';
  exception when no_data_found then
    return null;
  end knight_tcard;

  function unit_tcard (p_unit_id in number, p_qty in number, p_note in varchar2) return clob is
    u     vw_unit_v%rowtype;
    l     clob;
    l_def varchar2(32767);
  begin
    select * into u from vw_unit_v where unit_id = p_unit_id;
    l := '<div class="vw-tc vw-tc-u"><div class="vw-tc-body">' || vw_game_api.unit_card(p_unit_id, nvl(p_qty, 1));
    -- The unit's own traits in full: these are the rules players look up most at the table.
    for t in (select tm.code, tm.definition
                from vw_unit_trait ut join vw_term tm on tm.term_id = ut.term_id
               where ut.unit_id = p_unit_id and tm.term_type = 'TRAIT' and tm.definition is not null
               order by tm.code) loop
      l_def := l_def || '<p><b>' || vw_fmt.esc(t.code) || ':</b> ' || vw_fmt.esc(t.definition) || '</p>';
    end loop;
    if l_def is not null then
      l := l || '<div class="vw-tc-rules">' || l_def || '</div>';
    end if;
    -- A row of wound boxes per model.
    l := l || '<div class="vw-track">';
    for i in 1 .. least(greatest(nvl(p_qty, 1), 1), 6) loop
      l := l || '<div>' || case when nvl(p_qty, 1) > 1 then '<span class="vw-slot">' || i || '</span> ' end
             || boxes(u.wnd) || '</div>';
    end loop;
    return l || '</div></div><div class="vw-tc-foot">' || vw_fmt.esc(p_note) || '</div></div>';
  exception when no_data_found then
    return null;
  end unit_tcard;

  ------------------------------------------------------------------------------
  -- List rows
  ------------------------------------------------------------------------------
  function knight_row (p_knight_id in number) return clob is
    k      vw_knight_v%rowtype;
    l_gear varchar2(32767);
  begin
    select * into k from vw_knight_v where knight_id = p_knight_id;
    for g in (select ki.slot_code, i.display_name, i.traits_html,
                     row_number() over (partition by ki.slot_code order by ki.seq, ki.item_id) n
                from vw_knight_item ki join vw_item_v i on i.item_id = ki.item_id
               where ki.knight_id = p_knight_id and ki.slot_code <> 'ARMOR'
               order by decode(ki.slot_code, 'PRIMARY', 1, 'SECONDARY', 2, 'MELEE', 3, 'EQUIPMENT', 4, 'ORDER', 5, 6),
                        ki.seq, ki.item_id) loop
      l_gear := l_gear || '<div><span class="vw-slot">'
             || case when g.slot_code = 'PRIMARY' and g.n = 2 then 'Combo' else initcap(g.slot_code) end
             || '</span> <b>' || vw_fmt.esc(g.display_name) || '</b> ' || g.traits_html || '</div>';
    end loop;
    for c in (select traits_html from vw_trait_list_v where owner_type = 'CLASS' and owner_id = k.class_id) loop
      l_gear := l_gear || '<div><span class="vw-slot">Class</span> ' || c.traits_html || '</div>';
    end loop;
    return '<tr><th scope="row"><b>' || vw_fmt.esc(k.callsign) || '</b><div class="vw-sub">' || vw_fmt.esc(k.class_name)
        || case when k.armor_name is not null then ' &middot; ' || vw_fmt.esc(k.armor_name) end || '</div></th>'
        || stats_row(k.spd, k.bod, k.mnd, k.wil, k.sig, k.arm, k.wounds, k.ap)
        || '<td class="vw-l-gear">' || l_gear || '</td><td class="vw-l-track">' || boxes(k.wounds) || '</td></tr>';
  exception when no_data_found then
    return null;
  end knight_row;

  function unit_row (p_unit_id in number, p_qty in number) return clob is
    u vw_unit_v%rowtype;
  begin
    select * into u from vw_unit_v where unit_id = p_unit_id;
    return '<tr><th scope="row"><b>' || vw_fmt.esc(u.name) || '</b>'
        || case when p_qty > 1 then ' &times;' || p_qty end
        || '<div class="vw-sub">Threat Cost ' || u.threat_cost || '</div></th>'
        || stats_row(u.spd, u.bod, u.mnd, u.wil, u.sig, u.arm, u.wnd, u.ap)
        || '<td class="vw-l-gear">'
        || case when u.primary_weapon_html is not null then '<div><span class="vw-slot">Primary</span> ' || u.primary_weapon_html || '</div>' end
        || case when u.secondary_weapon_html is not null then '<div><span class="vw-slot">Secondary</span> ' || u.secondary_weapon_html || '</div>' end
        || case when u.traits_html is not null then '<div><span class="vw-slot">Traits</span> ' || u.traits_html || '</div>' end
        || case when u.keywords_html is not null then '<div><span class="vw-slot">Keywords</span> ' || u.keywords_html || '</div>' end
        || '</td></tr>';
  exception when no_data_found then
    return null;
  end unit_row;

  ------------------------------------------------------------------------------
  -- Rules sheet: every term that appears in the printed HTML, with its definition.
  ------------------------------------------------------------------------------
  function rules_sheet (p_html in clob) return clob is
    type t_set is table of number index by varchar2(100);
    l_codes t_set;
    l_code  varchar2(100);
    l_list  apex_t_varchar2 := apex_t_varchar2();
    l       clob;
    i       pls_integer := 1;
  begin
    loop
      l_code := regexp_substr(p_html, 'data-code="([^"]+)"', 1, i, null, 1);
      exit when l_code is null or i > 2000;
      l_codes(replace(replace(replace(replace(l_code, '&quot;', '"'), '&gt;', '>'), '&lt;', '<'), '&amp;', '&')) := 1;
      i := i + 1;
    end loop;
    l_code := l_codes.first;
    while l_code is not null loop
      l_list.extend; l_list(l_list.count) := l_code;
      l_code := l_codes.next(l_code);
    end loop;
    if l_list.count = 0 then return null; end if;
    l := '<section class="vw-gloss"><h2>Rules used on these sheets</h2><dl>';
    for t in (select code, term_type, definition from vw_term
               where code in (select column_value from table(l_list)) and status = 'ACTIVE'
               order by code) loop
      l := l || '<div><dt>' || vw_fmt.esc(t.code) || ' <span class="vw-sub">' || vw_fmt.esc(initcap(t.term_type)) || '</span></dt>'
             || '<dd>' || nvl(vw_fmt.esc(t.definition), 'No definition yet.') || '</dd></div>';
    end loop;
    return l || '</dl></section>';
  end rules_sheet;

  ------------------------------------------------------------------------------
  -- Powers sheet: what the printed casters can channel, and the Directives of a printed Commander.
  -- A power goes to a model as on the game board (vw_game_api.powers_html).
  ------------------------------------------------------------------------------
  function powers_sheet (p_entries in t_entries) return clob is
    type t_set is table of number index by pls_integer;
    l_ids  t_set;
    l_list apex_t_number := apex_t_number();
    l      clob;
    i      pls_integer;
  begin
    for e in 1 .. p_entries.count loop
      for p in (with own as (
                  select t.term_id, t.ref_attribute_code
                    from vw_trait_base_v t
                   where t.parent_id is null
                     and (   (p_entries(e).kind = 'U' and t.owner_type = 'UNIT' and t.owner_id = p_entries(e).id)
                          or (p_entries(e).kind = 'K' and t.owner_type = 'CLASS'
                              and t.owner_id = (select class_id from vw_knight where knight_id = p_entries(e).id))
                          or (p_entries(e).kind = 'K' and t.owner_type = 'ITEM'
                              and t.owner_id in (select item_id from vw_knight_item where knight_id = p_entries(e).id)))),
                fac as (
                  select case when p_entries(e).kind = 'K' then vw_catalog.faction_id('VOIDWATCH')
                              else (select faction_id from vw_unit where unit_id = p_entries(e).id) end faction_id from dual)
                select distinct pw.power_id
                  from own
                  join vw_term tm on tm.term_id = own.term_id
                  join vw_power pw on pw.status = 'ACTIVE'
                 where (tm.code = 'TACTICIAN' and pw.kind = 'DIRECTIVE')
                    or (tm.code = 'CHANNEL (X)'
                        and (pw.universal = 'Y'
                             or exists (select null from vw_power_access pa join fac on fac.faction_id = pa.faction_id
                                         where pa.power_id = pw.power_id and pa.attribute_code = own.ref_attribute_code)))) loop
        l_ids(p.power_id) := 1;
      end loop;
    end loop;
    i := l_ids.first;
    while i is not null loop
      l_list.extend; l_list(l_list.count) := i;
      i := l_ids.next(i);
    end loop;
    if l_list.count = 0 then return null; end if;
    l := '<section class="vw-gloss"><h2>Powers and Directives used on these sheets</h2><dl>';
    for p in (select name, kind, strain, sustain, contested, description, access_list from vw_power_v
               where power_id in (select column_value from table(l_list))
               order by decode(kind, 'POWER', 1, 'SPELL', 2, 'CREED', 3, 4), strain, name) loop
      l := l || '<div><dt>' || vw_fmt.esc(p.name) || ' <span class="vw-sub">' || initcap(p.kind)
             || case when p.strain is not null then ', STRAIN ' || p.strain end
             || case when p.sustain = 'Y' then ', SUSTAIN' end
             || case when p.contested = 'Y' then ', target can contest' end
             || '. ' || vw_fmt.esc(p.access_list) || '</span></dt><dd>' || vw_fmt.esc(p.description) || '</dd></div>';
    end loop;
    return l || '</dl></section>';
  end powers_sheet;

  ------------------------------------------------------------------------------
  procedure print_toolbar (p_squad in varchar2, p_game in varchar2, p_faction in varchar2, p_units in varchar2,
                           p_layout in varchar2) is
    l_layout varchar2(10) := case when p_layout = 'LIST' then 'LIST' else 'CARDS' end;
    function seg (p_value varchar2, p_label varchar2) return varchar2 is
    begin
      return '<a class="t-Button t-Button--small' || case when p_value = l_layout then ' t-Button--hot' end
          || '" aria-current="' || case when p_value = l_layout then 'true' else 'false' end || '" href="'
          || apex_escape.html_attribute(apex_page.get_url(p_page => 75,
               p_items  => 'P75_SQUAD,P75_GAME,P75_FACTION,P75_UNITS,P75_LAYOUT',
               p_values => p_squad || ',' || p_game || ',' || p_faction || ',' || p_units || ',' || p_value))
          || '">' || p_label || '</a>';
    end seg;
  begin
    htp.p('<div class="vw-print-bar vw-noprint">'
       || '<div class="vw-seg" role="group" aria-label="Layout">'
       || seg('CARDS', 'Cards') || seg('LIST', 'List') || '</div>'
       || '<label class="vw-check"><input type="checkbox" id="vw-gloss" checked> Rules sheet</label>'
       || '<button type="button" class="t-Button t-Button--hot t-Button--iconLeft" onclick="window.print()">'
       || '<span class="t-Icon fa fa-print" aria-hidden="true"></span>Print</button></div>'
       || '<p class="vw-hint vw-noprint">'
       || case when l_layout = 'CARDS'
               then 'Tarot size (70 &times; 120 mm), four to a Letter or A4 sheet; cut on the dashed lines. '
               else 'One compact table. ' end
       || 'Print at 100% scale (Actual size), not Fit to page.</p>');
  end print_toolbar;

  ------------------------------------------------------------------------------
  procedure print_sheet (p_squad in varchar2, p_game in varchar2, p_faction in varchar2, p_units in varchar2,
                         p_layout in varchar2) is
    e       t_entries;
    l_title varchar2(400);
    l_id    number;
    l_buf   clob;
    l_n     pls_integer := 0;
    l_cards boolean := nvl(p_layout, 'CARDS') <> 'LIST';
    l_kind  varchar2(1);

    procedure add (p_kind varchar2, p_id number, p_qty number, p_note varchar2) is
      x t_entry;
    begin
      x.kind := p_kind; x.id := p_id; x.qty := p_qty; x.note := p_note;
      e(e.count + 1) := x;
    end add;
  begin
    -- What to print
    if p_squad is not null then
      l_id := vw_squad_api.squad_id_for(p_squad);
      if l_id is not null then
        select 'Squad: ' || name into l_title from vw_squad where squad_id = l_id;
        for r in (select k.knight_id, s.name from vw_knight k join vw_squad s on s.squad_id = k.squad_id
                   where k.squad_id = l_id order by k.seq, k.knight_id) loop
          add('K', r.knight_id, null, r.name);
        end loop;
      end if;
    elsif p_game is not null then
      l_id := vw_game_api.game_id_for(p_game);
      if l_id is not null then
        select 'Game: ' || title into l_title from vw_game where game_id = l_id;
        for r in (select knight_id, unit_id, models_max, squad_name from vw_game_model
                   where game_id = l_id and (knight_id is not null or unit_id is not null)
                   order by case when knight_id is not null then 1 else 2 end, seq, game_model_id) loop
          if r.knight_id is not null then add('K', r.knight_id, null, r.squad_name);
          else add('U', r.unit_id, r.models_max, l_title); end if;
        end loop;
      end if;
    elsif p_units is not null then
      l_title := 'Spawned threats';
      for r in (select to_number(regexp_substr(column_value, '^[0-9]+')) unit_id,
                       to_number(regexp_substr(column_value, '[0-9]+$')) qty
                  from table(apex_string.split(p_units, '-'))
                 where regexp_like(column_value, '^[0-9]+x[0-9]+$')) loop
        add('U', r.unit_id, r.qty, 'Spawn');
      end loop;
    elsif p_faction is not null then
      l_title := 'Threat profiles';
      for r in (select u.unit_id, f.name from vw_unit u join vw_faction f on f.faction_id = u.faction_id
                 where u.status = 'ACTIVE' and f.is_player_side = 'N' and f.status = 'ACTIVE'
                   and (upper(p_faction) = 'ALL' or f.code = upper(p_faction))
                 order by f.sort_order, u.threat_cost, u.name) loop
        add('U', r.unit_id, null, r.name);
      end loop;
    end if;

    if e.count = 0 then
      htp.p('<p class="vw-hint">Nothing to print. Open this page from a squad, a game, a spawn or the Threats page.</p>');
      return;
    end if;

    dbms_lob.createtemporary(l_buf, true);
    out('<h1 class="vw-print-title">' || vw_fmt.esc(l_title) || '</h1>', l_buf);
    if l_cards then
      -- Four cards to a sheet; each sheet starts a new printed page.
      out('<div class="vw-sheets">', l_buf);
      for i in 1 .. e.count loop
        if mod(l_n, 4) = 0 then
          out(case when l_n > 0 then '</div>' end || '<div class="vw-sheet">', l_buf);
        end if;
        out(case e(i).kind when 'K' then knight_tcard(e(i).id, e(i).note)
                           else unit_tcard(e(i).id, e(i).qty, e(i).note) end, l_buf);
        l_n := l_n + 1;
      end loop;
      out('</div></div>', l_buf);
    else
      for i in 1 .. e.count loop
        if l_kind is null or l_kind <> e(i).kind then
          out(case when l_kind is not null then '</tbody></table></div>' end
              || '<div class="vw-plist-wrap"><table class="vw-plist"><thead><tr><th scope="col">' || case e(i).kind when 'K' then 'Knight' else 'Threat' end
              || '</th>' || c_stat_heads || '<th scope="col">' || case e(i).kind when 'K' then 'Gear' else 'Weapons and rules' end
              || '</th>' || case e(i).kind when 'K' then '<th scope="col">Wounds</th>' end || '</tr></thead><tbody>', l_buf);
          l_kind := e(i).kind;
        end if;
        out(case e(i).kind when 'K' then knight_row(e(i).id) else unit_row(e(i).id, e(i).qty) end, l_buf);
      end loop;
      out('</tbody></table></div>', l_buf);
    end if;
    out(powers_sheet(e), l_buf);
    out(rules_sheet(l_buf), l_buf);
    print_clob(l_buf);
    dbms_lob.freetemporary(l_buf);
  end print_sheet;

end vw_print_api;
/

select object_name, object_type from user_objects where status = 'INVALID' and object_name like 'VW%';
