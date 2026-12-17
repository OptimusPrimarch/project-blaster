prompt --workspace/credentials/google_oauth
begin
--   Manifest
--     CREDENTIAL: Google OAuth
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.1'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_imp_workspace.create_credential(
 p_id=>8962541248757905
,p_name=>'Google OAuth'
,p_static_id=>'google-oauth'
,p_authentication_type=>'OAUTH2_CLIENT_CREDENTIALS'
,p_prompt_on_install=>true
,p_oauth_token_request_type=>'BASIC'
);
wwv_flow_imp.component_end;
end;
/
