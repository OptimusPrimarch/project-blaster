prompt --application/pages/page_00090
begin
--   Manifest
--     PAGE: 00090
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
 p_id=>90
,p_name=>'Rulebook'
,p_alias=>'RULEBOOK'
,p_step_title=>'Rulebook'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Rulebook reader (page 90): contents open on wide screens, copy-link buttons, and',
'   highlighting the words searched for. No ampersand characters in this file (APEX substitution). */',
'var vwBook = (function () {',
'  /* Wrap each match of the searched words in <mark>, building nodes (no HTML strings). */',
'  function highlight(root, words) {',
'    var walker, node, nodes = [], re;',
'    if (!words || !root) { return; }',
'    re = new RegExp(words.replace(/[.*+?^${}()|[\]\\]/g, function (c) { return ''\\'' + c; }), ''gi'');',
'    walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null);',
'    while ((node = walker.nextNode())) {',
'      re.lastIndex = 0;',
'      if (re.test(node.nodeValue)) { nodes.push(node); }',
'    }',
'    nodes.forEach(function (n) {',
'      var frag = document.createDocumentFragment(), text = n.nodeValue, last = 0, m, mark;',
'      re.lastIndex = 0;',
'      while ((m = re.exec(text))) {',
'        frag.appendChild(document.createTextNode(text.slice(last, m.index)));',
'        mark = document.createElement(''mark'');',
'        mark.className = ''vw-hl'';',
'        mark.textContent = m[0];',
'        frag.appendChild(mark);',
'        last = m.index + m[0].length;',
'      }',
'      frag.appendChild(document.createTextNode(text.slice(last)));',
'      n.parentNode.replaceChild(frag, n);',
'    });',
'  }',
'',
'  /* Go to the search results. Enter in the box must not submit the APEX page form. */',
'  function search(box) {',
'    var q = box.querySelector(''.vw-book-q'').value.trim();',
'    if (q) { apex.navigation.redirect(box.getAttribute(''data-url'').replace(''vwq0'', encodeURIComponent(q))); }',
'  }',
'',
'  /* A link without the session id, so it works for anyone (they sign in first). */',
'  function copyLink(btn) {',
'    var slug = btn.getAttribute(''data-slug'');',
'    var url = location.origin + location.pathname + ''?p90_section='' + slug + ''#s-'' + slug;',
'    var done = function () {',
'      btn.setAttribute(''title'', ''Link copied'');',
'      apex.message.showPageSuccess(''Link copied.'');',
'    };',
'    if (navigator.clipboard) { navigator.clipboard.writeText(url).then(done); } else { window.prompt(''Copy this link'', url); }',
'  }',
'',
'  /* Phones stack table rows as cards: each cell is labelled with its column heading. */',
'  function labelCells(root) {',
'    if (!root) { return; }',
'    root.querySelectorAll(''.vw-book-table table'').forEach(function (t) {',
'      var heads = Array.prototype.map.call(t.querySelectorAll(''thead th''), function (th) { return th.textContent.trim(); });',
'      if (!heads.length) { return; }',
'      t.classList.add(''vw-cards'');',
'      t.querySelectorAll(''tbody tr'').forEach(function (tr) {',
'        Array.prototype.forEach.call(tr.children, function (td, i) { if (heads[i]) { td.setAttribute(''data-label'', heads[i]); } });',
'      });',
'    });',
'  }',
'',
'  function init() {',
'    var book = document.querySelector(''.vw-book'');',
'    var toc = document.querySelector(''.vw-book-toc'');',
'    var hl, first;',
'    if (toc) { toc.open = window.matchMedia(''(min-width: 901px)'').matches; }',
'    document.addEventListener(''click'', function (e) {',
'      var btn = e.target.closest ? e.target.closest(''.vw-link'') : null;',
'      var go = e.target.closest ? e.target.closest(''.vw-book-go'') : null;',
'      if (btn) { copyLink(btn); }',
'      if (go) { search(go.parentNode); }',
'    });',
'    document.addEventListener(''keydown'', function (e) {',
'      if (e.key === ''Enter'' ? e.target.classList.contains(''vw-book-q'') : false) {',
'        e.preventDefault();',
'        search(e.target.parentNode);',
'      }',
'    }, true);',
'    if (book) {',
'      labelCells(book.querySelector(''.vw-book-main''));',
'      hl = book.getAttribute(''data-hl'');',
'      if (hl) {',
'        highlight(book.querySelector(''.vw-book-main''), hl);',
'        first = location.hash ? document.querySelector(location.hash + '' mark.vw-hl'') : null;',
'        if (first) { first.scrollIntoView({ block: ''center'' }); }',
'      }',
'    }',
'  }',
'',
'  return { init: init };',
'})();'))
,p_javascript_code_onload=>wwv_flow_string.join(wwv_flow_t_varchar2(
'vwBook.init();',
'$(document).on(''apexafterclosedialog'', function () { location.reload(); });'))
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Rulebook reader (page 90). Uses Universal Theme variables so it follows the theme.',
'   No ampersands in this file: APEX would treat them as substitutions. */',
'.vw-book { display: grid; grid-template-columns: minmax(220px, 280px) minmax(0, 1fr); gap: 24px; align-items: start; }',
'.vw-book-toc { position: sticky; top: 64px; max-height: calc(100vh - 80px); overflow: auto; padding: 8px 12px;',
'  border: 1px solid var(--ut-component-border-color, #d6d6d6); border-radius: 8px; background: var(--ut-component-background-color, #fff); }',
'.vw-book-toc summary { cursor: pointer; font-weight: 700; padding: 6px 0; }',
'.vw-toc, .vw-toc ol { list-style: none; margin: 0; padding: 0; }',
'.vw-toc > li { margin: 2px 0; }',
'.vw-toc a { display: block; padding: 5px 6px; border-radius: 4px; color: inherit; text-decoration: none; line-height: 1.3; }',
'.vw-toc a:hover, .vw-toc a:focus-visible { background: rgba(255, 106, 19, .14); }',
'.vw-toc ol { margin: 2px 0 8px 12px; padding-left: 8px; border-left: 2px solid var(--ut-component-border-color, #ccc); font-size: .9rem; }',
'.vw-toc li.is-current > a { font-weight: 700; color: #ff6a13; }',
'.vw-num-label { display: inline-block; min-width: 2.2em; opacity: .65; font-variant-numeric: tabular-nums; }',
'.vw-book-main h2 .vw-num-label, .vw-book-main h3 .vw-num-label { min-width: 0; margin-right: .35em; }',
'',
'/* Reading column: comfortable line length and spacing. */',
'.vw-book-main { max-width: 46rem; font-size: 1.02rem; line-height: 1.6; }',
'.vw-book-main h2 { font-size: 1.6rem; margin: 0 0 12px; color: #ff6a13; text-transform: uppercase; letter-spacing: .03em; }',
'.vw-book-main h3 { font-size: 1.2rem; margin: 28px 0 8px; }',
'.vw-book-main h4 { font-size: 1.05rem; margin: 20px 0 6px; }',
'.vw-book-main h2, .vw-book-main h3, .vw-book-main h4 { scroll-margin-top: 72px; }',
'.vw-sec { scroll-margin-top: 72px; }',
'.vw-sec p, .vw-sec li { margin: 0 0 10px; }',
'.vw-sec ul, .vw-sec ol { padding-left: 1.4em; margin: 0 0 12px; }',
'.vw-sec blockquote { margin: 0 0 12px; padding: 8px 14px; border-left: 4px solid #ff6a13; background: rgba(255, 106, 19, .08); border-radius: 4px; }',
'.vw-sec:target > h2, .vw-sec:target > h3, .vw-sec:target > h4 { background: rgba(255, 106, 19, .16); border-radius: 4px; }',
'.vw-book-table { overflow-x: auto; margin: 0 0 14px; }',
'.vw-book-table table { border-collapse: collapse; width: 100%; font-size: .92rem; line-height: 1.45; }',
'.vw-book-table th, .vw-book-table td { padding: 6px 8px; text-align: left; vertical-align: top;',
'  border-top: 1px solid var(--ut-component-border-color, #ddd); }',
'.vw-book-table thead th { font-size: .78rem; text-transform: uppercase; letter-spacing: .04em; opacity: .75; border-top: 0; }',
'.vw-term-inline { display: inline; margin: 0; padding: 0; border: 0; border-bottom: 1px dotted currentColor;',
'  border-radius: 0; background: none; font-size: inherit; line-height: inherit; white-space: normal; }',
'.vw-link, .vw-edit-sec { margin-left: 8px; padding: 2px 6px; border: 0; background: none; color: inherit; opacity: .45;',
'  font-size: .8rem; font-weight: 400; text-transform: none; letter-spacing: 0; cursor: pointer; vertical-align: middle; }',
'.vw-link:hover, .vw-link:focus-visible, .vw-edit-sec:hover { opacity: 1; }',
'.vw-upd, .vw-draft { margin-left: 8px; padding: 1px 8px; border-radius: 10px; font-size: .7rem; font-weight: 700;',
'  text-transform: uppercase; letter-spacing: .03em; vertical-align: middle; }',
'.vw-upd { background: #ff6a13; color: #000; }',
'.vw-draft { background: #777; color: #fff; }',
'.vw-book-pager { display: flex; justify-content: space-between; gap: 12px; margin: 28px 0 8px; }',
'.vw-book-pager a { flex: 1 1 0; max-width: 48%; padding: 10px 14px; border: 1px solid var(--ut-component-border-color, #ccc);',
'  border-radius: 8px; color: inherit; text-decoration: none; }',
'.vw-book-pager a:hover, .vw-book-pager a:focus-visible { border-color: #ff6a13; }',
'.vw-book-pager .vw-sub { display: block; font-size: .75rem; text-transform: uppercase; letter-spacing: .04em; }',
'.vw-book-pager .vw-next { margin-left: auto; text-align: right; }',
'mark.vw-hl, .vw-results mark { background: #ff6a13; color: #000; border-radius: 2px; padding: 0 1px; }',
'',
'/* Search, landing page and results */',
'.vw-book-search { display: flex; gap: 6px; margin: 4px 0 12px; max-width: 46rem; }',
'.vw-book-search input { flex: 1 1 auto; min-width: 0; min-height: 40px; padding: 6px 10px; border-radius: 6px;',
'  border: 1px solid var(--ut-component-border-color, #bbb); background: transparent; color: inherit; font-size: 16px; }',
'.vw-book-contents { max-width: 46rem; }',
'.vw-book-contents .vw-toc > li > a { font-weight: 700; font-size: 1.05rem; }',
'.vw-book-news ul { margin: 0 0 16px; padding-left: 1.2em; }',
'.vw-results { list-style: none; margin: 0; padding: 0; max-width: 46rem; }',
'.vw-results li { padding: 10px 0; border-top: 1px solid var(--ut-component-border-color, #ddd); }',
'.vw-results li > a { font-weight: 700; }',
'.vw-results p { margin: 4px 0 0; opacity: .85; }',
'.vw-chips .vw-term { margin: 2px 4px 2px 0; }',
'',
'/* Phones: contents fold into a button above the text. */',
'@media (max-width: 900px) {',
'  .vw-book { grid-template-columns: minmax(0, 1fr); gap: 12px; }',
'  .vw-book-toc { position: static; max-height: none; }',
'  .vw-book-main { font-size: 1rem; }',
'  .vw-book-main h2 { font-size: 1.35rem; }',
'}',
'',
'/* Printing a chapter: just the text. */',
'/* Phones: table rows become cards, each cell labelled (vw-book.js sets data-label). */',
'@media (max-width: 640px) {',
'  .vw-book-table table.vw-cards, .vw-book-table table.vw-cards tbody, .vw-book-table table.vw-cards tr,',
'  .vw-book-table table.vw-cards td { display: block; width: auto; }',
'  .vw-book-table table.vw-cards thead { display: none; }',
'  .vw-book-table table.vw-cards tr { padding: 8px 0; border-top: 1px solid var(--ut-component-border-color, #ddd); }',
'  .vw-book-table table.vw-cards td { border: 0; padding: 2px 0; }',
'  .vw-book-table table.vw-cards td[data-label]::before { content: attr(data-label); display: block;',
'    font-size: 11px; text-transform: uppercase; letter-spacing: .04em; opacity: .65; }',
'  .vw-book-table table.vw-cards td:first-child::before { display: none; }',
'  .vw-book-table table.vw-cards td:first-child { font-weight: 700; }',
'}',
'',
'@media print {',
'  .vw-book { display: block; }',
'  .vw-book-toc, .vw-book-pager, .vw-link, .vw-edit-sec, .vw-noprint, .vw-book-search { display: none !important; }',
'  .vw-book-main { max-width: none; color: #000; }',
'  .vw-book-main h2 { color: #000; }',
'  .vw-sec { break-inside: auto; }',
'  .vw-book-main h3, .vw-book-main h4 { break-after: avoid; }',
'  .vw-book-table tr { break-inside: avoid; }',
'  .vw-term-inline { border: 0; }',
'}'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_help_text=>'The core rules. Pick a chapter from the contents, or search. Tap any highlighted rules term for its definition; the link button next to a heading copies a link to that section.'
,p_page_component_map=>'17'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000090001)
,p_plug_name=>'Rulebook'
,p_static_id=>'rulebook'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>3374665444246510938
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>'vw_book_api.print_reader(:P90_SECTION, :P90_Q, :P90_HL);'
,p_plug_source_type=>'NATIVE_PLSQL'
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000090004)
,p_name=>'P90_HL'
,p_item_sequence=>30
,p_item_plug_id=>wwv_flow_imp.id(71000000090001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000090003)
,p_name=>'P90_Q'
,p_item_sequence=>20
,p_item_plug_id=>wwv_flow_imp.id(71000000090001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp_page.create_page_item(
 p_id=>wwv_flow_imp.id(71000000090002)
,p_name=>'P90_SECTION'
,p_item_sequence=>10
,p_item_plug_id=>wwv_flow_imp.id(71000000090001)
,p_source_type=>'ALWAYS_NULL'
,p_display_as=>'NATIVE_HIDDEN'
,p_lov_display_extra=>'NO'
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'value_protected', 'N')).to_clob
);
wwv_flow_imp.component_end;
end;
/
