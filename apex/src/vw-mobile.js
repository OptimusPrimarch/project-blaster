/* Voidwatch: keep the side menu open on phones.
   Universal Theme collapses the left navigation on every window resize when the
   screen is small. Phones resize the page whenever the address bar or toolbar
   slides in or out (often right as the menu opens), so the menu snapped shut.
   This listener is registered before APEX loads, so it runs first: it swallows
   resize events that keep the width while the menu is open. Width changes
   (rotating the phone) still reach the theme. */
(function () {
  var lastWidth = window.innerWidth;
  window.addEventListener('resize', function (e) {
    var w = window.innerWidth;
    var sameWidth = Math.abs(w - lastWidth) < 2;
    lastWidth = w;
    if (sameWidth) {
      if (document.body.classList.contains('js-navExpanded')) { e.stopImmediatePropagation(); }
    }
  });
})();
