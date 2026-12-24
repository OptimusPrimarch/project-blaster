/* Voidwatch: say what was saved. Edits happen in a dialog; when it closes, the
   page behind it reloads to show the new data, which would also throw away the
   dialog's "Knight saved." message. This keeps the message across the reload and
   shows it at the top of the page. Cancel closes a dialog without this event,
   so no message means nothing was saved. */
(function () {
  var KEY = 'vwSaved', MAX_AGE = 15000;
  document.addEventListener('DOMContentLoaded', function () {
    if (!window.apex) { return; }
    apex.jQuery(document).on('apexafterclosedialog', function (e, data) {
      var m = data ? data.successMessage : null;
      if (m) { m = m.text || m; }
      if (typeof m !== 'string') { return; }
      try { sessionStorage.setItem(KEY, JSON.stringify({ text: m, at: Date.now() })); } catch (x) { /* private mode: no message */ }
    });
    apex.jQuery(function () {
      var saved = null;
      try { saved = JSON.parse(sessionStorage.getItem(KEY)); sessionStorage.removeItem(KEY); } catch (x) { return; }
      if (!saved) { return; }
      if (Date.now() - saved.at < MAX_AGE) { apex.message.showPageSuccess(saved.text); }
    });
  });
})();
