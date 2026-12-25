/* Voidwatch: rules-term popups. Any element with class "vw-term" and a
   data-code attribute shows that term's type and definition on hover, tap or
   keyboard focus. Definitions come from window.vwTerms (written once per page
   by vw_fmt.print_terms_js on the global page), so there is no server call.
   Rules named inside a definition are links too: tapping one shows it in the
   same popup, and the Back button returns to the rule you came from.
   Rules text on the pages (LINKED below) gets the same links.
   No ampersands in this file: APEX would treat them as substitutions. */
(function () {
  var pop = null, current = null, shownAt = 0;
  var trail = [];       /* codes opened in this popup, the one on screen last */
  var pinned = false;   /* clicked: moving the mouse away no longer closes it */
  var below = true, timer = null, swapping = false;

  /* Finding rules in text ------------------------------------------------- */

  /* Report cells, gear rules and the game board's condition reminders. */
  var LINKED = '.vw-rtext, .vw-rules, .vw-prompts > li';
  /* Never link inside these. Printed cards are fitted to their size, so they stay as they are. */
  var SKIP = '.vw-term, a, button, #print-sheet';
  var index = null;

  function buildIndex() {
    var terms = window.vwTerms || {}, bases = [];
    index = { plain: {}, valued: {}, plus: {}, re: null };
    function add(text, code) {
      var map = index.plain, base = text;
      if (/ \+\(X\)$/.test(text)) { map = index.plus; base = text.slice(0, -5); }          /* BODY +(X) */
      else if (/ \(X\)$/.test(text)) { map = index.valued; base = text.slice(0, -4); }     /* BURN (X) */
      else if (/^ANTI-/.test(text)) { return; }                                            /* matched by pattern */
      if (!Object.prototype.hasOwnProperty.call(map, base)) { map[base] = code; bases.push(base); }
    }
    var codes = Object.keys(terms);
    codes.forEach(function (c) { add(c, c); });
    codes.forEach(function (c) { (terms[c].a || []).forEach(function (a) { add(a, c); }); });
    if (!bases.length) { return; }
    bases.sort(function (a, b) { return b.length - a.length; });   /* longest first: VENOM MINE before MINE */
    index.re = new RegExp('ANTI-(?:\\(X\\)|[A-Z]+)|(?:' + bases.map(function (b) {
      return b.replace(/[^A-Za-z0-9 ]/g, function (c) { return '\\' + c; });
    }).join('|') + ')(?![A-Za-z0-9]|-[A-Z])', 'g');
  }

  /* The rule a match stands for, and how much of the text after it belongs to it ("BURN" + " 2"). */
  function lookup(word, rest) {
    if (/^ANTI-/.test(word)) { return { code: 'ANTI-(X)', extra: '' }; }
    var value = /^ (?:\(X\)|\+?\d+"?(?![\d-]))/.exec(rest);
    var plus = /^ \+(?:\(X\)|\d+)/.exec(rest);
    if (plus ? index.plus[word] : false) { return { code: index.plus[word], extra: plus[0] }; }
    /* DODGE is an action and DODGE (X) a trait: the value tells them apart. */
    if (index.valued[word] ? (value || /^ \([A-Z]/.test(rest) || !index.plain[word]) : false) {
      return { code: index.valued[word], extra: value ? value[0] : '' };
    }
    return index.plain[word] ? { code: index.plain[word], extra: '' } : null;
  }

  /* Calls onText(string) and onTerm(string, code) for the pieces of a text, in order. */
  function scan(text, onText, onTerm) {
    if (!index) { buildIndex(); }
    var from = 0, m, hit;
    if (index.re) {
      index.re.lastIndex = 0;
      while ((m = index.re.exec(text))) {
        if (m.index > 0 ? /[A-Za-z]/.test(text.charAt(m.index - 1)) : false) { continue; }
        hit = lookup(m[0], text.slice(index.re.lastIndex));
        if (!hit) { continue; }
        if (m.index > from) { onText(text.slice(from, m.index)); }
        onTerm(m[0] + hit.extra, hit.code);
        from = index.re.lastIndex = m.index + m[0].length + hit.extra.length;
      }
    }
    if (from < text.length) { onText(text.slice(from)); }
  }

  function linkNode(node) {
    var out = document.createDocumentFragment(), found = false;
    scan(node.nodeValue, function (s) { out.appendChild(document.createTextNode(s)); }, function (s, code) {
      var el = document.createElement('span');
      el.className = 'vw-term vw-term-inline';
      el.tabIndex = 0;
      el.setAttribute('data-code', code);
      el.textContent = s;
      out.appendChild(el);
      found = true;
    });
    if (found) { node.parentNode.replaceChild(out, node); }
  }

  function linkIn(root) {
    var els = Array.prototype.slice.call(root.querySelectorAll(LINKED));
    if (root.matches ? root.matches(LINKED) : false) { els.push(root); }
    els.forEach(function (el) {
      if (el.vwLinked) { return; }
      el.vwLinked = true;
      var walker = document.createTreeWalker(el, NodeFilter.SHOW_TEXT), nodes = [];
      while (walker.nextNode()) { nodes.push(walker.currentNode); }
      nodes.forEach(function (n) { if (!n.parentNode.closest(SKIP)) { linkNode(n); } });
    });
  }

  /* Popup ----------------------------------------------------------------- */

  function button(cls, text, label) {
    var b = document.createElement('button');
    b.type = 'button';
    b.className = cls;
    b.textContent = text;
    if (label) { b.setAttribute('aria-label', label); }
    return b;
  }

  function build() {
    pop = document.createElement('div');
    pop.className = 'vw-pop';
    pop.setAttribute('role', 'dialog');
    pop.id = 'vw-pop';
    pop.tabIndex = -1;
    /* Keep the focus on the term, so tapping in the popup does not close it. */
    pop.addEventListener('mousedown', function (e) { e.preventDefault(); });
    document.body.appendChild(pop);
  }

  function render() {
    var code = trail[trail.length - 1], term = window.vwTerms[code];
    pop.textContent = '';
    pop.setAttribute('aria-label', code);
    if (trail.length > 1) {
      var prev = trail[trail.length - 2];
      pop.appendChild(button('vw-pop-back', '\u2039 ' + prev, 'Back to ' + prev));
    }
    pop.appendChild(button('vw-pop-close', '\u00d7', 'Close'));
    var head = document.createElement('div');
    head.className = 'vw-pop-head';
    head.textContent = code;
    var type = document.createElement('span');
    type.className = 'vw-pop-type';
    type.textContent = term.t;
    head.appendChild(type);
    var body = document.createElement('div');
    body.className = 'vw-pop-body';
    function text(s) { body.appendChild(document.createTextNode(s)); }
    scan(term.d || 'No definition yet.', text, function (s, to) {
      if (to === code) { text(s); return; }   /* no link to the rule you are reading */
      var b = button('vw-pop-link', s);
      b.setAttribute('data-to', to);
      body.appendChild(b);
    });
    pop.appendChild(head);
    pop.appendChild(body);
    pop.scrollTop = 0;
  }

  function place(first) {
    if (!document.body.contains(current)) { return; }   /* the page behind was refreshed: stay put */
    var r = current.getBoundingClientRect();
    var roomBelow = window.innerHeight - r.bottom - 14, roomAbove = r.top - 14;
    pop.style.left = '0';
    pop.style.maxHeight = 'none';
    /* The side is chosen once, so the popup does not jump while you follow links. */
    if (first) { below = roomBelow >= Math.min(pop.offsetHeight + 80, 320) ? true : roomBelow >= roomAbove; }
    pop.style.maxHeight = Math.max(120, below ? roomBelow : roomAbove) + 'px';
    var left = Math.min(r.left, document.documentElement.clientWidth - pop.offsetWidth - 8);
    var top = below ? r.bottom + 6 : r.top - pop.offsetHeight - 6;
    pop.style.left = Math.max(8, left) + window.scrollX + 'px';
    pop.style.top = top + window.scrollY + 'px';
  }

  function show(el) {
    clearTimeout(timer);
    if (el === current) { return; }   /* already open: keep the rule being read */
    var code = el.getAttribute('data-code');
    if (!(window.vwTerms || {})[code]) { return; }
    hide();
    if (!pop) { build(); }
    shownAt = Date.now();
    current = el;
    trail = [code];
    render();
    el.setAttribute('aria-describedby', 'vw-pop');
    pop.style.display = 'block';
    place(true);
  }

  function hide() {
    clearTimeout(timer);
    if (pop) { pop.style.display = 'none'; }
    if (current) { current.removeAttribute('aria-describedby'); current = null; }
    trail = [];
    pinned = false;
  }

  /* The mouse needs a moment to cross from the term to the popup. */
  function hideSoon() {
    clearTimeout(timer);
    if (!pinned) { timer = setTimeout(hide, 300); }
  }

  function inPop(node) { return pop ? pop.contains(node) : false; }

  function popClick(target) {
    var b = target.closest('button'), keys = inPop(document.activeElement);
    clearTimeout(timer);
    pinned = true;
    if (!b) { return; }
    if (b.className === 'vw-pop-close') { close(keys); return; }
    if (b.className === 'vw-pop-back') { trail.pop(); } else { trail.push(b.getAttribute('data-to')); }
    swapping = true;
    render();
    place(false);
    if (keys) { pop.focus({ preventScroll: true }); }
    swapping = false;
  }

  function close(refocus) {
    var el = current;
    swapping = true;   /* giving the focus back must not reopen the popup */
    hide();
    if (refocus ? el : false) { el.focus({ preventScroll: true }); }
    swapping = false;
  }

  function termOf(e) { return e.target.closest ? e.target.closest('.vw-term') : null; }

  document.addEventListener('mouseover', function (e) {
    var t = termOf(e);
    if (inPop(e.target)) { clearTimeout(timer); }
    else if (t ? (!pinned || t === current) : false) { show(t); }
  });
  document.addEventListener('mouseout', function (e) { if (termOf(e) || inPop(e.target)) { hideSoon(); } });
  document.addEventListener('focusin', function (e) { var t = termOf(e); if (swapping ? false : t) { show(t); } });
  document.addEventListener('focusout', function (e) {
    if (swapping || inPop(e.relatedTarget)) { return; }
    if (termOf(e) || inPop(e.target)) { hide(); }
  });
  document.addEventListener('click', function (e) {
    var t = termOf(e);
    if (inPop(e.target)) { e.preventDefault(); e.stopPropagation(); popClick(e.target); }
    else if (t) { e.preventDefault(); e.stopPropagation(); /* a tap fires mouseover and focus first, which already opened it: only a later tap closes it */
      if (current === t ? Date.now() - shownAt > 500 : false) { hide(); } else { show(t); pinned = current === t; } }
    else { hide(); }
  }, true);
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') { close(inPop(document.activeElement)); return; }
    /* Enter on a term moves into its popup, where Tab reaches the links. */
    if (e.key === 'Enter' ? (current ? e.target === current : false) : false) {
      e.preventDefault();
      pinned = true;
      pop.focus({ preventScroll: true });
    }
  });
  window.addEventListener('scroll', hide, { passive: true });

  /* Link rules text now, and whenever a report or the game board draws new rows. */
  document.addEventListener('DOMContentLoaded', function () {
    linkIn(document);
    new MutationObserver(function (list) {
      list.forEach(function (m) {
        Array.prototype.forEach.call(m.addedNodes, function (n) { if (n.nodeType === 1) { linkIn(n); } });
      });
    }).observe(document.body, { childList: true, subtree: true });
  });
})();
