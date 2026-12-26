prompt --application/pages/page_00072
begin
--   Manifest
--     PAGE: 00072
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
 p_id=>72
,p_name=>'Knight'
,p_alias=>'KNIGHT'
,p_page_mode=>'MODAL'
,p_step_title=>'Knight'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Knight dialog: live preview of the build (on-demand process PREVIEW). */',
'var vwKnight = (function () {',
'  var ITEMS = [''P72_CALLSIGN'', ''P72_CLASS_ID'', ''P72_ARMOR_ID'', ''P72_PRIMARY_1'', ''P72_PRIMARY_2'',',
'               ''P72_SECONDARY'', ''P72_MELEE'', ''P72_EQUIP_1'', ''P72_EQUIP_2'', ''P72_ORDER''];',
'  var timer = null;',
'  function show(html) { document.getElementById(''vw-preview'').innerHTML = html; }',
'  function refresh() {',
'    if (timer) { clearTimeout(timer); }',
'    timer = setTimeout(function () {',
'      apex.server.process(''PREVIEW'', { pageItems: ''#'' + ITEMS.join('',#'') }, { dataType: ''text'' })',
'        .done(show)',
'        .fail(function () { show(''<p class="vw-hint">Preview unavailable. You can still save.</p>''); });',
'    }, 200);',
'  }',
'  function init() {',
'    ITEMS.slice(1).forEach(function (id) { apex.jQuery(''#'' + id).on(''change'', refresh); });',
'    refresh();',
'  }',
'  return { init: init, refresh: refresh };',
'})();'))
,p_javascript_code_onload=>'vwKnight.init();'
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
,p_step_template=>2103835248774687739
,p_page_template_options=>'#DEFAULT#'
,p_dialog_width=>'1100'
,p_dialog_chained=>'N'
,p_dialog_resizable=>'Y'
,p_protection_level=>'C'
,p_help_text=>'Pick a class first: armor and gear lists only show what that class (and armor) can take. The preview shows the knight and any build problems.'
,p_page_component_map=>'16'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000072003)
,p_plug_name=>'Buttons'
,p_static_id=>'buttons'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>2129856781885180476
,p_plug_display_sequence=>30
,p_plug_display_point=>'REGION_POSITION_03'
,p_plug_item_display_point=>'ABOVE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000072001)
,p_plug_name=>'Loadout'
,p_static_id=>'loadout'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_plug_grid_column_span=>6
,p_plug_item_display_point=>'ABOVE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000072002)
,p_plug_name=>'Preview'
,p_static_id=>'preview'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>20
,p_plug_new_grid_row=>false
,p_plug_grid_column_span=>6
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'<div id="vw-preview" aria-live="polite"><p class="vw-hint">Loading preview...</p></div>'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000072016)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000072003)
,p_button_name=>'CANCEL'
,p_static_id=>'cancel'
,p_show_as_disabled=>false
,p_button_action=>'DEFINED_BY_DA_ACTION'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Cancel'
,p_button_position=>'PREVIOUS'
,p_button_execute_validations=>'N'
,p_warn_on_unsaved_changes=>null
);
wwv_flow_imp_page.create_component_da_action(
 p_id=>wwv_flow_imp.id(71000000072017)
,p_button_id=>wwv_flow_imp.id(71000000072016)
,p_action_sequence=>10
,p_action=>'NATIVE_DIALOG_CANCEL'
,p_static_id=>'native-dialog-cancel'
,p_stop_execution_on_error=>true
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000072018)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000072003)
,p_button_name=>'DELETE'
,p_static_id=>'delete'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--danger:t-Button--simple'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Delete'
,p_button_position=>'PREVIOUS'
,p_button_execute_validations=>'N'
,p_confirm_message=>'Remove this knight from the squad?'
,p_confirm_style=>'danger'
,p_button_condition=>'P72_KNIGHT_ID'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000072019)
,p_button_sequence=>30
,p_button_plug_id=>wwv_flow_imp.id(71000000072003)
,p_button_name=>'SAVE'
,p_static_id=>'save'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Save'
,p_button_position=>'NEXT'
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072008)
,p_name=>'P72_ARMOR_ID'
,p_is_required=>true
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Armor'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select v.name || '' - SPD '' || v.spd || '' BOD '' || v.bod || '' MND '' || v.mnd || '' WIL '' || v.wil',
'       || '' SIG '' || v.sig || '' ARM '' || v.arm d, v.item_id r',
'  from vw_armor_v v',
'  join vw_item i on i.item_id = v.item_id',
' where i.status = ''ACTIVE''',
'   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, null) = ''Y''',
' order by v.name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Pick armor -'
,p_lov_cascade_parent_items=>'P72_CLASS_ID'
,p_ajax_items_to_submit=>'P72_CLASS_ID'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072006)
,p_name=>'P72_CALLSIGN'
,p_is_required=>true
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Callsign'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>40
,p_cMaxlength=>60
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'N',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072007)
,p_name=>'P72_CLASS_ID'
,p_is_required=>true
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Class'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>'select name d, class_id r from vw_class where status = ''ACTIVE'' order by sort_order, name'
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Pick a class -'
,p_cHeight=>1
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072013)
,p_name=>'P72_EQUIP_1'
,p_item_sequence=>100
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Equipment'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select v.display_name || case when v.traits is not null then '' - '' || v.traits end d, v.item_id r',
'  from vw_item_v v',
' where v.faction_code = ''VOIDWATCH''',
'   and v.status = ''ACTIVE''',
'   and v.item_type = ''EQUIPMENT''',
'   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, :P72_ARMOR_ID) = ''Y''',
' order by v.display_name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- None -'
,p_lov_cascade_parent_items=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_items_to_submit=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072014)
,p_name=>'P72_EQUIP_2'
,p_item_sequence=>110
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Equipment'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select v.display_name || case when v.traits is not null then '' - '' || v.traits end d, v.item_id r',
'  from vw_item_v v',
' where v.faction_code = ''VOIDWATCH''',
'   and v.status = ''ACTIVE''',
'   and v.item_type = ''EQUIPMENT''',
'   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, :P72_ARMOR_ID) = ''Y''',
' order by v.display_name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- None -'
,p_lov_cascade_parent_items=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_items_to_submit=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072004)
,p_name=>'P72_KNIGHT_ID'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072012)
,p_name=>'P72_MELEE'
,p_item_sequence=>90
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Melee weapon'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select v.display_name || case when v.traits is not null then '' - '' || v.traits end d, v.item_id r',
'  from vw_item_v v',
' where v.faction_code = ''VOIDWATCH''',
'   and v.status = ''ACTIVE''',
'   and v.slot_code = ''MELEE''',
'   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, :P72_ARMOR_ID) = ''Y''',
' order by v.display_name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- None -'
,p_lov_cascade_parent_items=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_items_to_submit=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072015)
,p_name=>'P72_ORDER'
,p_item_sequence=>120
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Order'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select v.display_name || case when v.traits is not null then '' - '' || v.traits end d, v.item_id r',
'  from vw_item_v v',
' where v.faction_code = ''VOIDWATCH''',
'   and v.status = ''ACTIVE''',
'   and v.ability_kind = ''ORDER''',
'   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, :P72_ARMOR_ID) = ''Y''',
' order by v.display_name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- None -'
,p_lov_cascade_parent_items=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_items_to_submit=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072009)
,p_name=>'P72_PRIMARY_1'
,p_item_sequence=>60
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Primary weapon'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select v.display_name || case when v.traits is not null then '' - '' || v.traits end d, v.item_id r',
'  from vw_item_v v',
' where v.faction_code = ''VOIDWATCH''',
'   and v.status = ''ACTIVE''',
'   and v.slot_code = ''PRIMARY''',
'   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, :P72_ARMOR_ID) = ''Y''',
' order by v.display_name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- None -'
,p_lov_cascade_parent_items=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_items_to_submit=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072010)
,p_name=>'P72_PRIMARY_2'
,p_item_sequence=>70
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Combo partner (COMBO weapons only)'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select v.display_name || case when v.traits is not null then '' - '' || v.traits end d, v.item_id r',
'  from vw_item_v v',
' where v.faction_code = ''VOIDWATCH''',
'   and v.status = ''ACTIVE''',
'   and v.slot_code = ''PRIMARY'' and vw_squad_api.has_trait(v.item_id, ''COMBO'') = ''Y''',
'   and vw_squad_api.has_trait(:P72_PRIMARY_1, ''COMBO'') = ''Y''',
'   and v.item_id <> :P72_PRIMARY_1',
'   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, :P72_ARMOR_ID) = ''Y''',
' order by v.display_name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- None -'
,p_lov_cascade_parent_items=>'P72_CLASS_ID,P72_ARMOR_ID,P72_PRIMARY_1'
,p_ajax_items_to_submit=>'P72_CLASS_ID,P72_ARMOR_ID,P72_PRIMARY_1'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072011)
,p_name=>'P72_SECONDARY'
,p_item_sequence=>80
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_prompt=>'Secondary weapon'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select v.display_name || case when v.traits is not null then '' - '' || v.traits end d, v.item_id r',
'  from vw_item_v v',
' where v.faction_code = ''VOIDWATCH''',
'   and v.status = ''ACTIVE''',
'   and v.slot_code = ''SECONDARY''',
'   and vw_squad_api.item_ok(v.item_id, :P72_CLASS_ID, :P72_ARMOR_ID) = ''Y''',
' order by v.display_name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- None -'
,p_lov_cascade_parent_items=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_items_to_submit=>'P72_CLASS_ID,P72_ARMOR_ID'
,p_ajax_optimize_refresh=>'Y'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000072005)
,p_name=>'P72_SQUAD_ID'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000072001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000072023)
,p_process_sequence=>30
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_CLOSE_WINDOW'
,p_process_name=>'Close Dialog'
,p_static_id=>'close-dialog'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'SAVE,DELETE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_internal_uid=>71000000072023
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000072022)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Delete knight'
,p_static_id=>'delete-knight'
,p_process_sql_clob=>'vw_squad_api.delete_knight(:P72_KNIGHT_ID);'
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'DELETE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Knight deleted.'
,p_internal_uid=>71000000072022
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000072020)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Load knight'
,p_static_id=>'load-knight'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'if :P72_KNIGHT_ID is not null then',
'  select squad_id, callsign, class_id, armor_item_id',
'    into :P72_SQUAD_ID, :P72_CALLSIGN, :P72_CLASS_ID, :P72_ARMOR_ID',
'    from vw_knight where knight_id = :P72_KNIGHT_ID;',
'  for r in (select item_id, slot_code || row_number() over (partition by slot_code order by seq, item_id) slot',
'              from vw_knight_item where knight_id = :P72_KNIGHT_ID) loop',
'    case r.slot',
'      when ''PRIMARY1'' then :P72_PRIMARY_1 := r.item_id;',
'      when ''PRIMARY2'' then :P72_PRIMARY_2 := r.item_id;',
'      when ''SECONDARY1'' then :P72_SECONDARY := r.item_id;',
'      when ''MELEE1'' then :P72_MELEE := r.item_id;',
'      when ''EQUIPMENT1'' then :P72_EQUIP_1 := r.item_id;',
'      when ''EQUIPMENT2'' then :P72_EQUIP_2 := r.item_id;',
'      when ''ORDER1'' then :P72_ORDER := r.item_id;',
'      else null;',
'    end case;',
'  end loop;',
'end if;',
'if vw_squad_api.can_edit(:P72_SQUAD_ID) = ''N'' then',
'  raise_application_error(-20201, ''Only the squad''''s owner can change it.'');',
'end if;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_internal_uid=>71000000072020
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000072024)
,p_process_sequence=>10
,p_process_point=>'ON_DEMAND'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'PREVIEW'
,p_static_id=>'preview'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'apex_util.prn(',
'  vw_squad_api.preview_html(:P72_CLASS_ID, :P72_ARMOR_ID, :P72_PRIMARY_1, :P72_PRIMARY_2, :P72_SECONDARY, :P72_MELEE, :P72_EQUIP_1, :P72_EQUIP_2, :P72_ORDER,',
'    vw_squad_api.knight_errors(:P72_SQUAD_ID, :P72_KNIGHT_ID, nvl(:P72_CALLSIGN, ''-''), :P72_CLASS_ID, :P72_ARMOR_ID,',
'      :P72_PRIMARY_1, :P72_PRIMARY_2, :P72_SECONDARY, :P72_MELEE, :P72_EQUIP_1, :P72_EQUIP_2, :P72_ORDER)),',
'  false);'))
,p_process_clob_language=>'PLSQL'
,p_internal_uid=>71000000072024
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000072021)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Save knight'
,p_static_id=>'save-knight'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_id number := :P72_KNIGHT_ID;',
'begin',
'  vw_squad_api.save_knight(l_id, :P72_SQUAD_ID, :P72_CALLSIGN, :P72_CLASS_ID, :P72_ARMOR_ID, :P72_PRIMARY_1, :P72_PRIMARY_2, :P72_SECONDARY, :P72_MELEE, :P72_EQUIP_1, :P72_EQUIP_2, :P72_ORDER);',
'  :P72_KNIGHT_ID := l_id;',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'SAVE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Knight saved.'
,p_internal_uid=>71000000072021
);
wwv_flow_imp.component_end;
end;
/
