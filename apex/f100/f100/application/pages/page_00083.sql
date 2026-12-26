prompt --application/pages/page_00083
begin
--   Manifest
--     PAGE: 00083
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
 p_id=>83
,p_name=>'Add Squad'
,p_alias=>'ADD-SQUAD'
,p_page_mode=>'MODAL'
,p_step_title=>'Bring a Squad'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>2103835248774687739
,p_page_template_options=>'#DEFAULT#'
,p_dialog_chained=>'N'
,p_dialog_resizable=>'Y'
,p_dialog_width=>'560'
,p_protection_level=>'C'
,p_help_text=>'Bring one of your squads. To bring a friend''s squad, open its share link and copy it to your squads first.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000083001)
,p_plug_name=>'Squad'
,p_static_id=>'squad-pick'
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
 p_id=>wwv_flow_imp.id(71000000083002)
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
 p_id=>wwv_flow_imp.id(71000000083003)
,p_name=>'P83_GAME_ID'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000083001)
,p_display_as=>'NATIVE_HIDDEN'
,p_protection_level=>'S'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000083004)
,p_name=>'P83_JOINING'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000083001)
,p_display_as=>'NATIVE_HIDDEN'
,p_protection_level=>'S'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000083005)
,p_name=>'P83_SQUAD_ID'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000083001)
,p_prompt=>'Bring your squad'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_is_required=>true
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select d, r from (',
'  select s.name || '' ('' || (select count(*) from vw_knight k where k.squad_id = s.squad_id) || '' knights)'' d, s.squad_id r, 1 o',
'    from vw_squad s',
'   where s.owner = vw_game_api.me',
'  union all',
'  select ''No squad for now'', 0, 2 from dual where :P83_JOINING = ''Y'')',
' order by o, d'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Pick a squad -'
,p_cHeight=>1
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000083006)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Joining or adding'
,p_static_id=>'joining-or-adding'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
':P83_JOINING := case when vw_game_api.is_player(:P83_GAME_ID) = ''Y'' then ''N'' else ''Y'' end;',
'if :P83_JOINING = ''Y'' then',
'  :P83_SQUAD_ID := nvl(:P83_SQUAD_ID, vw_game_api.default_squad);',
'end if;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_internal_uid=>71000000083006
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000083007)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000083002)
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
 p_id=>wwv_flow_imp.id(71000000083008)
,p_button_id=>wwv_flow_imp.id(71000000083007)
,p_action_sequence=>10
,p_action=>'NATIVE_DIALOG_CANCEL'
,p_static_id=>'native-dialog-cancel'
,p_stop_execution_on_error=>true
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000083009)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000083002)
,p_button_name=>'JOIN'
,p_static_id=>'join'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Join game'
,p_button_position=>'NEXT'
,p_button_condition=>'P83_JOINING'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000083010)
,p_button_sequence=>30
,p_button_plug_id=>wwv_flow_imp.id(71000000083002)
,p_button_name=>'ADD'
,p_static_id=>'add'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Add to game'
,p_button_position=>'NEXT'
,p_button_condition=>'P83_JOINING'
,p_button_condition2=>'N'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000083011)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Add squad'
,p_static_id=>'add-squad'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'vw_game_api.add_squad(:P83_GAME_ID, :P83_SQUAD_ID);'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'ADD'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Squad added to the game.'
,p_internal_uid=>71000000083011
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000083012)
,p_process_sequence=>15
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Join game'
,p_static_id=>'join-game'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'vw_game_api.join_with_squad(:P83_GAME_ID, :P83_SQUAD_ID);'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'JOIN'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'You joined the game.'
,p_internal_uid=>71000000083012
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000083013)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_CLOSE_WINDOW'
,p_process_name=>'Close Dialog'
,p_static_id=>'close-dialog'
,p_process_when=>'ADD,JOIN'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_internal_uid=>71000000083013
);
wwv_flow_imp.component_end;
end;
/
