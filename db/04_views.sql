--------------------------------------------------------------------------------
-- Voidwatch: display package and views
-- The tables store traits as (term, value). These views turn them back into
-- the text players read: BRUTAL 1, SWEEP 3", ANTI-INFANTRY, CHANNEL (WILL),
-- AURA (ACCURATE 1). APEX pages read from these views.
--------------------------------------------------------------------------------

set define off

create or replace package vw_fmt as
  -- 1 -> '1', 1.5 -> '1.5'
  function num (p_value in number) return varchar2 deterministic;

  -- One trait as printed. p_children is the already-formatted nested trait list (AURA).
  function trait_label (p_code      in varchar2,
                        p_kind      in varchar2,
                        p_num       in number,
                        p_ref_code  in varchar2,
                        p_attr_name in varchar2,
                        p_children  in varchar2 default null) return varchar2 deterministic;

  -- HTML-escape text for output
  function esc (p_text in varchar2) return varchar2 deterministic;

  -- A clickable rules term: <span class="vw-term" data-code="BRUTAL (X)">BRUTAL 1</span>.
  -- The app's global page shows the definition on hover, tap or keyboard focus.
  function chip (p_code in varchar2, p_label in varchar2 default null) return varchar2 deterministic;

  -- Writes <script>window.vwTerms={...}</script> with every active term's
  -- type, definition and aliases (called by a region on the APEX global page).
  procedure print_terms_js;
end vw_fmt;
/

create or replace package body vw_fmt as

  function num (p_value in number) return varchar2 deterministic is
  begin
    return rtrim(to_char(p_value, 'fm99990.9'), '.');
  end num;

  function trait_label (p_code      in varchar2,
                        p_kind      in varchar2,
                        p_num       in number,
                        p_ref_code  in varchar2,
                        p_attr_name in varchar2,
                        p_children  in varchar2 default null) return varchar2 deterministic is
  begin
    case p_kind
      when 'NUMBER' then
        if p_num is null then return trim(replace(p_code, '(X)')); end if;
        return replace(p_code, '(X)', num(p_num));
      when 'DISTANCE' then
        if p_num is null then return trim(replace(p_code, '(X)')); end if;
        return replace(p_code, '(X)', num(p_num) || '"');
      when 'TERM_REF' then
        if p_code like '%-(X)' then                       -- ANTI-(X) -> ANTI-INFANTRY
          return replace(p_code, '(X)', p_ref_code);
        end if;
        return replace(p_code, '(X)', '(' || p_ref_code || ')');
      when 'ATTRIBUTE_REF' then
        return replace(p_code, '(X)', '(' || p_attr_name || ')');
      when 'TRAIT_REF' then
        return replace(p_code, '(X)', '(' || p_children || ')');
      else
        return p_code;
    end case;
  end trait_label;

  function esc (p_text in varchar2) return varchar2 deterministic is
  begin
    return replace(replace(replace(replace(p_text, '&', '&amp;'), '<', '&lt;'), '>', '&gt;'), '"', '&quot;');
  end esc;

  function chip (p_code in varchar2, p_label in varchar2 default null) return varchar2 deterministic is
  begin
    return '<span class="vw-term" tabindex="0" data-code="' || esc(p_code) || '">'
           || esc(nvl(p_label, p_code)) || '</span>';
  end chip;

  procedure print_terms_js is
    l_json clob;
    l_pos  pls_integer := 1;
    l_len  pls_integer;
  begin
    select json_objectagg(key t.code value
             json_object('t' value initcap(replace(t.term_type, '_', ' ')),
                         'd' value t.definition,
                         'a' value (select json_arrayagg(a.alias_text) from vw_term_alias a where a.term_id = t.term_id)
                         absent on null returning clob) returning clob)
      into l_json
      from vw_term t
     where t.status = 'ACTIVE';
    htp.prn('<script>window.vwTerms=');
    l_len := dbms_lob.getlength(l_json);
    while l_pos <= l_len loop
      htp.prn(dbms_lob.substr(l_json, 8000, l_pos));
      l_pos := l_pos + 8000;
    end loop;
    htp.prn(';</script>');
  end print_terms_js;

