prompt --application/pages/page_00075
begin
--   Manifest
--     PAGE: 00075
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
 p_id=>75
,p_name=>'Print'
,p_alias=>'PRINT'
,p_step_title=>'Print'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Print page (75): shrink the text of any card that does not fit its 70 x 120 mm, and the rules-sheet switch.',
'   No ampersand characters in this file (APEX substitution). */',
'var vwPrint = (function () {',
'  var BASE = 8.5, MIN = 5.5;   /* card font size in pt */',
'',
'  function fit() {',
'    document.querySelectorAll(''.vw-tc'').forEach(function (tc) {',
'      var body = tc.querySelector(''.vw-tc-body''), size = BASE;',
'      tc.style.fontSize = '''';',
'      tc.classList.remove(''vw-tc-full'');',
'      while (body.scrollHeight > body.clientHeight + 1 ? size > MIN : false) {',
'        size -= 0.25;',
'        tc.style.fontSize = size + ''pt'';',
'      }',
'      if (body.scrollHeight > body.clientHeight + 1) { tc.classList.add(''vw-tc-full''); }',
'    });',
'  }',
'',
'  function init() {',
'    var gloss = document.getElementById(''vw-gloss'');',
'    fit();',
'    if (document.fonts) { document.fonts.ready.then(fit); }',
'    window.addEventListener(''beforeprint'', fit);',
'    if (gloss) {',
'      gloss.addEventListener(''change'', function () { document.body.classList.toggle(''vw-no-gloss'', !gloss.checked); });',
'    }',
'  }',
'',
'  return { init: init, fit: fit };',
'})();'))
,p_javascript_code_onload=>'vwPrint.init();'
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Print page (75): tarot cards (70 x 120 mm, four to a sheet), compact lists and the rules sheet.',
'   Everything printed is black on white. Card text is sized in em so vw-print.js can shrink a full card to fit.',
'   No ampersand characters in this file (APEX substitution). */',
'.vw-print-bar { display: flex; flex-wrap: wrap; gap: 8px 12px; align-items: center; margin: 0 0 6px; }',
'.vw-seg { display: inline-flex; gap: 4px; }',
'.vw-check { display: inline-flex; align-items: center; gap: 6px; min-height: 40px; }',
'.vw-check input { width: 20px; height: 20px; }',
'.vw-print-title { font-size: 1.25rem; margin: 4px 0 10px; }',
'',
'/* Screen: the cards flow and wrap; the sheets only matter on paper. */',
'.vw-sheets { display: flex; flex-wrap: wrap; gap: 12px; }',
'.vw-sheet { display: contents; }',
'',
'.vw-tc, .vw-plist, .vw-gloss { -webkit-print-color-adjust: exact; print-color-adjust: exact; }',
'.vw-tc { width: 70mm; height: 120mm; box-sizing: border-box; display: flex; flex-direction: column; overflow: hidden;',
'  padding: 3mm 3mm 2mm; background: #fff; color: #111; border: 1px dashed #888; font-size: 8.5pt; line-height: 1.25; }',
'.vw-tc-body { flex: 1 1 auto; min-height: 0; overflow: hidden; }',
'.vw-tc-foot { display: flex; justify-content: space-between; gap: 2mm; margin-top: 1mm; padding-top: .8mm;',
'  border-top: 1px solid #bbb; font-size: .78em; color: #555; white-space: nowrap; overflow: hidden; }',
'.vw-tc-foot::after { content: "Voidwatch TacNET"; }',
'.vw-tc article { display: block; margin: 0; padding: 0; border: 0; border-radius: 0; background: none; box-shadow: none; color: inherit; }',
'.vw-tc header { display: block; margin: 0 0 1.2mm; padding: 0 0 .8mm; border-bottom: .5mm solid #111; }',
'.vw-tc header h3 { margin: 0; font-size: 1.45em; line-height: 1.15; text-transform: uppercase; letter-spacing: .02em; color: #111; }',
'.vw-tc .vw-sub { display: block; font-size: .9em; color: #444; }',
'.vw-tc .vw-qty { font-size: .85em; }',
'.vw-tc .vw-stats { width: 100%; margin: 0 0 1.2mm; border-collapse: collapse; table-layout: fixed; }',
'.vw-tc .vw-stats th { padding: .3mm 0; background: #111; color: #fff; font-size: .72em; font-weight: 700; text-align: center; }',
'.vw-tc .vw-stats td { padding: .5mm 0; border: 1px solid #111; background: #fff; color: #111; font-size: 1.25em;',
'  font-weight: 700; text-align: center; }',
'.vw-tc .vw-stats td.vw-bonus { text-decoration: underline; }',
'.vw-tc .vw-gear { margin: 0; padding: 0; list-style: none; }',
'.vw-tc .vw-gear li { margin: 0; padding: .5mm 0; border-bottom: 1px solid #ddd; }',
'.vw-tc .vw-slot { display: inline-block; min-width: 0; margin-right: .8mm; font-size: .75em; color: #555;',
'  text-transform: uppercase; letter-spacing: .04em; }',
'.vw-tc .vw-rules { margin-top: .3mm; font-size: .87em; color: #333; }',
'.vw-tc .vw-term, .vw-plist .vw-term { display: inline-block; margin: 0 0 .3mm; padding: 0 .6mm; border: 1px solid #888 !important;',
'  border-radius: 2px; background: #fff !important; color: #111 !important; font-size: .87em; line-height: 1.3; box-shadow: none; }',
'.vw-tc-rules { margin-top: 1mm; font-size: .87em; color: #222; }',
'.vw-tc-rules p { margin: 0 0 .5mm; }',
'.vw-track { margin-top: 1mm; }',
'.vw-track > div { margin-bottom: .4mm; }',
'.vw-box { display: inline-block; width: 3.6mm; height: 3.6mm; margin: 0 .6mm .6mm 0; border: 1px solid #111;',
'  background: #fff; vertical-align: middle; }',
'',
'/* List */',
'.vw-plist-wrap { overflow-x: auto; margin-bottom: 16px; }',
'.vw-plist { width: 100%; min-width: 640px; border-collapse: collapse; background: #fff; color: #111; font-size: 8pt; line-height: 1.3; }',
'.vw-plist th, .vw-plist td { padding: 1mm 1.2mm; border: 1px solid #999; vertical-align: top; text-align: left; }',
'.vw-plist thead th { background: #111; color: #fff; font-size: 7pt; }',
'.vw-plist tbody td:not(.vw-l-gear):not(.vw-l-track) { width: 7mm; text-align: center; font-weight: 700; font-size: 9pt; }',
'.vw-plist tbody th { width: 34mm; font-weight: 400; }',
'.vw-plist .vw-sub { color: #444; font-size: 7pt; }',
'.vw-plist .vw-slot { font-size: 6.5pt; color: #555; text-transform: uppercase; letter-spacing: .04em; }',
'.vw-plist .vw-l-gear div { margin: 0 0 .5mm; }',
'.vw-plist .vw-l-track { width: 24mm; }',
'.vw-plist tr { break-inside: avoid; }',
'',
'/* Rules sheet */',
'.vw-gloss { margin-top: 16px; padding: 6mm; background: #fff; color: #111; }',
'.vw-gloss h2 { margin: 0 0 3mm; font-size: 11pt; color: #111; }',
'.vw-gloss dl { margin: 0; columns: 2 60mm; column-gap: 6mm; font-size: 7.5pt; line-height: 1.3; }',
'.vw-gloss dl > div { break-inside: avoid; margin-bottom: 1.5mm; }',
'.vw-gloss dt { font-weight: 700; }',
'.vw-gloss dt .vw-sub { font-weight: 400; color: #666; }',
'.vw-gloss dd { margin: 0; }',
'body.vw-no-gloss .vw-gloss { display: none; }',
'',
'@page { margin: 10mm; }',
'@media print {',
'  .t-Header, .t-Body-nav, .t-Body-title, .t-Body-actions, .t-Body-side, .t-Footer, .t-Body-topButton, .t-Breadcrumb,',
'  .t-Region-header, .vw-noprint, #vw-pop, #vw-undo { display: none !important; }',
'  html, body, .t-Body, .t-Body-main, .t-Body-content, .t-Body-contentInner, .t-Body-wrap, .t-Region, .t-Region-body,',
'  .t-Region-bodyWrap { margin: 0 !important; padding: 0 !important; border: 0 !important; box-shadow: none !important;',
'    background: #fff !important; color: #000 !important; }',
'  .vw-print-title { margin: 0 0 3mm; font-size: 10pt; color: #000; }',
'  .vw-sheets { display: block; }',
'  .vw-sheet { display: grid; grid-template-columns: 70mm 70mm; grid-auto-rows: 120mm; justify-content: center;',
'    break-inside: avoid; break-after: page; }',
'  .vw-sheet:last-child { break-after: auto; }',
'  .vw-plist-wrap { overflow: visible; }',
'  .vw-plist { min-width: 0; }',
'  .vw-gloss { break-before: page; margin: 0; padding: 0; }',
'}',
'@media screen {',
'  .vw-tc-full { border: 2px solid #c62828; }   /* still too long at the smallest size: shorten the rules text */',
'}'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_help_text=>'Print cards (tarot size, 70 x 120 mm, four to a sheet) or a compact list. Open it from a squad, a game, a spawn result or the Threats page.'
,p_page_component_map=>'10'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000075001)
,p_plug_name=>'Print Options'
,p_static_id=>'print-options'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>5
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'vw_print_api.print_toolbar(:P75_SQUAD, :P75_GAME, :P75_FACTION, :P75_UNITS, :P75_LAYOUT);'
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000075002)
,p_plug_name=>'Print Sheet'
,p_static_id=>'print-sheet'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'vw_print_api.print_sheet(:P75_SQUAD, :P75_GAME, :P75_FACTION, :P75_UNITS, :P75_LAYOUT);'
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000075005)
,p_name=>'P75_FACTION'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000075001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000075004)
,p_name=>'P75_GAME'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000075001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000075007)
,p_name=>'P75_LAYOUT'
,p_item_sequence=>50
,p_item_plug_id=>wwv_flow_imp.id(71000000075001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000075003)
,p_name=>'P75_SQUAD'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000075001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000075006)
,p_name=>'P75_UNITS'
,p_item_sequence=>40
,p_item_plug_id=>wwv_flow_imp.id(71000000075001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp.component_end;
end;
/
