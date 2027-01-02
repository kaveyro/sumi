// Deutsche Startseite, wenn der Browser deutsch ist. Das Spiel selbst schaltet seine Sprache in den Einstellungen
(() => {
  if (!/^de\b/i.test(navigator.language || '')) return;
  document.documentElement.lang = 'de';
  const W = {
    'Loading': 'Lädt', 'Reload': 'Neu laden', 'The graphics card lost the picture. Reloading helps.': 'Die Grafikkarte hat das Bild verloren. Neu laden hilft.', 'Play': 'Spielen', 'Play in fullscreen': 'Im Vollbild spielen', 'Load anyway': 'Trotzdem laden', 'Connect PS5 controller': 'PS5-Controller verbinden', 'PS5 controller connected': 'PS5-Controller verbunden',
    'Left mouse': 'Linke Maus', 'Right mouse': 'Rechte Maus', 'Space': 'Leertaste', 'move': 'laufen', 'strike, finish': 'schlagen, vollenden', 'guard, deflect': 'decken, parieren', 'dash': 'springen', 'dash through and plant a seal': 'hindurchspringen und ein Siegel setzen', 'throw a needle': 'Nadel werfen', 'drink': 'trinken', 'map and gifts': 'Karte und Gaben',
    'Best with a controller: ✕ or A starts the game. A PS5 controller over Bluetooth needs to be connected once, in Chrome or Edge.': 'Am besten mit Controller: ✕ oder A startet das Spiel. Ein PS5-Controller über Bluetooth muss einmal verbunden werden, in Chrome oder Edge.',
    'Source and Windows version': 'Quelltext und Windows-Version', 'Licences': 'Lizenzen', 'Turn your device sideways': 'Dreh dein Gerät quer', 'Sumi. A ninja, a brush of blood, fourteen gates': 'Sumi. Ein Ninja, ein Pinsel voll Blut, vierzehn Tore',
    'Click once or press a key to turn on the sound.': 'Einmal klicken oder eine Taste drücken, dann kommt der Ton.', 'Connected! Your PS5 controller works now.': 'Verbunden! Dein PS5-Controller funktioniert jetzt.', 'Connected! Press ✕ to play.': 'Verbunden! Drück ✕ zum Spielen.', 'Allowed. Press any button on the controller.': 'Erlaubt. Drück irgendeine Taste am Controller.',
  };
  const T = [
    [/^Loading (\d+) of (\d+) MB$/, 'Lädt $1 von $2 MB'], [/^Grinding the ink/, 'Tusche wird angerieben'], [/^Blood, flashes and sound/, 'Blut, Blitze und Ton'], [/^(\d+) MB\. Needs a controller or a keyboard\.$/, '$1 MB. Braucht einen Controller oder eine Tastatur.'], [/^Loading failed: /, 'Laden fehlgeschlagen: '], [/^This browser is too old for Sumi: (.*) is missing\.$/, 'Dieser Browser ist zu alt für Sumi: $1 fehlt.'],
    [/^This browser cannot read a PS5 controller over Bluetooth while Steam is running\. Chrome and Edge can\. /, 'Dieser Browser kann einen PS5-Controller über Bluetooth nicht lesen, solange Steam läuft. Chrome und Edge können es. '],
    [/^No controller chosen\. If the list was empty, press the PS button and try again\. /, 'Kein Controller ausgewählt. War die Liste leer, drück die PS-Taste und versuch es noch einmal. '], [/^The controller could not be opened\. /, 'Der Controller ließ sich nicht öffnen. '],
    [/Ways that always work: a USB cable\. Or quit Steam completely, switch the controller off \(hold the PS button for 10 seconds\) and on again\.$/, 'Das geht immer: ein USB-Kabel. Oder Steam ganz beenden, den Controller aus- (PS-Taste 10 Sekunden halten) und wieder einschalten.'],
  ];
  const um = n => { const s = n.nodeValue, k = s.trim(); if (!k) return; let r = W[k]; if (!r) { r = k; for (const [a, b] of T) r = r.replace(a, b); } if (r !== k) n.nodeValue = s.replace(k, () => r); };
  const alle = n => { if (n.nodeType === 3) return um(n); if (n.nodeType !== 1 || /^(SCRIPT|STYLE)$/.test(n.tagName)) return; n.childNodes.forEach(alle); };
  alle(document.body); new MutationObserver(l => l.forEach(m => m.type === 'characterData' ? um(m.target) : m.addedNodes.forEach(alle))).observe(document.body, { subtree: true, childList: true, characterData: true });
})();
