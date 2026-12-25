prompt --application/pages/page_00092
begin
--   Manifest
--     PAGE: 00092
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
 p_id=>92
,p_name=>'Quick Reference'
,p_alias=>'QUICK-REFERENCE'
,p_step_title=>'Quick Reference'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Quick Reference (page 92): remembers which cards are open until the tab closes, so going to a full rule',
'   and back does not lose your place. No ampersand characters in this file (APEX substitution). */',
'var vwQuickRef = (function () {',
'  var KEY = ''vwQuickRefOpen'';',
'',
'  function cards() { return Array.prototype.slice.call(document.querySelectorAll(''.vw-qr-card'')); }',
'  function isOpen(c) { return c.open; }',
'',
'  function label(btn) { btn.textContent = cards().every(isOpen) ? ''Close all'' : ''Open all''; }',
'',
'  /* Storage can be blocked (private windows): then the page just does not remember. */',
'  function save() {',
'    try { sessionStorage.setItem(KEY, JSON.stringify(cards().filter(isOpen).map(function (c) { return c.id; }))); } catch (e) { }',
'  }',
'  function saved() {',
'    try { return JSON.parse(sessionStorage.getItem(KEY)); } catch (e) { return null; }',
'  }',
'',
'  function openHash() {',
'    var c = location.hash ? document.getElementById(location.hash.slice(1)) : null;',
'    if (c ? c.classList.contains(''vw-qr-card'') : false) { c.open = true; c.scrollIntoView(); }',
'  }',
'',
'  function init() {',
'    var btn = document.querySelector(''.vw-qr-all''), was = saved();',
'    var wide = window.matchMedia(''(min-width: 901px)'').matches;',
'    if (!btn) { return; }',
'    cards().forEach(function (c) {',
'      c.open = was ? was.indexOf(c.id) >= 0 : wide;',
'      c.addEventListener(''toggle'', function () { save(); label(btn); });',
'    });',
'    btn.addEventListener(''click'', function () {',
'      var open = !cards().every(isOpen);',
'      cards().forEach(function (c) { c.open = open; });',
'    });',
'    window.addEventListener(''hashchange'', openHash);',
'    openHash();',
'    label(btn);',
'  }',
'',
'  return { init: init };',
'})();'))
,p_javascript_code_onload=>wwv_flow_string.join(wwv_flow_t_varchar2(
'vwQuickRef.init();',
'$(document).on(''apexafterclosedialog'', function () { location.reload(); });'))
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Quick Reference (page 92): one card per topic, closed until tapped.',
'   No ampersands in this file: APEX would treat them as substitutions. */',
'.vw-qr-intro, .vw-qr-bar { max-width: 72rem; margin: 0 auto 8px; }',
'.vw-qr-intro p { margin: 0; opacity: .8; }',
'.vw-qr { max-width: 72rem; margin: 0 auto; }',
'.vw-qr-card { margin: 0 0 8px; border: 1px solid var(--ut-component-border-color, #d6d6d6); border-radius: 8px;',
'  background: var(--ut-component-background-color, #fff); break-inside: avoid; scroll-margin-top: 72px; }',
'.vw-qr-card > summary { display: flex; align-items: center; min-height: 48px; padding: 6px 14px; cursor: pointer;',
'  list-style: none; font-size: 1.05rem; font-weight: 700; }',
'.vw-qr-card > summary::-webkit-details-marker { display: none; }',
'.vw-qr-card > summary::after { content: "+"; margin-left: auto; padding-left: 12px; color: #ff6a13; font-size: 1.4rem; line-height: 1; }',
'.vw-qr-card[open] > summary::after { content: "\2212"; }',
'.vw-qr-card[open] > summary { color: #ff6a13; }',
'.vw-qr-body { padding: 0 14px 6px; line-height: 1.5; overflow-wrap: break-word; }',
'.vw-qr-body p, .vw-qr-body li { margin: 0 0 6px; font-size: 1rem; line-height: 1.5; }',
'.vw-qr-body ul, .vw-qr-body ol { margin: 0 0 10px; padding-left: 1.4em; }',
'.vw-qr-body li > ul { margin: 6px 0 0; }',
'.vw-qr-body table { width: 100%; margin: 0 0 12px; border-collapse: collapse; font-size: .94rem; line-height: 1.4; }',
'.vw-qr-body th, .vw-qr-body td { padding: 6px 10px 6px 0; text-align: left; vertical-align: top;',
'  border-top: 1px solid var(--ut-component-border-color, #ddd); }',
'.vw-qr-body thead th { border-top: 0; font-size: .75rem; text-transform: uppercase; letter-spacing: .04em; opacity: .7; }',
'.vw-qr-body td:first-child { font-weight: 600; }',
'.vw-draft { margin-left: 8px; padding: 1px 8px; border-radius: 10px; background: #777; color: #fff; font-size: .7rem; }',
'@media (min-width: 901px) { .vw-qr { columns: 2; column-gap: 12px; } .vw-qr-body td:first-child { white-space: nowrap; } }',
'@media print { .vw-qr-bar, .vw-qr-edit { display: none; } .vw-qr-card > summary::after { content: ""; } }'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_help_text=>'Short versions of the rules that come up most often. Tap a card to open it, and tap any underlined rules term for its definition.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000092001)
,p_plug_name=>'Quick Reference'
,p_static_id=>'quick-reference'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'vw_book_api.print_quick_reference;'
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp.component_end;
end;
/
