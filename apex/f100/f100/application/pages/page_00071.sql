prompt --application/pages/page_00071
begin
--   Manifest
--     PAGE: 00071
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
 p_id=>71
,p_name=>'Squad'
,p_alias=>'SQUAD'
,p_step_title=>'Squad'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Squad page: copy the share link. */',
'function vwCopyShareLink(btn) {',
'  var input = document.getElementById(''vw-share-link'');',
'  if (!input) { return; }',
'  input.select();',
'  var done = function () { btn.textContent = ''Copied''; setTimeout(function () { btn.textContent = ''Copy link''; }, 2000); };',
'  if (navigator.clipboard) {',
'    navigator.clipboard.writeText(input.value).then(done, function () { document.execCommand(''copy''); done(); });',
'  } else {',
'    document.execCommand(''copy'');',
'    done();',
'  }',
'}'))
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
,p_help_text=>'A squad and its knights. Anyone signed in can open a squad from its share link; only the owner can change it.'
,p_page_component_map=>'10'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000071001)
,p_plug_name=>'&P71_NAME.'
,p_static_id=>'squad'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'vw_squad_api.print_squad(:P71_CODE);'
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000071006)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000071001)
,p_button_name=>'ADD_KNIGHT'
,p_static_id=>'add-knight'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Add knight'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:72:&APP_SESSION.::&DEBUG.:72:P72_SQUAD_ID:&P71_SQUAD_ID.'
,p_button_execute_validations=>'N'
,p_button_condition=>'P71_CAN_EDIT'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_icon_css_classes=>'fa-plus'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000071009)
,p_button_sequence=>30
,p_button_plug_id=>wwv_flow_imp.id(71000000071001)
,p_button_name=>'COPY'
,p_static_id=>'copy'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Copy to my squads'
,p_button_position=>'NEXT'
,p_button_condition=>'P71_SQUAD_ID'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
,p_icon_css_classes=>'fa-copy'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000071011)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000071001)
,p_button_name=>'DELETE_SQUAD'
,p_static_id=>'delete-squad'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--danger:t-Button--simple'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Delete squad'
,p_button_position=>'PREVIOUS'
,p_button_execute_validations=>'N'
,p_confirm_message=>'Delete this squad and all its knights?'
,p_confirm_style=>'danger'
,p_button_condition=>'P71_CAN_EDIT'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000071007)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000071001)
,p_button_name=>'EDIT_SQUAD'
,p_static_id=>'edit-squad'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Rename'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:74:&APP_SESSION.::&DEBUG.:74:P74_SQUAD_ID:&P71_SQUAD_ID.'
,p_button_execute_validations=>'N'
,p_button_condition=>'P71_CAN_EDIT'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_icon_css_classes=>'fa-pencil'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000071010)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000071001)
,p_button_name=>'MY_SQUADS'
,p_static_id=>'my-squads'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'My squads'
,p_button_position=>'PREVIOUS'
,p_button_redirect_url=>'f?p=&APP_ID.:70:&APP_SESSION.::&DEBUG.:::'
,p_button_execute_validations=>'N'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000071008)
,p_button_sequence=>25
,p_button_plug_id=>wwv_flow_imp.id(71000000071001)
,p_button_name=>'PRINT'
,p_static_id=>'print'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Print'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:75:&APP_SESSION.::&DEBUG.:75:P75_SQUAD:&P71_CODE.'
,p_button_execute_validations=>'N'
,p_icon_css_classes=>'fa-print'
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000071015)
,p_branch_action=>'f?p=&APP_ID.:71:&APP_SESSION.::&DEBUG.::P71_CODE:&P71_CODE.&success_msg=#SUCCESS_MSG#'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_imp.id(71000000071009)
,p_branch_sequence=>10
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000071016)
,p_branch_action=>'f?p=&APP_ID.:70:&APP_SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_imp.id(71000000071011)
,p_branch_sequence=>20
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000071005)
,p_name=>'P71_CAN_EDIT'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000071001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000071002)
,p_name=>'P71_CODE'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000071001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000071004)
,p_name=>'P71_NAME'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000071001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000071003)
,p_name=>'P71_SQUAD_ID'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000071001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000071013)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Copy squad'
,p_static_id=>'copy-squad'
,p_process_sql_clob=>':P71_CODE := vw_squad_api.copy_squad(:P71_CODE);'
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'COPY'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Squad copied to your squads.'
,p_internal_uid=>71000000071013
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000071014)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Delete squad'
,p_static_id=>'delete-squad'
,p_process_sql_clob=>'vw_squad_api.delete_squad(vw_squad_api.squad_id_for(:P71_CODE));'
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'DELETE_SQUAD'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Squad deleted.'
,p_internal_uid=>71000000071014
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000071012)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Load squad'
,p_static_id=>'load-squad'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
':P71_CODE     := upper(trim(:P71_CODE));',
':P71_SQUAD_ID := vw_squad_api.squad_id_for(:P71_CODE);',
':P71_CAN_EDIT := case when :P71_SQUAD_ID is null then ''N'' else vw_squad_api.can_edit(:P71_SQUAD_ID) end;',
'if :P71_SQUAD_ID is null then',
'  :P71_NAME := ''Squad not found'';',
'else',
'  select name into :P71_NAME from vw_squad where squad_id = :P71_SQUAD_ID;',
'end if;'))
,p_process_clob_language=>'PLSQL'
,p_internal_uid=>71000000071012
);
wwv_flow_imp.component_end;
end;
/
