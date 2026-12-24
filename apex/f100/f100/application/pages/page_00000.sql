prompt --application/pages/page_00000
begin
--   Manifest
--     PAGE: 00000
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
 p_id=>0
,p_name=>'Global Page'
,p_reload_on_submit=>null
,p_warn_on_unsaved_changes=>null
,p_autocomplete_on_off=>'OFF'
,p_protection_level=>'D'
,p_page_component_map=>'14'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000000001)
,p_plug_name=>'Rules Term Popups'
,p_static_id=>'rules-term-popups'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>9000
,p_plug_display_point=>'BODY'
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
'  var pop = null, current = null, shownAt = 0;',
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
'    if (current !== el) { shownAt = Date.now(); }',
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
'    if (t) { e.preventDefault(); e.stopPropagation(); /* a tap fires mouseover and focus first, which already opened it: only a later tap closes it */',
'      if (current === t ? Date.now() - shownAt > 500 : false) { hide(); } else { show(t); } }',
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
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000000002)
,p_plug_name=>'Mobile Menu Fix'
,p_static_id=>'mobile-menu-fix'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>8990
,p_plug_display_point=>'BODY'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<style>',
'/* Voidwatch: phone layout for every page (inlined on the Global Page).',
'   No ampersands in this file: APEX would treat them as substitutions. */',
'',
'/* Touch screens: iPhones zoom the page in when a field under 16px is tapped,',
'   and small buttons are hard to hit, so raise both. */',
'@media (pointer: coarse) {',
'  input:not([type=checkbox]):not([type=radio]):not([type=hidden]), select, textarea { font-size: 16px; }',
'  .t-Button--small { min-height: 40px; padding-left: 12px; padding-right: 12px; }',
'  .a-IRR-button--pagination, .t-Button--closeAlert { min-width: 40px; min-height: 40px; }',
'}',
'',
'@media (max-width: 640px) {',
'  /* Region buttons wrap onto a second line instead of running off screen. */',
'  .t-Region-buttons { flex-wrap: wrap; gap: 6px; height: auto; }',
'  .t-Region-buttons-left, .t-Region-buttons-right { display: flex; flex-wrap: wrap; gap: 6px; min-width: 0; max-width: 100%; }',
'  .t-Region-buttons-right { justify-content: flex-end; flex: 1 1 0; }',
'  .t-Region-buttons .t-Button { margin: 0; }',
'',
'  /* Report search bar fits the screen. */',
'  .a-IRR-search, .a-IRR-searchFieldContainer { min-width: 0; max-width: 100%; }',
'',
'  /* Reports: each row becomes a card, each value gets its column name above it',
'     (vw-mobile.js copies the names into data-label). Numbers sit side by side. */',
'  table.vw-stack tr.vw-hrow { display: none; }',
'  /* Admin interactive reports: the sticky-header widget pulls the table up by the header height; undo that once the header is hidden. */',
'  .a-IRR-reportView .t-fht-thead { display: none; }',
'  .a-IRR-reportView table.a-IRR-table.vw-stack { margin-top: 0 !important; }',
'  table.vw-stack,',
'  table.vw-stack > tbody { display: block; width: 100%; }',
'  table.vw-stack > tbody > tr { display: block; padding: 10px 12px; border-bottom: 1px solid var(--ut-component-border-color, #444); }',
'  table.vw-stack td[data-label] { display: block; height: auto; border: 0; padding: 3px 0; line-height: 1.4;',
'    text-align: left; white-space: normal; }',
'  table.vw-stack td[data-label]::before { content: attr(data-label); display: block; font-size: .7rem;',
'    font-weight: 600; text-transform: uppercase; letter-spacing: .04em; opacity: .65; }',
'  table.vw-stack td[data-label]:first-child { font-size: 1.05rem; font-weight: 700; }',
'  table.vw-stack td[data-label]:first-child::before { display: none; }',
'  table.vw-stack td[data-label].vw-num { display: inline-block; min-width: 3.4em; margin-right: 4px; text-align: center; }',
'  table.vw-stack td[data-label]:empty { display: none; }',
'}',
'</style>',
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
'/* Voidwatch: phone-friendly reports. On small screens vw-mobile.css shows each',
'   report row as a card; this copies each column heading onto its cells',
'   (data-label) so the card can name every value. Runs on load and after every',
'   report refresh (search, sort, paging). */',
'(function () {',
'  function label(root) {',
'    var tables = (root || document).querySelectorAll(''.a-IRR-reportView table.a-IRR-table, table.t-Report-report'');',
'    Array.prototype.forEach.call(tables, function (t) {',
'      var names = {};',
'      Array.prototype.forEach.call(t.querySelectorAll(''th[id]''), function (th) {',
'        names[th.id] = (th.textContent || '''').trim();',
'        th.parentNode.classList.add(''vw-hrow'');',
'      });',
'      Array.prototype.forEach.call(t.querySelectorAll(''td[headers]''), function (td) {',
'        var n = names[td.getAttribute(''headers'')];',
'        if (n) {',
'          /* Centered or right-aligned columns are numbers: they sit side by side on the card. */',
'          var al = t.classList.contains(''vw-stack'') ? '''' : getComputedStyle(td).textAlign;',
'          if (/center|right|end/.test(al)) { td.classList.add(''vw-num''); }',
'          td.setAttribute(''data-label'', n);',
'        }',
'      });',
'      t.classList.add(''vw-stack'');',
'    });',
'  }',
'  document.addEventListener(''DOMContentLoaded'', function () {',
'    label();',
'    if (window.apex) {',
'      apex.jQuery(document).on(''apexafterrefresh'', function (e) { label(e.target); });',
'    }',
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
,p_plug_display_point=>'BODY'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'vw_fmt.print_terms_js;'))
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000000004)
,p_plug_name=>'Saved Message'
,p_static_id=>'saved-message'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>9020
,p_plug_display_point=>'BODY'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<script>',
'/* Voidwatch: say what was saved. Edits happen in a dialog; when it closes, the',
'   page behind it reloads to show the new data, which would also throw away the',
'   dialog''s "Knight saved." message. This keeps the message across the reload and',
'   shows it at the top of the page. Cancel closes a dialog without this event,',
'   so no message means nothing was saved. */',
'(function () {',
'  var KEY = ''vwSaved'', MAX_AGE = 15000;',
'  document.addEventListener(''DOMContentLoaded'', function () {',
'    if (!window.apex) { return; }',
'    apex.jQuery(document).on(''apexafterclosedialog'', function (e, data) {',
'      var m = data ? data.successMessage : null;',
'      if (m) { m = m.text || m; }',
'      if (typeof m !== ''string'') { return; }',
'      try { sessionStorage.setItem(KEY, JSON.stringify({ text: m, at: Date.now() })); } catch (x) { /* private mode: no message */ }',
'    });',
'    apex.jQuery(function () {',
'      var saved = null;',
'      try { saved = JSON.parse(sessionStorage.getItem(KEY)); sessionStorage.removeItem(KEY); } catch (x) { return; }',
'      if (!saved) { return; }',
'      if (Date.now() - saved.at < MAX_AGE) { apex.message.showPageSuccess(saved.text); }',
'    });',
'  });',
'})();',
'</script>'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp.component_end;
end;
/
