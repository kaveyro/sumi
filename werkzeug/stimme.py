# Stimmen ohne Worte: Kehle und Mundraum gerechnet, keine Aufnahmen.   python werkzeug/stimme.py   -> klang/st_ART_WAS.wav
# WAS: a0 a1 Anstrengung beim Schlag, w getroffen, r Ruf (wie im Kabuki), t Fall, m0 bis m3 Silben fuer Gespraeche
import numpy as np, wave, os
O = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "klang"); SR = 22050; TAU = 2 * np.pi; Z = np.random.default_rng(11)
V = {"a": (760, 1250, 2600, 3500), "o": (480, 850, 2500, 3400), "u": (330, 750, 2350, 3300), "e": (480, 1850, 2550, 3500), "i": (300, 2200, 2950, 3600), "h": (560, 1450, 2500, 3500), "m": (260, 1050, 2200, 3200)}
#        Grundton, Mundraum, Hauch, Rauheit, Besonderes
ART = {"tief": (84, .86, .12, .5, ""), "glocke": (72, .8, .15, .25, "metall"), "frau": (218, 1.15, .22, .08, ""), "hauch": (150, 1.02, .95, .1, "hauch"), "alt": (112, .98, .34, .75, ""), "maske": (124, .95, .15, .2, "maske"), "mann": (132, 1., .16, .25, ""), "kind": (335, 1.33, .2, .05, "")}
B = np.array([90, 110, 160, 220])
def kurve(P, n): x = np.linspace(0, 1, n); return np.interp(x, [p[0] for p in P], [p[1] for p in P])
def glatt(x, w): k = np.hanning(max(3, int(w * SR))); k /= k.sum(); return np.convolve(np.pad(x, len(k), mode="edge"), k, "same")[len(k):-len(k)]
# mund: [(Zeit 0..1, Selbstlaut)], ton: Faktor auf den Grundton, kraft: Huelle, hauch: Zuschlag
def laut(art, d, mund, ton, kraft, hauch=((0, 1), (1, 1))):
    f0, gr, ha, rau, extra = ART[art]; n = int(d * SR); F = np.array([glatt(kurve([(t, V[v][i]) for t, v in mund], n), .03) for i in range(4)]) * gr; g = glatt(kurve(kraft, n), .012); zt = np.arange(n) / SR
    zit = np.cumsum(Z.standard_normal(n)) ; zit -= np.linspace(zit[0], zit[-1], n); zit = glatt(zit, .02); zit /= np.abs(zit).max() + 1e-9
    f = f0 * glatt(kurve(ton, n), .02) * (1 + .012 * zit * (1 + 3 * rau)); ph = np.cumsum(f) / SR; x = np.zeros(n); hm = int(min(9500, SR * .46) / f.min())
    for h in range(1, hm + 1):
        fh = f * h; a = sum(w / (1 + ((fh - F[i]) / (B[i] * (1 + .25 * gr))) ** 2) for i, w in enumerate((1., .62, .34, .2))) + .012; x += np.sin(TAU * h * ph + h * h * .13) * a * h ** -.72 * (fh < SR * .46)
    if rau: x *= 1 - rau * .55 * (.5 + .5 * np.sin(np.pi * 2 * ph / 2 + 1.5 * zit)) ** 2
    r = Z.standard_normal(n); S = np.fft.rfft(r); q = np.fft.rfftfreq(n, 1 / SR); m = F.mean(1); huelle = sum(w / (1 + ((q - m[i]) / (B[i] * 3.2)) ** 2) for i, w in enumerate((.5, .8, .8, .6))) * (q > 180); r = np.fft.irfft(S * huelle, n); r /= r.std() + 1e-9; x /= x.std() + 1e-9
    if extra == "hauch": x = x * .22 + r * .9
    else: x = x * (1 - ha * .5) + r * ha * glatt(kurve(hauch, n), .02) * .8
    x *= g
    if extra == "metall": e = np.zeros(n + int(.5 * SR)); e[:n] = x; te = np.arange(int(.5 * SR)) / SR; ir = sum(a * np.sin(TAU * p * te) * np.exp(-te * k) for p, a, k in ((131, 1, 7), (247, .7, 9), (351, .5, 11), (662, .3, 14))); N = len(e) + len(ir); y = np.fft.irfft(np.fft.rfft(e, N) * np.fft.rfft(ir, N), N)[:len(e)]; x = e / (e.std() + 1e-9) * .6 + y / (y.std() + 1e-9) * .5
    if extra == "maske": S = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / SR); S *= 1 / (1 + (q / 1900) ** 4) * (1 + 1.6 * np.exp(-((q - 620) / 160) ** 2)); y = np.fft.irfft(S, len(x)); z = np.interp(np.arange(len(y)) * .965, np.arange(len(y)), y); x = y + .6 * z
    k = int(.006 * SR); x[:k] *= np.linspace(0, 1, k); e = int(.03 * SR); x[-e:] *= np.linspace(1, 0, e) ** 2
    # kurzer Raum, damit niemand im Ohr steht
    w = int(.22 * SR); ir = Z.standard_normal(w) * np.exp(-np.arange(w) / SR * 26); ir /= np.sqrt((ir ** 2).sum()); N = len(x) + w; y = np.zeros(N); y[:len(x)] = x; return y + .2 * np.fft.irfft(np.fft.rfft(x, N) * np.fft.rfft(ir, N), N)
