/* Quick Reference (page 92): remembers which cards are open until the tab closes, so going to a full rule
   and back does not lose your place. No ampersand characters in this file (APEX substitution). */
var vwQuickRef = (function () {
  var KEY = 'vwQuickRefOpen';

  function cards() { return Array.prototype.slice.call(document.querySelectorAll('.vw-qr-card')); }
  function isOpen(c) { return c.open; }

  function label(btn) { btn.textContent = cards().every(isOpen) ? 'Close all' : 'Open all'; }

  /* Storage can be blocked (private windows): then the page just does not remember. */
  function save() {
    try { sessionStorage.setItem(KEY, JSON.stringify(cards().filter(isOpen).map(function (c) { return c.id; }))); } catch (e) { }
  }
  function saved() {
    try { return JSON.parse(sessionStorage.getItem(KEY)); } catch (e) { return null; }
  }

  function openHash() {
    var c = location.hash ? document.getElementById(location.hash.slice(1)) : null;
    if (c ? c.classList.contains('vw-qr-card') : false) { c.open = true; c.scrollIntoView(); }
  }

  function init() {
    var btn = document.querySelector('.vw-qr-all'), was = saved();
    var wide = window.matchMedia('(min-width: 901px)').matches;
    if (!btn) { return; }
    cards().forEach(function (c) {
      c.open = was ? was.indexOf(c.id) >= 0 : wide;
      c.addEventListener('toggle', function () { save(); label(btn); });
    });
    btn.addEventListener('click', function () {
      var open = !cards().every(isOpen);
      cards().forEach(function (c) { c.open = open; });
    });
    window.addEventListener('hashchange', openHash);
    openHash();
    label(btn);
  }

  return { init: init };
})();
