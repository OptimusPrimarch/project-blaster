prompt --application/shared_components/security/app_access_control/player
begin
--   Manifest
--     ACL ROLE: Player
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.1'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_flow_imp_shared.create_acl_role(
 p_id=>wwv_flow_imp.id(8605018915559884)
,p_static_id=>'PLAYER'
,p_name=>'Player'
,p_description=>'Every signed-in player: read rules, build squads, join games. Given automatically on first sign-in.'
,p_version_scn=>'SH256:vmP-ozbK0YK2PWJBw-FIve6SxhPxsqFi7yI6JPE-efc'
);
wwv_flow_imp.component_end;
end;
/
