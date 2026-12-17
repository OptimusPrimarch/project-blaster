--------------------------------------------------------------------------------
-- Voidwatch: VW_CATALOG package
-- Lookups by name/code (clear errors instead of silent NULLs) and the one place
-- trait assignments are written, so every value is checked against its term:
--   NUMBER / DISTANCE  -> optional number         (BRUTAL 1, SWEEP 3", bare STUN)
--   TERM_REF           -> required term of the right type (ANTI-INFANTRY)
--   ATTRIBUTE_REF      -> required attribute       (CHANNEL (WILL))
--   TRAIT_REF          -> no value; children via p_parent (AURA (ACCURATE 1))
--   NONE               -> no value
-- Used by the load scripts now and by the APEX admin pages later.
--------------------------------------------------------------------------------

create or replace package vw_catalog as

  -- Lookups (raise ORA-20001 with the missing key)
  function term_id      (p_code in varchar2) return number;
  function faction_id   (p_code in varchar2) return number;
  function class_id     (p_name in varchar2) return number;
  function unit_id      (p_name in varchar2, p_faction in varchar2 default null) return number;
  function item_id      (p_type in varchar2, p_name in varchar2, p_faction in varchar2 default null,
                         p_variant in varchar2 default null) return number;
  function power_id     (p_name in varchar2) return number;

  -- Resolve a word that may be a code or an alias (returns NULL if neither).
  function resolve_term_id (p_text in varchar2) return number;

  -- Trait writers. The new_* functions return the new row id (needed for nesting).
  function new_item_trait  (p_item_id in number, p_code in varchar2, p_num in number default null,
                            p_ref in varchar2 default null, p_attr in varchar2 default null,
                            p_parent in number default null, p_seq in number default null) return number;
  procedure item_trait     (p_item_id in number, p_code in varchar2, p_num in number default null,
                            p_ref in varchar2 default null, p_attr in varchar2 default null,
                            p_parent in number default null, p_seq in number default null);

  function new_unit_trait  (p_unit_id in number, p_code in varchar2, p_num in number default null,
                            p_ref in varchar2 default null, p_attr in varchar2 default null,
                            p_parent in number default null, p_seq in number default null) return number;
  procedure unit_trait     (p_unit_id in number, p_code in varchar2, p_num in number default null,
                            p_ref in varchar2 default null, p_attr in varchar2 default null,
                            p_parent in number default null, p_seq in number default null);

  function new_class_trait (p_class_id in number, p_code in varchar2, p_num in number default null,
                            p_ref in varchar2 default null, p_attr in varchar2 default null,
                            p_parent in number default null, p_seq in number default null) return number;
  procedure class_trait    (p_class_id in number, p_code in varchar2, p_num in number default null,
                            p_ref in varchar2 default null, p_attr in varchar2 default null,
                            p_parent in number default null, p_seq in number default null);

end vw_catalog;
/

create or replace package body vw_catalog as

  procedure not_found (p_what in varchar2, p_key in varchar2) is
  begin
    raise_application_error(-20001, 'Unknown ' || p_what || ': ' || p_key);
  end not_found;

  function term_id (p_code in varchar2) return number is
    l_id number;
  begin
    select term_id into l_id from vw_term where code = upper(trim(p_code));
    return l_id;
  exception when no_data_found then not_found('term', p_code);
  end term_id;

  function resolve_term_id (p_text in varchar2) return number is
    l_id number;
  begin
    select term_id into l_id from vw_term where code = upper(trim(p_text));
    return l_id;
  exception when no_data_found then
    begin
      select term_id into l_id from vw_term_alias where alias_text = upper(trim(p_text));
      return l_id;
    exception when no_data_found then return null;
    end;
  end resolve_term_id;

  function faction_id (p_code in varchar2) return number is
    l_id number;
  begin
    select faction_id into l_id from vw_faction where code = upper(trim(p_code));
    return l_id;
  exception when no_data_found then not_found('faction', p_code);
  end faction_id;

  function class_id (p_name in varchar2) return number is
    l_id number;
  begin
    select class_id into l_id from vw_class where upper(name) = upper(trim(p_name));
    return l_id;
  exception when no_data_found then not_found('class', p_name);
  end class_id;

  function unit_id (p_name in varchar2, p_faction in varchar2 default null) return number is
    l_id number;
  begin
    select u.unit_id into l_id
      from vw_unit u join vw_faction f on f.faction_id = u.faction_id
     where upper(u.name) = upper(trim(p_name))
       and (p_faction is null or f.code = upper(p_faction));
    return l_id;
  exception
    when no_data_found then not_found('unit', p_name);
    when too_many_rows then raise_application_error(-20002, 'Unit name in several factions, pass p_faction: ' || p_name);
  end unit_id;

  function item_id (p_type in varchar2, p_name in varchar2, p_faction in varchar2 default null,
                    p_variant in varchar2 default null) return number is
    l_id number;
  begin
    select i.item_id into l_id
      from vw_item i join vw_faction f on f.faction_id = i.faction_id
     where i.item_type = upper(p_type)
       and upper(i.name) = upper(trim(p_name))
       and (p_faction is null or f.code = upper(p_faction))
       and ((p_variant is null and i.variant_label is null) or upper(i.variant_label) = upper(p_variant));
    return l_id;
  exception
    when no_data_found then not_found(lower(p_type), p_name || case when p_variant is not null then ' (' || p_variant || ')' end);
    when too_many_rows then raise_application_error(-20002, 'Item name in several factions, pass p_faction: ' || p_name);
  end item_id;

  function power_id (p_name in varchar2) return number is
    l_id number;
  begin
    select power_id into l_id from vw_power where upper(name) = upper(trim(p_name));
    return l_id;
  exception when no_data_found then not_found('power', p_name);
  end power_id;

  -- Checks a value against the term's value_kind; returns the resolved ids.
  procedure check_value (p_code in varchar2, p_num in number, p_ref in varchar2, p_attr in varchar2,
                         o_term_id out number, o_ref_id out number, o_attr out varchar2) is
    l_kind     vw_term.value_kind%type;
    l_ref_type vw_term.value_ref_type%type;
    l_ref_kind vw_term.term_type%type;
  begin
    select term_id, value_kind, value_ref_type into o_term_id, l_kind, l_ref_type
      from vw_term where code = upper(trim(p_code));

    if l_kind in ('NUMBER','DISTANCE') then
      if p_ref is not null or p_attr is not null then
        raise_application_error(-20010, p_code || ' takes a number, not a reference');
      end if;
    elsif l_kind = 'TERM_REF' then
      if p_ref is null then raise_application_error(-20010, p_code || ' needs a ' || l_ref_type); end if;
      o_ref_id := resolve_term_id(p_ref);
      if o_ref_id is null then not_found(lower(l_ref_type), p_ref); end if;
      select term_type into l_ref_kind from vw_term where term_id = o_ref_id;
      if l_ref_kind <> l_ref_type then
        raise_application_error(-20010, p_code || ' needs a ' || l_ref_type || '; ' || p_ref || ' is a ' || l_ref_kind);
      end if;
    elsif l_kind = 'ATTRIBUTE_REF' then
      if p_attr is null then raise_application_error(-20010, p_code || ' needs an attribute'); end if;
      o_attr := upper(p_attr);
    elsif p_num is not null or p_ref is not null or p_attr is not null then
      raise_application_error(-20010, p_code || ' takes no value');
    end if;
  exception when no_data_found then not_found('term', p_code);
  end check_value;

  function new_item_trait (p_item_id in number, p_code in varchar2, p_num in number default null,
                           p_ref in varchar2 default null, p_attr in varchar2 default null,
                           p_parent in number default null, p_seq in number default null) return number is
    l_term number; l_ref number; l_attr varchar2(3); l_id number;
  begin
    check_value(p_code, p_num, p_ref, p_attr, l_term, l_ref, l_attr);
    insert into vw_item_trait (item_id, term_id, num_value, ref_term_id, ref_attribute_code, parent_id, seq)
    values (p_item_id, l_term, p_num, l_ref, l_attr, p_parent, nvl(p_seq, 10))
    returning item_trait_id into l_id;
    return l_id;
  end new_item_trait;

  procedure item_trait (p_item_id in number, p_code in varchar2, p_num in number default null,
                        p_ref in varchar2 default null, p_attr in varchar2 default null,
                        p_parent in number default null, p_seq in number default null) is
    l_id number;
  begin
    l_id := new_item_trait(p_item_id, p_code, p_num, p_ref, p_attr, p_parent, p_seq);
  end item_trait;

  function new_unit_trait (p_unit_id in number, p_code in varchar2, p_num in number default null,
                           p_ref in varchar2 default null, p_attr in varchar2 default null,
                           p_parent in number default null, p_seq in number default null) return number is
    l_term number; l_ref number; l_attr varchar2(3); l_id number;
  begin
    check_value(p_code, p_num, p_ref, p_attr, l_term, l_ref, l_attr);
    insert into vw_unit_trait (unit_id, term_id, num_value, ref_term_id, ref_attribute_code, parent_id, seq)
    values (p_unit_id, l_term, p_num, l_ref, l_attr, p_parent, nvl(p_seq, 10))
    returning unit_trait_id into l_id;
    return l_id;
  end new_unit_trait;

  procedure unit_trait (p_unit_id in number, p_code in varchar2, p_num in number default null,
                        p_ref in varchar2 default null, p_attr in varchar2 default null,
                        p_parent in number default null, p_seq in number default null) is
    l_id number;
  begin
    l_id := new_unit_trait(p_unit_id, p_code, p_num, p_ref, p_attr, p_parent, p_seq);
  end unit_trait;

  function new_class_trait (p_class_id in number, p_code in varchar2, p_num in number default null,
                            p_ref in varchar2 default null, p_attr in varchar2 default null,
                            p_parent in number default null, p_seq in number default null) return number is
    l_term number; l_ref number; l_attr varchar2(3); l_id number;
  begin
    check_value(p_code, p_num, p_ref, p_attr, l_term, l_ref, l_attr);
    insert into vw_class_trait (class_id, term_id, num_value, ref_term_id, ref_attribute_code, parent_id, seq)
    values (p_class_id, l_term, p_num, l_ref, l_attr, p_parent, nvl(p_seq, 10))
    returning class_trait_id into l_id;
    return l_id;
  end new_class_trait;

  procedure class_trait (p_class_id in number, p_code in varchar2, p_num in number default null,
                         p_ref in varchar2 default null, p_attr in varchar2 default null,
                         p_parent in number default null, p_seq in number default null) is
    l_id number;
  begin
    l_id := new_class_trait(p_class_id, p_code, p_num, p_ref, p_attr, p_parent, p_seq);
  end class_trait;

end vw_catalog;
/

select object_type, object_name from user_objects where status = 'INVALID' order by 1, 2;
