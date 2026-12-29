prompt --application/pages/page_00081
begin
--   Manifest
--     PAGE: 00081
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
 p_id=>81
,p_name=>'Game'
,p_alias=>'GAME'
,p_step_title=>'&P81_TITLE.'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Game board (page 81).',
'   Taps on a model (data-act) call the page''s ACT process, which returns the new board. Taps on the game',
'   itself (data-gact: who goes first, smoke) call the GACT process. After each tap an Undo bar shows',
'   for a few seconds; it calls the UNDO process. New round runs the same way (ROUND process). Every 4 seconds the page asks the',
'   BOARD process whether the game changed (another player tapped); if so it redraws.',
'   Open panels (Conditions, Profile) are remembered per model so a redraw does not close them.',
'   If a request fails, the bar at the top says why: signed out, or no connection. A tap the app refuses',
'   (a rule, or a round already started) shows the app''s own message, and the board is fetched again.',
'   No ampersand characters in this file: APEX would treat them as substitution strings. */',
'var vwGame = (function () {',
'  var open = {};',
'  var busy = false;',
'  var undoTimer = null;',
'  var UNDO_SECONDS = 8;',
'  var POLL_TIMEOUT = 15000;',
'  var taps = 0;        /* taps sent so far: a poll answer older than the latest tap is thrown away */',
'  var misses = 0;      /* polls in a row that did not reach the server */',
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
'      apex.message.showErrors([{ type: ''error'', location: ''page'', message: data.error, unsafe: true }]);',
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
'        call(''UNDO'', { x01: id }, true);',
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
'  /* A bar at the top of the screen while this phone is not in step with the game. */',
'  function showStatus(text, signIn) {',
'    var bar = document.getElementById(''vw-offline'');',
'    if (!bar) {',
'      bar = document.createElement(''div'');',
'      bar.id = ''vw-offline'';',
'      bar.setAttribute(''role'', ''alert'');',
'      bar.innerHTML = ''<span></span><button type="button" class="vw-b">Sign in again</button>'';',
'      document.body.appendChild(bar);',
'      bar.querySelector(''button'').addEventListener(''click'', function () { location.reload(); });',
'    }',
'    if (bar.querySelector(''span'').textContent !== text) { bar.querySelector(''span'').textContent = text; }',
'    bar.querySelector(''button'').style.display = signIn ? '''' : ''none'';',
'    bar.classList.add(''is-open'');',
'  }',
'',
'  function hideStatus() {',
'    var bar = document.getElementById(''vw-offline'');',
'    if (bar) { bar.classList.remove(''is-open''); }',
'  }',
'',
'  /* APEX answers an expired session with its sign-in page and an error header. */',
'  function signedOut(xhr) {',
'    var code = xhr.getResponseHeader ? xhr.getResponseHeader(''APEX-Error-Code'') || '''' : '''';',
'    var text = xhr.getResponseHeader ? xhr.getResponseHeader(''APEX-Error'') || '''' : '''';',
'    return code.indexOf(''APEX.SESSION'') === 0 ? true : /session/i.test(text);',
'  }',
'',
'  /* Every call to the server. APEX sends a reply with an "error" to this error handler, not to done().',
'     Giving our own handler also stops APEX from showing its technical message. */',
'  function call(process, data, isTap) {',
'    var mine;',
'    if (isTap) { taps += 1; }',
'    mine = taps;',
'    busy = true;',
'    return apex.server.process(process, data, {',
'      dataType: ''json'',',
'      timeout: isTap ? 0 : POLL_TIMEOUT,',
'      error: function (xhr, status, message) {',
'        if (signedOut(xhr)) {',
'          showStatus(''You are signed out, so this board no longer updates.'', true);',
'        } else if (status === ''APEX'') {',
'          misses = 0;',
'          hideStatus();',
'          apply({ error: message });',
'          if (isTap) { setTimeout(poll, 0); }',
'        } else if (isTap) {',
'          showStatus(''No connection. Your last tap may not be saved: check the board when it is back.'', false);',
'        } else {',
'          misses += 1;',
'          /* One missed poll is normal on a phone; two in a row means the board is out of date. */',
'          if (misses > 1) { showStatus(''No connection. This board may be out of date.'', false); }',
'        }',
'      }',
'    }).done(function (reply) {',
'      misses = 0;',
'      hideStatus();',
'      if (mine === taps) { apply(reply); }',
'    }).always(function () {',
'      if (mine === taps) { busy = false; }',
'    });',
'  }',
'',
'  function newRound() {',
'    var shown = board() ? board().querySelector(''[data-round]'') : null;',
'    var from = shown ? shown.getAttribute(''data-round'') : '''';',
'    apex.message.confirm(''Start the next round? Every model becomes Ready. Downed knights who were not ''',
'      + ''stabilized become casualties (rulebook 6.5).'', function (ok) {',
'      if (!ok) { return; }',
'      call(''ROUND'', { x01: from }, true);',
'    });',
'  }',
'',
'  function poll() {',
'    if (busy || document.hidden || !board()) { return; }',
'    call(''BOARD'', { x01: version() }, false);',
'  }',
'',
'  function send(btn, process, data) {',
'    btn.disabled = true;',
'    call(process, data, true).always(function () { btn.disabled = false; });',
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
'vwGame.init();',
'$(document).on(''apexafterclosedialog'', function () { location.reload(); });'))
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
'  border-radius: 6px; background: transparent; color: inherit; font-size: 1rem; }',
'',
'.vw-joincode { position: relative; gap: 4px 14px; }',
'.vw-joincode b { margin-left: 4px; font: 700 1.9rem/1.1 monospace; letter-spacing: .14em; color: #ff6a13; }',
'.vw-joincode input { flex: none; }',
'.vw-tools .vw-pwb { border-color: #ff6a13; color: #ff6a13; font-weight: 700; }',
'.vw-pw { list-style: none; margin: 0 0 8px; padding: 0; }',
'.vw-pw > li { padding: 7px 0; border-top: 1px solid var(--ut-component-border-color, #e6e6e6); line-height: 1.4; }',
'.vw-pw-s { margin-left: 6px; color: #ff6a13; font-weight: 700; white-space: nowrap; }',
'.vw-pw-tn { margin: 0 0 6px; line-height: 1.5; }',
'.vw-pw-tn > b { margin-right: 6px; font-size: 1.15rem; }',
'.vw-pw-stop { margin: 0 0 6px; padding-left: 8px; border-left: 3px solid #b3261e; font-weight: 600; }'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_help_text=>'The shared board. Everyone in the game sees the same models; tap to change wounds, activation, Overwatch tokens and conditions. The board updates by itself every few seconds.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000081002)
,p_plug_name=>'&P81_TITLE.'
,p_static_id=>'board'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'if :P81_GAME_ID is null then',
'  htp.p(''<p>No game matches that code. It may have been deleted.</p>'');',
'else',
'  vw_game_api.print_board(:P81_GAME_ID);',
'end if;'))
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000081001)
,p_plug_name=>'Share'
,p_static_id=>'share'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>5
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'if :P81_GAME_ID is not null then',
'  htp.p(''<div class="vw-share vw-joincode"><span>Game code <b>'' || apex_escape.html(:P81_CODE) || ''</b></span>''',
'     || ''<span class="vw-sub">To join: open Games on the other phone and type this code.</span>''',
'     || ''<input type="text" id="vw-game-link" class="u-VisuallyHidden" readonly tabindex="-1" aria-hidden="true" value="https://optimusprimarch.github.io/project-blaster/game?p81_code=''',
'     || apex_escape.html_attribute(:P81_CODE) || ''">''',
'     || ''<button type="button" class="t-Button t-Button--small" onclick="vwCopyText(''''vw-game-link'''', this)">Copy link</button></div>'');',
'end if;'))
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081010)
,p_button_sequence=>20
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'ADD_SQUAD'
,p_static_id=>'add-squad'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Add squad'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:83:&APP_SESSION.::&DEBUG.:83:P83_GAME_ID:&P81_GAME_ID.'
,p_button_execute_validations=>'N'
,p_button_condition=>'P81_CAN_PLAY'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_icon_css_classes=>'fa-flag'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081016)
,p_button_sequence=>60
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'DELETE_GAME'
,p_static_id=>'delete-game'
,p_show_as_disabled=>false
,p_button_action=>'SUBMIT'
,p_button_template_options=>'#DEFAULT#:t-Button--danger:t-Button--simple'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Delete game'
,p_button_position=>'NEXT'
,p_confirm_message=>'Delete this game for everyone? Its log is deleted too. To keep it in the playtest log, use End game instead.'
,p_confirm_style=>'danger'
,p_button_condition=>'P81_IS_HOST'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081015)
,p_button_sequence=>50
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'END_GAME'
,p_static_id=>'end-game'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'End game'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:84:&APP_SESSION.::&DEBUG.:84:P84_GAME_ID:&P81_GAME_ID.'
,p_button_execute_validations=>'N'
,p_button_condition=>'P81_IS_HOST'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_icon_css_classes=>'fa-flag-checkered'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081014)
,p_button_sequence=>47
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'FEEDBACK'
,p_static_id=>'feedback'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Add feedback'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:88:&APP_SESSION.::&DEBUG.:88:P88_GAME_ID:&P81_GAME_ID.'
,p_button_execute_validations=>'N'
,p_button_condition=>'P81_GAME_ID'
,p_button_condition_type=>'ITEM_IS_NOT_NULL'
,p_icon_css_classes=>'fa-comment-o'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081009)
,p_button_sequence=>10
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'JOIN'
,p_static_id=>'join'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'Join game'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:83:&APP_SESSION.::&DEBUG.:83:P83_GAME_ID:&P81_GAME_ID.'
,p_button_execute_validations=>'N'
,p_button_condition=>'P81_CAN_JOIN'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_icon_css_classes=>'fa-sign-in'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081017)
,p_button_sequence=>5
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'MY_GAMES'
,p_static_id=>'my-games'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Games'
,p_button_position=>'PREVIOUS'
,p_button_redirect_url=>'f?p=&APP_ID.:80:&APP_SESSION.::&DEBUG.:::'
,p_button_execute_validations=>'N'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081012)
,p_button_sequence=>40
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'NEW_ROUND'
,p_static_id=>'new-round'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_URL'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_is_hot=>'Y'
,p_button_image_alt=>'New round'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'javascript:vwGame.newRound();'
,p_button_execute_validations=>'N'
,p_button_condition=>'P81_CAN_PLAY'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_icon_css_classes=>'fa-refresh'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081013)
,p_button_sequence=>45
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'PRINT'
,p_static_id=>'print'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Print'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:75:&APP_SESSION.::&DEBUG.:75:P75_GAME:&P81_CODE.'
,p_button_execute_validations=>'N'
,p_icon_css_classes=>'fa-print'
);
wwv_flow_imp_page.create_page_button(
 p_id=>wwv_flow_imp.id(71000000081011)
,p_button_sequence=>30
,p_button_plug_id=>wwv_flow_imp.id(71000000081002)
,p_button_name=>'SPAWN'
,p_static_id=>'spawn'
,p_show_as_disabled=>false
,p_button_action=>'REDIRECT_PAGE'
,p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'
,p_button_template_id=>4075790603270660137
,p_button_image_alt=>'Spawn'
,p_button_position=>'NEXT'
,p_button_redirect_url=>'f?p=&APP_ID.:85:&APP_SESSION.::&DEBUG.:85:P85_GAME_ID:&P81_GAME_ID.'
,p_button_execute_validations=>'N'
,p_button_condition=>'P81_CAN_PLAY'
,p_button_condition2=>'Y'
,p_button_condition_type=>'VAL_OF_ITEM_IN_COND_EQ_COND2'
,p_icon_css_classes=>'fa-random'
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000081020)
,p_branch_action=>'f?p=&APP_ID.:80:&APP_SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_when_button_id=>wwv_flow_imp.id(71000000081016)
,p_branch_sequence=>10
);
wwv_flow_imp_page.create_page_branch(
 p_id=>wwv_flow_imp.id(71000000081021)
,p_branch_action=>'f?p=&APP_ID.:81:&APP_SESSION.::&DEBUG.::P81_CODE:&P81_CODE.&success_msg=#SUCCESS_MSG#'
,p_branch_point=>'AFTER_PROCESSING'
,p_branch_type=>'REDIRECT_URL'
,p_branch_sequence=>20
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000081007)
,p_name=>'P81_CAN_JOIN'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(71000000081001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000081006)
,p_name=>'P81_CAN_PLAY'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000081001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000081003)
,p_name=>'P81_CODE'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000081001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000081004)
,p_name=>'P81_GAME_ID'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000081001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000081008)
,p_name=>'P81_IS_HOST'
,p_item_sequence=>60
,p_item_plug_id=>wwv_flow_imp.id(71000000081001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000081005)
,p_name=>'P81_TITLE'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000081001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_protection_level=>'S'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'Y')).to_clob
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000081022)
,p_process_sequence=>10
,p_process_point=>'ON_DEMAND'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'ACT'
,p_static_id=>'act'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'begin',
'  vw_game_api.act(to_number(apex_application.g_x01), apex_application.g_x02,',
'                  to_number(apex_application.g_x03), to_number(apex_application.g_x04));',
'  vw_game_api.print_board_json(:P81_GAME_ID, null);',
'exception when others then',
'  rollback;',
'  htp.prn(''{"error":'' || apex_json.stringify(regexp_replace(sqlerrm, ''^ORA-[0-9]+: '')) || ''}'');',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_internal_uid=>71000000081022
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000081026)
,p_process_sequence=>20
,p_process_point=>'ON_DEMAND'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'BOARD'
,p_static_id=>'board'
,p_process_sql_clob=>'vw_game_api.print_board_json(:P81_GAME_ID, to_number(apex_application.g_x01));'
,p_process_clob_language=>'PLSQL'
,p_internal_uid=>71000000081026
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000081019)
,p_process_sequence=>30
,p_process_point=>'AFTER_SUBMIT'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Delete game'
,p_static_id=>'delete-game'
,p_process_sql_clob=>'vw_game_api.delete_game(:P81_GAME_ID);'
,p_process_clob_language=>'PLSQL'
,p_process_error_message=>'#SQLERRM_TEXT#'
,p_error_display_location=>'INLINE_IN_NOTIFICATION'
,p_process_when=>'DELETE_GAME'
,p_process_when_type=>'REQUEST_IN_CONDITION'
,p_process_success_message=>'Game deleted.'
,p_internal_uid=>71000000081019
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000081025)
,p_process_sequence=>15
,p_process_point=>'ON_DEMAND'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'GACT'
,p_static_id=>'gact'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'begin',
'  vw_game_api.game_act(:P81_GAME_ID, apex_application.g_x02,',
'                       to_number(apex_application.g_x03), to_number(apex_application.g_x01));',
'  vw_game_api.print_board_json(:P81_GAME_ID, null);',
'exception when others then',
'  rollback;',
'  htp.prn(''{"error":'' || apex_json.stringify(regexp_replace(sqlerrm, ''^ORA-[0-9]+: '')) || ''}'');',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_internal_uid=>71000000081025
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000081018)
,p_process_sequence=>10
,p_process_point=>'BEFORE_HEADER'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'Load game'
,p_static_id=>'load-game'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'declare',
'  l_status vw_game.status%type;',
'begin',
'  :P81_GAME_ID := vw_game_api.game_id_for(:P81_CODE);',
'  if :P81_GAME_ID is null then',
'    :P81_TITLE := ''Game not found'';',
'    :P81_CAN_PLAY := ''N''; :P81_CAN_JOIN := ''N''; :P81_IS_HOST := ''N'';',
'  else',
'    select share_code, title, status into :P81_CODE, :P81_TITLE, l_status from vw_game where game_id = :P81_GAME_ID;',
'    :P81_IS_HOST  := case when l_status <> ''ENDED'' then vw_game_api.is_host(:P81_GAME_ID) else ''N'' end;',
'    :P81_CAN_PLAY := case when l_status <> ''ENDED'' and vw_game_api.is_player(:P81_GAME_ID) = ''Y'' then ''Y'' else ''N'' end;',
'    :P81_CAN_JOIN := case when l_status <> ''ENDED'' and vw_game_api.is_player(:P81_GAME_ID) = ''N'' then ''Y'' else ''N'' end;',
'  end if;',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_internal_uid=>71000000081018
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000081023)
,p_process_sequence=>30
,p_process_point=>'ON_DEMAND'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'ROUND'
,p_static_id=>'round'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'begin',
'  vw_game_api.new_round(:P81_GAME_ID, to_number(apex_application.g_x01));',
'  vw_game_api.print_board_json(:P81_GAME_ID, null);',
'exception when others then',
'  rollback;',
'  htp.prn(''{"error":'' || apex_json.stringify(regexp_replace(sqlerrm, ''^ORA-[0-9]+: '')) || ''}'');',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_internal_uid=>71000000081023
);
wwv_flow_imp_page.create_page_process(
 p_id=>wwv_flow_imp.id(71000000081024)
,p_process_sequence=>40
,p_process_point=>'ON_DEMAND'
,p_process_type=>'NATIVE_PLSQL'
,p_process_name=>'UNDO'
,p_static_id=>'undo'
,p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(
'begin',
'  vw_game_api.undo(to_number(apex_application.g_x01));',
'  vw_game_api.print_board_json(:P81_GAME_ID, null);',
'exception when others then',
'  rollback;',
'  htp.prn(''{"error":'' || apex_json.stringify(regexp_replace(sqlerrm, ''^ORA-[0-9]+: '')) || ''}'');',
'end;'))
,p_process_clob_language=>'PLSQL'
,p_internal_uid=>71000000081024
);
wwv_flow_imp.component_end;
end;
/
