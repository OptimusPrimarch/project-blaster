/* Rulebook reader (page 90): contents open on wide screens, copy-link buttons, and
   highlighting the words searched for. No ampersand characters in this file (APEX substitution). */
var vwBook = (function () {
  /* Wrap each match of the searched words in <mark>, building nodes (no HTML strings). */
  function highlight(root, words) {
    var walker, node, nodes = [], re;
    if (!words || !root) { return; }
    re = new RegExp(words.replace(/[.*+?^${}()|[\]\\]/g, function (c) { return '\\' + c; }), 'gi');
    walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null);
    while ((node = walker.nextNode())) {
      re.lastIndex = 0;
      if (re.test(node.nodeValue)) { nodes.push(node); }
    }
    nodes.forEach(function (n) {
      var frag = document.createDocumentFragment(), text = n.nodeValue, last = 0, m, mark;
      re.lastIndex = 0;
      while ((m = re.exec(text))) {
        frag.appendChild(document.createTextNode(text.slice(last, m.index)));
        mark = document.createElement('mark');
        mark.className = 'vw-hl';
        mark.textContent = m[0];
        frag.appendChild(mark);
        last = m.index + m[0].length;
      }
      frag.appendChild(document.createTextNode(text.slice(last)));
      n.parentNode.replaceChild(frag, n);
    });
  }

  /* Go to the search results. Enter in the box must not submit the APEX page form. */
  function search(box) {
    var q = box.querySelector('.vw-book-q').value.trim();
    if (q) { apex.navigation.redirect(box.getAttribute('data-url').replace('vwq0', encodeURIComponent(q))); }
  }

  /* A link without the session id, so it works for anyone (they sign in first). */
  function copyLink(btn) {
    var slug = btn.getAttribute('data-slug');
    var url = location.origin + location.pathname + '?p90_section=' + slug + '#s-' + slug;
    var done = function () {
      btn.setAttribute('title', 'Link copied');
      apex.message.showPageSuccess('Link copied.');
    };
    if (navigator.clipboard) { navigator.clipboard.writeText(url).then(done); } else { window.prompt('Copy this link', url); }
  }

  /* Phones stack table rows as cards: each cell is labelled with its column heading. */
  function labelCells(root) {
    if (!root) { return; }
    root.querySelectorAll('.vw-book-table table').forEach(function (t) {
      var heads = Array.prototype.map.call(t.querySelectorAll('thead th'), function (th) { return th.textContent.trim(); });
      if (!heads.length) { return; }
      t.classList.add('vw-cards');
      t.querySelectorAll('tbody tr').forEach(function (tr) {
        Array.prototype.forEach.call(tr.children, function (td, i) { if (heads[i]) { td.setAttribute('data-label', heads[i]); } });
      });
    });
  }

  function init() {
    var book = document.querySelector('.vw-book');
    var toc = document.querySelector('.vw-book-toc');
    var hl, first;
    if (toc) { toc.open = window.matchMedia('(min-width: 901px)').matches; }
    document.addEventListener('click', function (e) {
      var btn = e.target.closest ? e.target.closest('.vw-link') : null;
      var go = e.target.closest ? e.target.closest('.vw-book-go') : null;
      if (btn) { copyLink(btn); }
      if (go) { search(go.parentNode); }
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Enter' ? e.target.classList.contains('vw-book-q') : false) {
        e.preventDefault();
        search(e.target.parentNode);
      }
    }, true);
    if (book) {
      labelCells(book.querySelector('.vw-book-main'));
      hl = book.getAttribute('data-hl');
      if (hl) {
        highlight(book.querySelector('.vw-book-main'), hl);
        first = location.hash ? document.querySelector(location.hash + ' mark.vw-hl') : null;
        if (first) { first.scrollIntoView({ block: 'center' }); }
      }
    }
  }

  return { init: init };
})();
