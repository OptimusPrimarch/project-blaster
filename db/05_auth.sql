--------------------------------------------------------------------------------
-- Voidwatch: sign-in hook for the APEX app
-- Set as the authentication scheme's post-authentication procedure:
--   vw_auth.post_login
--------------------------------------------------------------------------------

create or replace package vw_auth as

  -- Default role for a new account (APEX access-control role static id).
  c_default_role constant varchar2(30) := 'PLAYER';

  -- Runs after every successful sign-in:
  --   * records the player (display name from the Google profile on first sign-in)
  --   * gives a brand-new account the Player role
  --   * blocked players are signed out
  procedure post_login;

end vw_auth;
/

create or replace package body vw_auth as

  function claim (p_name in varchar2) return varchar2 is
  begin
    -- Social sign-in leaves the identity provider's user info parsed in APEX_JSON.
    return apex_json.get_varchar2(p_path => p_name);
  exception
    when others then return null;    -- not a social sign-in (e.g. workspace login)
  end claim;

  procedure post_login is
    l_user   varchar2(255) := apex_application.g_user;
    l_app    number        := apex_application.g_flow_id;
    l_name   varchar2(60);
    l_status vw_player.status%type;
  begin
    l_name := substr(coalesce(claim('given_name'), claim('name'), regexp_substr(l_user, '^[^@]+')), 1, 60);

    merge into vw_player p
    using (select l_user username from dual) s
       on (p.username = s.username)
     when matched then
       update set p.last_login_at = systimestamp
     when not matched then
       insert (username, display_name) values (l_user, l_name);

    select status into l_status from vw_player where username = l_user;
    if l_status = 'BLOCKED' then
      raise_application_error(-20100, 'This account has been blocked. Contact the game admin.');
    end if;

    if not apex_acl.has_user_any_roles(p_application_id => l_app, p_user_name => l_user) then
      apex_acl.add_user_role(p_application_id => l_app, p_user_name => l_user, p_role_static_id => c_default_role);
    end if;
  end post_login;

end vw_auth;
/

select object_type, object_name from user_objects where status = 'INVALID' order by 1, 2;
