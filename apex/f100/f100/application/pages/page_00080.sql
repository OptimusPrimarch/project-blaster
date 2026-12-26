prompt --application/pages/page_00080
begin
--   Manifest
--     PAGE: 00080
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
 p_id=>80
,p_name=>'Games'
,p_alias=>'GAMES'
,p_step_title=>'Games'
,p_autocomplete_on_off=>'OFF'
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
'#vw-preview .vw-kcard { border: 0; padding: 0; }',
'',
'/* Game board (page 81) and Spawn (page 85). Uses Universal Theme variables so it follows the theme. */',
'.vw-gbar { display: flex; flex-wrap: wrap; align-items: center; gap: 6px 18px; padding: 8px 12px; margin-bottom: 8px;',
'  border: 1px solid var(--ut-component-border-color, #d6d6d6); border-radius: 8px; background: var(--ut-component-background-color, #fff); }',
'.vw-round { font-weight: 700; font-size: 1.25rem; color: #ff6a13; }',
'.vw-h { font-size: 1.1rem; margin: 18px 0 8px; }',
'.vw-h .vw-sub { font-weight: 400; font-size: .8rem; margin-left: 6px; }',
'.vw-ggrid { display: grid; grid-template-columns: repeat(auto-fill, minmax(min(300px, 100%), 1fr)); gap: 10px; }',
'.vw-gm { border: 1px solid var(--ut-component-border-color, #d6d6d6); border-left: 4px solid #6b8fb5; border-radius: 8px;',
'  padding: 10px 12px; background: var(--ut-component-background-color, #fff); }',
'.vw-gm.vw-st-downed { border-left-color: #d9822b; }',
'.vw-gm.vw-st-casualty { opacity: .6; border-left-color: #777; }',
'.vw-gm header { display: flex; flex-wrap: wrap; align-items: baseline; gap: 2px 10px; margin-bottom: 4px; }',
'.vw-gm h3 { margin: 0; font-size: 1.1rem; }',
'.vw-qty { display: inline-block; padding: 0 8px; border-radius: 10px; background: #ff6a13; color: #000; font-size: .85em; }',
'.vw-flag { margin-left: auto; padding: 2px 8px; border-radius: 10px; background: #d9822b; color: #000;',
'  font-size: .75rem; font-weight: 700; text-transform: uppercase; }',
'.vw-gbar .vw-flag, .vw-kialist .vw-flag { margin-left: 0; }',
'.vw-flag.vw-kia { background: #b3261e; color: #fff; }',
'.vw-kialist { list-style: none; margin: 10px 0 0; padding: 0; }',
'.vw-kialist li { padding: 6px 0; }',
'.vw-row { display: flex; flex-wrap: wrap; align-items: center; gap: 8px 14px; margin: 6px 0; }',
'.vw-ctr { display: inline-flex; align-items: center; gap: 6px; white-space: nowrap; }',
'.vw-lbl { font-size: .75em; text-transform: uppercase; letter-spacing: .04em; opacity: .7; }',
'.vw-num { display: inline-block; min-width: 2.6em; text-align: center; font-size: 1.15rem; font-variant-numeric: tabular-nums; }',
'.vw-b { min-width: 42px; min-height: 42px; padding: 4px 10px; border: 1px solid var(--ut-component-border-color, #bbb);',
'  border-radius: 6px; background: transparent; color: inherit; font-size: 1.05rem; line-height: 1; cursor: pointer;',
'  touch-action: manipulation; }',
'.vw-b:hover, .vw-b:focus-visible { border-color: #ff6a13; outline: none; }',
'.vw-b:disabled { opacity: .5; }',
'.vw-act { min-width: 128px; font-weight: 700; font-size: .95rem; }',
'span.vw-act { display: inline-block; padding: 8px 10px; border-radius: 6px; }',
'.vw-act-ready { background: #1f6f43; border-color: #1f6f43; color: #fff; }',
'.vw-act-spent { background: #8a6d1a; border-color: #8a6d1a; color: #fff; }',
'.vw-act-done { background: #3a3f47; border-color: #3a3f47; color: #c9ced6; }',
'.vw-chips { display: flex; flex-wrap: wrap; gap: 4px; margin: 4px 0; }',
'.vw-tools .vw-b { min-height: 34px; font-size: .85rem; }',
'.vw-panel { display: none; margin-top: 8px; padding-top: 8px; border-top: 1px dashed var(--ut-component-border-color, #ccc); }',
'.vw-panel.is-open { display: block; }',
'.vw-crow > span:last-child { display: inline-flex; align-items: center; gap: 6px; }',
'.vw-crow { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 2px 0; }',
'.vw-panel .vw-kcard { border: 0; padding: 0; }',
'.vw-fallen, .vw-log { margin-top: 18px; }',
'.vw-fallen summary, .vw-log summary { cursor: pointer; font-weight: 600; }',
'.vw-log ol { list-style: none; margin: 6px 0; padding: 0; max-height: 320px; overflow: auto; }',
'.vw-log li { padding: 3px 0; border-top: 1px solid var(--ut-component-border-color, #e6e6e6); }',
'.vw-spawn-sum { font-size: 1.1rem; }',
'.vw-ucard h3 .vw-qty { font-size: .8em; }',
'.vw-kill { border-color: #b3261e; color: #ff8a80; font-weight: 700; font-size: .9rem; }',
'.vw-kill:hover, .vw-kill:focus-visible { background: #b3261e; color: #fff; border-color: #b3261e; }',
'.vw-owact { border-color: #4f8fd6; color: #8ec1ff; font-weight: 700; font-size: .9rem; }',
'.vw-owact:hover, .vw-owact:focus-visible { background: #2d6cb5; color: #fff; border-color: #2d6cb5; }',
'/* Undo bar (appears for a few seconds after each tap on the board). */',
'#vw-undo { position: fixed; left: 50%; bottom: 16px; z-index: 900; display: none; align-items: center; gap: 12px;',
'  max-width: calc(100% - 24px); padding: 8px 8px 8px 16px; transform: translateX(-50%); overflow: hidden;',
'  border-radius: 8px; background: #2b2f36; color: #fff; box-shadow: 0 4px 16px rgba(0,0,0,.45); }',
'#vw-undo.is-open { display: flex; }',
'#vw-undo .vw-undo-text { flex: 1 1 auto; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }',
'#vw-undo .vw-b { border-color: #ff6a13; color: #ff6a13; font-weight: 700; }',
'#vw-undo .vw-undo-time { position: absolute; left: 0; bottom: 0; height: 3px; width: 100%; background: #ff6a13; }',
'/* Shown while this phone is signed out or offline. */',
'#vw-offline { position: fixed; left: 0; right: 0; top: 0; z-index: 1000; display: none; align-items: center; justify-content: center;',
'  flex-wrap: wrap; gap: 6px 12px; padding: 8px 12px; background: #b3261e; color: #fff; font-weight: 600; }',
'#vw-offline.is-open { display: flex; }',
'#vw-offline .vw-b { border-color: #fff; color: #fff; }',
'@keyframes vw-undo-count { from { width: 100%; } to { width: 0; } }',
'/* Activation flow: the model activating now, its tests, and the turn and round tracker. */',
'.vw-act-active { background: #ff6a13; border-color: #ff6a13; color: #000; }',
'.vw-gm.is-active { border-color: #ff6a13; border-left-color: #ff6a13; box-shadow: 0 0 0 2px rgba(255,106,19,.35); }',
'.vw-go { border-color: #ff6a13; color: #ff6a13; font-weight: 700; font-size: .95rem; }',
'.vw-go:hover, .vw-go:focus-visible { background: #ff6a13; color: #000; }',
'.vw-reset { min-width: 34px; font-size: 1rem; opacity: .75; }',
'.vw-prompts { margin: 6px 0; padding: 0; list-style: none; }',
'.vw-prompts li { padding: 6px 0; border-top: 1px solid var(--ut-component-border-color, #e6e6e6); font-size: .9rem; line-height: 1.4; }',
'.vw-prompts li:first-child { border-top: 0; }',
'.vw-prompt { border-left: 3px solid #ff6a13; padding-left: 8px !important; }',
'.vw-prompt.is-done { border-left-color: #1f6f43; opacity: .7; }',
'.vw-pbtns { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 6px; }',
'.vw-pbtns .vw-b, .vw-trow .vw-b { min-height: 36px; font-size: .9rem; }',
'.vw-roll { border-color: #4f8fd6; color: #8ec1ff; font-weight: 700; }',
'.vw-turn { padding: 8px 12px; margin-bottom: 8px; border: 1px solid #ff6a13; border-radius: 8px;',
'  background: var(--ut-component-background-color, #fff); }',
'.vw-th { margin: 0 0 4px; font-size: 1rem; }',
'.vw-trow { display: flex; flex-wrap: wrap; align-items: center; gap: 6px 10px; padding: 4px 0; }',
'.vw-smk { display: inline-flex; align-items: center; gap: 6px; padding: 2px 4px 2px 10px; border-radius: 14px;',
'  background: rgba(127,127,127,.18); }',
'.vw-x { min-width: 30px; min-height: 30px; padding: 2px 6px; }',
'.vw-smk-add { display: inline-flex; align-items: center; gap: 6px; margin-left: auto; }',
'.vw-smk-add input { width: 4em; min-height: 36px; padding: 4px 6px; border: 1px solid var(--ut-component-border-color, #bbb);',
'  border-radius: 6px; background: transparent; color: inherit; font-size: 1rem; }'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'Games you are playing. Start a game, or type the code from a friend''s board to join theirs.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000080001)
,p_plug_name=>'Your Games'
,p_static_id=>'your-games'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_display_point=>'BODY'
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'vw_game_api.print_my_games;'))
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000080002)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000080001)
,p_button_name=>'NEW_GAME'
,p_static_id=>'new-game'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'New game'
,p_button_position=>'NEXT'
,p_icon_css_classes=>'fa-plus'
,p_button_execute_validations=>'N'
,p_button_redirect_url=>'f?p=&APP_ID.:82:&APP_SESSION.::&DEBUG.:82::'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000080003)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000080001)
,p_button_name=>'PLAYTEST_LOG'
,p_static_id=>'playtest-log'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Playtest log'
,p_button_position=>'PREVIOUS'
,p_icon_css_classes=>'fa-list-alt'
,p_button_execute_validations=>'N'
,p_button_redirect_url=>'f?p=&APP_ID.:87:&APP_SESSION.::&DEBUG.:::'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000080004)
,p_plug_name=>'Join a Game'
,p_static_id=>'join-game'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>20
,p_plug_display_point=>'BODY'
,p_plug_item_display_point=>'ABOVE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000080005)
,p_name=>'P80_CODE'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000080004)
,p_prompt=>'Game code (large, at the top of your friend''s board)'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>40
,p_cMaxlength=>12
,p_tag_attributes=>'autocapitalize="characters" autocomplete="off" autocorrect="off" spellcheck="false" enterkeyhint="go" style="text-transform:uppercase"'
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'disabled', 'N',
  'submit_when_enter_pressed', 'Y',
  'subtype', 'TEXT',
  'trim_spaces', 'BOTH')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000080006)
