-- Voidlash, Spells, Creeds and Directives (docs/decisions.md, 2027-01-01; Changes 32 to 38). Run after 68.
-- Then run 04_views.sql and 07_game.sql. Exact-text replaces, safe to re-run: text edited in the app is left alone
-- and shows as NOT CHANGED below.
set define off

-- What a power is: a Spell, a Creed, a Directive, or a plain power (the Horde's, and Voidlash).
-- UNIVERSAL = Y: every model with CHANNEL (X) has it, with no rows in VW_POWER_ACCESS.
begin
  for c in (select null from dual
             where not exists (select null from user_tab_columns where table_name = 'VW_POWER' and column_name = 'KIND')) loop
    execute immediate q'~alter table vw_power add (
      kind       varchar2(10) default 'POWER' not null constraint vw_power_kind_ck check (kind in ('POWER','SPELL','CREED','DIRECTIVE')),
      universal  char(1) default 'N' not null constraint vw_power_universal_ck check (universal in ('Y','N')))~';
  end loop;
end;
/
comment on column vw_power.kind is 'SPELL (Warlock), CREED (Zealot), DIRECTIVE (models with TACTICIAN, no roll) or POWER (the Horde, and Voidlash).';
comment on column vw_power.universal is 'Y: every model with CHANNEL (X) has this power, whatever its faction and attribute.';
comment on column vw_power.contested is 'Y: the target can contest it (rulebook 11.4).';

-- Dictionary.
merge into vw_term t
using (select 'SPELL' code, 'CONCEPT' term_type, 'A Warlock''s power. It uses MIND and is mostly cast against enemy models.' definition from dual union all
       select 'CREED', 'CONCEPT', 'A Zealot''s power. It uses WILL and mostly helps friendly models.' from dual union all
       select 'DIRECTIVE', 'CONCEPT', 'An instruction that a model with TACTICIAN issues with the COMMAND action. It needs no roll. (Section 12.2)' from dual union all
       select 'TACTICIAN', 'TRAIT', 'This model can issue Directives with the COMMAND action (Section 12.2).' from dual) s
   on (t.code = s.code)
 when not matched then insert (code, term_type, definition) values (s.code, s.term_type, s.definition);

update vw_term
   set definition = definition || ' This model always has the power Voidlash (Section 11.7).'
 where code = 'CHANNEL (X)' and dbms_lob.instr(definition, 'Voidlash') = 0;
update vw_term set definition = replace(definition, 'divine litanies', 'Creeds') where code = 'WILL';
update vw_term
   set definition = replace(definition, 'change which aura is active, or issue orders (Section 3.2, 12).',
                                        'issue a Directive, or change which aura is active (Section 3.3, 12).')
 where code = 'COMMAND';

-- The Commander issues Directives.
declare
  l_class number;
  l_n     number;
begin
  select class_id into l_class from vw_class where name = 'Commander';
  select count(*) into l_n from vw_class_trait ct join vw_term t on t.term_id = ct.term_id
   where ct.class_id = l_class and t.code = 'TACTICIAN';
  if l_n = 0 then vw_catalog.class_trait(l_class, 'TACTICIAN', p_seq => 10); end if;
end;
/

-- Powers. A power is found by its old or new name, so its id stays the same.
declare
  procedure pw (p_name varchar2, p_kind varchar2, p_strain number, p_sustain varchar2, p_contested varchar2, p_text varchar2,
                p_attr varchar2 default null, p_old varchar2 default null, p_universal varchar2 default 'N') is
    l_id number;
  begin
    select max(power_id) into l_id from vw_power where name in (p_name, p_old);
    if l_id is null then
      insert into vw_power (name, description, strain, sustain, contested, kind, universal)
      values (p_name, p_text, p_strain, p_sustain, p_contested, p_kind, p_universal) returning power_id into l_id;
    else
      update vw_power set name = p_name, description = p_text, strain = p_strain, sustain = p_sustain,
             contested = p_contested, kind = p_kind, universal = p_universal
       where power_id = l_id;
    end if;
    if p_attr is not null then
      delete from vw_power_access
       where power_id = l_id and faction_id = vw_catalog.faction_id('VOIDWATCH') and attribute_code <> p_attr;
      insert into vw_power_access (power_id, faction_id, attribute_code)
      select l_id, vw_catalog.faction_id('VOIDWATCH'), p_attr from dual
       where not exists (select null from vw_power_access
                          where power_id = l_id and faction_id = vw_catalog.faction_id('VOIDWATCH') and attribute_code = p_attr);
    end if;
  end pw;
