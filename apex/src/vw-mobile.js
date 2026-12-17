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
