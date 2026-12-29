set define off
--------------------------------------------------------------------------------
-- 06_squad.sql : squad builder logic (vw_squad, vw_knight, vw_knight_item)
--
-- All writes go through vw_squad_api so the build rules live in one place:
--   * class must be allowed to wear the armor and use each item
--   * items that need specific armor need one of those patterns
--   * slot limits come from vw_loadout_slot; COMBO weapons can share a slot
--     (up to COMBO_WEAPONS_PER_SLOT)
--   * squad size limit comes from vw_setting SQUAD_MAX_KNIGHTS
-- Only the squad's owner can change it. Anyone signed in can view a squad
-- through its share code and copy it.
--------------------------------------------------------------------------------

create or replace view vw_knight_v as
select k.knight_id, k.squad_id, k.seq, k.callsign,
       c.class_id, c.name class_name, c.bonus_attribute_code,
       k.armor_item_id, ai.name armor_name,
       ar.spd + case c.bonus_attribute_code when 'SPD' then 1 else 0 end spd,
       ar.bod + case c.bonus_attribute_code when 'BOD' then 1 else 0 end bod,
       ar.mnd + case c.bonus_attribute_code when 'MND' then 1 else 0 end mnd,
       ar.wil + case c.bonus_attribute_code when 'WIL' then 1 else 0 end wil,
       ar.sig + case c.bonus_attribute_code when 'SIG' then 1 else 0 end sig,
       ar.arm + case c.bonus_attribute_code when 'ARM' then 1 else 0 end arm,
       c.base_wounds + nvl(ar.wounds_mod, 0) wounds,
       (select num_value from vw_setting where code = 'KNIGHT_AP') ap
  from vw_knight k
  join vw_class c on c.class_id = k.class_id
  left join vw_armor ar on ar.item_id = k.armor_item_id
  left join vw_item ai on ai.item_id = k.armor_item_id;
comment on table vw_knight_v is 'Knight stat line: armor sets the attributes, the class adds 1 to its bonus attribute, wounds = class base + armor modifier.';

create or replace package vw_squad_api as

  -- 'Y' when the item is ACTIVE, belongs to the knights' side, the class may take it,
  -- and the armor satisfies its armor requirement. Used by the builder's pick lists.
  function item_ok (p_item_id in number, p_class_id in number, p_armor_id in number) return varchar2;

  function has_trait (p_item_id in number, p_code in varchar2) return varchar2;

  function can_edit (p_squad_id in number) return varchar2;
  function squad_id_for (p_share_code in varchar2) return number;

  function  create_squad (p_name in varchar2, p_notes in varchar2 default null) return number;
  procedure update_squad (p_squad_id in number, p_name in varchar2, p_notes in varchar2);
  procedure delete_squad (p_squad_id in number);
  -- Copies a squad (yours or a shared one) into your squads. Returns the new share code.
  function  copy_squad (p_share_code in varchar2) return varchar2;

  -- Problems with a build, one message per entry (empty = valid).
  function knight_errors (p_squad_id    in number,
                          p_knight_id   in number,
                          p_callsign    in varchar2,
                          p_class_id    in number,
                          p_armor_id    in number,
                          p_primary_1   in number,
                          p_primary_2   in number,
                          p_secondary   in number,
                          p_melee       in number,
                          p_equip_1     in number,
                          p_equip_2     in number,
                          p_order       in number) return apex_t_varchar2;

  -- Validates, then inserts or updates. p_knight_id comes back set on insert.
  procedure save_knight (p_knight_id   in out number,
                         p_squad_id    in number,
                         p_callsign    in varchar2,
                         p_class_id    in number,
                         p_armor_id    in number,
                         p_primary_1   in number,
                         p_primary_2   in number,
                         p_secondary   in number,
                         p_melee       in number,
                         p_equip_1     in number,
                         p_equip_2     in number,
                         p_order       in number);
  procedure delete_knight (p_knight_id in number);

  -- HTML for the builder: the live preview in the knight dialog, a knight card, a squad page.
  function preview_html (p_class_id in number, p_armor_id in number,
                         p_primary_1 in number, p_primary_2 in number, p_secondary in number,
                         p_melee in number, p_equip_1 in number, p_equip_2 in number,
                         p_order in number, p_errors in apex_t_varchar2 default null) return clob;
  procedure print_squad (p_share_code in varchar2);
  procedure print_my_squads;
  -- One knight's card (no edit link), for the game board.
  -- p_weapons N leaves the weapons out (the game board shows them as buttons).
  function knight_card_html (p_knight_id in number, p_weapons in varchar2 default 'Y') return clob;

