prompt --application/pages/page_00001
begin
--   Manifest
--     PAGE: 00001
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.2'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_flow_imp_page.create_page(
 p_id=>1
,p_name=>'Home'
,p_alias=>'HOME'
,p_step_title=>'Voidwatch TacNET'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_page_component_map=>'13'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000001001)
,p_plug_name=>'Quick Links'
,p_static_id=>'quick-links'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>20
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  procedure tile (p_page number, p_icon varchar2, p_title varchar2, p_text varchar2) is',
'  begin',
'    htp.p(''<a class="vw-tile" href="'' || apex_escape.html_attribute(apex_page.get_url(p_page => p_page)) || ''">''',
'       || ''<span class="vw-tile-icon fa '' || p_icon || ''" aria-hidden="true"></span>''',
'       || ''<span class="vw-tile-title">'' || apex_escape.html(p_title) || ''</span>''',
'       || ''<span class="vw-tile-text">'' || apex_escape.html(p_text) || ''</span></a>'');',
'  end tile;',
'begin',
'  htp.p(''<style>''',
'     || ''.vw-tiles{display:grid;grid-template-columns:repeat(2,1fr);gap:12px;max-width:720px;margin:0 auto 24px}''',
'     || ''@media (min-width:640px){.vw-tiles{grid-template-columns:repeat(3,1fr)}}''',
'     || ''.vw-tile{display:flex;flex-direction:column;gap:4px;padding:14px;border-radius:8px;text-decoration:none;color:inherit;''',
'     || ''border:1px solid var(--ut-component-border-color,#2a3444);background:var(--ut-component-background-color,#1b2230)}''',
'     || ''.vw-tile:hover,.vw-tile:focus{border-color:#ff6a13;text-decoration:none}''',
'     || ''.vw-tile-icon{font-size:24px;color:#ff6a13}''',
'     || ''.vw-tile-title{font-weight:700;font-size:1.05rem}''',
'     || ''.vw-tile-text{font-size:.85rem;opacity:.75}''',
'     || ''</style><nav class="vw-tiles" aria-label="Quick links">'');',
'  tile(70, ''fa-flag'',   ''My Squads'',         ''Build and share your strike teams'');',
'  tile(80, ''fa-gamepad'', ''Games'',            ''Start or join a shared game board'');',
'  tile(85, ''fa-random'', ''Spawn'',             ''Random threats for your knight count'');',
'  tile(92, ''fa-table'', ''Quick Reference'',    ''The rules you need most, in short'');',
'  tile(90, ''fa-file-text-o'', ''Rulebook'',     ''Read and search the core rules'');',
'  tile(10, ''fa-book'',   ''Rules Dictionary'',  ''Every trait, keyword and condition'');',
'  tile(20, ''fa-bug'',    ''Threats'',           ''Enemy profiles and weapons'');',
'  tile(30, ''fa-shield'', ''Armory'',            ''Weapons, equipment and Orders'');',
'  tile(40, ''fa-users'',  ''Classes and Armor'', ''Knight classes and armor patterns'');',
'  tile(50, ''fa-bolt'',   ''Powers'',            ''Psionic powers and their strain'');',
'  tile(86, ''fa-calculator'', ''Dice Calculator'', ''Odds for any roll, advantage and ARM'');',
'  tile(87, ''fa-list-alt'', ''Playtest Log'',    ''Results and notes from every game'');',
'  if apex_authorization.is_authorized(''Administration Rights'') then',
'    tile(60, ''fa-heartbeat'', ''Data Health'', ''Gaps in the rules data (admin)'');',
'  end if;',
'  htp.p(''</nav>'');',
'end;'))
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(8614589595560039)
,p_plug_name=>'Voidwatch Banner'
,p_static_id=>'voidwatch-banner'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<div style="text-align:center;padding:8px 0 16px">',
'  <img src="#APP_FILES#voidwatch-banner.webp" alt="Voidwatch" width="1200" height="600"',
'       style="width:100%;max-width:720px;height:auto">',
'</div>'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp.component_end;
end;
/
