/* Knight dialog: live preview of the build (on-demand process PREVIEW). */
var vwKnight = (function () {
  var ITEMS = ['P72_CALLSIGN', 'P72_CLASS_ID', 'P72_ARMOR_ID', 'P72_PRIMARY_1', 'P72_PRIMARY_2',
               'P72_SECONDARY', 'P72_MELEE', 'P72_EQUIP_1', 'P72_EQUIP_2', 'P72_ORDER'];
  var timer = null;
  function show(html) { document.getElementById('vw-preview').innerHTML = html; }
  function refresh() {
    if (timer) { clearTimeout(timer); }
    timer = setTimeout(function () {
      apex.server.process('PREVIEW', { pageItems: '#' + ITEMS.join(',#') }, { dataType: 'text' })
        .done(show)
        .fail(function () { show('<p class="vw-hint">Preview unavailable. You can still save.</p>'); });
    }, 200);
  }
  function init() {
    ITEMS.slice(1).forEach(function (id) { apex.jQuery('#' + id).on('change', refresh); });
    refresh();
  }
  return { init: init, refresh: refresh };
})();
