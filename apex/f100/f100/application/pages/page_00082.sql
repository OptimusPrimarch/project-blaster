prompt --application/pages/page_00082
begin
--   Manifest
--     PAGE: 00082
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
 p_id=>82
,p_name=>'New Game'
,p_alias=>'NEW-GAME'
,p_step_title=>'New Game'
,p_autocomplete_on_off=>'OFF'
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'Start a game. Friends join with the 4-letter code at the top of the board.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000082001)
,p_plug_name=>'New Game'
,p_static_id=>'new-game'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_display_point=>'BODY'
,p_plug_item_display_point=>'ABOVE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000082002)
,p_name=>'P82_TITLE'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000082001)
,p_prompt=>'Game name'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_is_required=>true
,p_cSize=>40
,p_cMaxlength=>80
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
 p_id=>wwv_flow_imp.id(71000000082003)
,p_name=>'P82_FACTION_ID'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000082001)
,p_prompt=>'Enemy faction'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_is_required=>true
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select f.name d, f.faction_id r',
'  from vw_faction f',
' where f.is_player_side = ''N'' and f.status = ''ACTIVE''',
'   and exists (select 1 from vw_unit u where u.faction_id = f.faction_id and u.status = ''ACTIVE'')',
' order by f.sort_order, f.name'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- Pick a faction -'
,p_cHeight=>1
,p_field_template=>1612549789555753698
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000082004)
,p_name=>'P82_SQUAD_ID'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000082001)
,p_prompt=>'Bring your squad'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select d, r from (',
'  select s.name || '' ('' || (select count(*) from vw_knight k where k.squad_id = s.squad_id) || '' knights)'' d, s.squad_id r, 1 o',
'    from vw_squad s',
'   where s.owner = vw_game_api.me',
'  union all',
'  select ''No squad for now'', 0, 2 from dual)',
' order by o, d'))
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000082005)
,p_name=>'P82_CODE'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000082001)
,p_display_as=>'NATIVE_HIDDEN'
,p_protection_level=>'S'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000082006)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000082001)
,p_button_name=>'CANCEL'
,p_static_id=>'cancel'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Cancel'
,p_button_position=>'PREVIOUS'
,p_button_execute_validations=>'N'
,p_button_redirect_url=>'f?p=&APP_ID.:80:&APP_SESSION.::&DEBUG.:::'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000082007)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000082001)
,p_button_name=>'CREATE'
,p_static_id=>'create'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Start game'
,p_button_position=>'NEXT'
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000082008)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Defaults'
,p_static_id=>'defaults'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
':P82_TITLE := nvl(:P82_TITLE, ''Game '' || to_char(sysdate, ''DD Mon''));',
':P82_FACTION_ID := nvl(:P82_FACTION_ID, vw_catalog.faction_id(''SWARM''));'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_internal_uid=>71000000082008
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000082009)
,p_process_sequence=>20
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Default squad'
,p_static_id=>'default-squad'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_n number;',
'begin',
'  select count(*) into l_n from vw_squad where squad_id = :P82_SQUAD_ID and owner = vw_game_api.me;',
'  if l_n = 0 and nvl(:P82_SQUAD_ID, -1) <> 0 then',
'    :P82_SQUAD_ID := vw_game_api.default_squad;',
'  end if;',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_internal_uid=>71000000082009
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000082010)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Create game'
,p_static_id=>'create-game'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
':P82_CODE := vw_game_api.create_game(:P82_TITLE, :P82_FACTION_ID);',
'vw_game_api.join_with_squad(vw_game_api.game_id_for(:P82_CODE), :P82_SQUAD_ID);'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'CREATE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_internal_uid=>71000000082010
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000082011)
,p_branch_action=>'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.:81:P81_CODE:&P82_CODE.'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_imp.id(71000000082007)
,p_branch_sequence=>10
);
wwv_flow_imp.component_end;
end;
/
