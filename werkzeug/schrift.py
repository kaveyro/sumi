# Zweiter Teil von schrift.gd: schreibt schrift/sumi-schmal.ttf (Archivo Black, OFL, auf 74 % Breite und schraeg gestellt)
import json, os, struct
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); D = json.load(open("web/zwischen/schrift.json")); BREIT, SCHRAEG = .74, .16
Z = sorted((int(c), g) for c, g in D["z"].items()); ord_ = {c: i + 1 for i, (c, _) in enumerate(Z)}; glyf, loca, hmtx, alle, punkte, bahnen = b"", [0, 0], [(500, 0)], [], 0, 0
for c, g in Z:
    P = [(round(x * BREIT - y * SCHRAEG), round(-y), t) for x, y, t in g["p"]]; E = [int(e) for e in g["e"]]; adv = round(g["b"] * BREIT)
    if not P: hmtx.append((adv, 0)); loca.append(len(glyf)); continue
    xs, ys = [p[0] for p in P], [p[1] for p in P]; k = (min(xs), min(ys), max(xs), max(ys)); alle.append(k + (adv,)); hmtx.append((adv, k[0])); punkte = max(punkte, len(P)); bahnen = max(bahnen, len(E))
    b = struct.pack(">hhhhh", len(E), *k) + b"".join(struct.pack(">H", e) for e in E) + struct.pack(">H", 0) + bytes(1 if t == 1 else 0 for _, _, t in P)
    for w in (xs, ys): b += b"".join(struct.pack(">h", w[i] - (w[i - 1] if i else 0)) for i in range(len(w)))
    glyf += b + b"\0" * (-len(b) % 4); loca.append(len(glyf))
n = len(hmtx); x0, y0, x1, y1 = min(a[0] for a in alle), min(a[1] for a in alle), max(a[2] for a in alle), max(a[3] for a in alle); hoch, tief = round(D["hoch"]), round(D["tief"]); mx = max(a for a, _ in hmtx)
S = []
for c, _ in Z:
    if S and S[-1][1] == c - 1: S[-1][1] = c
    else: S.append([c, c])
S.append([0xffff, 0xffff]); q = 1
while q * 2 <= len(S): q *= 2
delta = [(ord_[a] - a) & 0xffff if a != 0xffff else 1 for a, _ in S]; sub = struct.pack(">HHHHHHH", 4, 16 + 8 * len(S), 0, len(S) * 2, q * 2, q.bit_length() - 1, len(S) * 2 - q * 2) + b"".join(struct.pack(">H", b) for _, b in S) + b"\0\0" + b"".join(struct.pack(">H", a) for a, _ in S) + b"".join(struct.pack(">H", d) for d in delta) + b"\0\0" * len(S)
K = sorted((ord_[a], ord_[b], round(k * BREIT)) for a, b, k in D["paar"] if round(k * BREIT)); q = 1
while q * 2 <= max(1, len(K)): q *= 2
kern = struct.pack(">HHHHH", 0, 1, 0, 14 + 6 * len(K), 1) + struct.pack(">HHHH", len(K), q * 6, q.bit_length() - 1, (len(K) - q) * 6) + b"".join(struct.pack(">HHh", *k) for k in K)
N = [(0, "Copyright 2017 The Archivo Black Project Authors (https://github.com/Omnibus-Type/ArchivoBlack)"), (1, "Sumi Schmal"), (2, "Regular"), (3, "Sumi Schmal 1.0"), (4, "Sumi Schmal"), (5, "Version 1.0"), (6, "SumiSchmal"), (13, "Modified version of Archivo Black, condensed and slanted. SIL Open Font License 1.1"), (14, "https://openfontlicense.org")]
rec, txt = b"", b""
for i, t in N: u = t.encode("utf-16-be"); rec += struct.pack(">HHHHHH", 3, 1, 0x409, i, len(u), len(txt)); txt += u
T = {b"cmap": struct.pack(">HHHHL", 0, 1, 3, 1, 12) + sub, b"glyf": glyf, b"kern": kern, b"loca": b"".join(struct.pack(">L", o) for o in loca), b"hmtx": b"".join(struct.pack(">Hh", *h) for h in hmtx),
     b"head": struct.pack(">LLLLHHqqhhhhHHhhh", 0x10000, 0x10000, 0, 0x5F0F3CF5, 3, 1000, 0, 0, x0, y0, x1, y1, 0, 8, 2, 1, 0), b"hhea": struct.pack(">LhhhHhhhhhhhhhhhH", 0x10000, hoch, -tief, 0, mx, x0, min(a[4] - a[2] for a in alle), x1, 1, 0, 0, 0, 0, 0, 0, 0, n),
     b"maxp": struct.pack(">LHHHHHHHHHHHHHH", 0x10000, n, punkte, bahnen, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0), b"name": struct.pack(">HHH", 0, len(N), 6 + len(rec)) + rec + txt, b"post": struct.pack(">LLhhLLLLL", 0x30000, 0, -75, 50, 0, 0, 0, 0, 0),
     b"OS/2": struct.pack(">HhHHHhhhhhhhhhhh10sLLLL4sHHHhhhHHLLhhHHH", 4, 500, 900, 3, 0, 500, 500, 0, 0, 500, 500, 0, 0, 50, 300, 0, bytes(10), 3, 0, 0, 0, b"SUMI", 64, 32, 0xffff, hoch, -tief, 0, hoch, tief, 1, 0, 520, 700, 0, 32, 2)}
summe = lambda b: sum(struct.unpack(">%dL" % (len(b) // 4), b)) & 0xffffffff
o = 12 + 16 * len(T); q = 1
while q * 2 <= len(T): q *= 2
kopf, leib = struct.pack(">LHHHH", 0x10000, len(T), q * 16, q.bit_length() - 1, len(T) * 16 - q * 16), b""
for t in sorted(T): b = T[t] + b"\0" * (-len(T[t]) % 4); kopf += struct.pack(">4sLLL", t, summe(b), o + len(leib), len(T[t])); leib += b
f = bytearray(kopf + leib); i = f.index(struct.pack(">L", 0x5F0F3CF5), o - 0) - 4; f[i:i + 4] = struct.pack(">L", (0xB1B0AFBA - summe(bytes(f))) & 0xffffffff); open("schrift/sumi-schmal.ttf", "wb").write(f); print(n, "Zeichen", len(K), "Paare", len(f), "Bytes")