end vw_fmt;
/

--------------------------------------------------------------------------------
-- All trait assignments in one shape
--------------------------------------------------------------------------------
create or replace view vw_trait_base_v as
select 'UNIT' owner_type, t.unit_id owner_id, t.unit_trait_id trait_id, t.parent_id, t.seq,
       t.term_id, t.num_value, t.ref_term_id, t.ref_attribute_code
  from vw_unit_trait t
union all
select 'ITEM', t.item_id, t.item_trait_id, t.parent_id, t.seq,
       t.term_id, t.num_value, t.ref_term_id, t.ref_attribute_code
  from vw_item_trait t
union all
select 'CLASS', t.class_id, t.class_trait_id, t.parent_id, t.seq,
       t.term_id, t.num_value, t.ref_term_id, t.ref_attribute_code
  from vw_class_trait t;

create or replace view vw_trait_v as
select b.owner_type, b.owner_id, b.trait_id, b.parent_id, b.seq,
       b.term_id, tm.code, tm.value_kind, b.num_value,
       b.ref_term_id, rt.code ref_code, b.ref_attribute_code, a.name ref_attribute_name,
       vw_fmt.trait_label(tm.code, tm.value_kind, b.num_value, rt.code, a.name,
         (select listagg(vw_fmt.trait_label(ctm.code, ctm.value_kind, c.num_value, crt.code, ca.name), ', ')
                   within group (order by c.seq, ctm.code)
            from vw_trait_base_v c
            join vw_term ctm on ctm.term_id = c.term_id
            left join vw_term crt on crt.term_id = c.ref_term_id
            left join vw_attribute ca on ca.attribute_code = c.ref_attribute_code
           where c.owner_type = b.owner_type
             and c.parent_id  = b.trait_id)) label,
       tm.definition
  from vw_trait_base_v b
  join vw_term tm on tm.term_id = b.term_id
  left join vw_term rt on rt.term_id = b.ref_term_id
  left join vw_attribute a on a.attribute_code = b.ref_attribute_code;
comment on table vw_trait_v is 'Every trait assignment with its printed label (nested traits are folded into their parent''s label).';

-- One line of traits per owner: 'ACCURATE 1, BRUTAL 1, COMBO'
create or replace view vw_trait_list_v as
select owner_type, owner_id,
       listagg(label, ', ') within group (order by label) traits,
       listagg(vw_fmt.chip(code, label), ' ') within group (order by label) traits_html
  from vw_trait_v
 where parent_id is null
 group by owner_type, owner_id;

--------------------------------------------------------------------------------
-- Items
--------------------------------------------------------------------------------
create or replace view vw_item_v as
select i.item_id, i.item_type, f.code faction_code, f.name faction_name,
       i.name, i.variant_label,
       i.name || case when i.variant_label is not null then ' (' || i.variant_label || ')' end display_name,
       i.base_item_id, w.slot_code, ab.ability_kind,
       tl.traits, tl.traits_html, i.rules_text,
       (select listagg(mt.code, ', ') within group (order by mt.code)
          from vw_item_munition_type im join vw_term mt on mt.term_id = im.munition_type_term_id
         where im.item_id = i.item_id) munition_types,
       nvl((select listagg(c.name, ', ') within group (order by c.sort_order)
              from vw_item_allowed_class ic join vw_class c on c.class_id = ic.class_id
             where ic.item_id = i.item_id), 'Any') allowed_classes,
       nvl((select listagg(ai.name, ', ') within group (order by ai.name)
              from vw_item_required_armor ra join vw_item ai on ai.item_id = ra.armor_item_id
             where ra.item_id = i.item_id), 'Any')
         -- A class limited to one armor for this item, e.g. "Recon, Tactical (Medic: Recon only)".
         -- It is shown here, not in allowed_classes, because the Armory filters on the class names.
         || (select listagg(' (' || c.name || ': ' || ca.name || ' only)') within group (order by c.sort_order)
               from vw_item_allowed_class ic
               join vw_class c on c.class_id = ic.class_id
               join vw_item ca on ca.item_id = ic.armor_item_id
              where ic.item_id = i.item_id) required_armor,
       i.status
  from vw_item i
  join vw_faction f on f.faction_id = i.faction_id
  left join vw_weapon w on w.item_id = i.item_id
  left join vw_ability ab on ab.item_id = i.item_id
  left join vw_trait_list_v tl on tl.owner_type = 'ITEM' and tl.owner_id = i.item_id;

