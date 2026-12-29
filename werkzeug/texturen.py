# Tuschespritzer, Pinsel, Rauschen, Papier und Schriftzeichen.   blender -b --factory-startup -P werkzeug/texturen.py
import sys, numpy as np, zlib, struct, os, math
ORT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "texturen"); Z = np.random.default_rng(5); TAU = math.tau
def png(name, a):
    a = (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8); h, w = a.shape[:2]; c = 1 if a.ndim == 2 else a.shape[2]; raw = np.hstack([np.zeros((h, 1), np.uint8), a.reshape(h, -1)]).tobytes(); K = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    open(os.path.join(ORT, name + ".png"), "wb").write(b"\x89PNG\r\n\x1a\n" + K(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, {1: 0, 3: 2, 4: 6}[c], 0, 0, 0)) + K(b"IDAT", zlib.compress(raw, 6)) + K(b"IEND", b"")); print(name, a.shape)
def rausch(h, w, beta, lo=1., sx=1., sy=1.):
    fy = np.fft.fftfreq(h)[:, None] * h * sy; fx = np.fft.rfftfreq(w)[None] * w * sx; f = np.sqrt(fx ** 2 + fy ** 2); g = np.where(f >= lo, 1 / np.maximum(f, 1) ** beta, 0)
    x = np.fft.irfft2(np.fft.rfft2(Z.standard_normal((h, w))) * g, (h, w)); r = np.empty(h * w); r[np.argsort(x.ravel())] = np.linspace(0, 1, h * w); return r.reshape(h, w)      # gleichverteilt
S = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def rauschen():
    n = 512; png("rausch", np.stack([rausch(n, n, 1.9, 2), rausch(n, n, 1.2, 5), rausch(n, n, 1.0, 8, 1, .12), rausch(n, n, .3, 40)], 2))
def papier():
    n = 1024; korn = rausch(n, n, .75, 12); wolke = rausch(n, n, 2.2, 1); f = np.zeros((n, n)); Y, X = np.mgrid[0:n, 0:n]
    for _ in range(420):
        x, y = Z.uniform(0, n, 2); w = Z.uniform(0, TAU); k = Z.normal(0, .02)
        for i in range(int(Z.uniform(20, 90))): f[int(y) % n, int(x) % n] += Z.uniform(.3, 1); x += math.cos(w); y += math.sin(w); w += k
    png("papier", np.stack([korn, wolke, np.clip(f, 0, 1)], 2))
