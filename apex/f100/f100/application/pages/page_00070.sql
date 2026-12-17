prompt --application/pages/page_00070
begin
--   Manifest
--     PAGE: 00070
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
 p_id=>70
,p_name=>'My Squads'
,p_alias=>'SQUADS'
,p_step_title=>'My Squads'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code_onload=>'$(document).on(''apexafterclosedialog'', function () { location.reload(); });'
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Squad builder cards (pages 70, 71, 72). */',
'.vw-sgrid, .vw-kgrid { display: grid; grid-template-columns: repeat(auto-fill, minmax(min(320px, 100%), 1fr)); gap: 12px; }',
'.vw-scard, .vw-kcard { display: block; border: 1px solid var(--ut-component-border-color, #d6d6d6); border-radius: 8px;',
'  padding: 12px 14px; background: var(--ut-component-background-color, #fff); color: inherit; }',
'.vw-scard { text-decoration: none; }',
'.vw-scard:hover, .vw-scard:focus { border-color: var(--ut-palette-primary, #0572ce); text-decoration: none; }',
'.vw-scard h3, .vw-kcard h3 { margin: 0; font-size: 1.15rem; }',
'.vw-kcard header { display: flex; flex-wrap: wrap; align-items: baseline; gap: 4px 10px; margin-bottom: 8px; }',
'.vw-kcard .vw-edit { margin-left: auto; }',
'.vw-sub { opacity: .75; font-size: .9em; }',
'.vw-hint { opacity: .75; }',
'.vw-warn { color: var(--ut-palette-warning, #b35c00); font-weight: 600; }',
'.vw-notes { white-space: pre-wrap; }',
'.vw-stats { border-collapse: collapse; width: 100%; margin: 4px 0 8px; text-align: center; font-variant-numeric: tabular-nums; }',
'.vw-stats th { font-size: .75em; font-weight: 600; opacity: .7; padding: 2px; }',
'.vw-stats td { font-size: 1.1em; font-weight: 600; padding: 2px; border-top: 1px solid var(--ut-component-border-color, #e0e0e0); }',
'.vw-stats td.vw-bonus { color: var(--ut-palette-success, #2e7d32); }',
'.vw-gear { list-style: none; margin: 0; padding: 0; }',
'.vw-gear li { padding: 4px 0; border-top: 1px dashed var(--ut-component-border-color, #e6e6e6); line-height: 1.6; }',
'.vw-slot { display: inline-block; min-width: 76px; font-size: .75em; text-transform: uppercase; letter-spacing: .04em; opacity: .65; }',
'.vw-rules { font-size: .9em; opacity: .85; margin-left: 80px; }',
'@media (max-width: 640px) {',
'  .vw-scard, .vw-kcard { padding: 10px; }',
'  .vw-rules { margin-left: 0; }',
'  .vw-stats th { font-size: .7em; padding: 2px 0; }',
'}',
'.vw-errors { margin: 0 0 10px; padding: 8px 8px 8px 28px; border-radius: 6px;',
'  background: var(--ut-palette-danger-shade, #fdecea); color: var(--ut-palette-danger, #b3261e); }',
'.vw-share { display: flex; gap: 6px; align-items: center; flex-wrap: wrap; margin: 4px 0 10px; }',
'.vw-share input { flex: 1 1 260px; min-width: 0; font-family: monospace; }',
'#vw-preview .vw-kcard { border: 0; padding: 0; }'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'Your squads. Open one to add knights, or start a new one.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000070001)
,p_plug_name=>'My Squads'
,p_static_id=>'my-squads'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'vw_squad_api.print_my_squads;'
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000070002)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000070001)
,p_button_name=>'NEW_SQUAD'
,p_static_id=>'new-squad'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'New squad'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:74:&APP_SESSION.::&DEBUG.:74::'
,p_button_execute_validations=>'N'
,p_icon_css_classes=>'fa-plus'
);
wwv_flow_imp.component_end;
end;
/
