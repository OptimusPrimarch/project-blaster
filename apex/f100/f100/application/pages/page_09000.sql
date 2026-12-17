prompt --application/pages/page_09000
begin
--   Manifest
--     PAGE: 09000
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
 p_id=>9000
,p_name=>'Privacy'
,p_alias=>'PRIVACY'
,p_step_title=>'Privacy Policy'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_page_is_public_y_n=>'Y'
,p_protection_level=>'C'
,p_page_component_map=>'18'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000009000001)
,p_plug_name=>'Privacy Policy'
,p_static_id=>'privacy-policy'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_display_point=>'BODY'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<p><strong>Voidwatch</strong> is a free companion app for a tabletop wargame, run by one person for a small group of players. It is not a business.</p>',
'<h3>What we store</h3>',
'<ul>',
'<li><strong>Your Google account email</strong>, used only as your sign-in identity. Other players never see it.</li>',
'<li><strong>A display name</strong> (your Google first name to start with). Other players see this; you can change it.</li>',
'<li><strong>When you sign in</strong> (first and last sign-in time).</li>',
'<li><strong>What you create in the app</strong>: squads, knights, games and feedback comments.</li>',
'</ul>',
'<h3>What we do not do</h3>',
'<ul>',
'<li>We do not sell or share your information with anyone.</li>',
'<li>We do not use it for advertising or tracking. Sign-in asks Google only for your name and email address.</li>',
'</ul>',
'<h3>Where it is kept</h3>',
'<p>In an Oracle Cloud database (United States) that only the game admin can access.</p>',
'<h3>Removing your data</h3>',
'<p>Ask the game admin and your account and everything you created will be deleted.</p>',
'<p><em>Last updated December 2026.</em></p>'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp.component_end;
end;
/