create or replace view vw_armor_v as
select i.item_id, i.name, ar.spd, ar.bod, ar.mnd, ar.wil, ar.sig, ar.arm, ar.wounds_mod,
       kt.code keyword, iv.traits, iv.traits_html, iv.allowed_classes
  from vw_armor ar
  join vw_item i on i.item_id = ar.item_id
  join vw_item_v iv on iv.item_id = ar.item_id
  left join vw_term kt on kt.term_id = ar.keyword_term_id;

--------------------------------------------------------------------------------
-- Threat units
--------------------------------------------------------------------------------
create or replace view vw_unit_v as
select u.unit_id, f.code faction_code, u.name, u.threat_cost,
       u.spd, u.bod, u.mnd, u.wil, u.sig, u.arm, u.wnd, u.ap,
       'SPD ' || u.spd || '" | BOD ' || u.bod || ' | MND ' || u.mnd || ' | WIL ' || u.wil ||
       ' | SIG ' || u.sig || ' | ARM ' || u.arm || ' | WND ' || u.wnd || ' | AP ' || u.ap stat_line,
       tl.traits, tl.traits_html,
       (select listagg(vw_fmt.chip(code), ' ') within group (order by code) from (
          select k.code from vw_unit_keyword uk join vw_term k on k.term_id = uk.keyword_term_id where uk.unit_id = u.unit_id
          union
          select k.code from vw_faction_keyword fk join vw_term k on k.term_id = fk.keyword_term_id where fk.faction_id = u.faction_id)) keywords_html,
       (select listagg('<b>' || vw_fmt.esc(iv.display_name) || '</b> ' || iv.traits_html, '<br>') within group (order by iv.display_name)
          from vw_unit_weapon uw join vw_item_v iv on iv.item_id = uw.item_id
         where uw.unit_id = u.unit_id and uw.slot = 'PRIMARY') primary_weapon_html,
       (select listagg('<b>' || vw_fmt.esc(iv.display_name) || '</b> ' || iv.traits_html, '<br>') within group (order by iv.display_name)
          from vw_unit_weapon uw join vw_item_v iv on iv.item_id = uw.item_id
         where uw.unit_id = u.unit_id and uw.slot = 'SECONDARY') secondary_weapon_html,
       (select listagg(code, ', ') within group (order by code) from (
          select k.code from vw_unit_keyword uk join vw_term k on k.term_id = uk.keyword_term_id where uk.unit_id = u.unit_id
          union
          select k.code from vw_faction_keyword fk join vw_term k on k.term_id = fk.keyword_term_id where fk.faction_id = u.faction_id)) keywords,
       (select listagg(iv.display_name || nvl2(iv.traits, ' | ' || iv.traits, null), ' / ') within group (order by iv.display_name)
          from vw_unit_weapon uw join vw_item_v iv on iv.item_id = uw.item_id
         where uw.unit_id = u.unit_id and uw.slot = 'PRIMARY') primary_weapon,
       (select listagg(iv.display_name || nvl2(iv.traits, ' | ' || iv.traits, null), ' / ') within group (order by iv.display_name)
          from vw_unit_weapon uw join vw_item_v iv on iv.item_id = uw.item_id
         where uw.unit_id = u.unit_id and uw.slot = 'SECONDARY') secondary_weapon,
       u.status, u.notes
  from vw_unit u
  join vw_faction f on f.faction_id = u.faction_id
  left join vw_trait_list_v tl on tl.owner_type = 'UNIT' and tl.owner_id = u.unit_id;