def spritzer():
    n = 512; Y, X = (np.mgrid[0:n, 0:n] - n / 2 + .5) / (n / 2); A = np.zeros((2 * n, 4 * n))
    for s in range(8):
        r = np.hypot(X, Y); w = np.arctan2(Y, X); gerichtet = s >= 4; kern = .2 if not gerichtet else .13; m = 256; t = np.linspace(0, TAU, m + 1)
        k = Z.uniform(0, 1, 64) ** 5; k = np.repeat(k, 4) * np.tile([.15, 1, .6, .1], 64); k = np.append(k, k[0]); g = np.interp(np.arange(m + 1), np.arange(0, m + 1, 32), (lambda q: np.append(q, q[0]))(Z.uniform(.75, 1.25, 8)))
        if gerichtet: k = k * (.25 + 2.0 * np.exp(-((np.minimum(t, TAU - t)) / .75) ** 2)); g = g * (1 + .7 * np.exp(-((np.minimum(t, TAU - t)) / .7) ** 2))
        R = np.interp(w % TAU, t, kern * g + .62 * k); F = np.clip(1.15 - r / np.maximum(R, .01) * .75, 0, 1)
        for i in range(95 if not gerichtet else 120):
            a = Z.uniform(0, TAU) if not gerichtet or i < 25 else Z.normal(0, .42); d = kern * .8 + (Z.uniform(.05, .74) if not gerichtet else Z.uniform(.0, .8)); g0 = .042 * Z.uniform(.12, 1) ** 2 * (1.5 - d) + .004; cx, cy = math.cos(a) * d, math.sin(a) * d; u = (X - cx) * math.cos(a) + (Y - cy) * math.sin(a); v = -(X - cx) * math.sin(a) + (Y - cy) * math.cos(a); st = Z.uniform(1, 3.4)
            u = np.where(u < 0, u / (st * 1.5), u / st * 1.4); F = np.maximum(F, np.clip(1.1 - np.hypot(u, v) / g0 * .6, 0, 1) * (1 - .45 * d))
        F *= S(1., .9, r); ka = rausch(n, n, 1.1, 10); A[(s // 4) * n:(s // 4 + 1) * n, (s % 4) * n:(s % 4 + 1) * n] = np.clip(F + (ka - .5) * .22 * (F > .02), 0, 1)
    png("spritzer", A)
def pinsel():
    h, w = 256, 1024; st = rausch(h, w, .55, 3, 22, 1); gr = rausch(h, w, 1.3, 3, 3, 1); re = np.repeat(np.convolve(Z.uniform(0, 1, h), [.25, .5, .25], "same")[:, None], w, 1); png("pinsel", np.stack([st, gr, re], 2))
def zeichen():
    G = {"一": "10,52 50,48 90,50", "二": "22,28 50,25 76,26|8,78 50,74 92,76", "三": "20,20 50,17 80,18|26,48 74,46|8,82 50,78 92,80", "四": "14,22 16,80|14,22 86,20 82,82|38,24 36,45 24,58|60,22 60,50 76,53|16,75 82,75", "五": "20,16 80,14|48,16 36,84|22,46 72,44 68,84|8,86 50,83 92,85",
         "六": "48,6 55,22|10,36 50,33 90,34|38,48 28,70 12,90|58,48 74,68 88,90", "七": "10,48 88,34|42,10 42,76 50,86 86,83 88,68", "八": "38,22 30,60 8,88|54,16 66,52 92,86", "九": "10,38 66,34 64,74 72,86 90,82 91,66|38,8 36,50 10,90", "十": "8,46 50,43 92,44|50,8 50,94", "百": "12,14 88,12|50,14 42,32|24,34 25,92|24,34 76,32 75,92|26,60 74,59|26,88 74,87",
         "死": "8,14 50,11 92,12|36,14 26,40 10,58|28,36 50,34 40,64 12,92|26,49 36,58|88,34 64,50|62,26 62,78 70,88 92,84 93,68", "斬": "8,20 50,18|14,32 14,64|14,32 45,31 45,64|14,47 45,46|14,63 45,62|4,78 54,76|29,6 29,96|86,9 62,22|62,22 62,56 50,93|62,46 97,43|81,45 81,96",
         "裂": "8,8 56,6|28,8 20,24 8,34|22,20 46,19 36,36 10,50|22,28 31,34|68,10 68,36|88,4 88,46 80,42|50,48 50,57|8,60 92,57|46,60 32,74 6,88|30,74 30,94 44,88|84,64 66,75|48,62 66,82 94,94", "連": "38,14 90,12|44,25 44,54|44,25 84,24 84,54|44,39 84,38|44,53 84,52|34,66 94,64|64,4 64,80|14,12 24,22|8,38 24,36 16,56 24,72 10,84|10,82 30,84 60,92 97,89", "殺": "14,10 44,42|44,8 10,42|6,54 54,52|30,42 30,94 22,88|22,62 8,80|40,62 52,76|66,8 64,28 54,42|66,10 86,9 86,30 96,34|58,50 88,48 76,72 52,94|62,58 76,78 97,94",
         "刀": "18,22 78,20 76,60 68,90 56,80|46,22 40,60 10,92", "風": "20,12 18,60 6,92|20,12 80,10 80,60 84,84 96,88 96,74|32,28 50,27 66,22|34,42 34,62|34,42 66,41 66,61|34,61 66,60|50,28 50,84|28,86 50,84 70,80|62,72 74,90", "光": "50,6 50,42|24,16 34,34|76,14 64,34|8,46 50,43 92,44|38,46 34,70 10,92|60,46 60,78 68,88 90,86 92,70",
         "血": "46,4 36,20|20,26 20,82|20,26 80,25 80,82|40,28 40,80|60,28 60,80|6,84 50,82 94,84", "心": "18,44 10,70|36,30 38,72 48,88 74,86 78,68|52,20 60,36|80,36 92,58", "鬼": "48,3 40,14|22,16 22,50|22,16 76,15 76,50|22,32 76,31|22,49 76,48|49,16 49,50|40,50 34,72 10,92|56,50 56,78 64,90 90,88 92,74|76,58 66,74 84,74",
         "休": "30,6 22,28 6,50|22,30 22,94|40,32 92,30|66,8 66,94|64,34 54,56 36,74|68,34 78,56 96,72", "王": "14,16 86,14|20,48 80,46|6,86 50,83 94,85|50,16 50,84", "勝": "14,10 14,60 4,90|14,10 38,9 38,88 30,84|14,34 37,33|14,58 37,57|54,8 60,20|84,6 76,20|46,26 94,25|44,42 96,41|70,8 68,42 44,62|72,42 96,60|52,64 84,63 80,92 70,88|68,52 64,74 44,94",
         "破": "6,14 44,12|24,14 18,40 6,60|16,46 16,84|16,46 40,45 40,83|16,82 40,81|54,24 52,56 42,92|54,24 94,22 88,36|72,6 72,52|56,52 86,50 76,74 54,94|60,60 76,80 97,93", "返": "36,14 90,10|46,14 44,44 34,68|48,34 82,32 70,54 46,74|54,42 70,60 92,74|14,12 24,22|8,38 24,36 16,56 24,72 10,84|10,82 30,84 60,92 97,89",
         "危": "42,4 28,24 10,38|38,15 68,13 56,31|12,33 92,31|20,33 18,62 6,92|40,48 74,46 71,67 59,65|40,48 40,80 52,88 84,86 89,70",
         "封": "20,17 44,15|32,4 32,34|10,35 52,33|16,56 48,54|32,38 32,82|8,84 54,78|56,30 96,28|80,6 80,90 68,80|62,46 70,60",
         "墨": "28,8 28,36|28,8 72,7 72,36|28,21 72,20|28,35 72,34|50,8 50,48|12,49 88,47|20,56 12,67|38,56 41,66|58,56 63,66|76,55 87,67|28,78 72,77|50,68 50,93|8,95 50,92 92,94",
         "鳥": "48,3 38,15|26,15 26,66|26,16 74,15 74,50|26,32 74,31|26,49 74,48|26,65 88,64 85,88 77,95 68,87|12,76 6,93|30,76 33,91|46,75 51,89|62,74 68,85", "止": "50,6 50,84|50,42 82,40|22,38 22,84|6,86 50,84 94,87"}
    n = 256; A = np.zeros((8 * n, 4 * n)); Y, X = np.mgrid[0:n, 0:n] / n * 112 - 6; no = rausch(n, n, 1.4, 4); fe = rausch(n, n, .8, 14)
    for q, (z, sp) in enumerate(G.items()):
        zug = sp.split("|"); B = 7.6 - .28 * len(zug); O = np.zeros((n, n))
        for g in zug:
            P = np.array([[float(c) for c in p.split(",")] for p in g.split()]); L = np.hypot(*np.diff(P, axis=0).T); s = np.append(0, np.cumsum(L)); m = max(12, int(s[-1] / 1.5)); t = np.linspace(0, s[-1], m); C = np.stack([np.interp(t, s, P[:, i]) for i in (0, 1)], 1)
            for _ in range(2): C[1:-1] = (C[:-2] + 2 * C[1:-1] + C[2:]) / 4
            u = np.linspace(0, 1, m); kurz = s[-1] < 25; br = B * (np.where(u < .12, .75 + 2.2 * u, 1.) * (1 - .22 * np.sin(u * np.pi)) + .25 * np.exp(-((u - .04) / .07) ** 2)); br *= (1 - .72 * S(.72, 1, u)) if (P[-1] - P[0])[1] > 12 and abs((P[-1] - P[0])[0]) > 8 or kurz else 1 + .18 * np.exp(-((u - .95) / .06) ** 2)
            fld = np.full((n, n), -99.); tt = np.zeros((n, n)); quer = np.zeros((n, n))
            for i in range(m): d = np.hypot(X - C[i, 0], Y - C[i, 1]); f = br[i] - d; k = f > fld; fld[k] = f[k]; tt[k] = u[i]
            v = np.gradient(C, axis=0)[(tt * (m - 1)).astype(int)]; v /= np.linalg.norm(v, axis=2, keepdims=True) + 1e-6; quer = (X * -v[..., 1] + Y * v[..., 0]); rng = Z.uniform(0, 1, 400); st = np.interp(quer * 1.6 + 200, np.arange(400), rng)
            a = S(-.5, .7, fld + (no - .5) * 2.4); tr = S(.5, 1., tt) * S(-.1, .5, st - .52 + .25 * (fe - .5)) * S(3.4, 1.0, fld + 0 * tt) * .9; O = np.maximum(O, a * (1 - tr))
        A[(q // 4) * n:(q // 4 + 1) * n, (q % 4) * n:(q % 4 + 1) * n] = O
    png("zeichen", A)

# ---- Titelbild: der Schriftzug malt sich selbst. R Tusche, G wann der Pinsel dort ankommt
def titel():
    global Z; Z = np.random.default_rng(77); W, H = 2080, 640; Y, X = np.mgrid[0:H, 0:W] / H * 112 - 6; no = rausch(H, W, 1.4, 4); fe = rausch(H, W, .8, 14); A = np.zeros((H, W)); G = np.ones((H, W))
    L = [("S", 0, ["84,24 70,10 44,8 24,22 30,42 56,52 80,64 78,84 52,95 26,92 8,78"]), ("U", 92, ["20,8 15,34 18,66 34,90 58,90 74,68 80,40", "80,6 79,50 84,84 96,92"]), ("M", 192, ["22,10 18,50 6,95", "22,12 36,44 50,72 64,44 80,8", "80,8 82,50 88,82 102,93"]), ("I", 297, ["22,6 20,50 17,97"])]
    alle = [(ox, g) for _, ox, zs in L for g in zs]; lang = []
    def kurve(g, ox):
        P = np.array([[float(c) for c in p.split(",")] for p in g.split()]) + [ox, 0]; l = np.hypot(*np.diff(P, axis=0).T); s = np.append(0, np.cumsum(l)); m = int(s[-1] / .8); t = np.linspace(0, s[-1], m); C = np.stack([np.interp(t, s, P[:, i]) for i in (0, 1)], 1)
        for _ in range(130): C[1:-1] = (C[:-2] + 2 * C[1:-1] + C[2:]) / 4
        return C, s[-1]
    K = [kurve(g, ox) for ox, g in alle]; ges = sum(l for _, l in K); ab = 0.
    for C, l in K:
        m = len(C); u = np.linspace(0, 1, m); d_ = np.gradient(C, axis=0); br = 11.5 * (.82 + .3 * np.exp(-((u - .06) / .09) ** 2) + .1 * np.sin(u * 9)) * (1 - .6 * S(.72, 1, u)); fld = np.full((H, W), -99.); tt = np.zeros((H, W))
        x0, x1 = max(0, int((C[:, 0].min() + 6 - 16) / 112 * H)), min(W, int((C[:, 0].max() + 6 + 16) / 112 * H)); sx, sy = X[:, x0:x1], Y[:, x0:x1]; f0, t0 = fld[:, x0:x1], tt[:, x0:x1]
        for i in range(m): ax, ay = sx - C[i, 0], sy - C[i, 1]; f = (br[i] - np.hypot(ax * .86 + ay * .5, (ay * .86 - ax * .5) * 2.3)) * .75; k = f > f0; f0[k] = f[k]; t0[k] = u[i]
        v = d_[(tt * (m - 1)).astype(int)]; v = v / (np.linalg.norm(v, axis=2, keepdims=True) + 1e-6); c = C[(tt * (m - 1)).astype(int)]; quer = (X - c[..., 0]) * -v[..., 1] + (Y - c[..., 1]) * v[..., 0]
        rng = np.convolve(Z.uniform(0, 1, 600), [.2, .6, .2], "same"); st = np.interp(quer * 4 + 300, np.arange(600), rng); a = S(-.45, .45, fld + (no - .5) * 1.7); tr = S(.3, 1., tt) * S(-.02, .3, st - .5 + .3 * (fe - .5)) * .96; a = a * (1 - tr)
        zeit = (ab + tt * l) / ges; k = a > A; G[k] = zeit[k]; A = np.maximum(A, a); ab += l
    fest = A.copy()
    for _ in range(170):      # Spritzer rund um die Striche
        C, l = K[Z.integers(len(K))]; i = Z.integers(len(C)); r = Z.exponential(7) + 8; w = Z.uniform(0, TAU); o = C[i] + [math.cos(w) * r, math.sin(w) * r]; g = .25 + 1.5 * Z.random() ** 5; f = S(-.12, .12, g - np.hypot(X - o[0], Y - o[1])); k = f > A; G[k] = min(1, (sum(q[1] for q in K[:[id(q[0]) for q in K].index(id(C))]) + l * i / len(C)) / ges + .01); A = np.maximum(A, f)
    png("titel", np.stack([A, G, fest], 2))

if "titel" in sys.argv: titel()
elif "zeichen" in sys.argv: zeichen()
else: rauschen(); papier(); spritzer(); pinsel(); zeichen(); titel()
