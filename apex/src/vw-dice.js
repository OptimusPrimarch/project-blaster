/* Dice calculator (page 86). Exact odds for the standard roll (rulebook section 2):
   roll 4d10; each die under the TN is 1 success, a die equal to the TN is 2 (critical).
   ADVANTAGE n: roll 4 + n dice, drop the n worst. DISADVANTAGE n: roll 4 + n, drop the n best.
   Every outcome of up to 7 dice is enumerated (3^7 = 2187 cases), so the numbers are exact.
   No ampersand characters in this file: APEX would treat them as substitution strings. */
var vwDice = (function () {

  function dieOdds(tn) {
    // [P(0 successes), P(1), P(2)] for one d10 (faces 1 to 10).
    var crit = (tn >= 1) ? (tn <= 10 ? 0.1 : 0) : 0;
    var hit = Math.max(0, Math.min(10, tn - 1)) / 10;
    return [1 - hit - crit, hit, crit];
  }

  // Probability of each total number of successes (index 0 to 8).
  function distribution(tn, mod) {
    var p = dieOdds(tn);
    var extra = Math.abs(mod);
    var n = 4 + extra;
    var out = [0, 0, 0, 0, 0, 0, 0, 0, 0];
    var faces = [];
    function walk(i, prob) {
      var kept, total, k;
      if (prob === 0) { return; }
      if (i === n) {
        kept = faces.slice().sort(function (a, b) { return b - a; });   // best first
        kept = mod >= 0 ? kept.slice(0, 4) : kept.slice(extra);
        total = 0;
        for (k = 0; k < kept.length; k++) { total += kept[k]; }
        out[total] += prob;
        return;
      }
      for (k = 0; k < 3; k++) {
        faces[i] = k;
        walk(i + 1, prob * p[k]);
      }
    }
    walk(0, 1);
    return out;
  }

  function atLeast(dist, k) {
    var s = 0, i;
    for (i = Math.max(0, k); i < dist.length; i++) { s += dist[i]; }
    return s;
  }

  function pct(x) {
    if (x > 0.9995) { return '100%'; }
    if (x < 0.0005) { return x > 0 ? '\u003C0.1%' : '0%'; }
    return (x * 100).toFixed(x < 0.1 ? 1 : 0) + '%';
  }

  function val(id) { return parseInt(document.getElementById(id).value, 10) || 0; }

  function render() {
    var tn = val('vw-tn'), mod = val('vw-mod'), arm = val('vw-arm'), need = val('vw-need');
    var dist = distribution(tn, mod);
    var avg = 0, wounds = 0, rows = '', k, a, bar;
    for (k = 0; k < dist.length; k++) {
      avg += k * dist[k];
      wounds += Math.max(0, k - arm) * dist[k];
    }
    for (k = 1; k <= 8; k++) {
      a = atLeast(dist, k);
      bar = Math.round(a * 100);
      rows += '<tr' + (k === need ? ' class="is-need"' : '') + '><th scope="row">' + k + '+</th>'
            + '<td>' + pct(a) + '</td><td>' + pct(dist[k]) + '</td>'
            + '<td class="vw-barcell"><span class="vw-bar" style="width:' + bar + '%"></span></td></tr>';
    }
    document.getElementById('vw-dice-sum').innerHTML =
      '<p><b>' + avg.toFixed(2) + '</b> successes on average.</p>'
      + (need > 0 ? '<p>Chance of at least <b>' + need + '</b> (checks, STRAIN): <b>' + pct(atLeast(dist, need)) + '</b></p>' : '')
      + '<p>Chance of <b>no</b> successes: <b>' + pct(dist[0]) + '</b> (a Channel roll with none is a Perilous Act).</p>'
      + '<p>Against ARM ' + arm + ': chance to wound <b>' + pct(atLeast(dist, arm + 1)) + '</b>, '
      + '<b>' + wounds.toFixed(2) + '</b> wounds on average (before BRUTAL).</p>';
    document.getElementById('vw-dice-rows').innerHTML = rows;
  }

  function init() {
    ['vw-tn', 'vw-mod', 'vw-arm', 'vw-need'].forEach(function (id) {
      document.getElementById(id).addEventListener('change', render);
    });
    render();
  }

  return { init: init, distribution: distribution };
})();
