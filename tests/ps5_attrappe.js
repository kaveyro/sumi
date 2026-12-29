// Ein DualSense, wie Steam ihn ueber Bluetooth hinterlaesst: nur Bericht 0x31. TASTE(byte, wert) legt Bytes fest, wie sie das echte Geraet sendet
(() => { const d = new EventTarget(); Object.assign(d, { vendorId: 0x054c, productId: 0x0ce6, opened: false, open: async () => { d.opened = true; } }); const b = new Uint8Array(77); b.set([0xc1, 0x83, 0x7e, 0x7e, 0x80, 0, 0, 1, 8]); window.TASTE = (i, v) => { b[i] = v; };
  setInterval(() => { if (!d.opened) return; const e = new Event('inputreport'); e.reportId = 0x31; e.data = new DataView(b.buffer.slice(0)); d.dispatchEvent(e); }, 8);
  const hid = new EventTarget(); hid.getDevices = async () => window.SCHONERLAUBT ? [d] : []; hid.requestDevice = async () => [d]; Object.defineProperty(navigator, 'hid', { value: hid }); })();
