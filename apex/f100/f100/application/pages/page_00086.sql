prompt --application/pages/page_00086
begin
--   Manifest
--     PAGE: 00086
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
 p_id=>86
,p_name=>'Dice Calculator'
,p_alias=>'DICE'
,p_step_title=>'Dice Calculator'
,p_autocomplete_on_off=>'OFF'
,p_javascript_code=>wwv_flow_string.join(wwv_flow_t_varchar2(
'/* Dice calculator (page 86). Exact odds for the standard roll (rulebook section 2):',
'   roll 4d10; each die under the TN is 1 success, a die equal to the TN is 2 (critical).',
'   ADVANTAGE n: roll 4 + n dice, drop the n worst. DISADVANTAGE n: roll 4 + n, drop the n best.',
'   Every outcome of up to 7 dice is enumerated (3^7 = 2187 cases), so the numbers are exact.',
'   No ampersand characters in this file: APEX would treat them as substitution strings. */',
'var vwDice = (function () {',
'',
'  function dieOdds(tn) {',
'    // [P(0 successes), P(1), P(2)] for one d10 (faces 1 to 10).',
'    var crit = (tn >= 1) ? (tn <= 10 ? 0.1 : 0) : 0;',
'    var hit = Math.max(0, Math.min(10, tn - 1)) / 10;',
'    return [1 - hit - crit, hit, crit];',
'  }',
'',
'  // Probability of each total number of successes (index 0 to 8).',
'  function distribution(tn, mod) {',
'    var p = dieOdds(tn);',
'    var extra = Math.abs(mod);',
'    var n = 4 + extra;',
'    var out = [0, 0, 0, 0, 0, 0, 0, 0, 0];',
'    var faces = [];',
'    function walk(i, prob) {',
'      var kept, total, k;',
'      if (prob === 0) { return; }',
'      if (i === n) {',
'        kept = faces.slice().sort(function (a, b) { return b - a; });   // best first',
'        kept = mod >= 0 ? kept.slice(0, 4) : kept.slice(extra);',
'        total = 0;',
'        for (k = 0; k < kept.length; k++) { total += kept[k]; }',
'        out[total] += prob;',
'        return;',
'      }',
'      for (k = 0; k < 3; k++) {',
'        faces[i] = k;',
'        walk(i + 1, prob * p[k]);',
'      }',
'    }',
'    walk(0, 1);',
'    return out;',
'  }',
'',
'  function atLeast(dist, k) {',
'    var s = 0, i;',
'    for (i = Math.max(0, k); i < dist.length; i++) { s += dist[i]; }',
'    return s;',
'  }',
'',
'  function pct(x) {',
'    if (x > 0.9995) { return ''100%''; }',
'    if (x < 0.0005) { return x > 0 ? ''\u003C0.1%'' : ''0%''; }',
'    return (x * 100).toFixed(x < 0.1 ? 1 : 0) + ''%'';',
'  }',
'',
'  function val(id) { return parseInt(document.getElementById(id).value, 10) || 0; }',
'',
'  function render() {',
'    var tn = val(''vw-tn''), mod = val(''vw-mod''), arm = val(''vw-arm''), need = val(''vw-need'');',
'    var dist = distribution(tn, mod);',
'    var avg = 0, wounds = 0, rows = '''', k, a, bar;',
'    for (k = 0; k < dist.length; k++) {',
'      avg += k * dist[k];',
'      wounds += Math.max(0, k - arm) * dist[k];',
'    }',
'    for (k = 1; k <= 8; k++) {',
'      a = atLeast(dist, k);',
'      bar = Math.round(a * 100);',
'      rows += ''<tr'' + (k === need ? '' class="is-need"'' : '''') + ''><th scope="row">'' + k + ''+</th>''',
'            + ''<td>'' + pct(a) + ''</td><td>'' + pct(dist[k]) + ''</td>''',
'            + ''<td class="vw-barcell"><span class="vw-bar" style="width:'' + bar + ''%"></span></td></tr>'';',
'    }',
'    document.getElementById(''vw-dice-sum'').innerHTML =',
'      ''<p><b>'' + avg.toFixed(2) + ''</b> successes on average.</p>''',
'      + (need > 0 ? ''<p>Chance of at least <b>'' + need + ''</b> (checks, STRAIN): <b>'' + pct(atLeast(dist, need)) + ''</b></p>'' : '''')',
'      + ''<p>Chance of <b>no</b> successes: <b>'' + pct(dist[0]) + ''</b> (a Channel roll with none is a Perilous Act).</p>''',
'      + ''<p>Against ARM '' + arm + '': chance to wound <b>'' + pct(atLeast(dist, arm + 1)) + ''</b>, ''',
'      + ''<b>'' + wounds.toFixed(2) + ''</b> wounds on average (before BRUTAL).</p>'';',
'    document.getElementById(''vw-dice-rows'').innerHTML = rows;',
'  }',
'',
'  function init() {',
'    [''vw-tn'', ''vw-mod'', ''vw-arm'', ''vw-need''].forEach(function (id) {',
'      document.getElementById(id).addEventListener(''change'', render);',
'    });',
'    render();',
'  }',
'',
'  return { init: init, distribution: distribution };',
'})();'))
,p_javascript_code_onload=>'vwDice.init();'
,p_inline_css=>wwv_flow_string.join(wwv_flow_t_varchar2(
'.vw-dice-form { display: flex; flex-wrap: wrap; gap: 12px 20px; margin-bottom: 12px; }',
'.vw-dice-form label { display: flex; flex-direction: column; gap: 4px; font-weight: 600; font-size: .9rem; }',
'.vw-dice-form select { min-width: 160px; min-height: 40px; }',
'#vw-dice-sum p { margin: 4px 0; }',
'.vw-dice-table { border-collapse: collapse; width: 100%; max-width: 600px; margin-top: 10px; font-variant-numeric: tabular-nums; }',
'.vw-dice-table th, .vw-dice-table td { white-space: nowrap; padding: 5px 8px; text-align: left; border-top: 1px solid var(--ut-component-border-color, #ddd); }',
'.vw-dice-table thead th { font-size: .8rem; opacity: .75; border-top: 0; }',
'.vw-dice-table tr.is-need { background: rgba(255, 106, 19, .16); }',
'.vw-barcell { width: 45%; }',
'.vw-bar { display: block; height: 10px; border-radius: 5px; background: #ff6a13; }'))
,p_step_template=>4075783602716660119
,p_page_template_options=>'#DEFAULT#'
,p_protection_level=>'C'
,p_help_text=>'Exact odds for the standard roll, with advantage or disadvantage, against a target ARM.'
,p_page_component_map=>'11'
);
wwv_flow_imp_page.create_page_plug(
 p_id=>wwv_flow_imp.id(71000000086001)
,p_plug_name=>'Dice'
,p_static_id=>'dice'
,p_region_template_options=>'#DEFAULT#'
,p_escape_on_http_output=>'Y'
,p_plug_template=>4075786578761660127
,p_plug_display_sequence=>10
,p_plug_item_display_point=>'ABOVE'
,p_plug_source=>wwv_flow_string.join(wwv_flow_t_varchar2(
'<div class="vw-dice">',
'<div class="vw-dice-form">',
'<label>Target number (TN)<select id="vw-tn" class="apex-item-select"><option value="1">1</option><option value="2">2</option><option value="3">3</option><option value="4">4</option><option value="5" selected>5</option><option value="6">6</option><opt'
||'ion value="7">7</option><option value="8">8</option><option value="9">9</option><option value="10">10</option></select></label>',
'<label>Dice<select id="vw-mod" class="apex-item-select"><option value="-3">Disadvantage 3</option><option value="-2">Disadvantage 2</option><option value="-1">Disadvantage 1</option><option value="0" selected>Standard (4d10)</option><option value="1"'
||'>Advantage 1</option><option value="2">Advantage 2</option><option value="3">Advantage 3</option></select></label>',
'<label>Target ARM<select id="vw-arm" class="apex-item-select"><option value="0" selected>0</option><option value="1">1</option><option value="2">2</option><option value="3">3</option><option value="4">4</option><option value="5">5</option><option val'
||'ue="6">6</option></select></label>',
'<label>Successes needed<select id="vw-need" class="apex-item-select"><option value="0" selected>Any</option><option value="1">1</option><option value="2">2</option><option value="3">3</option><option value="4">4</option><option value="5">5</option><o'
||'ption value="6">6</option><option value="7">7</option><option value="8">8</option></select></label>',
'</div>',
'<div id="vw-dice-sum" aria-live="polite"></div>',
'<table class="vw-dice-table">',
'<thead><tr><th scope="col">Successes</th><th scope="col">At least</th><th scope="col">Exactly</th><th scope="col"><span class="u-VisuallyHidden">Chart</span></th></tr></thead>',
'<tbody id="vw-dice-rows"></tbody>',
'</table>',
'<p class="vw-hint">Standard roll: 4d10. A die under the TN is 1 success; a die equal to the TN is a critical, 2 successes.',
'Advantage rolls extra dice and drops the worst; disadvantage drops the best. Each success left after ARM is 1 wound (melee and ranged alike).</p>',
'</div>'))
,p_attributes=>wwv_flow_t_plugin_attributes(wwv_flow_t_varchar2(
  'expand_shortcuts', 'N',
  'output_as', 'HTML')).to_clob
);
wwv_flow_imp.component_end;
end;
/
