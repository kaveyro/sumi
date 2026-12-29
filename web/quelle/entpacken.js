// Gegenstueck zu web/packen.py: macht aus daten.bin (schon entgzippt) wieder die .bin-Dateien des Spiels.
function entpacken(puffer, schreib) {
  const u8 = new Uint8Array(puffer), kl = new DataView(puffer).getUint32(0, true), liste = JSON.parse(new TextDecoder().decode(u8.subarray(4, 4 + kl))); let o = 4 + kl;
  for (const e of liste) {
    if (e.r) { schreib(e.n, u8.slice(o, o + e.r)); o += e.r; continue; }
    const kopf = Uint8Array.from(e.k, c => c.charCodeAt(0)), leib = new ArrayBuffer(e.l);
    for (const f of e.f) {
      if (f.n === 'idx') { const z = new Int32Array(leib, f.o, f.z), n = f.z; let q = 0; for (let i = 0; i < n; i++) { const d = u8[o + i] | u8[o + n + i] << 8 | u8[o + 2 * n + i] << 16; q += d & 1 ? -(d + 1 >> 1) : d >> 1; z[i] = q; } o += n * 3; continue; }
      const c = f.s.length, n = f.z / c, z = f.a === 'f' ? new Float32Array(leib, f.o, f.z) : new Int32Array(leib, f.o, f.z);
      for (let s = 0; s < c; s++) { const [lo, st, nb] = f.s[s]; if (!nb) { for (let i = 0; i < n; i++) z[i * c + s] = lo; continue; } const m = nb === 1 ? 255 : 65535; let q = 0; for (let i = 0; i < n; i++) { q = (q + (nb === 1 ? u8[o + i] : u8[o + i] | u8[o + n + i] << 8)) & m; z[i * c + s] = lo + q * st; } o += nb * n; }
    }
    const aus = new Uint8Array(kopf.length + e.l); aus.set(kopf); aus.set(new Uint8Array(leib), kopf.length); schreib(e.n, aus);
  }
}
if (typeof module !== 'undefined') module.exports = entpacken;
