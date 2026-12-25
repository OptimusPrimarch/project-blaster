/* Game board (page 81).
   Taps on a model (data-act) call the page's ACT process, which returns the new board. Taps on the game
   itself (data-gact: who goes first, smoke) call the GACT process. After each tap an Undo bar shows
   for a few seconds; it calls the UNDO process. New round runs the same way (ROUND process). Every 4 seconds the page asks the
   BOARD process whether the game changed (another player tapped); if so it redraws.
   Open panels (Conditions, Profile) are remembered per model so a redraw does not close them.
   If a request fails, the bar at the top says why: signed out, or no connection. A tap the app refuses
   (a rule, or a round already started) shows the app's own message, and the board is fetched again.
   No ampersand characters in this file: APEX would treat them as substitution strings. */
var vwGame = (function () {
  var open = {};
  var busy = false;
  var undoTimer = null;
  var UNDO_SECONDS = 8;
  var POLL_TIMEOUT = 15000;
  var taps = 0;        /* taps sent so far: a poll answer older than the latest tap is thrown away */
  var misses = 0;      /* polls in a row that did not reach the server */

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
      apex.message.showErrors([{ type: 'error', location: 'page', message: data.error, unsafe: true }]);
    }
    if (b) {
      if (typeof data.html === 'string') {
        b.innerHTML = data.html;
        restore();
      }
      if (data.v !== undefined) { b.setAttribute('data-version', data.v); }
    }
    if (data.undo) { showUndo(data.undo); }
  }

  function hideUndo() {
    var bar = document.getElementById('vw-undo');
    if (bar) { bar.classList.remove('is-open'); }
    clearTimeout(undoTimer);
  }

  /* A bar at the bottom of the screen: what just happened, and an Undo button. */
  function showUndo(undo) {
    var bar = document.getElementById('vw-undo');
    if (!bar) {
      bar = document.createElement('div');
      bar.id = 'vw-undo';
      bar.setAttribute('role', 'status');
      bar.innerHTML = '<span class="vw-undo-text"></span><button type="button" class="vw-b">Undo</button>'
        + '<span class="vw-undo-time"></span>';
      document.body.appendChild(bar);
      bar.querySelector('button').addEventListener('click', function () {
        var id = bar.getAttribute('data-id');
        hideUndo();
        call('UNDO', { x01: id }, true);
      });
    }
    bar.setAttribute('data-id', undo.id);
    bar.querySelector('.vw-undo-text').textContent = undo.label;
    var time = bar.querySelector('.vw-undo-time');
    time.style.animation = 'none';
    void time.offsetWidth;  /* restart the countdown line */
    time.style.animation = 'vw-undo-count ' + UNDO_SECONDS + 's linear forwards';
    bar.classList.add('is-open');
    clearTimeout(undoTimer);
    undoTimer = setTimeout(hideUndo, UNDO_SECONDS * 1000);
  }

  /* A bar at the top of the screen while this phone is not in step with the game. */
  function showStatus(text, signIn) {
    var bar = document.getElementById('vw-offline');
    if (!bar) {
      bar = document.createElement('div');
      bar.id = 'vw-offline';
      bar.setAttribute('role', 'alert');
      bar.innerHTML = '<span></span><button type="button" class="vw-b">Sign in again</button>';
      document.body.appendChild(bar);
      bar.querySelector('button').addEventListener('click', function () { location.reload(); });
    }
    if (bar.querySelector('span').textContent !== text) { bar.querySelector('span').textContent = text; }
    bar.querySelector('button').style.display = signIn ? '' : 'none';
    bar.classList.add('is-open');
  }

  function hideStatus() {
    var bar = document.getElementById('vw-offline');
    if (bar) { bar.classList.remove('is-open'); }
  }

  /* APEX answers an expired session with its sign-in page and an error header. */
  function signedOut(xhr) {
    var code = xhr.getResponseHeader ? xhr.getResponseHeader('APEX-Error-Code') || '' : '';
    var text = xhr.getResponseHeader ? xhr.getResponseHeader('APEX-Error') || '' : '';
    return code.indexOf('APEX.SESSION') === 0 ? true : /session/i.test(text);
  }

  /* Every call to the server. APEX sends a reply with an "error" to this error handler, not to done().
     Giving our own handler also stops APEX from showing its technical message. */
  function call(process, data, isTap) {
    var mine;
    if (isTap) { taps += 1; }
    mine = taps;
    busy = true;
    return apex.server.process(process, data, {
      dataType: 'json',
      timeout: isTap ? 0 : POLL_TIMEOUT,
      error: function (xhr, status, message) {
        if (signedOut(xhr)) {
          showStatus('You are signed out, so this board no longer updates.', true);
        } else if (status === 'APEX') {
          misses = 0;
          hideStatus();
          apply({ error: message });
          if (isTap) { setTimeout(poll, 0); }
        } else if (isTap) {
          showStatus('No connection. Your last tap may not be saved: check the board when it is back.', false);
        } else {
          misses += 1;
          /* One missed poll is normal on a phone; two in a row means the board is out of date. */
          if (misses > 1) { showStatus('No connection. This board may be out of date.', false); }
        }
      }
    }).done(function (reply) {
      misses = 0;
      hideStatus();
      if (mine === taps) { apply(reply); }
    }).always(function () {
      if (mine === taps) { busy = false; }
    });
  }

  function newRound() {
    var shown = board() ? board().querySelector('[data-round]') : null;
    var from = shown ? shown.getAttribute('data-round') : '';
    apex.message.confirm('Start the next round? Every model becomes Ready. Downed knights who were not '
      + 'stabilized become casualties (rulebook 6.5).', function (ok) {
      if (!ok) { return; }
      call('ROUND', { x01: from }, true);
    });
  }

  function poll() {
    if (busy || document.hidden || !board()) { return; }
    call('BOARD', { x01: version() }, false);
  }

  function send(btn, process, data) {
    btn.disabled = true;
    call(process, data, true).always(function () { btn.disabled = false; });
  }

  /* A model tap. The model is the button's own data-id (turn tracker), else its card's. */
  function act(btn) {
    var card = btn.closest('.vw-gm');
    send(btn, 'ACT', {
      x01: btn.getAttribute('data-id') || (card ? card.getAttribute('data-id') : ''),
      x02: btn.getAttribute('data-act'),
      x03: btn.getAttribute('data-val') || '',
      x04: btn.getAttribute('data-cond') || ''
    });
  }

  /* A game tap. Placing smoke sends the SMOKE X typed next to the button. */
  function gact(btn) {
    var what = btn.getAttribute('data-gact');
    var x = document.getElementById('vw-smoke-x');
    var val = '';
    if (what === 'SMOKE_ADD') { val = x ? x.value : '7'; }
    send(btn, 'GACT', { x01: btn.getAttribute('data-id') || '', x02: what, x03: val });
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
    if (btn.getAttribute('data-js') === 'round') { newRound(); return; }
    if (btn.getAttribute('data-gact')) { gact(btn); return; }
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

  return { init: init, newRound: newRound };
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
