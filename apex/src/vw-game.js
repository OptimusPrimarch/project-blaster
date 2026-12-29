/* Game board (page 81).
   Taps on a model (data-act) call the page's ACT process, which returns the new board. Taps on the game
   itself (data-gact: who goes first, smoke) call the GACT process. After each tap an Undo bar shows
   for a few seconds; it calls the UNDO process. New round runs the same way (ROUND process). Every 4 seconds the page asks the
   BOARD process whether the game changed (another player tapped); if so it redraws.
   Open panels (Conditions, Profile) are remembered per model so a redraw does not close them.
   Buttons with data-sheet open a sheet over the board: the Damage / Heal panel (built here), the models of
   an enemy group, or a weapon's profile (both copied from the hidden .vw-src blocks of the card).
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

  /* Show the panels that were open, on the cards and in the sheet. */
  function restore() {
    var b = board();
    if (!b) { return; }
    var cards = Array.prototype.slice.call(b.querySelectorAll('.vw-gm'));
    if (sheet) { cards.push(sheet); }
    cards.forEach(function (card) {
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
        refreshSheet();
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

  /* Sheet ------------------------------------------------------------------- */

  var sheet = null;     /* the element, made when first needed */
  var shown = null;     /* what it shows: { kind, id, member, n, heal, total, back, html }, null when closed */
  var opener = null;    /* what had the focus before: found again by its attributes, because a redraw replaces it */

  function esc(text) {
    var d = document.createElement('div');
    d.textContent = text;
    return d.innerHTML;
  }

  function cardOf(id) {
    return board() ? board().querySelector('.vw-gm[data-id="' + id + '"]') : null;
  }

  /* The models of a group: [{ id, no, wounds }]. Empty for a knight or a lone enemy. */
  function members(card) {
    return (card.getAttribute('data-members') || '').split(',').filter(Boolean).map(function (m) {
      var p = m.split(':');
      return { id: p[0], no: p[1], wounds: Number(p[2]) };
    });
  }

  function buildSheet() {
    sheet = document.createElement('div');
    sheet.id = 'vw-sheet';
    sheet.setAttribute('role', 'dialog');
    sheet.setAttribute('aria-modal', 'true');
    sheet.setAttribute('aria-labelledby', 'vw-sheet-title');
    sheet.innerHTML = '<div class="vw-sheet-box" tabindex="-1"><div class="vw-sheet-head"><h3 id="vw-sheet-title"></h3>'
      + '<button type="button" class="vw-b" data-close="1" aria-label="Close">\u00d7</button></div>'
      + '<div class="vw-sheet-body"></div></div>';
    document.body.appendChild(sheet);
    sheet.addEventListener('click', function (e) {
      if (e.target === sheet) { closeSheet(); } else { onClick(e); }
    });
    /* A rule popup is placed on the page: tell it that what it points at moved. */
    sheet.querySelector('.vw-sheet-body').addEventListener('scroll', function () { window.dispatchEvent(new Event('scroll')); },
      { passive: true });
    window.addEventListener('keydown', function (e) {
      var pop = document.getElementById('vw-pop');
      if (!shown) { return; }
      if (e.key === 'Escape') {
        if (pop ? pop.style.display === 'block' : false) { return; }   /* Escape closes the rule popup first */
        closeSheet();
      } else if (e.key === 'Tab') { keepFocus(e); }
    }, true);
  }

  function keepFocus(e) {
    var all = Array.prototype.filter.call(sheet.querySelectorAll('button, [tabindex="0"]'), function (el) {
      return el.disabled ? false : el.offsetParent !== null;
    });
    var first = all[0], last = all[all.length - 1], on = document.activeElement;
    if (!sheet.contains(on)) { e.preventDefault(); first.focus(); }
    else if (e.shiftKey ? (on === first || on.className === 'vw-sheet-box') : false) { e.preventDefault(); last.focus(); }
    else if (e.shiftKey ? false : on === last) { e.preventDefault(); first.focus(); }
  }

  function openSheet(what) {
    if (!sheet) { buildSheet(); }
    if (!shown) {
      var on = document.activeElement;
      opener = on ? { id: what.id, kind: on.getAttribute('data-sheet'), n: on.getAttribute('data-n') } : null;
    }
    shown = what;
    sheet.setAttribute('data-id', what.id);
    sheet.querySelector('.vw-sheet-body').scrollTop = 0;
    drawSheet();
    restore();
    sheet.classList.add('is-open');
    document.body.classList.add('vw-sheet-on');
    sheet.querySelector('.vw-sheet-box').focus({ preventScroll: true });
  }

  function closeSheet() {
    var card, btn;
    if (!shown) { return; }
    shown = null;
    sheet.classList.remove('is-open');
    document.body.classList.remove('vw-sheet-on');
    card = opener ? cardOf(opener.id) : null;
    btn = card ? card.querySelector('[data-sheet="' + opener.kind + '"]' + (opener.n ? '[data-n="' + opener.n + '"]' : '')) : null;
    if (btn) { btn.focus({ preventScroll: true }); }
  }

  /* After a redraw of the board: the sheet follows it, and closes when its model is gone. */
  function refreshSheet() {
    if (!shown) { return; }
    var card = cardOf(shown.id);
    var gone = card ? card.getAttribute('data-state') === 'CASUALTY' : true;
    if (card ? (gone ? shown.kind === 'weapon' : false) : true) { closeSheet(); return; }
    drawSheet();
  }

  function drawSheet() {
    var card = cardOf(shown.id), body = sheet.querySelector('.vw-sheet-body'), src, html;
    if (!card) { return; }
    if (shown.kind === 'dmg') { drawDamage(card, body); return; }
    src = card.querySelector('.vw-src[data-src="' + shown.kind + '"]');
    html = src ? src.innerHTML : '';
    if (html !== shown.html) { body.innerHTML = html; shown.html = html; }   /* keep an open rule popup in place */
    sheet.querySelector('h3').textContent = card.getAttribute('data-label');
    if (shown.kind === 'weapon') {
      body.querySelectorAll('.vw-wprof').forEach(function (w) { w.hidden = w.getAttribute('data-n') !== shown.n; });
      body.querySelectorAll('[data-tab]').forEach(function (t) {
        t.setAttribute('aria-pressed', t.getAttribute('data-tab') === shown.n ? 'true' : 'false');
      });
    }
  }

  /* The Damage / Heal panel: pick Damage or Heal, tap amounts (they add up), Submit. */
  function drawDamage(card, body) {
    var label = card.getAttribute('data-label'), max = Number(card.getAttribute('data-max'));
    var state = card.getAttribute('data-state'), knight = card.getAttribute('data-side') === 'KNIGHTS';
    var all = members(card), wounds = Number(card.getAttribute('data-wounds')), heal = shown.heal;
    var one = null, after, result, html, scrolled = document.activeElement, again = null;

    if (all.length) {
      all.forEach(function (m) { if (m.id === shown.member) { one = m; } });
      /* No model chosen, or the chosen one was slain meanwhile: the most wounded one that can take it. */
      if (one ? (heal ? one.wounds >= max : one.wounds === 0) : true) {
        one = null;
        all.forEach(function (m) {
          var fits = heal ? m.wounds < max : m.wounds > 0;
          var better = one ? (one.wounds === 0 ? m.wounds > 0 : (m.wounds > 0 ? m.wounds < one.wounds : false)) : true;
          if (fits ? better : false) { one = m; }
        });
        one = one || all[0];
        if (shown.member) { shown.total = 0; }   /* never carry an amount over to a model nobody chose */
      }
      shown.member = one.id;
      wounds = one.wounds;
      state = wounds ? 'ACTIVE' : 'CASUALTY';
    }

    after = heal ? Math.min(wounds + shown.total, max) : Math.max(wounds - shown.total, 0);
    if (!heal ? state === 'DOWNED' : false) { result = 'DOWNED: any damage makes it a CASUALTY.'; }
    else if (heal ? (knight ? state === 'CASUALTY' : false) : false) { result = 'Puts it back to DOWNED (to fix a mistake).'; }
    else if (!shown.total) { result = 'Tap the amounts. They add up.'; }
    else {
      result = 'Wounds ' + wounds + ' \u2192 ' + after;
      if (!heal ? after === 0 : false) {
        result += knight ? ': DOWNED' : ': slain';
        if (shown.total > wounds) { result += ' (' + (shown.total - wounds) + ' extra lost)'; }
      } else if (heal ? wounds + shown.total > max : false) { result += ' (full)'; }
    }

    html = '<div class="vw-seg2" role="group" aria-label="Damage or heal">'
      + '<button type="button" class="vw-b vw-dmg" data-mode="dmg" aria-pressed="' + !heal + '">Damage</button>'
      + '<button type="button" class="vw-b vw-heal" data-mode="heal" aria-pressed="' + heal + '">Heal</button></div>';
    if (all.length) {
      html += '<div class="vw-pick" role="group" aria-label="Which model">' + all.map(function (m) {
        var off = heal ? m.wounds >= max : m.wounds === 0;
        return '<button type="button" class="vw-b" data-pick="' + m.id + '" aria-pressed="' + (m.id === one.id) + '"' + (off ? ' disabled' : '')
          + '>Model ' + m.no + '<small>' + (m.wounds ? m.wounds + '/' + max : 'slain') + '</small></button>';
      }).join('') + '</div>';
    }
    html += '<p class="vw-total ' + (heal ? 'is-heal' : 'is-dmg') + '" aria-live="polite"><b>' + (shown.total ? (heal ? '+' : '\u2212') : '') + shown.total + '</b>'
      + '<span>' + esc(result) + '</span></p><div class="vw-amts">'
      + [1, 3, 5, 10].map(function (n) {
        return '<button type="button" class="vw-b" data-amt="' + n + '" aria-label="Add ' + n + '">+' + n + '</button>';
      }).join('') + '</div><div class="vw-row vw-sub-row">'
      + '<button type="button" class="vw-b" data-amt="0"' + (shown.total ? '' : ' disabled') + '>Clear</button>'
      + (knight ? '' : (heal ? '' : '<button type="button" class="vw-b vw-kill" data-act="KILL" data-member="' + (one ? one.id : '') + '">Kill</button>'))
      + '<button type="button" class="vw-b vw-submit" data-submit="1"' + (shown.total ? '' : ' disabled') + '>Submit '
      + (shown.total ? shown.total + ' ' : '') + (heal ? 'healing' : 'damage') + '</button></div>';

    /* Drawn again after each tap, so give the focus back to the same button. */
    if (body.contains(scrolled)) {
      ['data-amt', 'data-mode', 'data-pick'].forEach(function (a) {
        if (scrolled.hasAttribute(a)) { again = '[' + a + '="' + scrolled.getAttribute(a) + '"]'; }
      });
    }
    sheet.querySelector('h3').textContent = label;
    body.innerHTML = html;
    if (again) {
      again = body.querySelector(again);
      if (again ? !again.disabled : false) { again.focus({ preventScroll: true }); }
      else { sheet.querySelector('.vw-sheet-box').focus({ preventScroll: true }); }
    }
  }

  /* After Submit or Kill in the Damage panel: back to the list of models if it was opened there, else to the board. */
  function leaveDamage() {
    var back = shown.back;
    if (back) { openSheet({ kind: 'group', id: shown.id }); } else { closeSheet(); }
  }

  function sheetTap(btn) {
    var kind = btn.getAttribute('data-sheet'), holder, id;
    if (kind) {
      holder = btn.closest('.vw-gm, #vw-sheet');
      id = holder.getAttribute('data-id');
      if (kind === 'dmg' || kind === 'heal') {
        openSheet({ kind: 'dmg', heal: kind === 'heal', id: id, member: btn.getAttribute('data-member'), total: 0,
          back: holder === sheet });
      } else { openSheet({ kind: kind, id: id, n: btn.getAttribute('data-n') }); }
      return true;
    }
    if (!shown) { return false; }
    if (btn.hasAttribute('data-close')) { closeSheet(); return true; }
    if (btn.hasAttribute('data-tab')) { shown.n = btn.getAttribute('data-tab'); drawSheet(); return true; }
    if (btn.hasAttribute('data-mode')) {
      shown.heal = btn.getAttribute('data-mode') === 'heal';
      shown.total = 0;
      drawSheet();
      return true;
    }
    if (btn.hasAttribute('data-pick')) { shown.member = btn.getAttribute('data-pick'); drawSheet(); return true; }
    if (btn.hasAttribute('data-amt')) {
      id = Number(btn.getAttribute('data-amt'));
      shown.total = id ? Math.min(shown.total + id, 99) : 0;
      drawSheet();
      return true;
    }
    if (btn.hasAttribute('data-submit')) {
      send(btn, 'ACT', { x01: shown.id, x02: 'WOUND', x03: shown.heal ? shown.total : -shown.total, x04: '', x05: shown.member || '' });
      leaveDamage();
      return true;
    }
    return false;
  }

  function newRound() {
    var round = board() ? board().querySelector('[data-round]') : null;
    var from = round ? round.getAttribute('data-round') : '';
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
    var card = btn.closest('.vw-gm, #vw-sheet');
    send(btn, 'ACT', {
      x01: btn.getAttribute('data-id') || (card ? card.getAttribute('data-id') : ''),
      x02: btn.getAttribute('data-act'),
      x03: btn.getAttribute('data-val') || '',
      x04: btn.getAttribute('data-cond') || '',
      x05: btn.getAttribute('data-member') || ''
    });
    if (card === sheet ? (shown ? shown.kind === 'dmg' : false) : false) { leaveDamage(); }   /* Kill */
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
    if (sheetTap(btn)) { return; }
    toggle = btn.getAttribute('data-toggle');
    if (toggle) {
      key = btn.closest('.vw-gm, #vw-sheet').getAttribute('data-id') + ':' + toggle;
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