begin
  pw('Voidlash', 'POWER', 1, 'N', 'N', 'Choose an enemy model within 18" and in line of sight. It cannot be DOWNED. It takes 1 wound. If the Channel roll has at least 1 critical, it takes 2 wounds instead. These wounds ignore ARM. The target cannot contest this power.', p_universal => 'Y');

  pw('Psionic Lance', 'SPELL', 3, 'N', 'Y', 'Choose an enemy model in line of sight. It takes 1 wound for each success on the Channel roll. These wounds ignore ARM. If the target has PSIONIC, subtract its ARM.', 'MND');
  pw('Inferno', 'SPELL', 3, 'N', 'N', 'Choose a point in line of sight and scatter it, with this model''s MIND as the TN. Resolve a BLAST attack there: BLAST 2, BURN 4, TEMPLATE (B).', 'MND');
  pw('Void Burst', 'SPELL', 2, 'N', 'N', 'Each enemy model within 3" of this model takes 2 hits. Subtract ARM.', 'MND');
  pw('Sunder Armor', 'SPELL', 2, 'N', 'Y', 'Choose an enemy model within 18" and in line of sight. Until the end of the round, its ARM is 2 lower, to a minimum of 0.', 'MND');
  pw('Grasping Void', 'SPELL', 3, 'N', 'Y', 'Choose an enemy model within 18" and in line of sight. It gains 1 PINNED token.', 'MND');
  pw('Veil Sight', 'SPELL', 2, 'N', 'N', 'Each enemy model in line of sight loses SHROUD. It cannot gain SHROUD until the end of the round. Do not resolve SHADOW.', 'MND');

  pw('Exhort Violence', 'CREED', 2, 'Y', 'N', 'Friendly models within 8" add BRUTAL 2 to their melee attacks.', 'WIL');
  pw('Aegis', 'CREED', 2, 'Y', 'N', 'Friendly models within 8" treat their ARM as 1 higher.', 'WIL', 'Psionic Shield');
  pw('Empowered by Purity', 'CREED', 2, 'Y', 'N', 'Friendly models within 8" cannot gain PINNED or STUNNED tokens.', 'WIL');
  pw('We Do Not Fall', 'CREED', 2, 'N', 'N', 'Choose a friendly model within 8". It regains 1 lost wound, or 1d5 if the Channel roll scores 3 or more successes. It can be DOWNED.', 'WIL');
  pw('Living Weapons', 'CREED', 3, 'N', 'N', 'Choose another friendly model within 8". It can immediately take a STRIKE action for 0 AP. This does not count toward its limit of attack actions.', 'WIL');
  pw('Retribution', 'CREED', 2, 'N', 'N', 'Manifest this power for 0 AP after an attack wounds this model. The attacker takes half of those wounds, to a minimum of 1. These wounds ignore ARM. The attacker cannot contest this power. Use it once in each round.', 'WIL');

  pw('Mark Target', 'DIRECTIVE', null, 'N', 'N', 'Choose an enemy model in line of sight that does not have SHROUD. It becomes TARGETED.');
  pw('Weak Points', 'DIRECTIVE', null, 'N', 'N', 'Until the end of the round, the chosen model''s ranged attacks add 1 to their PEN. A weapon without PEN counts as PEN 1.');
  pw('Covering Fire', 'DIRECTIVE', null, 'N', 'N', 'The chosen model gains 1 OVERWATCH token.');
  pw('Bound Forward', 'DIRECTIVE', null, 'N', 'N', 'The chosen model immediately moves up to half its SPEED. It cannot be PINNED. Enemies cannot react to this move.');
  pw('Double Time', 'DIRECTIVE', null, 'N', 'N', 'Until the end of the round, each friendly model now within 8" adds 2" to its SPEED.');
  pw('On Your Feet', 'DIRECTIVE', null, 'N', 'N', 'The chosen model loses all of its PINNED and STUNNED tokens.');

  update vw_power set status = 'RETIRED' where name in ('Bolster', 'Expedience', 'Exalted Rage') and status <> 'RETIRED';
  -- The Horde's powers that target 1 model: contested, as Section 11.4 already said.
  update vw_power set contested = 'Y' where name in ('Venomous Thoughts', 'Psionic Maw') and contested <> 'Y';
end;
/

