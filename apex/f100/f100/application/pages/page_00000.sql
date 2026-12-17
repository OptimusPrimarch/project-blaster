prompt --application/pages/page_00000
begin
--   Manifest
--     PAGE: 00000
--   Manifest End
wwv_flow_imp.component_begin (
 p_version_yyyy_mm_dd=>'2026.04.07'
,p_release=>'26.2.1'
,p_default_workspace_id=>8557037856432863
,p_default_application_id=>100
,p_default_id_offset=>0
,p_default_owner=>'VOIDWATCH_GAME'
);
wwv_flow_imp_page.create_page(
 p_id=>0
,p_name=>'Global Page'
,p_reload_on_submit=>null
,p_warn_on_unsaved_changes=>null
,p_autocomplete_on_off=>'OFF'
,p_protection_level=>'D'
,p_page_component_map=>'14'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000000002)
,p_plug_name=>'Mobile Menu Fix'
,p_static_id=>'mobile-menu-fix'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>8990
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<script>',
'/* Voidwatch: keep the side menu open on phones.',
'   Universal Theme closes the left navigation whenever the "apexwindowresized"',
'   event fires on a small screen. That event comes from real resizes (phones',
'   resize the page when the address bar slides) and is also sent by page code',
'   without any resize at all (seen on Home right after the menu opened), so the',
'   menu snapped shut. This handler is bound before the theme''s (at',
'   DOMContentLoaded, before jQuery''s ready handlers run) and swallows the event',
'   while the menu is open unless the width really changed, e.g. on rotation. */',
'(function () {',
'  var lastWidth = window.innerWidth;',
'  document.addEventListener(''DOMContentLoaded'', function () {',
'    if (!window.apex) { return; }',
'    apex.jQuery(window).on(''apexwindowresized'', function (e) {',
'      var w = window.innerWidth;',
'      var sameWidth = Math.abs(w - lastWidth) < 2;',
'      lastWidth = w;',
'      if (sameWidth) {',
'        if (document.body.classList.contains(''js-navExpanded'')) { e.stopImmediatePropagation(); }',
'      }',
'    });',
'  });',
'})();',
'',
'/* Diagnostics for the side menu: add #vwdebug to the page address to switch on',
'   (it stays on for this browser tab), #vwdebug-off to switch off. Shows a log',
'   panel: resizes, taps, scrolls, and the code location that closed the menu. */',
'(function () {',
'  if (location.hash === ''#vwdebug-off'') { sessionStorage.removeItem(''vwdebug''); }',
'  if (location.hash === ''#vwdebug'') { sessionStorage.setItem(''vwdebug'', ''1''); }',
'  if (sessionStorage.getItem(''vwdebug'') !== ''1'') { return; }',
'  var t0 = Date.now(), panel = null, lines = [];',
'  function ms() { return (''     '' + (Date.now() - t0)).slice(-6); }',
'  function log(msg) {',
'    lines.push(ms() + '' '' + msg);',
'    if (lines.length > 60) { lines.shift(); }',
'    if (panel) { panel.textContent = lines.join(''\n''); panel.scrollTop = panel.scrollHeight; }',
'  }',
'  function name(el) {',
'    if (!el || !el.tagName) { return String(el); }',
'    var cls = (typeof el.className === ''string'') ? el.className.trim() : '''';',
'    return el.tagName.toLowerCase() + (el.id ? ''#'' + el.id : '''') +',
'      (cls ? ''.'' + cls.split(/\s+/).slice(0, 2).join(''.'') : '''');',
'  }',
'  function where() {',
'    var st = (new Error()).stack || '''';',
'    var hits = st.match(/[\w.]+\.js[^:\s)]*:\d+:\d+/g) || [];',
'    return hits.filter(function (h) { return h.indexOf(''vw'') !== 0; }).slice(1, 6).join('' < '');',
'  }',
'  log(''start '' + innerWidth + ''x'' + innerHeight + '' dpr='' + devicePixelRatio + '' '' + navigator.userAgent.slice(0, 90));',
'  window.addEventListener(''resize'', function () { log(''resize '' + innerWidth + ''x'' + innerHeight); }, true);',
'  if (window.visualViewport) {',
'    visualViewport.addEventListener(''resize'', function () { log(''vv '' + Math.round(visualViewport.width) + ''x'' + Math.round(visualViewport.height)); });',
'  }',
'  window.addEventListener(''orientationchange'', function () { log(''orientationchange''); });',
'  [''touchstart'', ''touchend'', ''pointerdown'', ''click''].forEach(function (ev) {',
'    document.addEventListener(ev, function (e) { log(ev + '' '' + name(e.target)); }, true);',
'  });',
'  var scrolls = 0;',
'  window.addEventListener(''scroll'', function () { scrolls++; if (scrolls % 10 === 1) { log(''scroll y='' + Math.round(scrollY)); } }, true);',
'  document.addEventListener(''DOMContentLoaded'', function () {',
'    panel = document.createElement(''pre'');',
'    panel.style.cssText = ''position:fixed;left:0;right:0;bottom:0;max-height:38vh;overflow:auto;margin:0;padding:4px;'' +',
'      ''font:10px/1.3 monospace;background:rgba(0,0,0,.85);color:#7f7;z-index:2147483647;pointer-events:none;white-space:pre-wrap'';',
'    document.body.appendChild(panel);',
'    panel.textContent = lines.join(''\n'');',
'    var $ = window.apex ? apex.jQuery : null;',
'    if ($) {',
'      $(window).on(''apexwindowresized'', function () { log(''apexwindowresized''); });',
'      [''removeClass'', ''toggleClass''].forEach(function (fn) {',
'        var orig = $.fn[fn];',
'        $.fn[fn] = function (cls) {',
'          if (this[0] === document.body) {',
'            if (String(cls).indexOf(''js-navExpanded'') >= 0) { log(fn + '' js-navExpanded at '' + where()); }',
'          }',
'          return orig.apply(this, arguments);',
'        };',
'      });',
'    }',
'    var wasOpen = null;',
'    new MutationObserver(function () {',
'      var open = document.body.classList.contains(''js-navExpanded'');',
'      if (open !== wasOpen) { wasOpen = open; log(''MENU '' + (open ? ''OPEN'' : ''CLOSED'')); }',
'    }).observe(document.body, { attributes: true, attributeFilter: [''class''] });',
'  });',
'})();',
'</script>'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000000003)
,p_plug_name=>'Rules Term Data'
,p_static_id=>'rules-term-data'
,p_region_template_options=>'#DEFAULT#'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>9010
,p_plug_source=>'vw_fmt.print_terms_js;'
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000000001)
,p_plug_name=>'Rules Term Popups'
,p_static_id=>'rules-term-popups'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>9000
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<style>',
'/* Voidwatch: rules-term chips and their popup */',
'.vw-term {',
'  display: inline-block;',
'  margin: 1px 2px;',
'  padding: 0 6px;',
'  border-radius: 4px;',
'  border: 1px solid var(--ut-component-border-color, rgba(0,0,0,.2));',
'  background: var(--ut-component-highlight-background-color, rgba(0,0,0,.04));',
'  font-size: .8125rem;',
'  line-height: 1.5;',
'  white-space: nowrap;',
'  cursor: help;',
'}',
'.vw-term:hover, .vw-term:focus { border-color: var(--ut-palette-primary, #056ac8); outline: none; }',
'.vw-pop {',
'  display: none;',
'  position: absolute;',
'  z-index: 10000;',
'  max-width: 360px;',
'  padding: 8px 10px;',
'  border-radius: 6px;',
'  background: var(--ut-body-background-color, #fff);',
'  color: var(--ut-body-text-color, #222);',
'  border: 1px solid var(--ut-component-border-color, rgba(0,0,0,.2));',
'  box-shadow: 0 4px 16px rgba(0,0,0,.2);',
'  font-size: .875rem;',
'  line-height: 1.4;',
'}',
'.vw-pop-head { font-weight: 700; margin-bottom: 4px; }',
'.vw-pop-type { font-weight: 400; opacity: .7; margin-left: 8px; font-size: .75rem; text-transform: uppercase; }',
'</style>',
'<script>',
'/* Voidwatch: rules-term popups. Any element with class "vw-term" and a',
'   data-code attribute shows that term''s type and definition on hover, tap or',
'   keyboard focus. Definitions come from window.vwTerms (written once per page',
'   by vw_fmt.print_terms_js on the global page), so there is no server call. */',
'(function () {',
'  var pop = null, current = null;',
'',
'  function build() {',
'    pop = document.createElement(''div'');',
'    pop.className = ''vw-pop'';',
'    pop.setAttribute(''role'', ''tooltip'');',
'    pop.id = ''vw-pop'';',
'    document.body.appendChild(pop);',
'  }',
'',
'  function show(el) {',
'    var code = el.getAttribute(''data-code'');',
'    var term = (window.vwTerms || {})[code];',
'    if (!term) { return; }',
'    if (!pop) { build(); }',
'    current = el;',
'    pop.textContent = '''';',
'    var head = document.createElement(''div'');',
'    head.className = ''vw-pop-head'';',
'    head.textContent = code;',
'    var type = document.createElement(''span'');',
'    type.className = ''vw-pop-type'';',
'    type.textContent = term.t;',
'    head.appendChild(type);',
'    var body = document.createElement(''div'');',
'    body.className = ''vw-pop-body'';',
'    body.textContent = term.d || ''No definition yet.'';',
'    pop.appendChild(head);',
'    pop.appendChild(body);',
'    el.setAttribute(''aria-describedby'', ''vw-pop'');',
'    pop.style.display = ''block'';',
'    var r = el.getBoundingClientRect();',
'    var vw = document.documentElement.clientWidth;',
'    var left = Math.min(r.left, vw - pop.offsetWidth - 8);',
'    var top = r.bottom + 6;',
'    if (top + pop.offsetHeight > window.innerHeight) {',
'      if (r.top > pop.offsetHeight + 6) { top = r.top - pop.offsetHeight - 6; }   /* no room below: open above */',
'    }',
'    pop.style.left = Math.max(8, left) + window.scrollX + ''px'';',
'    pop.style.top = top + window.scrollY + ''px'';',
'  }',
'',
'  function hide() {',
'    if (pop) { pop.style.display = ''none''; }',
'    if (current) { current.removeAttribute(''aria-describedby''); current = null; }',
'  }',
'',
'  function termOf(e) { return e.target.closest ? e.target.closest(''.vw-term'') : null; }',
'',
'  document.addEventListener(''mouseover'', function (e) { var t = termOf(e); if (t) { show(t); } });',
'  document.addEventListener(''mouseout'', function (e) { if (termOf(e)) { hide(); } });',
'  document.addEventListener(''focusin'', function (e) { var t = termOf(e); if (t) { show(t); } });',
'  document.addEventListener(''focusout'', function (e) { if (termOf(e)) { hide(); } });',
'  document.addEventListener(''click'', function (e) {',
'    var t = termOf(e);',
'    if (t) { e.preventDefault(); e.stopPropagation(); if (current === t) { hide(); } else { show(t); } }',
'    else { hide(); }',
'  }, true);',
'  document.addEventListener(''keydown'', function (e) { if (e.key === ''Escape'') { hide(); } });',
'  window.addEventListener(''scroll'', hide, { passive: true });',
'})();',
'</script>'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp.component_end;
end;
/