,p_name=>'P80_SQUAD_ID'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000080004)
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
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000080007)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000080004)
,p_button_name=>'JOIN'
,p_static_id=>'join'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Join game'
,p_button_position=>'NEXT'
,p_icon_css_classes=>'fa-sign-in'
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000080008)
,p_process_sequence=>5
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Default squad'
,p_static_id=>'default-squad'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_n number;',
'begin',
'  select count(*) into l_n from vw_squad where squad_id = :P80_SQUAD_ID and owner = vw_game_api.me;',
'  if l_n = 0 and nvl(:P80_SQUAD_ID, -1) <> 0 then',
'    :P80_SQUAD_ID := vw_game_api.default_squad;',
'  end if;',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_internal_uid=>71000000080008
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000080009)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Join with code'
,p_static_id=>'join-with-code'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_id     number := vw_game_api.game_id_for(:P80_CODE);',
'  l_status vw_game.status%type;',
'begin',
'  if trim(:P80_CODE) is null then',
'    raise_application_error(-20300, ''Type the game code first. It is at the top of your friend''''s board.'');',
'  elsif l_id is null then',
'    raise_application_error(-20300, ''No game has the code '' || upper(trim(:P80_CODE)) || ''. Check it on your friend''''s board.'');',
'  end if;',
'  select share_code, status into :P80_CODE, l_status from vw_game where game_id = l_id;',
'  if l_status <> ''ENDED'' then',
'    vw_game_api.join_with_squad(l_id, :P80_SQUAD_ID);',
'  end if;',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'JOIN,P80_CODE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_internal_uid=>71000000080009
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000080010)
,p_branch_action=>'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.:80,81:P81_CODE:&P80_CODE.'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_sequence=>10
);
wwv_flow_imp.component_end;
end;
/
