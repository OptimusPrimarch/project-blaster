--------------------------------------------------------------------------------
-- Voidwatch: audit columns, foreign-key indexes, and change-log triggers
--
-- VW_SCHEMA_UTIL is re-runnable. After you add or change a table, run:
--   begin vw_schema_util.refresh_all; end;
-- It will:
--   1. add the standard audit columns to any VW_ table missing them
--   2. index any foreign key that has no supporting index (Oracle doesn't do this
--      automatically; unindexed foreign keys make deletes and locking slow)
--   3. regenerate one trigger per table that stamps the audit columns and, for
--      rules/catalog tables, writes column-level history to VW_CHANGE_LOG
--------------------------------------------------------------------------------

create or replace package vw_audit as
  -- Who is making the change: the APEX user when called from APEX, else the DB user.
  function current_user_name return varchar2;

  -- Turn change logging off for bulk loads in this session (stamping still happens).
  procedure set_logging (p_enabled in boolean);
  function  logging_enabled return boolean;

  procedure log_change (
    p_table_name  in varchar2,
    p_row_key     in varchar2,
    p_operation   in varchar2,
    p_column_name in varchar2 default null,
    p_old_value   in varchar2 default null,
    p_new_value   in varchar2 default null);
end vw_audit;
/

create or replace package body vw_audit as
  g_logging boolean := true;

  function current_user_name return varchar2 is
  begin
    return coalesce(sys_context('APEX$SESSION', 'APP_USER'), sys_context('USERENV', 'SESSION_USER'));
  end current_user_name;

  procedure set_logging (p_enabled in boolean) is
  begin
    g_logging := p_enabled;
  end set_logging;

  function logging_enabled return boolean is
  begin
    return g_logging;
  end logging_enabled;

  procedure log_change (
    p_table_name  in varchar2,
    p_row_key     in varchar2,
    p_operation   in varchar2,
    p_column_name in varchar2 default null,
    p_old_value   in varchar2 default null,
    p_new_value   in varchar2 default null) is
  begin
    insert into vw_change_log (table_name, row_key, operation, column_name, old_value, new_value, changed_by)
    values (p_table_name, substr(p_row_key, 1, 200), p_operation, p_column_name,
            substr(p_old_value, 1, 4000), substr(p_new_value, 1, 4000), current_user_name);
  end log_change;
end vw_audit;
/

create or replace package vw_schema_util authid current_user as
  -- Invoker's rights: DDL privileges granted through roles (e.g. RESOURCE) only apply this way.
  procedure add_audit_columns;
  procedure index_foreign_keys;
  procedure generate_triggers;
  procedure refresh_all;
end vw_schema_util;
/

