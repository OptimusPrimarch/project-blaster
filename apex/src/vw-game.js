/* Game board (page 81).
   Taps call the page's ACT process, which returns the new board. Every 4 seconds the page asks the
   BOARD process whether the game changed (another player tapped); if so it redraws.
   Open panels (Conditions, Profile) are remembered per model so a redraw does not close them.
   No ampersand characters in this file: APEX would treat them as substitution strings. */
var vwGame = (function () {
  var open = {};
  var busy = false;

  function board() { return document.getElementById('vw-board'); }

  function version() {
    var b = board();
    return b ? b.getAttribute('data-version') : '';
  }

  function restore() {
    var b = board();
    if (!b) { return; }
    b.querySelectorAll('.vw-gm').forEach(function (card) {
      var id = card.getAttribute('data-id');
      card.querySelectorAll('.vw-panel').forEach(function (panel) {
        var name = panel.getAttribute('data-panel');
        var on = open[id + ':' + name] === true;
        var toggle = card.querySelector('[data-toggle="' + name + '"]');
        panel.classList.toggle('is-open', on);
        if (toggle) { toggle.setAttribute('aria-expanded', on ? 'true' : 'false'); }
      });
    });
  }

  function apply(data) {
    var b = board();
    if (!data) { return; }
    if (data.gone) { location.reload(); return; }
    if (data.error) {
      apex.message.clearErrors();
      apex.message.showErrors([{ type: 'error', location: 'page', message: data.error, unsafe: false }]);
    }
    if (b) {
      if (typeof data.html === 'string') {
        b.innerHTML = data.html;
        restore();
      }
      if (data.v !== undefined) { b.setAttribute('data-version', data.v); }
    }
  }

  function poll() {
    if (busy || document.hidden || !board()) { return; }
    busy = true;
    apex.server.process('BOARD', { x01: version() }, { dataType: 'json' })
      .done(apply)
      .always(function () { busy = false; });
  }

  function act(btn) {
    var card = btn.closest('.vw-gm');
    busy = true;
    btn.disabled = true;
    apex.server.process('ACT', {
      x01: card.getAttribute('data-id'),
      x02: btn.getAttribute('data-act'),
      x03: btn.getAttribute('data-val') || '',
      x04: btn.getAttribute('data-cond') || ''
    }, { dataType: 'json' })
      .done(apply)
      .fail(function () { apex.message.alert('Could not reach the server. Check your connection and try again.'); })
      .always(function () { busy = false; btn.disabled = false; });
  }

  function onClick(e) {
    var btn = e.target.closest ? e.target.closest('button') : null;
    var toggle, key, what;
    if (!btn) { return; }
    toggle = btn.getAttribute('data-toggle');
    if (toggle) {
      key = btn.closest('.vw-gm').getAttribute('data-id') + ':' + toggle;
      open[key] = !open[key];
      restore();
      return;
    }
    what = btn.getAttribute('data-act');
    if (!what) { return; }
    if (what === 'REMOVE') {
      apex.message.confirm('Remove this model from the board?', function (ok) { if (ok) { act(btn); } });
    } else {
      act(btn);
    }
  }

  function init() {
    var b = board();
    if (!b) { return; }
    b.addEventListener('click', onClick);
    setInterval(poll, 4000);
    document.addEventListener('visibilitychange', function () { if (!document.hidden) { poll(); } });
    restore();
  }

  return { init: init };
})();

/* Copy the value of an input (share link, TTS code) and confirm on the button. */
function vwCopyText(id, btn) {
  var input = document.getElementById(id);
  var label = btn.textContent;
  function done(ok) {
    btn.textContent = ok ? 'Copied' : 'Select and copy';
    setTimeout(function () { btn.textContent = label; }, 1400);
  }
  input.select();
  if (navigator.clipboard) {
    navigator.clipboard.writeText(input.value).then(function () { done(true); }, function () { done(false); });
  } else {
    done(document.execCommand('copy'));
  }
}
