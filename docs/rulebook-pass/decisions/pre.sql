-- D8 (docs/rulebook-pass/README.md): SMOKE takes a value, SMOKE (X), where X is the persistence TN.
-- The old name stays as an alias, so "SMOKE" in text and on cards still finds it.
update vw_term set code = 'SMOKE (X)', value_kind = 'NUMBER' where code = 'SMOKE';
insert into vw_term_alias (alias_text, term_id, alias_kind)
select 'SMOKE', term_id, 'LEGACY' from vw_term
 where code = 'SMOKE (X)' and not exists (select 1 from vw_term_alias where alias_text = 'SMOKE');
commit;
