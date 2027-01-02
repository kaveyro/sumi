// Laedt gepacktes Programm und Modelle, legt sie in Godots Dateisystem und startet das Spiel.
(() => {
  const $ = id => document.getElementById(id), suche = new URLSearchParams(location.search), finger = matchMedia('(pointer: coarse)').matches && !matchMedia('(any-pointer: fine)').matches;
  const stand = s => { $('stand').textContent = s; }, balken = w => $('lade').style.setProperty('--w', w), zeit = n => { (window.ZEITEN ||= {})[n] = Math.round(performance.now()); };
  // Vollbild fuer die ganze Seite. Wo der Browser es erlaubt, kommt Esc dabei als Taste im Spiel an, statt das Vollbild zu beenden.
  window.vollbild = an => { const d = document; if (an === undefined) an = !d.fullscreenElement; if (an === !!d.fullscreenElement) return; if (!an) return d.exitFullscreen(); return d.documentElement.requestFullscreen?.({ navigationUI: 'hide' })?.then(() => finger ? screen.orientation?.lock?.('landscape') : navigator.keyboard?.lock?.(['Escape']))?.catch(() => {}); };
  addEventListener('keydown', e => { if (e.key === 'F11') { e.preventDefault(); e.stopImmediatePropagation(); if (!e.repeat) vollbild(); } }, true);
  addEventListener('contextmenu', e => { if (e.target === $('canvas')) e.preventDefault(); });
  // Im Hintergrund schweigen: Der Browser haelt dort nur das Bild an, der Ton liefe weiter.
  const toene = []; if (window.AudioContext) { const Echt = window.AudioContext; window.AudioContext = class extends Echt { constructor(...a) { super(...a); toene.push(this); } }; }
  document.addEventListener('visibilitychange', () => { for (const t of toene) if (document.hidden) { if (t.state === 'running') { t.still = true; t.suspend(); } } else if (t.still) { t.still = false; t.resume(); } });
  // Geht die Grafikkarte verloren (Treiber, Ruhezustand, wenig Speicher), sagt die Startseite, was hilft.
  addEventListener('webglcontextlost', e => { if (e.target !== $('canvas')) return; e.preventDefault(); e.stopImmediatePropagation(); $('start').classList.remove('weg'); $('start').inert = false; $('lade').hidden = false; stand('The graphics card lost the picture. Reloading helps.'); $('voll').hidden = true; const b = $('los'); b.firstElementChild.textContent = 'Reload'; b.hidden = false; b.onclick = () => location.reload(); b.focus(); }, true);
  if (window.GAST) return;      // zu Gast bei jemandem, siehe mit.js
  $('ps5').onclick = () => PS5()
  const gl = document.createElement('canvas').getContext('webgl2'); if (!gl || typeof DecompressionStream === 'undefined') { stand('This browser is too old for Sumi: ' + (gl ? 'DecompressionStream' : 'WebGL 2') + ' is missing.'); return; } gl.getExtension('WEBGL_lose_context')?.loseContext();

  const summe = Object.values(window.PAKETE).reduce((a, b) => a + b, 0); let da = 0;
  // Jede Datei laeuft fuer sich. Stockt eine Verbindung 15 s oder reisst sie ab, holt ein neuer Versuch den Rest: Was schon da ist, wird uebersprungen.
  // Cloudflare nimmt hoechstens 25 MiB je Datei, das Spielpaket kommt deshalb in Stuecken
  const hole = async (...namen) => new Response(new Blob((await Promise.all(namen.map(rohdatei))).flat()).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer();
  const rohdatei = async n => {
    const teile = []; let hat = 0;
    for (let v = 0; ; v++) { const ab = new AbortController(); let uhr; const wach = () => { clearTimeout(uhr); uhr = setTimeout(() => ab.abort(), 15000); }; try {
      wach(); const r = await fetch(n, { signal: ab.signal, cache: v ? 'no-store' : 'default' }); if (!r.ok) throw new Error(n + ' ' + r.status); const l = r.body.getReader(); let weg = hat;
      for (;;) { let { done, value } = await l.read(); if (done) break; wach(); const s = Math.min(weg, value.length); weg -= s; if (s) value = value.subarray(s); if (!value.length) continue; hat += value.length; da += value.length; teile.push(value); balken(Math.min(da / summe, 1) * .75); stand(`Loading ${(da / 1e6).toFixed(0)} of ${(summe / 1e6).toFixed(0)} MB`); }
      clearTimeout(uhr); break; } catch (f) { clearTimeout(uhr); if (v > 3) throw f; console.warn('neuer Versuch', n, hat, f.message); await new Promise(r => setTimeout(r, 800 * (v + 1))); } }
    return teile;
  };
  // Windows uebersetzt Shader langsam und Godot wartet auf jeden einzeln. Hier alle auf einmal, Godot findet sie dann im Zwischenspeicher des Browsers.
  const vorlauf = async () => {
    if (suche.has('ohneshader')) return;
    try {
      const { e: erw, z, p } = JSON.parse(new TextDecoder().decode(await hole('shader.bin'))), g = document.createElement('canvas').getContext('webgl2', { alpha: false, antialias: false }); for (const e of g.getSupportedExtensions()) if (erw.includes(e)) g.getExtension(e);      // genau Godots Auswahl, sie gehoert zum Schluessel des Zwischenspeichers
      const K = g.getExtension('KHR_parallel_shader_compile'); if (!K) { window.GEDULD = '. Firefox may stop for up to 20 seconds here, once.'; return; }      // Firefox: vorab uebersetzen hielte dort die Seite nur noch laenger an
      const l = p.map(({ q, a, t }) => { const o = g.createProgram(); q.forEach((s, i) => { const h = g.createShader(i ? g.FRAGMENT_SHADER : g.VERTEX_SHADER); g.shaderSource(h, s.map(n => z[n]).join('\n')); g.compileShader(h); g.attachShader(o, h); }); for (const [i, n] of a) g.bindAttribLocation(o, i, n); if (t) g.transformFeedbackVaryings(o, t[0], t[1]); g.linkProgram(o); return o; });
      const t0 = performance.now(); for (let n = 0; n < l.length && performance.now() - t0 < 60000;) { await new Promise(r => setTimeout(r, 50)); n = l.filter(o => g.getProgramParameter(o, K.COMPLETION_STATUS_KHR)).length; if (da >= summe) { stand('Grinding the ink'); balken(.75 + .15 * n / l.length); } }
      zeit('shader'); g.halt = l; return g;
    } catch (e) { console.warn('Shader-Vorlauf uebersprungen', e); }
  };
  const lade = async () => {
    $('los').hidden = true; const vor = vorlauf(), [wasm, pck, daten] = await Promise.all([hole('index.wasm.gz.bin'), hole(...Object.keys(window.PAKETE).filter(n => n.startsWith('pck')).map(n => `index.${n}.bin`)), hole('daten.bin')]); zeit('geladen'); stand('Grinding the ink'); window.VORLAUF = await vor; stand('Grinding the ink' + (window.GEDULD || ''));      // festhalten, sonst raeumt der Browser die Programme weg
    // Godot fragt nach index.wasm: aus dem Speicher antworten
    const echt = window.fetch; window.fetch = (u, o) => String(u && u.url || u).split('?')[0].endsWith('index.wasm') ? Promise.resolve(new Response(wasm, { headers: { 'Content-Type': 'application/wasm' } })) : echt(u, o); await new Promise(r => setTimeout(r, 50));
    const args = ['--main-pack', 'index.pck', '--', 'web', ...(suche.get('args') || '').split(',').filter(Boolean)];
    const m = new Engine(Object.assign({}, GODOT_CONFIG, { args, mainPack: 'index.pck', canvas: $('canvas'), focusCanvas: false }));
    await m.init('index'); zeit('wasm'); m.copyToFS('index.pck', pck); entpacken(daten, (n, d) => m.copyToFS('/' + n, d)); zeit('entpackt'); balken(.93); await new Promise(r => setTimeout(r, 50));
    await m.start({ args }); zeit('gestartet'); while (!window.LAEUFT) await new Promise(r => setTimeout(r, 50)); zeit('laeuft'); balken(1); $('lade').hidden = true;
    const los = $('los'), voll = $('voll'); los.hidden = false; voll.hidden = !document.fullscreenEnabled; los.focus();
    los.onclick = voll.onclick = e => { $('start').classList.add('weg'); $('start').inert = true; $('canvas').focus(); if (e.currentTarget === voll) vollbild(true); window.DRIN = true;
      // Ein Controller gilt dem Browser nicht immer als Bedienung. Bleibt der Ton gesperrt, sagt die Seite, was hilft
      setTimeout(() => { if (!toene.some(t => t.state === 'suspended')) return; SAGE('Click once or press a key to turn on the sound.', 9000); const an = () => { for (const t of toene) if (t.state === 'suspended') t.resume(); }; for (const n of ['pointerdown', 'keydown']) addEventListener(n, an, { capture: true, once: true }); }, 900); };
    // Kreuz oder Options startet das Spiel. Erst loslassen lassen, falls die Taste beim Laden schon gedrueckt war
    let frei = false; const lausche = () => { if (window.DRIN) return; const an = PADS().some(p => p && p.connected && p.mapping === 'standard' && (p.buttons[0]?.pressed || p.buttons[9]?.pressed)); if (!an) frei = true; else if (frei) return los.click(); requestAnimationFrame(lausche); }; lausche();
  };
  const start = () => lade().catch(e => { console.error(e); stand('Loading failed: ' + (e && e.message || e)); });
  if (finger) { stand(`${Math.round(summe / 1e6)} MB. You can play with your fingers, a controller works too.`); const b = $('los'); b.firstElementChild.textContent = 'Load'; b.hidden = false; b.onclick = () => { b.firstElementChild.textContent = 'Play'; start(); }; } else start();
})();
