prompt --workspace/credentials/app_100_push_notifications_credentials
begin
--   Manifest
--     CREDENTIAL: App 100 Push Notifications Credentials
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_imp_workspace.create_credential(
 p_id=>8808779169561284
,p_name=>'App 100 Push Notifications Credentials'
,p_static_id=>'app-100-push-notifications-credentials'
,p_authentication_type=>'KEY_PAIR'
,p_prompt_on_install=>false
);
wwv_flow_imp.component_end;
end;
/
