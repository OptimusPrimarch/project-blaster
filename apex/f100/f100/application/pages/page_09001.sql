prompt --application/pages/page_09001
begin
--   Manifest
--     PAGE: 09001
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.1'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_flow_imp_page.create_page(
 p_id=>9001
,p_name=>'Signed Out'
,p_alias=>'SIGNED-OUT'
,p_step_title=>'Signed Out'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_page_is_public_y_n=>'Y'
,p_protection_level=>'C'
,p_page_component_map=>'18'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000009001001)
,p_plug_name=>'Signed Out'
,p_static_id=>'signed-out'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'htp.p(''<p>You are signed out of Voidwatch.</p>''',
'   || ''<p>You may still be signed in to Google in this browser. To use a different Google account, ''',
'   || ''sign out of Google first or use a private window.</p>''',
'   || ''<p><a class="t-Button t-Button--hot" href="''',
'   || apex_escape.html_attribute(apex_page.get_url(p_page => 1, p_session => 0))',
'   || ''">Sign in with Google</a></p>'');'))
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp.component_end;
end;
/
