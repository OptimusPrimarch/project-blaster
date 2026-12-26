prompt --application/pages/page_00085
begin
--   Manifest
--     PAGE: 00085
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
 p_id=>85
,p_name=>'Spawn'
,p_alias=>'SPAWN'
,p_step_title=>'Spawn'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Game board (page 81).',
'   Taps on a model (data-act) call the page''s ACT process, which returns the new board. Taps on the game',
'   itself (data-gact: who goes first, smoke) call the GACT process. After each tap an Undo bar shows',
'   for a few seconds; it calls the UNDO process. New round runs the same way (ROUND process). Every 4 seconds the page asks the',
'   BOARD process whether the game changed (another player tapped); if so it redraws.',
'   Open panels (Conditions, Profile) are remembered per model so a redraw does not close them.',
'   No ampersand characters in this file: APEX would treat them as substitution strings. */',
'var vwGame = (function () {',
'  var open = {};',
'  var busy = false;',
'  var undoTimer = null;',
'  var UNDO_SECONDS = 8;',
'',
'  function board() { return document.getElementById(''vw-board''); }',
'',
'  function version() {',
'    var b = board();',
'    return b ? b.getAttribute(''data-version'') : '''';',
'  }',
'',
'  function restore() {',
'    var b = board();',
'    if (!b) { return; }',
'    b.querySelectorAll(''.vw-gm'').forEach(function (card) {',
'      var id = card.getAttribute(''data-id'');',
'      card.querySelectorAll(''.vw-panel'').forEach(function (panel) {',
'        var name = panel.getAttribute(''data-panel'');',
'        var on = open[id + '':'' + name] === true;',
'        var toggle = card.querySelector(''[data-toggle="'' + name + ''"]'');',
'        panel.classList.toggle(''is-open'', on);',
'        if (toggle) { toggle.setAttribute(''aria-expanded'', on ? ''true'' : ''false''); }',
'      });',
'    });',
'  }',
'',
'  function apply(data) {',
'    var b = board();',
'    if (!data) { return; }',
'    if (data.gone) { location.reload(); return; }',
'    if (data.error) {',
'      apex.message.clearErrors();',
'      apex.message.showErrors([{ type: ''error'', location: ''page'', message: data.error, unsafe: false }]);',
'    }',
'    if (b) {',
'      if (typeof data.html === ''string'') {',
'        b.innerHTML = data.html;',
'        restore();',
'      }',
'      if (data.v !== undefined) { b.setAttribute(''data-version'', data.v); }',
'    }',
'    if (data.undo) { showUndo(data.undo); }',
'  }',
'',
'  function hideUndo() {',
'    var bar = document.getElementById(''vw-undo'');',
'    if (bar) { bar.classList.remove(''is-open''); }',
'    clearTimeout(undoTimer);',
'  }',
'',
'  /* A bar at the bottom of the screen: what just happened, and an Undo button. */',
'  function showUndo(undo) {',
'    var bar = document.getElementById(''vw-undo'');',
'    if (!bar) {',
'      bar = document.createElement(''div'');',
'      bar.id = ''vw-undo'';',
'      bar.setAttribute(''role'', ''status'');',
'      bar.innerHTML = ''<span class="vw-undo-text"></span><button type="button" class="vw-b">Undo</button>''',
'        + ''<span class="vw-undo-time"></span>'';',
'      document.body.appendChild(bar);',
'      bar.querySelector(''button'').addEventListener(''click'', function () {',
'        var id = bar.getAttribute(''data-id'');',
'        hideUndo();',
'        busy = true;',
'        apex.server.process(''UNDO'', { x01: id }, { dataType: ''json'' })',
'          .done(apply)',
'          .fail(function () { apex.message.alert(''Could not reach the server. Check your connection and try again.''); })',
'          .always(function () { busy = false; });',
'      });',
'    }',
'    bar.setAttribute(''data-id'', undo.id);',
'    bar.querySelector(''.vw-undo-text'').textContent = undo.label;',
'    var time = bar.querySelector(''.vw-undo-time'');',
'    time.style.animation = ''none'';',
'    void time.offsetWidth;  /* restart the countdown line */',
'    time.style.animation = ''vw-undo-count '' + UNDO_SECONDS + ''s linear forwards'';',
'    bar.classList.add(''is-open'');',
'    clearTimeout(undoTimer);',
'    undoTimer = setTimeout(hideUndo, UNDO_SECONDS * 1000);',
'  }',
'',
'  function newRound() {',
'    apex.message.confirm(''Start the next round? Every model becomes Ready. Downed knights who were not ''',
'      + ''stabilized become casualties (rulebook 6.5).'', function (ok) {',
'      if (!ok) { return; }',
'      busy = true;',
'      apex.server.process(''ROUND'', {}, { dataType: ''json'' })',
'        .done(apply)',
'        .fail(function () { apex.message.alert(''Could not reach the server. Check your connection and try again.''); })',
'        .always(function () { busy = false; });',
'    });',
'  }',
'',
'  function poll() {',
'    if (busy || document.hidden || !board()) { return; }',
'    busy = true;',
'    apex.server.process(''BOARD'', { x01: version() }, { dataType: ''json'' })',
'      .done(apply)',
'      .always(function () { busy = false; });',
'  }',
'',
'  function send(btn, process, data) {',
'    busy = true;',
'    btn.disabled = true;',
'    apex.server.process(process, data, { dataType: ''json'' })',
'      .done(apply)',
'      .fail(function () { apex.message.alert(''Could not reach the server. Check your connection and try again.''); })',
'      .always(function () { busy = false; btn.disabled = false; });',
'  }',
'',
'  /* A model tap. The model is the button''s own data-id (turn tracker), else its card''s. */',
'  function act(btn) {',
'    var card = btn.closest(''.vw-gm'');',
'    send(btn, ''ACT'', {',
'      x01: btn.getAttribute(''data-id'') || (card ? card.getAttribute(''data-id'') : ''''),',
'      x02: btn.getAttribute(''data-act''),',
'      x03: btn.getAttribute(''data-val'') || '''',',
'      x04: btn.getAttribute(''data-cond'') || ''''',
'    });',
'  }',
'',
'  /* A game tap. Placing smoke sends the SMOKE X typed next to the button. */',
'  function gact(btn) {',
'    var what = btn.getAttribute(''data-gact'');',
'    var x = document.getElementById(''vw-smoke-x'');',
'    var val = '''';',
'    if (what === ''SMOKE_ADD'') { val = x ? x.value : ''7''; }',
'    send(btn, ''GACT'', { x01: btn.getAttribute(''data-id'') || '''', x02: what, x03: val });',
'  }',
'',
'  function onClick(e) {',
'    var btn = e.target.closest ? e.target.closest(''button'') : null;',
'    var toggle, key, what;',
'    if (!btn) { return; }',
'    toggle = btn.getAttribute(''data-toggle'');',
'    if (toggle) {',
'      key = btn.closest(''.vw-gm'').getAttribute(''data-id'') + '':'' + toggle;',
'      open[key] = !open[key];',
'      restore();',
'      return;',
'    }',
'    if (btn.getAttribute(''data-js'') === ''round'') { newRound(); return; }',
'    if (btn.getAttribute(''data-gact'')) { gact(btn); return; }',
'    what = btn.getAttribute(''data-act'');',
'    if (!what) { return; }',
'    if (what === ''REMOVE'') {',
'      apex.message.confirm(''Remove this model from the board?'', function (ok) { if (ok) { act(btn); } });',
'    } else {',
'      act(btn);',
'    }',
'  }',
'',
'  function init() {',
'    var b = board();',
'    if (!b) { return; }',
'    b.addEventListener(''click'', onClick);',
'    setInterval(poll, 4000);',
'    document.addEventListener(''visibilitychange'', function () { if (!document.hidden) { poll(); } });',
'    restore();',
'  }',
'',
'  return { init: init, newRound: newRound };',
'})();',
'',
'/* Copy the value of an input (share link, TTS code) and confirm on the button. */',
'function vwCopyText(id, btn) {',
'  var input = document.getElementById(id);',
'  var label = btn.textContent;',
'  function done(ok) {',
'    btn.textContent = ok ? ''Copied'' : ''Select and copy'';',
'    setTimeout(function () { btn.textContent = label; }, 1400);',
'  }',
'  input.select();',
'  if (navigator.clipboard) {',
'    navigator.clipboard.writeText(input.value).then(function () { done(true); }, function () { done(false); });',
'  } else {',
'    done(document.execCommand(''copy''));',
'  }',
'}'))
,p_javascript_code_onload=>wwv_flow_string.join(wwv_flow_t_varchar2(
'$(''#P85_KNIGHTS'').on(''change'', function () {',
'  var n = parseInt(this.value, 10);',
'  if (n > 0) { apex.item(''P85_BUDGET'').setValue(n * Number(apex.item(''P85_TPK'').getValue())); }',
'});',
'$(''#P85_GAME_ID'').on(''change'', function () { apex.page.submit(''GAME''); });'))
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
'.vw-gbar .vw-flag { margin-left: 0; }',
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
,p_help_text=>'Random threats for a Threat Cost budget (4 per knight by default). Each profile appears once; cheap units come in groups. With a game picked, the knights and faction come from that game and the spawn only fills the room left: threats already on the t'
||'able count against the budget and are not picked again.'
,p_page_component_map=>'10'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000085002)
,p_plug_name=>'Spawned Threats'
,p_static_id=>'spawn-result'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>20
,p_plug_new_grid_row=>false
,p_plug_grid_column_span=>8
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'vw_game_api.print_spawn(:P85_RESULT, :P85_FACTION_ID, to_number(:P85_BUDGET), :P85_GAME_ID);'
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000085001)
,p_plug_name=>'Spawn Settings'
,p_static_id=>'spawn-settings'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_grid_column_span=>4
,p_plug_item_display_point=>'ABOVE'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000085011)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000085002)
,p_button_name=>'ADD_TO_GAME'
,p_static_id=>'add-to-game'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Add to game'
,p_button_position=>'NEXT'
,p_button_condition=>'P85_RESULT'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
,p_icon_css_classes=>'fa-plus'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000085012)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000085001)
,p_button_name=>'BACK_TO_GAME'
,p_static_id=>'back-to-game'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Back to game'
,p_button_position=>'PREVIOUS'
,p_button_redirect_url=>'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.::P81_CODE:&P85_GAME_CODE.'
,p_button_execute_validations=>'N'
,p_button_condition=>'P85_GAME_CODE'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000085010)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000085001)
,p_button_name=>'GENERATE'
,p_static_id=>'generate'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Generate'
,p_button_position=>'NEXT'
,p_icon_css_classes=>'fa-random'
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000085017)
,p_branch_action=>'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.::P81_CODE:&P85_GAME_CODE.&success_msg=#SUCCESS_MSG#'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_imp.id(71000000085011)
,p_branch_sequence=>10
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000085018)
,p_branch_action=>'f?p=&APP_ID.:85:&APP_SESSION.::&DEBUG.:::'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_imp.id(71000000085010)
,p_branch_sequence=>20
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000085019)
,p_branch_action=>'f?p=&APP_ID.:85:&APP_SESSION.::&DEBUG.:::'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_sequence=>30
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000085005)
,p_name=>'P85_BUDGET'
,p_is_required=>true
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000085001)
,p_prompt=>'Threat Cost budget'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>40
,p_cMaxlength=>3
,p_tag_attributes=>'inputmode="numeric"'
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
 p_id=>wwv_flow_imp.id(71000000085003)
,p_name=>'P85_FACTION_ID'
,p_is_required=>true
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000085001)
,p_prompt=>'Enemy faction'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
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
 p_id=>wwv_flow_imp.id(71000000085009)
,p_name=>'P85_GAME_CODE'
,p_item_sequence=>70
,p_item_plug_id=>wwv_flow_imp.id(71000000085001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000085006)
,p_name=>'P85_GAME_ID'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000085001)
,p_prompt=>'Game'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_SELECT_LIST'
,p_lov=>wwv_flow_string.join(wwv_flow_t_varchar2(
'select g.title || '' ('' || g.share_code || '')'' d, g.game_id r',
'  from vw_game g',
' where g.status <> ''ENDED''',
'   and exists (select 1 from vw_game_player p where p.game_id = g.game_id and p.username = vw_game_api.me)',
' order by g.started_at desc'))
,p_lov_display_null=>'YES'
,p_lov_null_text=>'- No game, just show me -'
,p_cHeight=>1
,p_field_template=>1612549609962752680
,p_item_template_options=>'#DEFAULT#'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'page_action_on_selection', 'NONE')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000085004)
,p_name=>'P85_KNIGHTS'
,p_is_required=>true
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000085001)
,p_prompt=>'Knights on the table'
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_TEXT_FIELD'
,p_cSize=>40
,p_cMaxlength=>2
,p_tag_attributes=>'inputmode="numeric"'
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
 p_id=>wwv_flow_imp.id(71000000085007)
