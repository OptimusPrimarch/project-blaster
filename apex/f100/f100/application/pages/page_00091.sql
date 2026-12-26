prompt --application/pages/page_00091
begin
--   Manifest
--     PAGE: 00091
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
 p_id=>91
,p_name=>'Edit Section'
,p_alias=>'EDIT-SECTION'
,p_page_mode=>'MODAL'
,p_step_title=>'Rulebook Section'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>2103835248774687739
,p_page_template_options=>'#DEFAULT#'
,p_required_role=>wwv_flow_imp.id(8605196331559885)
,p_dialog_width=>'900'
,p_dialog_chained=>'N'
,p_dialog_resizable=>'Y'
,p_protection_level=>'C'
,p_help_text=>wwv_flow_string.join(wwv_flow_t_varchar2(
'Markdown: a blank line starts a new paragraph; **bold**, *italic*; lines starting "- " or "1. " make lists;',
'| Head | Head | rows make a table. Live tables, each on its own line: {{conditions}}, {{armor}},',
'{{terms:BLAST (X)|PEN (X)}} (each keyword with its current definition). UPPERCASE rules terms get popups by themselves.'))
,p_page_component_map=>'16'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000091002)
,p_plug_name=>'Buttons'
,p_static_id=>'buttons'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>2129856781885180476
,p_plug_display_sequence=>20
,p_plug_display_point=>'REGION_POSITION_03'
,p_plug_item_display_point=>'ABOVE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000091010)
,p_plug_name=>'How to format'
,p_static_id=>'format-help'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>15
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'<p class="vw-hint">Markdown: a blank line starts a new paragraph; **bold**, *italic*; lines starting "- " or "1. " make lists; | Head | Head | rows make a table. Live tables, each on its own line: {{conditions}}, {{armor}}, {{terms:BLAST (X)|PEN (X)}'
||'} (each keyword with its current definition). UPPERCASE rules terms get popups by themselves.</p>'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000091001)
,p_plug_name=>'Section'
,p_static_id=>'section'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000091011)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000091002)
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
 p_id=>wwv_flow_imp.id(71000000091012)
,p_button_id=>wwv_flow_imp.id(71000000091011)
,p_action_sequence=>10
,p_action=>'NATIVE_DIALOG_CANCEL'
,p_static_id=>'native-dialog-cancel'
,p_stop_execution_on_error=>true
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000091013)
,p_button_sequence=>15
,p_button_plug_id=>wwv_flow_imp.id(71000000091002)
,p_button_name=>'DELETE'
,p_static_id=>'delete'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--danger:t-Button--simple'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Delete'
,p_button_position=>'PREVIOUS'
,p_button_execute_validations=>'N'
,p_confirm_message=>'Delete this section? Its text is kept in the change log, but links to it stop working.'
,p_confirm_style=>'danger'
,p_button_condition=>'P91_SECTION_ID'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000091014)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000091002)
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
 p_id=>wwv_flow_imp.id(71000000091009)
,p_name=>'P91_BODY'
,p_item_sequence=>70
,p_item_plug_id=>wwv_flow_imp.id(71000000091001)
,p_prompt=>'Text (Markdown)'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXTAREA'
,p_cSize=>60
,p_cMaxlength=>32000
,p_cHeight=>18
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'auto_height', 'N',
  'character_counter', 'Y',
  'resizable', 'Y',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000091005)
,p_name=>'P91_NUM'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000091001)
,p_prompt=>'Number (as printed, e.g. 6.2)'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>40
,p_cMaxlength=>10
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'N',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000091006)
,p_name=>'P91_PARENT_ID'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000091001)
,p_prompt=>'Part of'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select lpad('' '', (level - 1) * 4, ''.'') || trim(num || '' '' || title) d, section_id r',
'  from vw_book_section',
' where level <= 2',
' start with parent_id is null',
'connect by prior section_id = parent_id',
' order siblings by seq, section_id'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Top level: a chapter -'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000091003)
,p_name=>'P91_SECTION_ID'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000091001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000091007)
,p_name=>'P91_SEQ'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(71000000091001)
,p_prompt=>'Order (lower comes first)'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>40
,p_cMaxlength=>5
,p_tag_attributes=>'inputmode="numeric"'
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'N',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000091008)
,p_name=>'P91_STATUS'
,p_is_required=>true
,p_item_sequence=>60
,p_item_plug_id=>wwv_flow_imp.id(71000000091001)
,p_prompt=>'Status'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select d, r from (',
'  select ''Published (everyone sees it)'' d, ''PUBLISHED'' r, 1 s from dual union all',
'  select ''Draft (admins only)'', ''DRAFT'', 2 from dual)',
' order by s'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Pick -'
,p_cHeight=>1
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000091004)
,p_name=>'P91_TITLE'
,p_is_required=>true
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000091001)
,p_prompt=>'Title'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>40
,p_cMaxlength=>200
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'N',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000091018)
,p_process_sequence=>30
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_CLOSE_WINDOW'
,p_process_name=>'Close Dialog'
,p_static_id=>'close-dialog'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'SAVE,DELETE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_internal_uid=>71000000091018
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000091017)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Delete'
,p_static_id=>'delete'
,p_process_sql_clob=>'vw_book_api.delete_section(:P91_SECTION_ID);'
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'DELETE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Section deleted.'
,p_internal_uid=>71000000091017
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000091015)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Load'
,p_static_id=>'load'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'if :P91_SECTION_ID is not null then',
'  select title, num, parent_id, seq, status, body_md',
'    into :P91_TITLE, :P91_NUM, :P91_PARENT_ID, :P91_SEQ, :P91_STATUS, :P91_BODY',
'    from vw_book_section where section_id = :P91_SECTION_ID;',
'else',
'  -- New section: last in its chapter, as a draft.',
'  select nvl(max(seq), 0) + 10 into :P91_SEQ from vw_book_section',
'   where (parent_id = :P91_PARENT_ID or (parent_id is null and :P91_PARENT_ID is null));',
'  :P91_STATUS := ''DRAFT'';',
'end if;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_internal_uid=>71000000091015
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000091016)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Save'
,p_static_id=>'save'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_id number := :P91_SECTION_ID;',
'begin',
'  if :P91_SEQ is not null and not regexp_like(:P91_SEQ, ''^[0-9]{1,5}$'') then',
'    raise_application_error(-20300, ''Order must be a whole number.'');',
'  end if;',
'  vw_book_api.save_section(l_id, :P91_PARENT_ID, to_number(:P91_SEQ), :P91_NUM, :P91_TITLE, :P91_BODY, :P91_STATUS);',
'  :P91_SECTION_ID := l_id;',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'SAVE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Section saved.'
,p_internal_uid=>71000000091016
);
wwv_flow_imp.component_end;
end;
/
