prompt --application/pages/page_00084
begin
--   Manifest
--     PAGE: 00084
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
 p_id=>84
,p_name=>'End Game'
,p_alias=>'END-GAME'
,p_page_mode=>'MODAL'
,p_step_title=>'End Game'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>2103835248774687739
,p_page_template_options=>'#DEFAULT#'
,p_dialog_chained=>'N'
,p_dialog_resizable=>'Y'
,p_dialog_width=>'640'
,p_protection_level=>'C'
,p_help_text=>'Record the result and anything worth remembering. The game moves to the playtest log.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000084001)
,p_plug_name=>'Result'
,p_static_id=>'result'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_plug_display_point=>'BODY'
,p_plug_item_display_point=>'ABOVE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000084002)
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
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000084003)
,p_name=>'P84_GAME_ID'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000084001)
,p_display_as=>'NATIVE_HIDDEN'
,p_protection_level=>'S'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000084004)
,p_name=>'P84_RESULT'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000084001)
,p_prompt=>'Result'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_is_required=>true
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select d, r from (',
'  select ''Knights win'' d, ''KNIGHTS'' r, 1 s from dual union all',
'  select ''Horde wins'', ''HORDE'', 2 from dual union all',
'  select ''Draw'', ''DRAW'', 3 from dual union all',
'  select ''Abandoned'', ''ABANDONED'', 4 from dual)',
' order by s'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Pick a result -'
,p_cHeight=>1
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000084005)
,p_name=>'P84_NOTES'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000084001)
,p_prompt=>'Playtest notes'
,p_display_as=>'NATIVE_TEXTAREA'
,p_cSize=>60
,p_cMaxlength=>4000
,p_cHeight=>4
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'auto_height', 'N',
  'character_counter', 'Y',
  'resizable', 'Y',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000084006)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000084002)
,p_button_name=>'CANCEL'
,p_static_id=>'cancel'
,p_show_as_disabled=>false
,p_button_action=>'DEFINED_BY_DA_ACTION'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Cancel'
,p_button_position=>'PREVIOUS'
,p_button_execute_validations=>'N'
);
wwv_flow_imp_page.create_component_da_action(
 p_id=>wwv_flow_imp.id(71000000084007)
,p_button_id=>wwv_flow_imp.id(71000000084006)
,p_action_sequence=>10
,p_action=>'NATIVE_DIALOG_CANCEL'
,p_static_id=>'native-dialog-cancel'
,p_stop_execution_on_error=>true
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000084008)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000084002)
,p_button_name=>'SAVE'
,p_static_id=>'save'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'End game'
,p_button_position=>'NEXT'
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000084009)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Check host'
,p_static_id=>'check-host'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'if vw_game_api.is_host(:P84_GAME_ID) = ''N'' then',
'  raise_application_error(-20300, ''Only the host can end the game.'');',
'end if;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_internal_uid=>71000000084009
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000084010)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'End game'
,p_static_id=>'end-game'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'vw_game_api.end_game(:P84_GAME_ID, :P84_RESULT, :P84_NOTES);'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'SAVE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Game ended. It is now in the Playtest Log.'
,p_internal_uid=>71000000084010
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000084011)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_CLOSE_WINDOW'
,p_process_name=>'Close Dialog'
,p_static_id=>'close-dialog'
,p_process_when=>'SAVE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_internal_uid=>71000000084011
);
wwv_flow_imp.component_end;
end;
/