,p_name=>'P85_RESULT'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(71000000085001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000085008)
,p_name=>'P85_TPK'
,p_item_sequence=>60
,p_item_plug_id=>wwv_flow_imp.id(71000000085001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000085016)
,p_process_sequence=>20
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Add to game'
,p_static_id=>'add-to-game'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'if :P85_GAME_ID is null then',
'  raise_application_error(-20300, ''Pick a game to add the threats to.'');',
'end if;',
'vw_game_api.add_spawn(:P85_GAME_ID, :P85_RESULT);',
'select share_code into :P85_GAME_CODE from vw_game where game_id = :P85_GAME_ID;',
':P85_RESULT := null;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'ADD_TO_GAME'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Threats added to the board.'
,p_internal_uid=>71000000085016
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000085013)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Defaults'
,p_static_id=>'defaults'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_n number;',
'begin',
'  select num_value into :P85_TPK from vw_setting where code = ''THREAT_PER_KNIGHT'';',
'  if :P85_GAME_ID is not null then',
'    -- A game sets the faction, and the knight count from its table (editable).',
'    select share_code, faction_id into :P85_GAME_CODE, :P85_FACTION_ID',
'      from vw_game where game_id = :P85_GAME_ID;',
'    if :P85_KNIGHTS is null then',
'      l_n := vw_game_api.knights_in_play(:P85_GAME_ID);',
'      if l_n > 0 then :P85_KNIGHTS := l_n; end if;',
'    end if;',
'  else',
'    :P85_GAME_CODE := null;',
'  end if;',
'  :P85_FACTION_ID := nvl(:P85_FACTION_ID, vw_catalog.faction_id(''SWARM''));',
'  :P85_KNIGHTS    := nvl(:P85_KNIGHTS, 3);',
'  :P85_BUDGET     := nvl(:P85_BUDGET, to_number(:P85_KNIGHTS) * to_number(:P85_TPK));',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_internal_uid=>71000000085013
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000085014)
,p_process_sequence=>5
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Game changed'
,p_static_id=>'game-changed'
,p_process_sql_clob=>':P85_KNIGHTS := null; :P85_BUDGET := null; :P85_RESULT := null; :P85_FACTION_ID := null;'
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'GAME'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_internal_uid=>71000000085014
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000085015)
,p_process_sequence=>10
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Generate'
,p_static_id=>'generate'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_room number;',
'begin',
'  if not regexp_like(:P85_BUDGET, ''^[0-9]{1,3}$'') or to_number(:P85_BUDGET) = 0 then',
'    raise_application_error(-20300, ''Threat Cost budget must be a whole number from 1 to 999.'');',
'  end if;',
'  if :P85_GAME_ID is null then',
'    :P85_RESULT := vw_game_api.spawn_roll(:P85_FACTION_ID, to_number(:P85_BUDGET));',
'    if :P85_RESULT is null then',
'      raise_application_error(-20300, ''Nothing in that faction fits a budget of '' || :P85_BUDGET || ''.'');',
'    end if;',
'  else',
'    -- Top up: only the room left, and only profiles not already on the table.',
'    l_room := to_number(:P85_BUDGET) - vw_game_api.threat_in_play(:P85_GAME_ID);',
'    if l_room <= 0 then',
'      :P85_RESULT := null;',
'      raise_application_error(-20300, ''The table is already at its budget ('' || vw_game_api.threat_in_play(:P85_GAME_ID)',
'        || '' of '' || :P85_BUDGET || '' Threat Cost). Kill something first, or raise the budget.'');',
'    end if;',
'    :P85_RESULT := vw_game_api.spawn_roll(:P85_FACTION_ID, l_room, vw_game_api.units_in_play(:P85_GAME_ID));',
'    if :P85_RESULT is null then',
'      raise_application_error(-20300, ''No profile that is not already on the table fits the '' || l_room',
'        || '' Threat Cost left.'');',
'    end if;',
'  end if;',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'GENERATE'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_internal_uid=>71000000085015
);
wwv_flow_imp.component_end;
end;
/
