/* Print page (75): shrink the text of any card that does not fit its 70 x 120 mm, and the rules-sheet switch.
   No ampersand characters in this file (APEX substitution). */
var vwPrint = (function () {
  var BASE = 8.5, MIN = 5.5;   /* card font size in pt */

  function fit() {
    document.querySelectorAll('.vw-tc').forEach(function (tc) {
      var body = tc.querySelector('.vw-tc-body'), size = BASE;
      tc.style.fontSize = '';
      tc.classList.remove('vw-tc-full');
      while (body.scrollHeight > body.clientHeight + 1 ? size > MIN : false) {
        size -= 0.25;
        tc.style.fontSize = size + 'pt';
      }
      if (body.scrollHeight > body.clientHeight + 1) { tc.classList.add('vw-tc-full'); }
    });
  }

  function init() {
    var gloss = document.getElementById('vw-gloss');
    fit();
    if (document.fonts) { document.fonts.ready.then(fit); }
    window.addEventListener('beforeprint', fit);
    if (gloss) {
      gloss.addEventListener('change', function () { document.body.classList.toggle('vw-no-gloss', !gloss.checked); });
    }
  }

  return { init: init, fit: fit };
})();
