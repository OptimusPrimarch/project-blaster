/* Squad page: copy the share link. */
function vwCopyShareLink(btn) {
  var input = document.getElementById('vw-share-link');
  if (!input) { return; }
  input.select();
  var done = function () { btn.textContent = 'Copied'; setTimeout(function () { btn.textContent = 'Copy link'; }, 2000); };
  if (navigator.clipboard) {
    navigator.clipboard.writeText(input.value).then(done, function () { document.execCommand('copy'); done(); });
  } else {
    document.execCommand('copy');
    done();
  }
}