--------------------------------------------------------------------------------
-- Classes and powers
--------------------------------------------------------------------------------
create or replace view vw_class_v as
select c.class_id, c.name, c.base_wounds, c.bonus_attribute_code, a.name bonus_attribute,
       tl.traits, tl.traits_html, c.sort_order, c.status
  from vw_class c
  left join vw_attribute a on a.attribute_code = c.bonus_attribute_code
  left join vw_trait_list_v tl on tl.owner_type = 'CLASS' and tl.owner_id = c.class_id;

create or replace view vw_power_v as
select p.power_id, p.name, p.strain, p.sustain, p.contested,
       case when p.strain is not null then 'STRAIN ' || p.strain || '. ' end
       || case when p.sustain = 'Y' then 'SUSTAIN. ' end || p.description full_text,
       p.description,
       case when p.universal = 'Y' then 'Every model with CHANNEL'
            when p.kind = 'DIRECTIVE' then
              (select listagg(c.name, ', ') within group (order by c.name)
                 from vw_class_trait ct
                 join vw_term t on t.term_id = ct.term_id and t.code = 'TACTICIAN'
                 join vw_class c on c.class_id = ct.class_id)
            else
       (select listagg(f.code || ' (' || a.name || ')', ', ') within group (order by f.sort_order, a.sort_order)
          from vw_power_access pa
          join vw_faction f on f.faction_id = pa.faction_id
          join vw_attribute a on a.attribute_code = pa.attribute_code
         where pa.power_id = p.power_id) end access_list,
       p.status, p.kind, p.universal
  from vw_power p;

--------------------------------------------------------------------------------
-- Data health: things to fix or review (admin dashboard)
--------------------------------------------------------------------------------
create or replace view vw_data_health_v as
select 'TERM_NO_DEFINITION' check_code, 'WARN' severity, t.term_type object_type, t.code object_name,
       'Has no definition text.' detail
  from vw_term t
 where t.definition is null and t.term_type <> 'KEYWORD' and t.status = 'ACTIVE'
union all
select 'TERM_UNUSED', 'INFO', t.term_type, t.code, 'Not used by any unit, item or class.'
  from vw_term t
 where t.term_type = 'TRAIT'
   and not exists (select 1 from vw_trait_base_v b where b.term_id = t.term_id)
union all
select 'KEYWORD_UNUSED', 'INFO', 'KEYWORD', t.code, 'No unit, faction, armor or ANTI-/HEALING trait uses it.'
  from vw_term t
 where t.term_type = 'KEYWORD'
   and not exists (select 1 from vw_unit_keyword x where x.keyword_term_id = t.term_id)
   and not exists (select 1 from vw_faction_keyword x where x.keyword_term_id = t.term_id)
   and not exists (select 1 from vw_armor x where x.keyword_term_id = t.term_id)
   and not exists (select 1 from vw_trait_base_v x where x.ref_term_id = t.term_id)
union all
select 'UNIT_NO_WEAPON', 'WARN', 'UNIT', u.name, 'Has no weapon.'
  from vw_unit u
 where not exists (select 1 from vw_unit_weapon w where w.unit_id = u.unit_id)
union all
select 'ITEM_EMPTY', 'INFO', i.item_type, i.display_name, 'No traits, rules text or munition type.'
  from vw_item_v i
 where i.traits is null and i.rules_text is null and i.munition_types is null
union all
select 'MUNITION_TYPE_NO_PROFILES', 'WARN', 'MUNITION_TYPE', t.code, 'A weapon can fire it, but no profile has this type.'
  from vw_term t
 where t.term_type = 'MUNITION_TYPE'
   and exists (select 1 from vw_item_trait it where it.ref_term_id = t.term_id)
   and not exists (select 1 from vw_item_munition_type m where m.munition_type_term_id = t.term_id);
comment on table vw_data_health_v is 'Review list for the admin dashboard: missing text, unused terms, empty profiles.';

select object_type, object_name from user_objects where status = 'INVALID' order by 1, 2;