def schreib(n, x, spitze):
    x = x - x.mean(); x = np.tanh(x / np.abs(x).max() * 1.5) / np.tanh(1.5) * spitze
    with wave.open(os.path.join(O, n + ".wav"), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())
STOSS = ((0, 0), (.06, 1), (.4, .7), (1, 0)); WEICH = ((0, 0), (.2, 1), (.6, .8), (1, 0))
for A in ART:
    la = 1.25 if A in ("tief", "glocke") else .85 if A == "kind" else 1.
    schreib(f"st_{A}_a0", laut(A, .3 * la, ((0, "h"), (.25, "a"), (1, "h")), ((0, 1.15), (.2, 1.45), (1, .95)), STOSS, ((0, 3), (.2, 1), (1, 2.4))), .8)
    schreib(f"st_{A}_a1", laut(A, .24 * la, ((0, "h"), (.3, "o"), (1, "u")), ((0, 1.35), (.25, 1.3), (1, .82)), STOSS, ((0, 2.6), (.3, 1), (1, 1.5))), .8)
    schreib(f"st_{A}_w", laut(A, .34 * la, ((0, "u"), (.3, "a"), (1, "u")), ((0, 1.1), (.15, 1.6), (1, .8)), ((0, 0), (.04, 1), (.35, .55), (.6, .6), (1, 0)), ((0, 1), (.6, 1.6), (1, 3))), .8)
    schreib(f"st_{A}_r", laut(A, .95 * la, ((0, "i"), (.16, "i"), (.3, "o"), (.8, "o"), (1, "u")), ((0, .9), (.18, 1.), (.32, 1.35), (.7, 1.6), (.86, 1.5), (1, 1.15)), ((0, 0), (.06, .55), (.2, .5), (.34, 1), (.75, .9), (1, 0))), .85)
    schreib(f"st_{A}_t", laut(A, 1. * la, ((0, "a"), (.35, "o"), (1, "h")), ((0, 1.3), (.15, 1.35), (.6, .85), (1, .6)), ((0, 0), (.05, 1), (.4, .55), (1, 0)), ((0, 1), (.5, 2), (1, 4))), .75)
    for i, (k, v, e, t) in enumerate((("m", "a", "o", 1.), ("h", "o", "u", .94), ("m", "e", "a", 1.1), ("h", "i", "e", 1.16))): schreib(f"st_{A}_m{i}", laut(A, (.17 + .02 * i) * la ** .5, ((0, k), (.3, v), (1, e)), ((0, t), (.4, t * 1.06), (1, t * .95)), WEICH), .6)
print(len([f for f in os.listdir(O) if f.startswith("st_") and f.endswith(".wav")]), "Stimmen,", sum(os.path.getsize(os.path.join(O, f)) for f in os.listdir(O) if f.startswith("st_") and f.endswith(".wav")) // 1024, "kB")
