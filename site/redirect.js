// Forwards the short GitHub Pages address to the Voidwatch TacNET APEX app.
//   /project-blaster/            -> app Home
//   /project-blaster/squads      -> app page "squads" (any page alias)
//   /project-blaster/squad?code=X -> app page "squad" with the same query string
// GitHub Pages serves 404.html for any path it has no file for, so deep links land here too.
(function () {
  var APP = 'https://ge59f0883d5ad33-voidwatchgame.adb.us-phoenix-1.oraclecloudapps.com/ords/r/voidwatch_game/voidwatch-codex/';
  var rest = location.pathname.replace(/^\/project-blaster\/?/, '').replace(/\/+$/, '');
  if (rest === 'index.html' || !/^[A-Za-z0-9-]+$/.test(rest)) { rest = ''; }
  location.replace(APP + rest + (rest ? location.search : '') + location.hash);
})();
