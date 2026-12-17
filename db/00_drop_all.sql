--------------------------------------------------------------------------------
-- Voidwatch: drop every VW_ object in this schema (clean reset).
-- DESTRUCTIVE: deletes all Voidwatch tables and data. Run only to rebuild from scratch.
--------------------------------------------------------------------------------
begin
  for o in (select object_name, object_type
              from user_objects
             where object_name like 'VW\_%' escape '\'
               and object_type in ('VIEW','PACKAGE','PROCEDURE','FUNCTION','TABLE')
             order by decode(object_type, 'VIEW', 1, 'PACKAGE', 2, 'PROCEDURE', 3, 'FUNCTION', 4, 5))
  loop
    begin
      if o.object_type = 'TABLE' then
        execute immediate 'drop table "' || o.object_name || '" cascade constraints purge';
      else
        execute immediate 'drop ' || o.object_type || ' "' || o.object_name || '"';
      end if;
    exception
      when others then
        if sqlcode != -942 and sqlcode != -4043 then raise; end if;   -- already gone via cascade
    end;
  end loop;
end;
/
