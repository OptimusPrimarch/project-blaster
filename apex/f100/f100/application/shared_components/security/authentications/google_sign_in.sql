prompt --application/shared_components/security/authentications/google_sign_in
begin
--   Manifest
--     AUTHENTICATION: Google Sign-In
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.1'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_flow_imp_shared.create_authentication(
 p_id=>wwv_flow_imp.id(71000000990001)
,p_name=>'Google Sign-In'
,p_static_id=>'google-sign-in'
,p_scheme_type=>'NATIVE_SOCIAL'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'additional_user_attributes', 'given_name,name',
  'authentication_provider', 'GOOGLE',
  'credential_store', 8962541248757905,
  'discovery_url', '',
  'scope', 'profile,email',
  'username', 'email')).to_clob
,p_invalid_session_type=>'LOGIN'
,p_logout_url=>'f?p=&APP_ID.:9001:0'
,p_post_auth_process=>'vw_auth.post_login'
,p_use_secure_cookie_yn=>'N'
,p_ras_mode=>0
);
wwv_flow_imp.component_end;
end;
/
