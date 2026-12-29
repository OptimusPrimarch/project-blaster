/* Voidwatch: "Back to game". The board (page 81) remembers which model was at the top of the screen when the
   player left it. The link brings the player back to that model instead of to the top of the board.
   No ampersands in this file: APEX would treat them as substitutions. */
(function () {
  var PLACE = 'vwBoardPlace', GO = 'vwBoardGo', HEAD = 80;   /* HEAD: height of the fixed page header */

  function read(key) {
    try { return JSON.parse(sessionStorage.getItem(key)); } catch (x) { return null; }
  }
  function write(key, value) {
    try { sessionStorage.setItem(key, JSON.stringify(value)); } catch (x) { /* private mode: the board opens at the top */ }
  }

  function leave(code) {
    var place = { code: code, y: window.scrollY, id: null, top: 0 };
    Array.prototype.some.call(document.querySelectorAll('#vw-board .vw-gm'), function (card) {
      var r = card.getBoundingClientRect();
      if (r.bottom <= HEAD) { return false; }
      place.id = card.getAttribute('data-id');
      place.top = r.top;
      return true;
    });
    write(PLACE, place);
  }

  function restore(code) {
    var go = read(GO), place = read(PLACE), card = null;
    try { sessionStorage.removeItem(GO); } catch (x) { return; }
    if (go !== code || !place) { return; }
    if (place.code !== code || !place.y) { return; }
    if (place.id) { card = document.querySelector('#vw-board .vw-gm[data-id="' + place.id + '"]'); }
    window.scrollTo(0, card ? window.scrollY + card.getBoundingClientRect().top - place.top : place.y);
  }

  document.addEventListener('DOMContentLoaded', function () {
    var link = document.getElementById('vw-back');
    var code = document.getElementById('P81_CODE');
    if (link) {
      document.body.appendChild(link);
      link.addEventListener('click', function () { write(GO, link.getAttribute('data-code')); });
    }
    if (code) {
      window.addEventListener('pagehide', function () { leave(code.value); });
      if (window.apex) { apex.jQuery(window).on('load', function () { restore(code.value); }); }
    }
  });
})();
