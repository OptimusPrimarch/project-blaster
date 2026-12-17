/* Voidwatch: keep the side menu open on phones.
   Universal Theme closes the left navigation whenever the "apexwindowresized"
   event fires on a small screen. That event comes from real resizes (phones
   resize the page when the address bar slides) and is also sent by page code
   without any resize at all (seen on Home right after the menu opened), so the
   menu snapped shut. This handler is bound before the theme's (at
   DOMContentLoaded, before jQuery's ready handlers run) and swallows the event
   while the menu is open unless the width really changed, e.g. on rotation. */
(function () {
  var lastWidth = window.innerWidth;
  document.addEventListener('DOMContentLoaded', function () {
    if (!window.apex) { return; }
    apex.jQuery(window).on('apexwindowresized', function (e) {
      var w = window.innerWidth;
      var sameWidth = Math.abs(w - lastWidth) < 2;
      lastWidth = w;
      if (sameWidth) {
        if (document.body.classList.contains('js-navExpanded')) { e.stopImmediatePropagation(); }
      }
    });
  });
})();

/* Diagnostics for the side menu: add #vwdebug to the page address to switch on
   (it stays on for this browser tab), #vwdebug-off to switch off. Shows a log
   panel: resizes, taps, scrolls, and the code location that closed the menu. */
(function () {
  if (location.hash === '#vwdebug-off') { sessionStorage.removeItem('vwdebug'); }
  if (location.hash === '#vwdebug') { sessionStorage.setItem('vwdebug', '1'); }
  if (sessionStorage.getItem('vwdebug') !== '1') { return; }
  var t0 = Date.now(), panel = null, lines = [];
  function ms() { return ('     ' + (Date.now() - t0)).slice(-6); }
  function log(msg) {
    lines.push(ms() + ' ' + msg);
    if (lines.length > 60) { lines.shift(); }
    if (panel) { panel.textContent = lines.join('\n'); panel.scrollTop = panel.scrollHeight; }
  }
  function name(el) {
    if (!el || !el.tagName) { return String(el); }
    var cls = (typeof el.className === 'string') ? el.className.trim() : '';
    return el.tagName.toLowerCase() + (el.id ? '#' + el.id : '') +
      (cls ? '.' + cls.split(/\s+/).slice(0, 2).join('.') : '');
  }
  function where() {
    var st = (new Error()).stack || '';
    var hits = st.match(/[\w.]+\.js[^:\s)]*:\d+:\d+/g) || [];
    return hits.filter(function (h) { return h.indexOf('vw') !== 0; }).slice(1, 6).join(' < ');
  }
  log('start ' + innerWidth + 'x' + innerHeight + ' dpr=' + devicePixelRatio + ' ' + navigator.userAgent.slice(0, 90));
  window.addEventListener('resize', function () { log('resize ' + innerWidth + 'x' + innerHeight); }, true);
  if (window.visualViewport) {
    visualViewport.addEventListener('resize', function () { log('vv ' + Math.round(visualViewport.width) + 'x' + Math.round(visualViewport.height)); });
  }
  window.addEventListener('orientationchange', function () { log('orientationchange'); });
  ['touchstart', 'touchend', 'pointerdown', 'click'].forEach(function (ev) {
    document.addEventListener(ev, function (e) { log(ev + ' ' + name(e.target)); }, true);
  });
  var scrolls = 0;
  window.addEventListener('scroll', function () { scrolls++; if (scrolls % 10 === 1) { log('scroll y=' + Math.round(scrollY)); } }, true);
  document.addEventListener('DOMContentLoaded', function () {
    panel = document.createElement('pre');
    panel.style.cssText = 'position:fixed;left:0;right:0;bottom:0;max-height:38vh;overflow:auto;margin:0;padding:4px;' +
      'font:10px/1.3 monospace;background:rgba(0,0,0,.85);color:#7f7;z-index:2147483647;pointer-events:none;white-space:pre-wrap';
    document.body.appendChild(panel);
    panel.textContent = lines.join('\n');
    var $ = window.apex ? apex.jQuery : null;
    if ($) {
      $(window).on('apexwindowresized', function () { log('apexwindowresized'); });
      ['removeClass', 'toggleClass'].forEach(function (fn) {
        var orig = $.fn[fn];
        $.fn[fn] = function (cls) {
          if (this[0] === document.body) {
            if (String(cls).indexOf('js-navExpanded') >= 0) { log(fn + ' js-navExpanded at ' + where()); }
          }
          return orig.apply(this, arguments);
        };
      });
    }
    var wasOpen = null;
    new MutationObserver(function () {
      var open = document.body.classList.contains('js-navExpanded');
      if (open !== wasOpen) { wasOpen = open; log('MENU ' + (open ? 'OPEN' : 'CLOSED')); }
    }).observe(document.body, { attributes: true, attributeFilter: ['class'] });
  });
})();