end vw_squad_api;
/

create or replace package body vw_squad_api as

  c_codeset constant varchar2(32) := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';  -- no 0/O, 1/I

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

  function fail (p_msg in varchar2) return number is
  begin
    raise_application_error(-20200, p_msg);
  end fail;

  function new_share_code return varchar2 is
    l_code varchar2(8);
    l_n    number;
  begin
    loop
      l_code := null;
      for i in 1 .. 8 loop
        l_code := l_code || substr(c_codeset, trunc(dbms_random.value(1, 33)), 1);
      end loop;
      select count(*) into l_n from vw_squad where share_code = l_code;
      exit when l_n = 0;
    end loop;
    return l_code;
  end new_share_code;

  procedure assert_owner (p_squad_id in number) is
  begin
    if can_edit(p_squad_id) = 'N' then
      raise_application_error(-20201, 'Only the squad''s owner can change it.');
    end if;
  end assert_owner;

  ------------------------------------------------------------------------------
  function item_ok (p_item_id in number, p_class_id in number, p_armor_id in number) return varchar2 is
    l_n number;
  begin
    select count(*) into l_n
      from vw_item i
      join vw_faction f on f.faction_id = i.faction_id and f.code = 'VOIDWATCH'
     where i.item_id = p_item_id
       and i.status = 'ACTIVE'
       and (not exists (select 1 from vw_item_allowed_class x where x.item_id = i.item_id)
            or exists (select 1 from vw_item_allowed_class x where x.item_id = i.item_id and x.class_id = p_class_id
                          -- A class can be limited to one armor for this item (HAMR Carbine: Medic only in Recon).
                          and (x.armor_item_id is null or x.armor_item_id = p_armor_id)))
       and (i.item_type = 'ARMOR'
            or not exists (select 1 from vw_item_required_armor r where r.item_id = i.item_id)
            or exists (select 1 from vw_item_required_armor r where r.item_id = i.item_id and r.armor_item_id = p_armor_id));
    return case when l_n > 0 then 'Y' else 'N' end;
  end item_ok;

  function has_trait (p_item_id in number, p_code in varchar2) return varchar2 is
    l_n number;
  begin
    select count(*) into l_n
      from vw_item_trait t join vw_term tm on tm.term_id = t.term_id
     where t.item_id = p_item_id and tm.code = p_code and t.parent_id is null;
    return case when l_n > 0 then 'Y' else 'N' end;
  end has_trait;

  function can_edit (p_squad_id in number) return varchar2 is
    l_n  number;
    l_me varchar2(255) := me;
  begin
    select count(*) into l_n from vw_squad where squad_id = p_squad_id and owner = l_me;
    return case when l_n > 0 then 'Y' else 'N' end;
  end can_edit;

  function squad_id_for (p_share_code in varchar2) return number is
    l number;
  begin
    select squad_id into l from vw_squad where share_code = upper(trim(p_share_code));
    return l;
  exception when no_data_found then return null;
  end squad_id_for;

  ------------------------------------------------------------------------------
  function create_squad (p_name in varchar2, p_notes in varchar2 default null) return number is
    l_id   number;
    l_me   varchar2(255) := me;
    l_code varchar2(8) := new_share_code;
  begin
    if trim(p_name) is null then l_id := fail('Give the squad a name.'); end if;
    insert into vw_squad (owner, name, share_code, notes)
    values (l_me, trim(p_name), l_code, p_notes)
    returning squad_id into l_id;
    return l_id;
  end create_squad;

  procedure update_squad (p_squad_id in number, p_name in varchar2, p_notes in varchar2) is
    l number;
  begin
    assert_owner(p_squad_id);
    if trim(p_name) is null then l := fail('Give the squad a name.'); end if;
    update vw_squad set name = trim(p_name), notes = p_notes where squad_id = p_squad_id;
  end update_squad;

  -- A knight on the board of a game in progress cannot be deleted: the board needs its profile.
  -- A game that nobody has changed for 2 days does not count.
  procedure assert_not_in_game (p_squad_id in number, p_knight_id in number default null) is
    l_codes varchar2(400);
  begin
    select listagg(distinct g.share_code, ', ') into l_codes
      from vw_knight k
      join vw_game_model m on m.knight_id = k.knight_id
      join vw_game g on g.game_id = m.game_id
     where k.squad_id = p_squad_id
       and (p_knight_id is null or k.knight_id = p_knight_id)
       and g.status <> 'ENDED'
       and g.updated_at > systimestamp - interval '2' day;
    if l_codes is not null then
      raise_application_error(-20203, case when p_knight_id is null then 'This squad' else 'This knight' end
        || ' is in a game in progress (code ' || l_codes || '). End that game first.');
    end if;
  end assert_not_in_game;

  procedure delete_squad (p_squad_id in number) is
  begin
    assert_owner(p_squad_id);
    assert_not_in_game(p_squad_id);
    delete from vw_squad where squad_id = p_squad_id;  -- knights and gear cascade
  end delete_squad;

  function copy_squad (p_share_code in varchar2) return varchar2 is
    l_src  number := squad_id_for(p_share_code);
    l_new  number;
    l_kid  number;
    l_code varchar2(8) := new_share_code;
    l_name  vw_squad.name%type;
    l_me    varchar2(255) := me;
    l_notes vw_squad.notes%type;
    l      number;
  begin
    if l_src is null then l := fail('That share code does not match a squad.'); end if;
    select substr(name || case when owner = l_me then ' (copy)' end, 1, 100), notes
      into l_name, l_notes
      from vw_squad where squad_id = l_src;
    insert into vw_squad (owner, name, share_code, notes)
    values (l_me, l_name, l_code, l_notes)
    returning squad_id into l_new;
    for k in (select * from vw_knight where squad_id = l_src order by seq, knight_id) loop
      insert into vw_knight (squad_id, callsign, class_id, armor_item_id, seq)
      values (l_new, k.callsign, k.class_id, k.armor_item_id, k.seq)
      returning knight_id into l_kid;
      insert into vw_knight_item (knight_id, item_id, slot_code, seq)
      select l_kid, item_id, slot_code, seq from vw_knight_item where knight_id = k.knight_id;
    end loop;
    return l_code;
  end copy_squad;

  ------------------------------------------------------------------------------
  function knight_errors (p_squad_id    in number,
                          p_knight_id   in number,
                          p_callsign    in varchar2,
                          p_class_id    in number,
                          p_armor_id    in number,
                          p_primary_1   in number,
                          p_primary_2   in number,
                          p_secondary   in number,
                          p_melee       in number,
                          p_equip_1     in number,
                          p_equip_2     in number,
                          p_order       in number) return apex_t_varchar2 is
    l_err   apex_t_varchar2 := apex_t_varchar2();
    l_n     number;
    l_class vw_class.name%type;

    procedure add (p_msg in varchar2) is
    begin
      l_err.extend; l_err(l_err.count) := p_msg;
    end add;

    function item_name (p_item_id in number) return varchar2 is
      l varchar2(200);
    begin
      select name || case when variant_label is not null then ' (' || variant_label || ')' end
        into l from vw_item where item_id = p_item_id;
      return l;
    exception when no_data_found then return 'item ' || p_item_id;
    end item_name;

    -- Item must be the right kind for the slot it was picked in.
    procedure check_item (p_item_id in number, p_slot in varchar2) is
      l_ok     number;
      l_rows   number;
      l_mine   number;
      l_armors varchar2(4000);
      l_only   varchar2(200);
    begin
      if p_item_id is null then return; end if;
      select count(*) into l_ok
        from vw_item i
        left join vw_weapon w on w.item_id = i.item_id
        left join vw_ability a on a.item_id = i.item_id
       where i.item_id = p_item_id
         and case p_slot
               when 'EQUIPMENT' then case when i.item_type = 'EQUIPMENT' then 1 end
               when 'ORDER'     then case when a.ability_kind = 'ORDER' then 1 end
               else case when w.slot_code = p_slot then 1 end
             end = 1;
      if l_ok = 0 then
        add(item_name(p_item_id) || ' does not go in the ' || lower(p_slot) || ' slot.');
      elsif item_ok(p_item_id, p_class_id, p_armor_id) = 'N' then
        select count(*), count(case when x.class_id = p_class_id then 1 end),
               max(case when x.class_id = p_class_id then ca.name end)
          into l_rows, l_mine, l_only
          from vw_item_allowed_class x
          left join vw_item ca on ca.item_id = x.armor_item_id
         where x.item_id = p_item_id;
        if l_rows > 0 and l_mine = 0 then
          add(item_name(p_item_id) || ' is not available to a ' || l_class || '.');
        elsif l_only is not null then
          add(item_name(p_item_id) || ' needs ' || l_only || ' armor for a ' || l_class || '.');
        else
          select listagg(ai.name, ' or ') within group (order by ai.name) into l_armors
            from vw_item_required_armor r join vw_item ai on ai.item_id = r.armor_item_id
           where r.item_id = p_item_id;
          add(item_name(p_item_id) || ' needs ' || nvl(l_armors, 'different') || ' armor.');
        end if;
      end if;
    end check_item;

    -- COMBO: two weapons in one slot only if both have COMBO, up to the setting.
    procedure check_pair (p_first in number, p_second in number, p_slot in varchar2) is
    begin
      if p_second is null then return; end if;
      if p_first is null then
        add('Pick the first ' || lower(p_slot) || ' weapon before its combo partner.');
      elsif p_first = p_second then
        add('Pick two different weapons for a combo.');
      elsif has_trait(p_first, 'COMBO') = 'N' or has_trait(p_second, 'COMBO') = 'N' then
        add('Two ' || lower(p_slot) || ' weapons are only allowed when both have COMBO.');
      elsif nvl(setting('COMBO_WEAPONS_PER_SLOT'), 2) < 2 then
        add('Combo weapons are switched off (COMBO_WEAPONS_PER_SLOT).');
      end if;
    end check_pair;

  begin
    if trim(p_callsign) is null then add('Give the knight a callsign.'); end if;

    begin
      select name into l_class from vw_class where class_id = p_class_id and status = 'ACTIVE';
    exception when no_data_found then
      add('Pick a class.');
      return l_err;
    end;

    if p_armor_id is null then
      add('Pick an armor pattern.');
    else
      select count(*) into l_n from vw_armor where item_id = p_armor_id;
      if l_n = 0 then add('Pick an armor pattern.');
      elsif item_ok(p_armor_id, p_class_id, null) = 'N' then
        add(item_name(p_armor_id) || ' is not available to a ' || l_class || '.');
      end if;
    end if;

    check_item(p_primary_1, 'PRIMARY');
    check_item(p_primary_2, 'PRIMARY');
    check_pair(p_primary_1, p_primary_2, 'PRIMARY');
    check_item(p_secondary, 'SECONDARY');
    check_item(p_melee,     'MELEE');
    check_item(p_equip_1,   'EQUIPMENT');
    check_item(p_equip_2,   'EQUIPMENT');
    if p_equip_1 = p_equip_2 then add('Pick two different pieces of equipment.'); end if;
    check_item(p_order,     'ORDER');

    -- Minimum counts from the loadout settings (all 0 today, so a knight can be saved half built).
    for s in (select slot_code, name, min_count from vw_loadout_slot where min_count > 0) loop
      if case s.slot_code
           when 'PRIMARY'   then case when p_primary_1 is not null then 1 else 0 end
           when 'SECONDARY' then case when p_secondary is not null then 1 else 0 end
           when 'MELEE'     then case when p_melee     is not null then 1 else 0 end
           when 'EQUIPMENT' then case when p_equip_1 is not null then 1 else 0 end
                               + case when p_equip_2 is not null then 1 else 0 end
           when 'ORDER'     then case when p_order     is not null then 1 else 0 end
           else s.min_count
         end < s.min_count then
        add('Needs at least ' || s.min_count || ' ' || lower(s.name) || '.');
      end if;
    end loop;

    if p_knight_id is null and p_squad_id is not null then
      select count(*) into l_n from vw_knight where squad_id = p_squad_id;
      if l_n >= nvl(setting('SQUAD_MAX_KNIGHTS'), 12) then
        add('A squad can have at most ' || setting('SQUAD_MAX_KNIGHTS') || ' knights.');
      end if;
    end if;

    return l_err;
  end knight_errors;

  procedure save_knight (p_knight_id   in out number,
                         p_squad_id    in number,
                         p_callsign    in varchar2,
                         p_class_id    in number,
                         p_armor_id    in number,
                         p_primary_1   in number,
                         p_primary_2   in number,
                         p_secondary   in number,
                         p_melee       in number,
                         p_equip_1     in number,
                         p_equip_2     in number,
                         p_order       in number) is
    l_err   apex_t_varchar2;
    l_squad number := p_squad_id;
    l_seq   number;
    procedure put (p_item in number, p_slot in varchar2, p_seq in number) is
    begin
      if p_item is not null then
        insert into vw_knight_item (knight_id, item_id, slot_code, seq)
        values (p_knight_id, p_item, p_slot, p_seq);
      end if;
    end put;
  begin
    if p_knight_id is not null then
      select squad_id into l_squad from vw_knight where knight_id = p_knight_id;
    end if;
    assert_owner(l_squad);

    l_err := knight_errors(l_squad, p_knight_id, p_callsign, p_class_id, p_armor_id,
                           p_primary_1, p_primary_2, p_secondary, p_melee,
                           p_equip_1, p_equip_2, p_order);
    if l_err.count > 0 then
      raise_application_error(-20202, apex_string.join(l_err, ' '));
    end if;

    if p_knight_id is null then
      select nvl(max(seq), 0) + 10 into l_seq from vw_knight where squad_id = l_squad;
      insert into vw_knight (squad_id, callsign, class_id, armor_item_id, seq)
      values (l_squad, trim(p_callsign), p_class_id, p_armor_id, l_seq)
      returning knight_id into p_knight_id;
    else
      update vw_knight
         set callsign = trim(p_callsign), class_id = p_class_id, armor_item_id = p_armor_id
       where knight_id = p_knight_id;
      delete from vw_knight_item where knight_id = p_knight_id;
    end if;

    put(p_primary_1, 'PRIMARY',   10);
    put(p_primary_2, 'PRIMARY',   20);
    put(p_secondary, 'SECONDARY', 30);
    put(p_melee,     'MELEE',     40);
    put(p_equip_1,   'EQUIPMENT', 50);
    put(p_equip_2,   'EQUIPMENT', 60);
    put(p_order,     'ORDER',     70);
  end save_knight;

  procedure delete_knight (p_knight_id in number) is
    l_squad number;
  begin
    select squad_id into l_squad from vw_knight where knight_id = p_knight_id;
    assert_owner(l_squad);
    assert_not_in_game(l_squad, p_knight_id);
    delete from vw_knight where knight_id = p_knight_id;
  end delete_knight;

  ------------------------------------------------------------------------------
  -- HTML
  ------------------------------------------------------------------------------
  function stat_table (p_spd number, p_bod number, p_mnd number, p_wil number, p_sig number,
                       p_arm number, p_wnd number, p_ap number, p_bonus varchar2) return varchar2 is
    function cell (p_code varchar2, p_val number) return varchar2 is
    begin
      return '<td' || case when p_code = p_bonus then ' class="vw-bonus" title="Class bonus +1"' end
             || '>' || nvl(to_char(p_val), '-') || '</td>';
    end cell;
  begin
    return '<table class="vw-stats"><tr><th>SPD</th><th>BOD</th><th>MND</th><th>WIL</th><th>SIG</th>'
        || '<th>ARM</th><th>WND</th><th>AP</th></tr><tr>'
        || cell('SPD', p_spd) || cell('BOD', p_bod) || cell('MND', p_mnd) || cell('WIL', p_wil)
        || cell('SIG', p_sig) || cell('ARM', p_arm) || cell('WND', p_wnd) || cell('AP', p_ap)
        || '</tr></table>';
  end stat_table;

  -- One gear line: "<b>Plasma Rifle</b> chips"
  function gear_line (p_label in varchar2, p_item_id in number) return varchar2 is
    l varchar2(32767);
  begin
    if p_item_id is null then return null; end if;
    select '<li><span class="vw-slot">' || vw_fmt.esc(p_label) || '</span> <b>'
           || vw_fmt.esc(display_name) || '</b> ' || traits_html
           || case when rules_text is not null then '<div class="vw-rules">' || vw_fmt.esc(rules_text) || '</div>' end
           || '</li>'
      into l from vw_item_v where item_id = p_item_id;
    return l;
  exception when no_data_found then return null;
  end gear_line;

  -- Class traits and the BASELINE abilities every knight has.
  function always_lines (p_class_id in number) return varchar2 is
    l varchar2(32767);
  begin
    for r in (select '<li><span class="vw-slot">Class</span> ' || traits_html || '</li>' line
                from vw_trait_list_v where owner_type = 'CLASS' and owner_id = p_class_id
              union all
              select '<li><span class="vw-slot">Ability</span> <b>' || vw_fmt.esc(display_name) || '</b> '
                     || traits_html
                     || case when rules_text is not null then '<div class="vw-rules">' || vw_fmt.esc(rules_text) || '</div>' end
                     || '</li>'
                from vw_item_v
               where ability_kind = 'BASELINE' and status = 'ACTIVE' and faction_code = 'VOIDWATCH'
                 and item_ok(item_id, p_class_id, null) = 'Y') loop
      l := l || r.line;
    end loop;
    return l;
  end always_lines;

  function preview_html (p_class_id in number, p_armor_id in number,
                         p_primary_1 in number, p_primary_2 in number, p_secondary in number,
                         p_melee in number, p_equip_1 in number, p_equip_2 in number,
                         p_order in number, p_errors in apex_t_varchar2 default null) return clob is
    l   clob;
    c   vw_class%rowtype;
    a   vw_armor%rowtype;
    function plus (p_code varchar2, p_val number) return number is
    begin
      return p_val + case when c.bonus_attribute_code = p_code then 1 else 0 end;
    end plus;
  begin
    if p_errors is not null and p_errors.count > 0 then
      l := '<ul class="vw-errors">';
      for i in 1 .. p_errors.count loop
        l := l || '<li>' || vw_fmt.esc(p_errors(i)) || '</li>';
      end loop;
      l := l || '</ul>';
    end if;
    begin
      select * into c from vw_class where class_id = p_class_id;
    exception when no_data_found then
      return l || '<p class="vw-hint">Pick a class to see the knight''s profile.</p>';
    end;
    begin
      select * into a from vw_armor where item_id = p_armor_id;
    exception when no_data_found then null;
    end;
    l := l || stat_table(plus('SPD', a.spd), plus('BOD', a.bod), plus('MND', a.mnd), plus('WIL', a.wil),
                         plus('SIG', a.sig), plus('ARM', a.arm), c.base_wounds + nvl(a.wounds_mod, 0),
                         setting('KNIGHT_AP'), c.bonus_attribute_code)
           || '<ul class="vw-gear">'
           || gear_line('Armor', p_armor_id)
           || gear_line('Primary', p_primary_1) || gear_line('Combo', p_primary_2)
           || gear_line('Secondary', p_secondary) || gear_line('Melee', p_melee)
           || gear_line('Equipment', p_equip_1) || gear_line('Equipment', p_equip_2)
           || gear_line('Order', p_order)
           || always_lines(p_class_id)
           || '</ul>';
    return l;
  end preview_html;

  function knight_card (k in vw_knight_v%rowtype, p_edit_url in varchar2, p_weapons in varchar2 default 'Y') return clob is
    l clob;
    function slot_item (p_slot varchar2, p_n number) return number is
      l_id number;
    begin
      select item_id into l_id from (
        select item_id, row_number() over (order by seq, item_id) rn
          from vw_knight_item where knight_id = k.knight_id and slot_code = p_slot)
       where rn = p_n;
      return l_id;
    exception when no_data_found then return null;
    end slot_item;
  begin
    l := '<article class="vw-kcard">'
      || '<header><h3>' || vw_fmt.esc(k.callsign) || '</h3>'
      || '<span class="vw-sub">' || vw_fmt.esc(k.class_name)
      || case when k.armor_name is not null then ' &middot; ' || vw_fmt.esc(k.armor_name) end || '</span>'
      || case when p_edit_url is not null then
           '<a class="t-Button t-Button--small t-Button--noUI vw-edit" href="' || apex_escape.html_attribute(p_edit_url)
           || '" title="Edit ' || apex_escape.html_attribute(k.callsign) || '"><span class="fa fa-pencil" aria-hidden="true"></span> Edit</a>'
         end
      || '</header>'
      || stat_table(k.spd, k.bod, k.mnd, k.wil, k.sig, k.arm, k.wounds, k.ap, k.bonus_attribute_code)
      || '<ul class="vw-gear">'
      || case when p_weapons = 'Y' then
           gear_line('Primary', slot_item('PRIMARY', 1)) || gear_line('Combo', slot_item('PRIMARY', 2))
           || gear_line('Secondary', slot_item('SECONDARY', 1)) || gear_line('Melee', slot_item('MELEE', 1)) end
      || gear_line('Equipment', slot_item('EQUIPMENT', 1)) || gear_line('Equipment', slot_item('EQUIPMENT', 2))
      || gear_line('Order', slot_item('ORDER', 1))
      || always_lines(k.class_id)
      || '</ul></article>';
    return l;
  end knight_card;

  function knight_card_html (p_knight_id in number, p_weapons in varchar2 default 'Y') return clob is
    k vw_knight_v%rowtype;
  begin
    select * into k from vw_knight_v where knight_id = p_knight_id;
    return knight_card(k, null, p_weapons);
  exception when no_data_found then
    return '<p class="vw-hint">This knight was deleted from its squad.</p>';
  end knight_card_html;

  procedure print_clob (p in clob) is
    l_off number := 1;
  begin
    while l_off <= nvl(dbms_lob.getlength(p), 0) loop
      htp.prn(dbms_lob.substr(p, 8000, l_off));
      l_off := l_off + 8000;
    end loop;
  end print_clob;

  procedure print_squad (p_share_code in varchar2) is
    l_squad  vw_squad%rowtype;
    l_edit   varchar2(1);
    l_n      number;
    l_min    number := setting('SQUAD_MIN_KNIGHTS');
    l_max    number := setting('SQUAD_MAX_KNIGHTS');
    l_k      vw_knight_v%rowtype;
  begin
    begin
      select * into l_squad from vw_squad where share_code = upper(trim(p_share_code));
    exception when no_data_found then
      htp.p('<p>No squad matches that link. It may have been deleted.</p>');
      return;
    end;
    l_edit := can_edit(l_squad.squad_id);
    select count(*) into l_n from vw_knight where squad_id = l_squad.squad_id;

    -- The Print button opens page 75 (tarot cards or a list). This style still keeps the browser's own Print
    -- of this page to the knight cards, black on white.
    htp.p('<style media="print">'
       || '.t-Header,.t-Body-nav,.t-Body-title,.t-Body-actions,.t-Footer,.t-Body-topButton,.t-Region-headerItems--buttons,'
       || '.t-Region-buttons,.vw-share,.vw-edit,.vw-noprint,.vw-hint{display:none !important}'
       || 'html,body,.t-Body,.t-Body-main,.t-Body-content,.t-Body-contentInner,.t-Region,.t-Region-header,.t-Region-body,'
       || '.vw-kcard{background:#fff !important;color:#000 !important;box-shadow:none !important}'
       || '.t-Body-main,.t-Body-content,.t-Body-contentInner{margin:0 !important;padding:0 !important}'
       || '.vw-kgrid{display:grid !important;grid-template-columns:repeat(2,1fr) !important;gap:8px !important}'
       || '.vw-kcard{break-inside:avoid;border:1px solid #000 !important}'
       || '.vw-term{color:#000 !important;background:none !important;border:1px solid #888 !important}'
       || '.vw-stats td.vw-bonus{color:#000 !important;text-decoration:underline}a{color:#000 !important}'
       || '</style>');
    htp.p('<div class="vw-squad-head">'
       || '<p><b>' || l_n || '</b> of ' || l_max || ' knights &middot; Threat budget <b>'
       || l_n * setting('THREAT_PER_KNIGHT') || '</b>'
       || case when l_n < l_min then ' &middot; <span class="vw-warn">needs at least ' || l_min || ' knights to play</span>' end
       || '</p>'
       || case when l_squad.notes is not null then '<p class="vw-notes">' || vw_fmt.esc(l_squad.notes) || '</p>' end
       || case when l_edit = 'Y' then
            '<div class="vw-share"><label for="vw-share-link">Share link</label>'
            || '<input type="text" id="vw-share-link" readonly class="text_field apex-item-text" value="'
            || apex_escape.html_attribute(apex_page.get_url(p_page => 71, p_session => 0, p_items => 'P71_CODE',
                                                            p_values => l_squad.share_code, p_absolute_url => true,
                                                            p_plain_url => true))
            || '"><button type="button" class="t-Button t-Button--small" onclick="vwCopyShareLink(this)">Copy link</button></div>'
          end
       || case when l_edit = 'N' then '<p class="vw-hint">Shared squad (read only). Use <b>Copy to my squads</b> to make your own version.</p>' end
       || '</div>');

    htp.p('<div class="vw-kgrid">');
    for r in (select knight_id from vw_knight where squad_id = l_squad.squad_id order by seq, knight_id) loop
      select * into l_k from vw_knight_v where knight_id = r.knight_id;
      print_clob(knight_card(l_k, case when l_edit = 'Y' then
        apex_page.get_url(p_page => 72, p_clear_cache => '72',
                          p_items => 'P72_KNIGHT_ID', p_values => r.knight_id) end));
    end loop;
    if l_n = 0 then
      htp.p('<p class="vw-hint">No knights yet.'
         || case when l_edit = 'Y' then ' Use <b>Add knight</b> to build your first one.' end || '</p>');
    end if;
    htp.p('</div>');
  end print_squad;

  procedure print_my_squads is
    l_any boolean := false;
    l_me  varchar2(255) := me;
    l_tpk number := setting('THREAT_PER_KNIGHT');
  begin
    htp.p('<div class="vw-sgrid">');
    for s in (select s.name, s.share_code, s.notes,
                     (select count(*) from vw_knight k where k.squad_id = s.squad_id) knights,
                     (select listagg(k.callsign || ' (' || c.name || ')', ', ') within group (order by k.seq, k.knight_id)
                        from vw_knight k join vw_class c on c.class_id = k.class_id
                       where k.squad_id = s.squad_id) roster
                from vw_squad s
               where s.owner = l_me
               order by lower(s.name)) loop
      l_any := true;
      htp.p('<a class="vw-scard" href="'
         || apex_escape.html_attribute(apex_page.get_url(p_page => 71, p_items => 'P71_CODE', p_values => s.share_code))
         || '"><h3>' || vw_fmt.esc(s.name) || '</h3>'
         || '<p class="vw-sub">' || s.knights || ' knights &middot; Threat budget '
         || s.knights * l_tpk || '</p>'
         || case when s.roster is not null then '<p>' || vw_fmt.esc(s.roster) || '</p>' end
         || '</a>');
    end loop;
    htp.p('</div>');
    if not l_any then
      htp.p('<p class="vw-hint">You have no squads yet. Use <b>New squad</b> to start one, '
         || 'or open a squad link a friend shared and copy it.</p>');
    end if;
  end print_my_squads;

end vw_squad_api;
/
