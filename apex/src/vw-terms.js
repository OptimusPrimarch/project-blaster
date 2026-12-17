/* Voidwatch: rules-term popups. Any element with class "vw-term" and a
   data-code attribute shows that term's type and definition on hover, tap or
   keyboard focus. Definitions come from window.vwTerms (written once per page
   by vw_fmt.print_terms_js on the global page), so there is no server call. */
(function () {
  var pop = null, current = null, shownAt = 0;

  function build() {
    pop = document.createElement('div');
    pop.className = 'vw-pop';
    pop.setAttribute('role', 'tooltip');
    pop.id = 'vw-pop';
    document.body.appendChild(pop);
  }

  function show(el) {
    var code = el.getAttribute('data-code');
    var term = (window.vwTerms || {})[code];
    if (!term) { return; }
    if (!pop) { build(); }
    if (current !== el) { shownAt = Date.now(); }
    current = el;
    pop.textContent = '';
    var head = document.createElement('div');
    head.className = 'vw-pop-head';
    head.textContent = code;
    var type = document.createElement('span');
    type.className = 'vw-pop-type';
    type.textContent = term.t;
    head.appendChild(type);
    var body = document.createElement('div');
    body.className = 'vw-pop-body';
    body.textContent = term.d || 'No definition yet.';
    pop.appendChild(head);
    pop.appendChild(body);
    el.setAttribute('aria-describedby', 'vw-pop');
    pop.style.display = 'block';
    var r = el.getBoundingClientRect();
    var vw = document.documentElement.clientWidth;
    var left = Math.min(r.left, vw - pop.offsetWidth - 8);
    var top = r.bottom + 6;
    if (top + pop.offsetHeight > window.innerHeight) {
      if (r.top > pop.offsetHeight + 6) { top = r.top - pop.offsetHeight - 6; }   /* no room below: open above */
    }
    pop.style.left = Math.max(8, left) + window.scrollX + 'px';
    pop.style.top = top + window.scrollY + 'px';
  }

  function hide() {
    if (pop) { pop.style.display = 'none'; }
    if (current) { current.removeAttribute('aria-describedby'); current = null; }
  }

  function termOf(e) { return e.target.closest ? e.target.closest('.vw-term') : null; }

  document.addEventListener('mouseover', function (e) { var t = termOf(e); if (t) { show(t); } });
  document.addEventListener('mouseout', function (e) { if (termOf(e)) { hide(); } });
  document.addEventListener('focusin', function (e) { var t = termOf(e); if (t) { show(t); } });
  document.addEventListener('focusout', function (e) { if (termOf(e)) { hide(); } });
  document.addEventListener('click', function (e) {
    var t = termOf(e);
    if (t) { e.preventDefault(); e.stopPropagation(); /* a tap fires mouseover and focus first, which already opened it: only a later tap closes it */
      if (current === t ? Date.now() - shownAt > 500 : false) { hide(); } else { show(t); } }
    else { hide(); }
  }, true);
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { hide(); } });
  window.addEventListener('scroll', hide, { passive: true });
})();
