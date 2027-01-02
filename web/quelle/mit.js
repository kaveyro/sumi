// Zu zweit ueber das Netz. Das Spiel laeuft nur beim Gastgeber. Der Gast sieht dessen Bild und Ton und schickt Stick und Knoepfe zurueck, direkt von Browser zu Browser (WebRTC).
// Ohne eigenen Dienst: Der Gastgeber schickt einen Link, der Gast einen Code zurueck. Danach laeuft nichts mehr ueber Dritte, nur ein STUN-Server sagt beiden vorher ihre Adresse.
// Der Gast laedt das Spiel gar nicht erst: window.GAST haelt start.js an. Was Godot davon sieht, steht in scripts/koop.gd (MIT.lies)
(() => {
  const STUN = [{ urls: 'stun:stun.cloudflare.com:3478' }], warte = ms => new Promise(r => setTimeout(r, ms));
  const M = window.MIT = { stand: 0, rtt: 0 };      // 0 nichts, 1 wartet auf den Gast, 2 verbunden
  // ---- Ton mitschneiden: merken, was Godot an den Lautsprecher haengt
  const verbinde = AudioNode.prototype.connect, am = []; AudioNode.prototype.connect = function (z, ...r) { if (z === this.context.destination && !am.includes(this)) am.push(this); return verbinde.call(this, z, ...r); };
  const tonspur = () => { const k = am[0]?.context; if (!k) return []; const d = k.createMediaStreamDestination(); for (const n of am) if (n.context === k) verbinde.call(n, d); return d.stream.getAudioTracks(); };
  // ---- Ein Verbindungsangebot als kurzer Text
  const strom = async (b, s) => new Uint8Array(await new Response(new Blob([b]).stream().pipeThrough(s)).arrayBuffer());
  M.packe = async d => btoa(String.fromCharCode(...await strom(new TextEncoder().encode((d.type === 'offer' ? 'o' : 'a') + d.sdp), new CompressionStream('deflate-raw')))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  M.entpacke = async s => { s = s.trim().replace(/^.*#mit=/s, '').replace(/\s+/g, '').replace(/-/g, '+').replace(/_/g, '/'); const t = new TextDecoder().decode(await strom(Uint8Array.from(atob(s), c => c.charCodeAt(0)), new DecompressionStream('deflate-raw'))); if (!/^[oa]v=0/.test(t)) throw new Error('kein Code'); return { type: t[0] === 'o' ? 'offer' : 'answer', sdp: t.slice(1) }; };
  const fertig = pc => new Promise(r => { if (pc.iceGatheringState === 'complete') return r(); const ab = setTimeout(r, 4000); pc.addEventListener('icegatheringstatechange', () => { if (pc.iceGatheringState === 'complete') { clearTimeout(ab); r(); } }); });
  // Chrome tastet sich sonst von 300 kbit/s hoch und schickt so lange ein winziges Bild
  const flott = d => ({ type: d.type, sdp: d.sdp.replace(/(a=rtpmap:(\d+) (?:H264|VP8|VP9|AV1)\/90000\r\n)/g, (m, z, n) => d.sdp.includes(`a=fmtp:${n} `) ? z : z + `a=fmtp:${n} x-google-start-bitrate=9000;x-google-min-bitrate=2000\r\n`).replace(/(a=fmtp:\d+ (?!x-google|apt=)[^\r]*(?:profile-level-id|profile-id|level-idx)[^\r]*)/g, '$1;x-google-start-bitrate=9000;x-google-min-bitrate=2000') });
  const neu = () => new RTCPeerConnection({ iceServers: STUN });
  // ---- Kasten auf der Seite
  const el = (n, p = {}, ...k) => { const e = Object.assign(document.createElement(n), p); e.append(...k); return e; };
  const stil = el('style', { textContent: '#mit{position:fixed;inset:0;display:grid;place-items:center;background:#080808b8;z-index:8;padding:1rem}#mit>div{background:#f5f4f1;color:#080808;box-shadow:0 0 0 4px #080808,0 0 0 8px #f5f4f1;padding:1.6rem 1.8rem;width:min(44rem,100%);display:grid;gap:.9rem;justify-items:start}#mit h2{font:400 1.7rem/1.1 "Archivo Black",Impact,sans-serif;margin:0;text-transform:uppercase}#mit textarea{width:100%;height:4.6rem;font:500 .85rem/1.35 ui-monospace,Consolas,monospace;resize:none;border:3px solid #080808;background:#fff;color:#080808;padding:.5rem;word-break:break-all}#mit textarea:focus{outline:4px solid #cc0408}#mit button{font-size:1.15rem}#mit .r{display:flex;gap:1.4rem;flex-wrap:wrap}#mit [role=status]{font-weight:700;min-height:1.45em}#bild{position:fixed;inset:0;width:100%;height:100%;object-fit:contain;background:#080808;z-index:5;cursor:none}' }); document.head.append(stil);
  const knopf = (t, f) => { const b = el('button', { className: 'kasten', type: 'button', onclick: f }); b.append(el('span', { textContent: t })); return b; };
  let kasten; const zu = () => { kasten?.remove(); kasten = null; }, auf = (...k) => { zu(); kasten = el('div', { id: 'mit' }, el('div', { role: 'dialog' }, ...k)); for (const n of ['keydown', 'keyup', 'pointerdown', 'mousedown']) kasten.addEventListener(n, e => { if (e.key === 'Escape' && n === 'keydown') abbruch(); e.stopPropagation(); }); document.body.append(kasten); };
  const kopiere = async (t, b) => { try { await navigator.clipboard.writeText(t); } catch { const f = kasten?.querySelector('textarea[readonly]'); f?.select(); document.execCommand('copy'); } b.firstElementChild.textContent = 'Copied'; await warte(1600); b.firstElementChild.textContent = 'Copy'; };
  const feld = (w, label, nur) => { const f = el('textarea', { value: w, readOnly: !!nur, spellcheck: false, ariaLabel: label }); if (nur) f.onclick = () => f.select(); return f; };
  // ---- Gastgeber
  let pc, tk; const ende = () => { const p = pc; pc = null; tk = null; M.stand = 0; M.daten = null; p?.close(); }; const abbruch = () => { zu(); if (M.stand === 1) ende(); document.getElementById('canvas').focus(); };
  M.trenne = ende;
  M.lade = async () => {
    if (M.stand === 2) return; ende(); M.stand = 1; const p = pc = neu(), c = document.getElementById('canvas'), s = c.captureStream(60), v = s.getVideoTracks()[0]; v.contentHint = 'motion'; for (const t of tonspur()) s.addTrack(t);
    for (const t of s.getTracks()) { const x = p.addTransceiver(t, { direction: 'sendonly', streams: [s] }); if (t.kind === 'video') { const C = RTCRtpSender.getCapabilities('video')?.codecs || [], h = C.filter(k => /H264/i.test(k.mimeType) && /packetization-mode=1/.test(k.sdpFmtpLine) && /42e01f|42001f|4d001f/i.test(k.sdpFmtpLine)).slice(0, 2); try { x.setCodecPreferences([...h, ...C.filter(k => /VP8|rtx/i.test(k.mimeType))]); } catch {} } }
    tk = p.createDataChannel('tasten', { ordered: false, maxRetransmits: 0 }); tk.onmessage = e => { const d = JSON.parse(e.data); if (!M.daten || d.n > M.daten.n || d.n < M.daten.n - 600) M.daten = d; };
    p.onconnectionstatechange = () => { if (p !== pc) return; if (p.connectionState === 'connected') { M.stand = 2; zu(); c.focus(); for (const x of p.getSenders()) if (x.track?.kind === 'video') { const q = x.getParameters(); if (!q.encodings?.length) continue; q.degradationPreference = 'maintain-framerate'; Object.assign(q.encodings[0], { maxBitrate: 14e6, maxFramerate: 60, scaleResolutionDownBy: Math.max(1, c.height / 900), priority: 'high', networkPriority: 'high' }); x.setParameters(q).catch(() => {}); } } else if (['failed', 'closed'].includes(p.connectionState)) ende(); else if (p.connectionState === 'disconnected') setTimeout(() => { if (p === pc && p.connectionState === 'disconnected') ende(); }, 5000); };
    const sage = el('p', { role: 'status' }), link = feld('...', 'Link', true), antwort = feld('', 'Code'), k1 = knopf('Copy', () => kopiere(link.value, k1)), k2 = knopf('Connect', async () => { try { const d = await M.entpacke(antwort.value); if (d.type !== 'answer') throw 0; sage.textContent = 'Connecting'; await p.setRemoteDescription(flott(d)); await warte(15000); if (M.stand !== 2 && p === pc) sage.textContent = 'No connection. Some networks do not allow it. Another network often helps, such as a phone hotspot.'; } catch { sage.textContent = 'That is not a code from your friend. Copy all of it and try again.'; } });
    auf(el('h2', { textContent: 'Play together' }), el('p', { textContent: '1. Send this link to your friend. Keep this window open.' }), link, k1, el('p', { textContent: '2. Your friend sends a code back. Paste it here.' }), antwort, el('div', { className: 'r' }, k2, knopf('Cancel', abbruch)), sage);
    await p.setLocalDescription(await p.createOffer()); await fertig(p); if (p !== pc) return; link.value = `${location.origin}${location.pathname}#mit=${await M.packe(p.localDescription)}`; M.link = link.value; M.nimm = async s => p.setRemoteDescription(flott(await M.entpacke(s)));
    M.pc = p;
  };
  // Fuer Godot, jedes Bild: Stand|Verzug in Sekunden|4 Achsen|2 Abzuege|gehaltene Knoepfe|wie oft jeder Knopf gedrueckt wurde
  M.lies = () => { const d = M.daten; return M.stand === 2 && d ? `2|${M.rtt}|${d.a.join('|')}|${d.h}|${d.z.join(',')}` : `${M.stand}`; };
  setInterval(async () => { if (M.stand !== 2 || !pc) return; (await pc.getStats()).forEach(s => { if (s.type === 'candidate-pair' && s.nominated && s.currentRoundTripTime !== undefined) M.rtt = s.currentRoundTripTime; }); }, 1000);

  // ---- Gast
  if (!location.hash.startsWith('#mit=')) return; window.GAST = true; const hash = location.hash; history.replaceState(null, '', location.pathname);
  const TASTEN = { Space: 0, ShiftLeft: 0, KeyK: 0, KeyJ: 2, KeyE: 3, KeyL: 3, KeyI: 4, ControlLeft: 4, KeyQ: 6, KeyR: 12 }, MAUS = { 0: 2, 2: 4, 1: 3 }, unten = new Set(), h = new Set(), z = Array(17).fill(0);
  const gast = async () => {
    const p = pc = neu(), bild = el('video', { id: 'bild', autoplay: true, playsInline: true }); let da = 0;
    p.ontrack = e => { bild.srcObject = e.streams[0]; try { e.receiver.jitterBufferTarget = 0; } catch {} if ('playoutDelayHint' in e.receiver) e.receiver.playoutDelayHint = 0; };
    const schluss = () => { if (M.stand !== 2) return; M.stand = 0; p.close(); bild.remove(); auf(el('h2', { textContent: 'The connection is gone' }), el('p', { textContent: 'Ask your friend for a new link.' }), knopf('Play alone', () => location.reload())); };
    p.ondatachannel = e => { tk = e.channel; tk.onclose = schluss; }; const sage = el('p', { role: 'status' });
    p.onconnectionstatechange = () => { if (p.connectionState === 'connected') { M.stand = 2; zu(); document.body.append(bild); bild.play().catch(() => {}); document.getElementById('start').hidden = true; if (!da++) spiele(bild); } else if (['failed', 'closed'].includes(p.connectionState)) schluss(); else if (p.connectionState === 'disconnected') setTimeout(() => { if (p.connectionState === 'disconnected') schluss(); }, 6000); };
    await p.setRemoteDescription(await M.entpacke(hash)); await p.setLocalDescription(await p.createAnswer()); await fertig(p); const code = feld(await M.packe(p.localDescription), 'Code', true), k = knopf('Copy', () => kopiere(code.value, k)); M.code = code.value;
    auf(el('h2', { textContent: 'You are the shadow' }), el('p', { textContent: 'Send this code back to your friend. The game starts as soon as they have pasted it.' }), code, k, sage);
  };
  const spiele = bild => {
    let n = 0, zuletzt = ''; const an = (k, ja) => { if (ja && !h.has(k)) { h.add(k); z[k] = (z[k] + 1) % 1000; } else if (!ja) h.delete(k); }, schicke = () => {
      let a = [0, 0, 0, 0, 0, 0], m = 0; for (const t of unten) { if (t === 'KeyA' || t === 'ArrowLeft') a[0]--; if (t === 'KeyD' || t === 'ArrowRight') a[0]++; if (t === 'KeyW' || t === 'ArrowUp') a[1]--; if (t === 'KeyS' || t === 'ArrowDown') a[1]++; }
      const L = window.PADS ? PADS() : [], neu_ = L.find(x => x && x.connected && (x.buttons.some(b => b.pressed) || x.axes.some(w => Math.abs(w) > .25))); if (neu_) M.pad = neu_; else if (M.pad) M.pad = L.find(x => x && x.index === M.pad.index) || null;
      if (M.pad) { const P = M.pad; M.pad.buttons.forEach((b, i) => { if (i > 16) return; const q = i + 100; if (b.pressed && !h.has(q)) { h.add(q); z[i] = (z[i] + 1) % 1000; } else if (!b.pressed) h.delete(q); }); for (let i = 0; i < 4; i++) if (Math.abs(P.axes[i] || 0) > Math.abs(a[i])) a[i] = P.axes[i]; a[4] = P.buttons[6]?.value || 0; a[5] = P.buttons[7]?.value || 0; }
      if (h.has(6)) a[4] = 1; for (const k of h) m |= 1 << (k % 100); const d = { n: n++, a: a.map(w => +w.toFixed(2)), h: m, z }; if (tk?.readyState === 'open') tk.send(JSON.stringify(d)); };
    const t = (e, ja) => { if (e.code === 'F11') return; e.preventDefault(); if (e.repeat) return; if (ja) unten.add(e.code); else unten.delete(e.code); if (e.code in TASTEN) an(TASTEN[e.code], ja); schicke(); };
    addEventListener('keydown', e => t(e, true)); addEventListener('keyup', e => t(e, false)); addEventListener('blur', () => { unten.clear(); h.clear(); schicke(); }); bild.onmousedown = bild.onmouseup = e => { if (e.button in MAUS) { an(MAUS[e.button], e.type === 'mousedown'); schicke(); } }; addEventListener('contextmenu', e => e.preventDefault());
    setInterval(schicke, 16); window.SAGE?.('WASD, mouse and E, or a controller. F11 is fullscreen.', 7000);
  };
  const B = document.getElementById('start'); B.querySelector('div').hidden = true;
  auf(el('h2', { textContent: 'You are invited' }), el('p', { textContent: 'Your friend plays the ninja, you play the shadow. There is nothing to download. Best with a controller and a cable connection.' }), knopf('Join', () => gast().catch(e => { console.warn('mit', e); auf(el('h2', { textContent: 'This link does not work' }), el('p', { textContent: 'Ask your friend for a new link.' }), knopf('Play alone', () => location.reload())); })));
})();
