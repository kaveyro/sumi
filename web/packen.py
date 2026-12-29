# Packt alle Modelle fuer den Browser in web/zwischen/daten.bin.gz: python web/packen.py
# Punkte auf 16 Bit, Farben auf 8 Bit, alles als Unterschied zum Vorgaenger und nach Bytes sortiert. web/quelle/entpacken.js baut daraus wieder die .bin-Dateien.
import glob, gzip, json, os, struct, numpy as np
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
BREIT = {"pos": 3, "nrm": 3, "col": 4, "bone": 4, "gew": 4, "teil": 1}
def eins(p):
    b = open(p, "rb").read(); k = struct.unpack("<I", b[:4])[0]; kopf = json.loads(b[4:4 + k]); leib = b[4 + k:]
    if "felder" not in kopf: print(os.path.basename(p), "roh", len(b)); return {"n": "modelle/" + os.path.basename(p), "r": len(b)}, b
    felder, aus, fehler = [], [], 0.
    for n, (o, zahl, art) in kopf["felder"].items():
        x = np.frombuffer(leib, "<f4" if art == "f" else "<i4", zahl, o)
        if n == "idx": d = np.diff(x.astype(np.int64), prepend=0); z = np.where(d < 0, -d * 2 - 1, d * 2).astype(np.uint32); assert z.max(initial=0) < 1 << 24; aus += [(z >> s & 255).astype(np.uint8) for s in (0, 8, 16)]; felder.append({"n": n, "o": o, "z": zahl, "a": "i"}); continue
        c = BREIT[n]; y = x.reshape(-1, c).astype(np.float64); S = []
        for i in range(c):
            v = y[:, i]; lo, hi = (float(v.min()), float(v.max())) if len(v) else (0., 0.)
            if hi - lo < 1e-9: S.append([lo, 0, 0]); continue
            if n in ("bone", "teil"): lo, st, nb = np.floor(lo), 1., 1 if hi - lo < 256 else 2
            elif n == "col": lo, st, nb = min(0., lo), max(1., hi - min(0., lo)) / 255, 1
            elif n == "nrm": lo, st, nb = -1.0, 1 / 511, 2
            else: st, nb = (hi - lo) / 65535, 2
            q = np.clip(np.round((v - lo) / st), 0, 255 if nb == 1 else 65535).astype(np.int64); fehler = max(fehler, float(np.abs(lo + q * st - v).max()) if n == "pos" else 0.)
            d = np.diff(q, prepend=0) & (255 if nb == 1 else 65535); aus += [(d >> s & 255).astype(np.uint8) for s in ((0,) if nb == 1 else (0, 8))]; S.append([float(lo), float(st), nb])
        felder.append({"n": n, "o": o, "z": zahl, "a": art, "s": S})
    r = b"".join(a.tobytes() for a in aus); print(f"{os.path.basename(p):22} {len(b) / 1e6:6.1f} MB -> {len(gzip.compress(r, 6)) / 1e6:5.2f}   Fehler {fehler * 1000:.2f} mm"); return {"n": "modelle/" + os.path.basename(p), "k": b[:4 + k].decode("latin1"), "l": len(leib), "f": felder}, r
if __name__ == "__main__":
    with ThreadPoolExecutor(6) as P: A = list(P.map(eins, sorted(glob.glob("modelle/*.bin"))))
    kopf = json.dumps([a for a, _ in A], separators=(",", ":")).encode(); alles = struct.pack("<I", len(kopf)) + kopf + b"".join(r for _, r in A); os.makedirs("web/zwischen", exist_ok=True)
    with open("web/zwischen/daten.bin", "wb") as f: f.write(gzip.compress(alles, 9, mtime=0))
    print(f"daten.bin {os.path.getsize('web/zwischen/daten.bin') / 1e6:.1f} MB")