create or replace package body vw_schema_util as

  c_audit_cols constant varchar2(200) := ',CREATED_BY,CREATED_AT,UPDATED_BY,UPDATED_AT,ROW_VERSION,';

  -- Rules/catalog tables get column-level history. Player and game tables only
  -- get their audit columns stamped (they change constantly during play).
  function is_logged (p_table in varchar2) return boolean is
  begin
    return p_table not like 'VW\_GAME%' escape '\'
       and p_table not in ('VW_PLAYER','VW_SQUAD','VW_KNIGHT','VW_KNIGHT_ITEM','VW_COMMENT','VW_CHANGE_LOG','VW_BOOK_RELEASE');
  end is_logged;

  procedure run (p_sql in clob) is
  begin
    execute immediate p_sql;
  end run;

  procedure add_audit_columns is
    procedure add_if_missing (p_table varchar2, p_col varchar2, p_def varchar2) is
      l_n pls_integer;
    begin
      select count(*) into l_n from user_tab_columns where table_name = p_table and column_name = p_col;
      if l_n = 0 then
        run('alter table ' || p_table || ' add (' || p_col || ' ' || p_def || ')');
      end if;
    end add_if_missing;
  begin
    for t in (select table_name from user_tables
               where table_name like 'VW\_%' escape '\' and table_name <> 'VW_CHANGE_LOG')
    loop
      add_if_missing(t.table_name, 'CREATED_BY',  'varchar2(255)');
      add_if_missing(t.table_name, 'CREATED_AT',  'timestamp');
      add_if_missing(t.table_name, 'UPDATED_BY',  'varchar2(255)');
      add_if_missing(t.table_name, 'UPDATED_AT',  'timestamp');
      add_if_missing(t.table_name, 'ROW_VERSION', 'number default 1 not null');
    end loop;
  end add_audit_columns;

  procedure index_foreign_keys is
    l_covered pls_integer;
    l_name    varchar2(128);
  begin
    for fk in (select c.constraint_name, c.table_name,
                      listagg(cc.column_name, ',') within group (order by cc.position) as cols
                 from user_constraints c
                 join user_cons_columns cc on cc.constraint_name = c.constraint_name
                where c.constraint_type = 'R'
                  and c.table_name like 'VW\_%' escape '\'
                group by c.constraint_name, c.table_name)
    loop
      select count(*) into l_covered
        from (select listagg(ic.column_name, ',') within group (order by ic.column_position) as cols
                from user_ind_columns ic
               where ic.table_name = fk.table_name
               group by ic.index_name)
       where cols = fk.cols or cols like fk.cols || ',%';

      if l_covered = 0 then
        l_name := substr(regexp_replace(fk.constraint_name, '_FK$', ''), 1, 125) || '_IX';
        run('create index ' || l_name || ' on ' || fk.table_name || ' (' || fk.cols || ')');
      end if;
    end loop;
  end index_foreign_keys;

  procedure generate_triggers is
    l_sql     clob;
    l_key_new varchar2(1000);
    l_key_old varchar2(1000);
    l_cols    clob;
  begin
    for t in (select table_name from user_tables
               where table_name like 'VW\_%' escape '\' and table_name <> 'VW_CHANGE_LOG'
               order by table_name)
    loop
      -- Primary key as "col1|col2" for the change log.
      select listagg('to_char(:new.' || cc.column_name || ')', q'[ || '|' || ]') within group (order by cc.position),
             listagg('to_char(:old.' || cc.column_name || ')', q'[ || '|' || ]') within group (order by cc.position)
        into l_key_new, l_key_old
        from user_constraints c
        join user_cons_columns cc on cc.constraint_name = c.constraint_name
       where c.table_name = t.table_name and c.constraint_type = 'P';

      l_cols := null;
      if is_logged(t.table_name) then
        for c in (select column_name, data_type from user_tab_columns
                   where table_name = t.table_name
                     and instr(c_audit_cols, ',' || column_name || ',') = 0
                     and data_type not in ('BLOB','RAW','LONG RAW')
                   order by column_id)
        loop
          if c.data_type = 'CLOB' then
            l_cols := l_cols ||
              '      if (dbms_lob.compare(:old.' || c.column_name || ', :new.' || c.column_name || ') <> 0)' ||
              ' or (:old.' || c.column_name || ' is null and :new.' || c.column_name || ' is not null)' ||
              ' or (:old.' || c.column_name || ' is not null and :new.' || c.column_name || ' is null) then' || chr(10) ||
              '        vw_audit.log_change(''' || t.table_name || ''', l_key, ''U'', ''' || c.column_name || ''',' ||
              ' dbms_lob.substr(:old.' || c.column_name || ', 1000, 1), dbms_lob.substr(:new.' || c.column_name || ', 1000, 1));' || chr(10) ||
              '      end if;' || chr(10);
          else
            l_cols := l_cols ||
              '      if (:old.' || c.column_name || ' <> :new.' || c.column_name || ')' ||
              ' or (:old.' || c.column_name || ' is null and :new.' || c.column_name || ' is not null)' ||
              ' or (:old.' || c.column_name || ' is not null and :new.' || c.column_name || ' is null) then' || chr(10) ||
              '        vw_audit.log_change(''' || t.table_name || ''', l_key, ''U'', ''' || c.column_name || ''',' ||
              ' to_char(:old.' || c.column_name || '), to_char(:new.' || c.column_name || '));' || chr(10) ||
              '      end if;' || chr(10);
          end if;
        end loop;
      end if;

      l_sql :=
        'create or replace trigger ' || substr(t.table_name, 1, 120) || '_AUD' || chr(10) ||
        'before insert or update or delete on ' || t.table_name || chr(10) ||
        'for each row' || chr(10) ||
        'declare' || chr(10) ||
        '  l_user varchar2(255) := vw_audit.current_user_name;' || chr(10) ||
        '  l_key  varchar2(1000);' || chr(10) ||
        'begin' || chr(10) ||
        '  -- Generated by vw_schema_util.generate_triggers. Do not edit by hand.' || chr(10) ||
        '  if inserting then' || chr(10) ||
        '    :new.created_by := l_user; :new.created_at := systimestamp;' || chr(10) ||
        '    :new.updated_by := l_user; :new.updated_at := systimestamp;' || chr(10) ||
        '    :new.row_version := 1;' || chr(10) ||
        '  elsif updating then' || chr(10) ||
        '    :new.created_by := :old.created_by; :new.created_at := :old.created_at;' || chr(10) ||
        '    :new.updated_by := l_user; :new.updated_at := systimestamp;' || chr(10) ||
        '    :new.row_version := nvl(:old.row_version, 0) + 1;' || chr(10) ||
        '  end if;' || chr(10);

      if is_logged(t.table_name) then
        l_sql := l_sql ||
        '  if vw_audit.logging_enabled then' || chr(10) ||
        '    l_key := case when deleting then ' || l_key_old || ' else ' || l_key_new || ' end;' || chr(10) ||
        '    if inserting then' || chr(10) ||
        '      vw_audit.log_change(''' || t.table_name || ''', l_key, ''I'');' || chr(10) ||
        '    elsif deleting then' || chr(10) ||
        '      vw_audit.log_change(''' || t.table_name || ''', l_key, ''D'');' || chr(10) ||
        '    else' || chr(10) ||
        nvl(l_cols, '      null;' || chr(10)) ||
        '    end if;' || chr(10) ||
        '  end if;' || chr(10);
      end if;

      l_sql := l_sql || 'end;';
      run(l_sql);
    end loop;
  end generate_triggers;

  procedure refresh_all is
  begin
    add_audit_columns;
    index_foreign_keys;
    generate_triggers;
  end refresh_all;

end vw_schema_util;
/

begin
  vw_schema_util.refresh_all;
end;
/

-- Anything listed here failed to compile:
select object_type, object_name from user_objects where status = 'INVALID' order by 1, 2;
