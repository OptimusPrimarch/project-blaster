-- "Back to game": the link that the Global Page (0) puts on every page while the player has a game in progress.
-- Run after 07_game.sql. Safe to re-run. To take the feature out: put the old page 0 back, then drop this procedure.
set define off

-- Which game, when the player is in more than one that has not ended:
--   1. the board they opened last since they signed in (page 81 keeps its code in the session);
--   2. else the game that changed last, if that was in the past 24 hours. An older game that nobody ended is
--      probably over, so it gets no link until the player opens its board again (from the Games page).
create or replace procedure vw_back_to_game is
  c_board constant number := 81;
  l_page  number := to_number(v('APP_PAGE_ID'));
  l_last  vw_game.share_code%type := substr(v('P81_CODE'), 1, 8);
begin
  -- The Spawn page has its own link when it was opened for a game.
  if l_page = c_board or (l_page = 85 and v('P85_GAME_CODE') is not null) then return; end if;
  for g in (select g.share_code, g.title, g.round_no, count(*) over () games
              from vw_game g join vw_game_player p on p.game_id = g.game_id
             where p.username = vw_game_api.me
               and g.status <> 'ENDED'
               and (g.share_code = l_last or g.updated_at > cast(systimestamp as timestamp) - interval '24' hour)
             order by case when g.share_code = l_last then 0 else 1 end, g.updated_at desc
             fetch first 1 row only) loop
    htp.p('<a id="vw-back" class="vw-back" data-code="' || apex_escape.html_attribute(g.share_code)
       || '" href="' || apex_escape.html_attribute(apex_page.get_url(p_page => c_board, p_items => 'P81_CODE', p_values => g.share_code))
       || '"><span class="fa fa-arrow-left" aria-hidden="true"></span><span class="vw-back-text">Back to game'
       || case when g.games > 1 then '<small>' || apex_escape.html(g.title) || '</small>' end  -- say which one
       || '</span></a>');
  end loop;
end vw_back_to_game;
/