-- Rulebook: new Sections 11.7 and 12.2.
insert into vw_book_section (parent_id, seq, num, slug, title, status, body_md)
select p.section_id, 70, '11.7', 'universal-power', 'Universal Power', 'PUBLISHED',
       q'~Every model with CHANNEL (X) has the power Voidlash, in addition to its other powers. Voidlash uses the attribute in the model's CHANNEL (X) trait. If the model has both attributes, the player chooses one.~'
  from vw_book_section p
 where p.slug = 'channeling' and not exists (select null from vw_book_section where slug = 'universal-power');

insert into vw_book_section (parent_id, seq, num, slug, title, status, body_md)
select p.section_id, 20, '12.2', 'directives', 'Directives', 'PUBLISHED',
       q'~A model with TACTICIAN can issue Directives. It takes the COMMAND action (1 AP) and chooses 1 Directive. No roll is needed.

- Unless the Directive says otherwise, choose another friendly model within 12". Line of sight is not needed.
- A model can issue each Directive only once in each activation.
- The same Directive does not stack with itself.
- A Directive is not a power. Enemies cannot contest it.
- COMMAND is a Movement action, so a PINNED model cannot issue a Directive. A STUNNED model can.~'
  from vw_book_section p
 where p.slug = 'auras' and not exists (select null from vw_book_section where slug = 'directives');

update vw_book_section
   set body_md = body_md || chr(10) || chr(10) || 'A model can manifest each power only once in each activation. A power cannot target an enemy model with SHROUD. A power is not an attack, unless its text says so. The same power does not stack with itself.'
 where slug = 'channel-action' and dbms_lob.instr(body_md, 'only once in each activation') = 0;

update vw_book_section
   set body_md = replace(replace(body_md, 'An enemy that is the target of an offensive power can contest it.',
                                          'An enemy that is the target of a power can contest it, unless the power says that it cannot.'),
         'The target rolls 4d10 against the attribute that the power names: usually WILL for psychic effects and MIND for hacking.',
         'The target rolls 4d10 against its WILL, unless the power names another attribute.')
 where slug = 'contested-channels';

update vw_book_section set body_md = replace(body_md, 'divine litanies', 'Creeds')
 where slug in ('attributes', 'channeling', 'channeling-attributes');
update vw_book_section set body_md = replace(body_md, 'A Knight has two litanies.', 'A Knight has 2 auras.') where slug = 'aura-rules';
update vw_book_section set body_md = replace(body_md, 'COMMAND: swap auras, issue orders', 'COMMAND: issue a Directive, swap auras') where slug = 'action-tags';
update vw_book_section
   set body_md = replace(body_md, 'The model issues an order or swaps its active aura ({{sec:aura-rules}}).',
                                  'The model issues a Directive ({{sec:directives}}) or swaps its active aura ({{sec:aura-rules}}).')
 where slug = 'command';
update vw_book_section set body_md = replace(body_md, 'Issues an order or changes its active aura.', 'Issues a Directive or changes its active aura.') where slug = 'qr-actions';
update vw_book_section
   set body_md = replace(body_md, '- **Contest:** an enemy that is the target of the power can contest it for free. If it wins, the power fails.',
         '- **Contest:** an enemy that is the target of the power can contest it for free with WILL, unless the power says that it cannot. If it wins, the power fails.' || chr(10)
         || '- **Limit:** a model can use each power once in each activation. It cannot target an enemy with SHROUD.' || chr(10)
         || '- **Voidlash:** every model that channels has this power. STRAIN 1, 18": 1 wound, or 2 with a critical. It ignores ARM.')
 where slug = 'channel-sequence';

commit;

select slug what, case when regexp_like(body_md, 'Voidlash|Directive|Creeds|2 auras|only once in each|unless the power says') then 'OK' else 'NOT CHANGED' end result
  from vw_book_section
 where slug in ('universal-power', 'directives', 'channel-action', 'contested-channels', 'attributes', 'channeling', 'channeling-attributes',
                'aura-rules', 'action-tags', 'command', 'qr-actions', 'channel-sequence')
union all
select code, case when regexp_like(definition, 'Voidlash|Directive|TACTICIAN|Creeds|power\.') then 'OK' else 'NOT CHANGED' end
  from vw_term where code in ('CHANNEL (X)', 'WILL', 'COMMAND', 'SPELL', 'CREED', 'DIRECTIVE', 'TACTICIAN');
select 'litanies or orders left in', slug from vw_book_section where regexp_like(body_md, 'litan|issues? an? ?order', 'i');
select kind, name, strain, sustain, contested, universal, status from vw_power order by kind, name;
