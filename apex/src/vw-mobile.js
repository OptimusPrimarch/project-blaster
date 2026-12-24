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

/* Voidwatch: phone-friendly reports. On small screens vw-mobile.css shows each
   report row as a card; this copies each column heading onto its cells
   (data-label) so the card can name every value. Runs on load and after every
   report refresh (search, sort, paging). */
(function () {
  function label(root) {
    var tables = (root || document).querySelectorAll('.a-IRR-reportView table.a-IRR-table, table.t-Report-report');
    Array.prototype.forEach.call(tables, function (t) {
      var names = {};
      Array.prototype.forEach.call(t.querySelectorAll('th[id]'), function (th) {
        names[th.id] = (th.textContent || '').trim();
        th.parentNode.classList.add('vw-hrow');
      });
      Array.prototype.forEach.call(t.querySelectorAll('td[headers]'), function (td) {
        var n = names[td.getAttribute('headers')];
        if (n) {
          /* Centered or right-aligned columns are numbers: they sit side by side on the card. */
          var al = t.classList.contains('vw-stack') ? '' : getComputedStyle(td).textAlign;
          if (/center|right|end/.test(al)) { td.classList.add('vw-num'); }
          td.setAttribute('data-label', n);
        }
      });
      t.classList.add('vw-stack');
    });
  }
  document.addEventListener('DOMContentLoaded', function () {
    label();
    if (window.apex) {
      apex.jQuery(document).on('apexafterrefresh', function (e) { label(e.target); });
    }
  });
})();
