-- Playtest feedback: players add rulings, ideas and problems to the Playtest Log (pages 87 and 88, and the game board).
-- Uses VW_COMMENT, which was created with the schema but had no page. Run after 07_game.sql. Safe to re-run.
--
-- Anyone signed in can read all feedback and add their own. The author can change or delete it. An admin can change
-- or delete any of it, and is the only one who can set its status.
-- To take the feature out: put the old pages 81 and 87 back. The two extra columns do no harm if they stay.
set define off

declare
  l_n pls_integer;
begin
  select count(*) into l_n from user_tab_columns where table_name = 'VW_COMMENT' and column_name = 'KIND';
  if l_n = 0 then
    execute immediate 'alter table vw_comment add (kind varchar2(10) default ''OTHER'' not null
      constraint vw_comment_kind_ck check (kind in (''RULING'',''RULE'',''BALANCE'',''APP'',''OTHER'')))';
  end if;
  select count(*) into l_n from user_tab_columns where table_name = 'VW_COMMENT' and column_name = 'ROUND_NO';
  if l_n = 0 then
    execute immediate 'alter table vw_comment add (round_no number(3))';
  end if;
  -- Feedback can be about a game.
  select count(*) into l_n from user_constraints
   where constraint_name = 'VW_COMMENT_TARGET_CK' and search_condition_vc like '%''GAME''%';
  if l_n = 0 then
    execute immediate 'alter table vw_comment drop constraint vw_comment_target_ck';
    execute immediate 'alter table vw_comment add constraint vw_comment_target_ck
      check (target_type in (''TERM'',''UNIT'',''ITEM'',''CLASS'',''POWER'',''SECTION'',''GAME'',''GENERAL''))';
  end if;
end;
/

comment on column vw_comment.kind is 'What the feedback is about: RULING (a question or a ruling made at the table), RULE (rule change), BALANCE, APP or OTHER.';
comment on column vw_comment.round_no is 'Round the game was in when the feedback was written. Null when the game had ended or no game was picked.';

create or replace package vw_feedback_api as
  c_max_chars constant pls_integer := 2000;   -- the text box limit; 4000 bytes also holds accents and symbols

  -- 'Y' when the signed-in player may change or delete this entry: its author, or an admin.
  function can_edit (p_comment_id in number) return varchar2;
  function is_admin return varchar2;

  -- Adds an entry (p_comment_id null) or changes one. p_status counts only for admins; null keeps the status.
  procedure save_feedback (
    p_comment_id in out number,
    p_kind       in varchar2,
    p_body       in varchar2,
    p_game_id    in number,
    p_status     in varchar2 default null);
  procedure delete_feedback (p_comment_id in number);
end vw_feedback_api;
/

create or replace package body vw_feedback_api as

  procedure fail (p_msg in varchar2) is
  begin
    raise_application_error(-20300, p_msg);
  end fail;

  function is_admin return varchar2 is
  begin
    return case when apex_authorization.is_authorized('Administration Rights') then 'Y' else 'N' end;
  end is_admin;

  function can_edit (p_comment_id in number) return varchar2 is
    l_author vw_comment.created_by%type;
  begin
    select created_by into l_author from vw_comment where comment_id = p_comment_id;
    return case when l_author = vw_game_api.me then 'Y' else is_admin end;
  exception when no_data_found then
    return 'N';
  end can_edit;

  procedure assert_can_edit (p_comment_id in number) is
  begin
    if can_edit(p_comment_id) = 'N' then
      fail('Only the person who wrote this feedback, or an admin, can change it.');
    end if;
  end assert_can_edit;

  procedure save_feedback (
    p_comment_id in out number,
    p_kind       in varchar2,
    p_body       in varchar2,
    p_game_id    in number,
    p_status     in varchar2 default null)
  is
    l_body   varchar2(32767) := trim(replace(p_body, chr(13)));
    l_type   vw_comment.target_type%type := case when p_game_id is null then 'GENERAL' else 'GAME' end;
    l_round  vw_comment.round_no%type;
  begin
    if l_body is null then fail('Write your feedback first.'); end if;
    if length(l_body) > c_max_chars or lengthb(l_body) > 4000 then
      fail('That is too long. Shorten it, or add it as two entries.');
    end if;
    if p_kind is null or p_kind not in ('RULING', 'RULE', 'BALANCE', 'APP', 'OTHER') then
      fail('Pick what the feedback is about.');
    end if;

    if p_comment_id is null then
      if p_game_id is not null then
        begin
          select case when status = 'LIVE' then round_no end into l_round from vw_game where game_id = p_game_id;
        exception when no_data_found then
          fail('That game was deleted. Pick another game, or none.');
        end;
      end if;
      insert into vw_comment (target_type, target_id, kind, body, round_no)
      values (l_type, p_game_id, p_kind, l_body, l_round)
      returning comment_id into p_comment_id;
    else
      assert_can_edit(p_comment_id);
      update vw_comment
         set kind        = p_kind,
             body        = l_body,
             round_no    = case when target_id = p_game_id then round_no end,   -- the round belongs to the old game
             target_type = l_type,
             target_id   = p_game_id
       where comment_id = p_comment_id;
    end if;

    if p_status is not null and is_admin = 'Y' then
      update vw_comment
         set status      = p_status,
             resolved_by = case when p_status <> 'OPEN' then vw_game_api.me end,
             resolved_at = case when p_status <> 'OPEN' then systimestamp end
       where comment_id = p_comment_id and status <> p_status;
    end if;
  end save_feedback;

  procedure delete_feedback (p_comment_id in number) is
  begin
    assert_can_edit(p_comment_id);
    delete from vw_comment where comment_id = p_comment_id;
  end delete_feedback;

end vw_feedback_api;
/

select object_type, object_name from user_objects where status = 'INVALID' order by 1, 2;
