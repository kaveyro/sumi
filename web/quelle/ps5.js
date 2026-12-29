// PS5 controllers over Bluetooth: as soon as Steam (or another program) has switched them to their extended report 0x31, browsers see no button any more.
// Chrome and Edge let the page read the controller itself (WebHID, the player allows it once). It then appears as an ordinary gamepad in slot 8 and up, and Godot notices nothing.
(() => {
  const real = navigator.getGamepads ? navigator.getGamepads.bind(navigator) : () => [], FIRST = 8, slots = [], known = new Map();
  const filters = [0x0ce6, 0x0df2].map(productId => ({ vendorId: 0x054c, productId, usagePage: 1, usage: 5 }));
  const all = window.PADS = () => { const l = Array.from(real() || []); if (!slots.some(Boolean)) return l; while (l.length < FIRST) l.push(null); return l.slice(0, FIRST).concat(slots.map(p => p || null)); };
  // While the start page is up, the page reads the controller itself. The game gets it after Play, once the button that pressed Play is released.
  let mine = true; const down = () => all().some(p => p && p.connected && p.buttons.some(b => b.pressed)); navigator.getGamepads = () => { if (mine && window.DRIN && !down()) mine = false; return mine ? [] : all(); };
  const tell = (n, p) => { const e = new Event(n); e.gamepad = p; dispatchEvent(e); };
  const state = () => { const b = document.getElementById('ps5'); if (b) b.firstElementChild.textContent = slots.some(Boolean) ? 'PS5 controller connected' : 'Connect PS5 controller'; };
  const HAT = [[1, 0, 0, 0], [1, 0, 0, 1], [0, 0, 0, 1], [0, 1, 0, 1], [0, 1, 0, 0], [0, 1, 1, 0], [0, 0, 1, 0], [1, 0, 1, 0]];      // up, down, left, right
  const off = d => { const p = known.get(d); if (p) { p.connected = false; slots[p.index - FIRST] = null; tell('gamepaddisconnected', p); } known.set(d, null); state(); };
  const report = d => e => {
    if (e.reportId !== 0x31 || e.data.byteLength < 11) { if (known.get(d)) off(d); return; }      // the simple report: the browser manages by itself
    const v = i => e.data.getUint8(i); let p = known.get(d);
    if (!p) { let i = slots.findIndex(x => !x); if (i < 0) i = slots.length; if (i > 7) return; p = slots[i] = { id: 'DualSense (WebHID)', index: FIRST + i, connected: true, mapping: 'standard', timestamp: 0, axes: [0, 0, 0, 0], buttons: [] }; known.set(d, p); }
    const a = v(8), b = v(9), c = v(10), h = HAT[a & 15] || [0, 0, 0, 0];
    p.axes = [1, 2, 3, 4].map(i => Math.max(-1, Math.min(1, (v(i) - 127.5) / 127.5)));
    p.buttons = [a & 32, a & 64, a & 16, a & 128, b & 1, b & 2, v(5) / 255, v(6) / 255, b & 16, b & 32, b & 64, b & 128, ...h, c & 1].map((x, i) => { const value = i === 6 || i === 7 ? x : x ? 1 : 0; return { value, pressed: value > .1, touched: value > 0 }; });
    p.timestamp = e.timeStamp || performance.now(); if (!p.told) { p.told = true; tell('gamepadconnected', p); state(); }
  };
  const use = async d => { if (known.has(d) || !filters.some(f => f.vendorId === d.vendorId && f.productId === d.productId)) return; known.set(d, null); try { if (!d.opened) await d.open(); d.addEventListener('inputreport', report(d)); } catch (e) { known.delete(d); throw e; } };
  const box = document.createElement('div'); box.setAttribute('role', 'status'); box.hidden = true; box.style.cssText = 'position:fixed;left:50%;top:24px;transform:translateX(-50%);max-width:min(760px,92vw);padding:18px 26px;background:#f4f3f0;color:#080808;box-shadow:0 0 0 4px #080808;text-align:center;text-wrap:balance;z-index:9;cursor:pointer'; box.onclick = () => { box.hidden = true; }; document.body.append(box); let gone;
  const say = window.SAGE = (s, ms) => { box.textContent = s; box.hidden = false; clearTimeout(gone); gone = setTimeout(() => { box.hidden = true; }, ms); };
  const help = () => 'Ways that always work: a USB cable. Or quit Steam completely, switch the controller off (hold the PS button for 10 seconds) and on again.';
  window.PS5 = async () => {      // needs a click
    if (!navigator.hid) return say('This browser cannot read a PS5 controller over Bluetooth while Steam is running. Chrome and Edge can. ' + help(), 20000);
    try {
      const l = await navigator.hid.requestDevice({ filters }); if (!l.length) return say('No controller chosen. If the list was empty, press the PS button and try again. ' + help(), 14000);
      for (const d of l) await use(d);
      await new Promise(r => setTimeout(r, 700)); say(slots.some(Boolean) || all().some(Boolean) ? 'Connected! ' + (window.DRIN ? 'Your PS5 controller works now.' : 'Press ✕ to play.') : 'Allowed. Press any button on the controller.', 7000);
    } catch (e) { console.warn('ps5', e); say('The controller could not be opened. ' + help(), 14000); }
  };
  if (navigator.hid) { navigator.hid.addEventListener('disconnect', e => { off(e.device); known.delete(e.device); }); navigator.hid.addEventListener('connect', e => use(e.device).catch(() => {})); navigator.hid.getDevices().then(l => l.forEach(d => use(d).catch(() => {}))).catch(() => {}); }      // allowed earlier
})();
