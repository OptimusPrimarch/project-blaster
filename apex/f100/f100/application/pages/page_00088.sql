prompt --application/pages/page_00088
begin
--   Manifest
--     PAGE: 00088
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
 p_id=>88
,p_name=>'Playtest Feedback'
,p_alias=>'PLAYTEST-FEEDBACK'
,p_page_mode=>'MODAL'
,p_step_title=>'Playtest Feedback'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>2103835248774687739
,p_page_template_options=>'#DEFAULT#'
,p_dialog_width=>'640'
,p_dialog_chained=>'N'
,p_dialog_resizable=>'Y'
,p_protection_level=>'C'
,p_help_text=>'Write down a ruling, an idea or a problem. Every player can read it in the Playtest Log.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000088002)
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
 p_id=>wwv_flow_imp.id(71000000088001)
,p_plug_name=>'Feedback'
,p_static_id=>'feedback-form'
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
 p_id=>wwv_flow_imp.id(71000000088008)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000088002)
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
 p_id=>wwv_flow_imp.id(71000000088009)
,p_button_id=>wwv_flow_imp.id(71000000088008)
,p_action_sequence=>10
,p_action=>'NATIVE_DIALOG_CANCEL'
,p_static_id=>'native-dialog-cancel'
,p_stop_execution_on_error=>true
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000088010)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000088002)
,p_button_name=>'DELETE'
,p_static_id=>'delete'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--danger:t-Button--simple'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Delete'
,p_button_position=>'PREVIOUS'
,p_button_execute_validations=>'N'
,p_confirm_message=>'Delete this feedback?'
,p_confirm_style=>'danger'
,p_button_condition=>'P88_COMMENT_ID'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000088011)
,p_button_sequence=>30
,p_button_plug_id=>wwv_flow_imp.id(71000000088002)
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
 p_id=>wwv_flow_imp.id(71000000088005)
,p_name=>'P88_BODY'
,p_is_required=>true
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000088001)
,p_prompt=>'Feedback'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXTAREA'
,p_cSize=>60
,p_cMaxlength=>2000
,p_cHeight=>6
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'auto_height', 'N',
  'character_counter', 'Y',
  'resizable', 'Y',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000088003)
,p_name=>'P88_COMMENT_ID'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000088001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000088006)
,p_name=>'P88_GAME_ID'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000088001)
,p_prompt=>'Game'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select g.title || '' ('' || to_char(g.started_at, ''DD Mon'') || '')'' d, g.game_id r',
'  from vw_game g',
' where g.status = ''ENDED''',
'    or vw_game_api.is_player(g.game_id) = ''Y''',
'    or g.game_id = :P88_GAME_ID',
' order by g.started_at desc'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- No game in particular -'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000088004)
,p_name=>'P88_KIND'
,p_is_required=>true
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000088001)
,p_prompt=>'What is it about?'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select d, r from (',
'  select ''Rules question or ruling'' d, ''RULING'' r, 1 s from dual union all',
'  select ''Rule change idea'' d, ''RULE'' r, 2 s from dual union all',
'  select ''Balance (unit, item, Threat Cost)'' d, ''BALANCE'' r, 3 s from dual union all',
'  select ''App problem'' d, ''APP'' r, 4 s from dual union all',
'  select ''Something else'' d, ''OTHER'' r, 5 s from dual)',
' order by s'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Pick one -'
,p_cHeight=>1
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000088007)
,p_name=>'P88_STATUS'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(71000000088001)
,p_prompt=>'Status (admin)'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select d, r from (',
'  select ''Open'' d, ''OPEN'' r, 1 s from dual union all',
'  select ''Done'' d, ''RESOLVED'' r, 2 s from dual union all',
'  select ''No change'' d, ''WONTFIX'' r, 3 s from dual)',
' order by s'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Keep as it is -'
,p_cHeight=>1
,p_display_when=>'vw_feedback_api.is_admin = ''Y'' and :P88_COMMENT_ID is not null'
,p_display_when2=>'PLSQL'
,p_display_when_type=>'EXPRESSION'
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000088015)
,p_process_sequence=>30
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_CLOSE_WINDOW'
,p_process_name=>'Close Dialog'
,p_static_id=>'close-dialog'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'SAVE,DELETE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_internal_uid=>71000000088015
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000088014)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Delete feedback'
,p_static_id=>'delete-feedback'
,p_process_sql_clob=>'vw_feedback_api.delete_feedback(:P88_COMMENT_ID);'
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'DELETE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Feedback deleted.'
,p_internal_uid=>71000000088014
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000088012)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Load feedback'
,p_static_id=>'load-feedback'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'if :P88_COMMENT_ID is not null then',
'  if vw_feedback_api.can_edit(:P88_COMMENT_ID) = ''N'' then',
'    raise_application_error(-20300, ''Only the person who wrote this feedback, or an admin, can change it.'');',
'  end if;',
'  select kind, body, case when target_type = ''GAME'' then target_id end, status',
'    into :P88_KIND, :P88_BODY, :P88_GAME_ID, :P88_STATUS',
'    from vw_comment where comment_id = :P88_COMMENT_ID;',
'end if;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_internal_uid=>71000000088012
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000088013)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Save feedback'
,p_static_id=>'save-feedback'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_id number := :P88_COMMENT_ID;',
'begin',
'  vw_feedback_api.save_feedback(l_id, :P88_KIND, :P88_BODY, :P88_GAME_ID, :P88_STATUS);',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'SAVE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Feedback saved.'
,p_internal_uid=>71000000088013
);
wwv_flow_imp.component_end;
end;
/
