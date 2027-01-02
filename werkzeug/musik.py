# Musik aus Saiten, Floete, Streichern, Chor und Trommeln. Alles Miyako-bushi auf D (D Es G A B), jede Schicht einzeln, damit das Spiel sie mischen kann.
#   blender -b --factory-startup -P werkzeug/musik.py -- kampf boss titel
import os, sys
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "klang.py"), encoding="utf8").read().split("for i in range(3): schreib")[0])      # Werkzeuge aus klang.py, ohne dessen Klaenge zu bauen
SC = (0, 1, 5, 7, 8); ton = lambda n, o=62: 440. * 2 ** ((o + 12 * (n // 5) + SC[n % 5] - 69) / 12)      # 0 = D4, 5 = D5, -5 = D3
def huell(n, a, r): t = np.arange(n) / SR; return np.minimum(t / a, 1) * np.clip((n / SR - t) / r, 0, 1)
def saite(f, d, hell=5000, k=2.6, s=.32, biss=.13):
    P = max(8, int(SR / f)); x = filt(np.concatenate([R(P * 4)]), 0, hell)[P:2 * P]; x -= x.mean(); x -= np.roll(x, int(P * biss)); m = int(d * SR / P) + 3; B = np.empty((m, P)); da = np.exp(-P / SR * k)
    for i in range(m): B[i] = x; x = da * ((1 - s) * x + s * np.roll(x, 1))
    y = B.ravel(); n = int(d * SR); q = np.arange(n) * f * (P + s) / SR * (1 + .006 * np.exp(-np.arange(n) / SR * 22)); return np.interp(np.minimum(q, len(y) - 2), np.arange(len(y)), y) / (np.abs(y).max() + 1e-9) * huell(n, .001, .04)
def koto(f, d=1.8): y = saite(f, d, 5200, 2.2, .26); return y + .35 * filt(y, 250, 700)
def shami(f, d=.5):      # Haut und Schnarren
    y = np.tanh(saite(f, d, 9000, 6., .16, .07) * 3.) * .7; h = schlagk(240, .09, 45, .4, .6); y[:min(len(h), len(y))] += .55 * h[:len(y)]; return filt(y, 170, 6500)
def saege(f, d, st=6, weit=.007, vib=.004):
    n = int(d * SR); t = np.arange(n) / SR; y = np.zeros(n)
    for i in range(st): g = f * (1 + weit * (i / max(1, st - 1) * 2 - 1)); ph = np.cumsum(g * (1 + vib * np.sin(TAU * (4.8 + .3 * i) * t + i) * np.clip(t * 2 - .3, 0, 1))) / SR + Z.random(); y += (ph % 1) * 2 - 1
    return y / st
def streich(f, d, a=.09, hell=2600): return filt(saege(f, d), 90, hell, 3) * huell(int(d * SR), a, min(.25, d * .4))
def stoss(f, d): y = filt(saege(f, d, 5, .009, 0), 60, 1900, 3); return (y + .5 * filt(R(len(y)), 900, 4000) * np.exp(-T(d)[:len(y)] * 60)) * huell(len(y), .006, .06) * np.exp(-np.arange(len(y)) / SR * 5)
def chor(f, d, a=.5, hoch=False):
    y = saege(f, d, 7, .011, .006); F = ((520, 1.), (900, .55), (2700, .14)) if not hoch else ((760, 1.), (1250, .6), (3000, .2)); return sum(g * filt(y, c * .82, c * 1.2, 5) for c, g in F) * huell(len(y), a, min(.7, d * .45)) * 1.8
def floete(f, d):
    x = T(d); hu = np.minimum(x / .12, 1) * np.clip((d - x) / min(.4, d * .4), 0, 1); ph = np.cumsum(f * (1 - .06 * np.exp(-x * 10)) * (1 + .01 * np.sin(TAU * 5.3 * x) * np.clip(x * 1.4 - .6, 0, 1))) / SR
    return (np.sin(TAU * ph) + .3 * np.sin(2 * TAU * ph) + .12 * np.sin(3 * TAU * ph) + .4 * filt(R(len(x)), f * .9, f * 4) * (.3 + np.exp(-x * 7))) * hu
def bass(f, d): y = np.tanh(2.2 * filt(saege(f, d, 3, .004, 0), 30, 700, 3) + 1.2 * np.sin(TAU * f * T(d)[:int(d * SR)])); return y * huell(len(y), .008, .07)
ODAIKO = lambda: schlagk(50 + Z.normal(0, .6), 1.5, 4.2, 1.5, .45); TAIKO = lambda: schlagk(78 + Z.normal(0, 1), .6, 9, 1.1, .5); SHIME = lambda: schlagk(215 + Z.normal(0, 3), .16, 26, .5, .9)
KANTE = lambda: misch(.12, (filt(R(int(.05 * SR)), 900, 4200) * np.exp(-T(.05) * 95), 0, 1), (np.sin(TAU * 1150 * T(.05)) * np.exp(-T(.05) * 90), 0, .5))
class Stueck:
    def __init__(s, bpm, takte): s.s = 60 / bpm / 4; s.L = int(s.s * 16 * takte * SR); s.b = np.zeros((2, s.L)); s.takte = takte
    def leg(s, x, schritt, g=1., p=0., wackel=.004): t = schritt * s.s + Z.normal(0, wackel); t = max(0., t); [leg(s.b[c], x, t, g * math.cos((p * (1 if c else -1) + 1) * .7854) * 1.414, True) for c in (0, 1)]
    def zeile(s, takt_, text, f, g=1., p=0., okt=0, d=None):      # 16 Zeichen je Takt: . Pause, 0-9 Tonstufe, a-e = unter dem Grundton
        for i, c in enumerate(text.replace(" ", "")):
            if c == ".": continue
            n = "edcba0123456789".index(c) - 5; s.leg(f(ton(n + okt * 5)) if d is None else f(ton(n + okt * 5), d), takt_ * 16 + i, g * (1.12 if i % 4 == 0 else .88) * Z.uniform(.9, 1.08), p)
    def melodie(s, L, f, g=1., p=0., okt=0):      # (Takt, Viertel, Stufe, Laenge in Vierteln)
        for t, v, n, l in L: s.leg(f(ton(n + okt * 5), l * 4 * s.s * 1.04), (t * 4 + v) * 4, g, p, .002)
    def aus(s, name, raum=2.2, m=.26, hell=4500, spitze=.8): schreib(name, hall(s.b, raum, m, hell, True), spitze); print(name, round(s.L / SR, 2))
import math
def kampf():
    N = 16; K = ["5..3..4.3.2.3.1.", "0..2..3.4.3.2.1.", "5..3..4.3.2.3.5.", "6..5..4.3...3434", "1..3..4.6.4.3.1.", "1..2..3.4.3.2.1.", "4..3..2.3.4.5.7.", "6..5..3.1.0....."]
    s = Stueck(104, N)
    for t in range(N): s.zeile(t, K[t % 8], koto, .8, -.25); s.zeile(t, "".join(c if i % 8 == 0 else "." for i, c in enumerate(K[t % 8])), koto, .5, -.4, -1)
    for t in range(8, N): s.zeile(t, "." * 3 + K[t % 8][:13], koto, .28, .55, 1)      # Echo eine Oktave hoeher
    s.aus("musik_koto", 2.4, .3, 6000, .7)
    s = Stueck(104, N); W = [0, 0, 0, 0, 1, 1, -1, -2] * 2; RF = ["0.00.0.00.0.1.0.", "0.00.0.00.2.1.0.", "0.00.0.00.0.1.0.", "0.0.3.2.1.2.1.0.", "1.11.1.11.1.2.1.", "1.11.1.11.3.2.1.", "a.aa.a.aa.a.0.a.", "b.bb.b.0.1.0.a.b."]
    for t in range(N):
        s.zeile(t, RF[t % 8][:16], shami, .62, .3, -1); f = ton(W[t] - 10)
        for i, l in ((0, 2.6), (3, 2.6), (6, 1.8), (8, 2.6), (11, 2.6), (14, 1.8)): s.leg(bass(f, l * s.s), t * 16 + i, .55)
    s.aus("musik_riff", 1.4, .16, 5000, .72)
    s = Stueck(104, N); A = [(0, 0, 5, 2.5), (0, 2.5, 6, .5), (0, 3, 5, 1), (1, 0, 3, 3), (1, 3, 4, 1), (2, 0, 2, 3), (2, 3, 3, 1), (3, 0, 5, 3.5), (4, 0, 6, 2.5), (4, 2.5, 7, .5), (4, 3, 6, 1), (5, 0, 4, 3), (5, 3, 3, 1), (6, 0, 4, 2), (6, 2, 5, 2), (7, 0, 3, 3.6)]
    B = [(8, 0, 5, 2), (8, 2, 7, 2), (9, 0, 8, 3), (9, 3, 9, 1), (10, 0, 8, 2), (10, 2, 7, 1), (10, 3, 6, 1), (11, 0, 5, 3.6), (12, 0, 6, 2), (12, 2, 8, 2), (13, 0, 9, 3), (13, 3, 8, 1), (14, 0, 7, 2), (14, 2, 6, 1), (14, 3, 4, 1), (15, 0, 5, 3.7)]
    s.melodie(A + B, streich, .8, .15); s.melodie(A + B, streich, .45, -.4, -1); s.melodie(B, floete, .22, .4, 1)
    for t, n in ((0, 0), (4, 1), (6, -1), (7, -2), (8, 0), (12, 1), (14, -1), (15, -2)): l = {0: 4, 4: 2, 6: 1, 7: 1, 8: 4, 12: 2, 14: 1, 15: 1}[t]; [s.leg(chor(ton(n + q), l * 16 * s.s * 1.03), t * 16, .34, p, .0) for q, p in ((-5, 0.), (-2, -.4), (0, .4))]
    s.aus("musik_weise", 2.8, .3, 4500, .72)
def boss():
    BPM, N = 148, 16; W = [0, 0, 0, 0, 1, 1, 1, 1, -1, -1, -1, -1, -2, -2, 1, 1]
    s = Stueck(BPM, N)      # Phase 1: grosse Trommeln, tiefe Streicher, Chor
    for t in range(N):
        for i, g in ((0, 1.), (3, .5), (6, .7), (10, .8), (14, .45 if t % 2 else 0)): s.leg(ODAIKO(), t * 16 + i, g * .9) if g else None
        for i in ((4, 12) if t % 4 < 3 else (4, 8, 10, 12, 13, 14, 15)): s.leg(TAIKO(), t * 16 + i, .62, -.3 if i % 2 else .3)
        for i, n in enumerate([0, 0, 1, 0, 0, 3, 1, 0] if t % 2 == 0 else [0, 0, 1, 0, 4, 3, 1, -1]): s.leg(stoss(ton(W[t] + n - 10), .24), t * 16 + i * 2, .8 if i % 4 == 0 else .55, -.15); s.leg(stoss(ton(W[t] + n - 5), .2), t * 16 + i * 2, .3, .35)
        if t % 4 == 0: [s.leg(chor(ton(W[t] + q), 64 * s.s * 1.02, .8), t * 16, .3, p) for q, p in ((-10, 0.), (-5, -.35), (-2, .35))]
    s.aus("boss_1", 2., .2, 4500, .82)
    s = Stueck(BPM, N); RF = ["0.0001.000.03.1.", "0.0001.0004.3.1.", "0.0001.000.03.5.", "6.5.4.3.4.3.1.0."]      # Phase 2: Shamisen und Weise
    for t in range(N):
        s.zeile(t, "".join("." if c == "." else "edcba0123456789"[min(14, "edcba0123456789".index(c) + W[t])] for c in RF[t % 4]), shami, .6, .25, -1)
        for i in range(0, 16, 2): s.leg(SHIME(), t * 16 + i, .3 if i % 4 else .5, .4)
        for i in (0, 6, 12): s.leg(KANTE(), t * 16 + i, .4, -.5)
    M = [(0, 0, 5, 3), (0, 3, 6, 1), (1, 0, 5, 2), (1, 2, 3, 2), (2, 0, 4, 3), (2, 3, 3, 1), (3, 0, 2, 4), (4, 0, 6, 3), (4, 3, 7, 1), (5, 0, 6, 2), (5, 2, 4, 2), (6, 0, 8, 3), (6, 3, 7, 1), (7, 0, 6, 4), (8, 0, 4, 2), (8, 2, 5, 2), (9, 0, 7, 3), (9, 3, 6, 1), (10, 0, 5, 2), (10, 2, 4, 2), (11, 0, 5, 4), (12, 0, 3, 2), (12, 2, 5, 2), (13, 0, 8, 3), (13, 3, 9, 1), (14, 0, 8, 2), (14, 2, 6, 2), (15, 0, 6, 4)]
    s.melodie(M, streich, .62, -.2); s.melodie(M, streich, .4, .35, -1); s.aus("boss_2", 1.8, .2, 5000, .78)
    s = Stueck(BPM, N)      # Phase 3: hoher Chor, Eisen, rollende Trommeln
    s.melodie(M, lambda f, d: chor(f, d, .06, True), .75, .1, 0); s.melodie(M, lambda f, d: chor(f, d, .06), .5, -.3, -1); s.melodie([m for m in M if m[3] >= 2], floete, .2, .5, 1)
    for t in range(N):
        for i in range(16): s.leg(TAIKO(), t * 16 + i, (.6 if i % 4 == 0 else .26 + .12 * (i % 2)) * (.7 + .5 * (t % 4 == 3) * i / 16), .5 if i % 2 else -.5)
        for i in (4, 12): s.leg(metall(1230, .5, 9) + .5 * metall(2210, .5, 11), t * 16 + i, .22, .3)
        if t % 4 == 0: s.leg(ODAIKO(), t * 16, 1.3); s.leg(filt(R(int(1.6 * SR)), 2500, 9000) * np.exp(-T(1.6) * 2.6), t * 16, .3)
    s.aus("boss_3", 2.2, .22, 5500, .8)
def reiher():      # The Heron: schwebende Koto ueber leichten Trommeln, in der zweiten Phase Streicher, Chor und Shamisen
    BPM, N = 132, 16; W = [0, 0, 1, 1, -2, -2, -1, 0, 0, 0, 3, 3, 1, 1, -1, -1]; K = ["0.35.8.5.3.5.8.a", "0.35.7.6.5.3.2.1"]
    um = lambda c, w: "." if c == "." else "edcba0123456789"[max(0, min(14, "edcba0123456789".index(c) + w))]
    s = Stueck(BPM, N)
    for t in range(N):
        z = "".join(um(c, W[t]) for c in K[t % 2]); s.zeile(t, z, koto, .72, -.25); s.zeile(t, "." * 3 + z[:13], koto, .26, .55, 1); s.zeile(t, z[0] + "." * 7 + z[8] + "." * 7, lambda f: koto(f, 2.6), .6, 0, -2)
        for i, g in ((0, 1.), (6, .55), (11, .7)): s.leg(ODAIKO(), t * 16 + i, .75 * g)
        for i in (4, 12): s.leg(SHIME(), t * 16 + i, .5, .35)
        for i in (2, 7, 10, 14, 15): s.leg(SHIME(), t * 16 + i, .2, -.35)
        for i, l in ((0, 5.), (6, 4.), (11, 4.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .45)
    A = [(0, 0, 8, 3), (0, 3, 7, 1), (1, 0, 5, 4), (2, 0, 6, 2), (2, 2, 9, 2), (3, 0, 8, 4), (4, 1, 6, 1), (4, 2, 5, 2), (5, 0, 3, 3), (5, 3, 4, 1), (6, 0, 4, 2), (6, 2, 7, 2), (7, 0, 5, 4)]; M = A + [(t + 8, v, n + (1 if t in (2, 3) else 0), l) for t, v, n, l in A]
    s.melodie(M, floete, .3, .3); s.aus("reiher_1", 2.8, .3, 5500, .78)
    s = Stueck(BPM, N); RF = ["0.00.0.0.00.3.1.", "0.00.0.5.4.3.1.0"]
    for t in range(N):
        s.zeile(t, "".join(um(c, W[t]) for c in RF[t % 2]), shami, .58, .3, -1)
        for i in range(0, 16, 2): s.leg(TAIKO(), t * 16 + i, .55 if i % 8 == 0 else .3, -.4 if i % 4 else .4)
        if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .25 + .04 * i, 0) for i in range(8, 16)]
        if t % 2 == 0: [s.leg(chor(ton(W[t] + q), 32 * s.s * 1.03, .3, True), t * 16, .26, p) for q, p in ((-5, 0.), (0, -.4), (3, .4))]
    s.melodie(M, streich, .66, -.15); s.melodie(M, streich, .42, .4, -1); s.aus("reiher_2", 2.2, .24, 5200, .8)
def glocke():      # The Drowned Bell: schwerer Schritt im Dreier, die Glocke gibt den Takt. Zweite Phase: Shamisen, Eisen, hoher Chor
    BPM, N = 126, 16; W = [0, 0, 0, 0, -2, -2, 1, 1, 0, 0, 3, 3, -1, -1, 1, -2]
    gl = lambda f: np.sum([a * np.sin(TAU * f * r * T(3.4)) * np.exp(-T(3.4) * k) for r, a, k in ((1, 1, 1.), (1.2, .5, 1.3), (2, .7, 1.7), (3, .4, 2.6), (4.05, .25, 3.6), (5.4, .15, 5.))], 0) * np.minimum(T(3.4) * 500, 1)
    s = Stueck(BPM, N)
    for t in range(N):
        for i, g in ((0, 1.1), (6, .6), (8, .9), (14, .5 if t % 2 else 0)): s.leg(ODAIKO(), t * 16 + i, g * .95) if g else None
        for i in ((4, 12) if t % 4 < 3 else (4, 7, 10, 12, 13, 14, 15)): s.leg(TAIKO(), t * 16 + i, .55, .3 if i % 2 else -.3)
        if t % 2 == 0: s.leg(gl(ton(W[t] - 5)), t * 16, .5, .2); s.leg(gl(ton(W[t] - 10)), t * 16, .4, -.2)
        for i, n in enumerate([0, 0, 0, 1, 0, 0, 3, 1]): s.leg(stoss(ton(W[t] + n - 10), .3), t * 16 + i * 2, .8 if i % 4 == 0 else .5, -.2)
        if t % 4 == 0: [s.leg(chor(ton(W[t] + q), 64 * s.s * 1.02, 1.), t * 16, .34, p) for q, p in ((-10, 0.), (-5, -.4), (-3, .4))]
    s.aus("glocke_1", 2.8, .27, 4200, .82)
    s = Stueck(BPM, N); RF = ["0.0.1.0.3.0.1.b.", "0.0.1.0.4.3.1.0."]; um = lambda c, w: "." if c == "." else "edcba0123456789"[max(0, min(14, "edcba0123456789".index(c) + w))]
    M = [(0, 0, 5, 4), (1, 0, 6, 2), (1, 2, 5, 2), (2, 0, 3, 4), (3, 0, 4, 2), (3, 2, 1, 2), (4, 0, 3, 4), (5, 0, 2, 2), (5, 2, 3, 2), (6, 0, 6, 3), (6, 3, 7, 1), (7, 0, 6, 4), (8, 0, 8, 4), (9, 0, 7, 2), (9, 2, 5, 2), (10, 0, 8, 2), (10, 2, 10, 2), (11, 0, 8, 4), (12, 0, 7, 3), (12, 3, 6, 1), (13, 0, 4, 4), (14, 0, 6, 2), (14, 2, 4, 2), (15, 0, 3, 4)]
    for t in range(N):
        s.zeile(t, "".join(um(c, W[t]) for c in RF[t % 2]), shami, .55, .3, -1)
        for i in range(0, 16, 2): s.leg(SHIME(), t * 16 + i, .45 if i % 8 == 4 else .22, -.4)
        for i in (4, 12): s.leg(metall(930, .7, 7) + .5 * metall(1710, .7, 9), t * 16 + i, .2, .4)
        if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .25 + .045 * i, 0) for i in range(8, 16)]
    s.melodie(M, lambda f, d: chor(f, d, .08, True), .7, .1); s.melodie(M, streich, .6, -.25, -1); s.melodie(M, streich, .35, .4); s.aus("glocke_2", 2.4, .24, 5200, .8)
def dorf():      # The Drowned Village: langsamer, tiefer, viel Raum. Drei Schichten wie im ersten Gebiet
    BPM, N = 92, 12; K = ["0...3.....4.....", "3.....1.........", "b...1.....3.....", "1.....0.........", "0...5.....6.....", "5.....3.........", "a...0.....1.....", "0.....b.........", "3...6.....8.....", "6.....5...3.....", "1...4.....3.....", "1.....0........."]; W = [0, 0, -2, -2, 0, 0, -1, -1, 1, 1, 1, 0]
    s = Stueck(BPM, N); tr = lambda f: np.sin(TAU * (f * T(.22) + f * 1.4 * T(.22) ** 2)) * np.exp(-T(.22) * 22)
    for t, z in enumerate(K):
        s.zeile(t, z, lambda f: koto(f, 3.4), .75, -.3); s.zeile(t, "." * 6 + z[:10], lambda f: koto(f, 2.6), .3, .6, 1); s.leg(ODAIKO(), t * 16, .8); s.leg(ODAIKO(), t * 16 + 10, .35)
        for i in range(3): s.leg(tr(Z.uniform(700, 1500)), t * 16 + Z.uniform(0, 16), .16, Z.uniform(-.9, .9))
        s.leg(chor(ton(W[t] - 10), 16 * s.s * 1.1, .9), t * 16, .22)
    s.aus("dorf_grund", 3.6, .38, 4200, .72)
    s = Stueck(BPM, N)
    for t in range(N):
        for i, g in ((0, 1.), (3, .5), (6, .75), (10, .85), (13, .4)): s.leg(ODAIKO(), t * 16 + i, .85 * g)
        for i in range(0, 16): s.leg(SHIME() if i % 4 else TAIKO(), t * 16 + i, (.5 if i % 4 == 0 else .14 + .1 * (i % 2)) * (1 + .4 * (t % 4 == 3) * i / 16), .45 if i % 2 else -.35)
        for i, n in enumerate([0, 0, 1, 0, 3, 1, 0, -1]): s.leg(stoss(ton(W[t] + n - 10), .34), t * 16 + i * 2, .65 if i % 4 == 0 else .42, .1)
        for i, l in ((0, 5.), (6, 3.), (10, 5.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .4)
    s.aus("dorf_kampf", 1.8, .22, 4200, .74)
    s = Stueck(BPM, N); M = [(0, 0, 5, 3), (0, 3, 6, 1), (1, 0, 5, 4), (2, 0, 3, 3), (2, 3, 1, 1), (3, 0, 2, 4), (4, 0, 5, 2), (4, 2, 8, 2), (5, 0, 7, 4), (6, 0, 4, 3), (6, 3, 5, 1), (7, 0, 3, 4), (8, 0, 6, 2), (8, 2, 9, 2), (9, 0, 8, 4), (10, 0, 6, 2), (10, 2, 4, 2), (11, 0, 5, 3.8)]
    s.melodie(M, streich, .7, -.15); s.melodie(M, streich, .4, .4, -1); s.melodie(M, floete, .2, .3); [s.leg(chor(ton(W[t] + q), 16 * s.s * 1.04, .4), t * 16, .24, p) for t in range(N) for q, p in ((-5, -.3), (-2, .3))]; s.aus("dorf_weise", 3., .32, 4500, .72)
def pass_():      # The White Pass: fast nichts. Einzelne hohe Koto, Atem der Bambusfloete, im Kampf trockene Trommeln und Holz
    BPM, N = 104, 12; W = [0, 0, 3, 3, -2, -2, 0, 0, 1, 1, -2, 0]; K = ["5.......8.......", "....7.......5...", "6.......9.......", "....8.....6.....", "3.......6.......", "....5.......3...", "5...8.......a...", "3...............", "6.......7.......", "....9.......7...", "3.......4.......", "5..............."]
    s = Stueck(BPM, N); glas = lambda f: np.sum([a * np.sin(TAU * f * r * T(2.6)) * np.exp(-T(2.6) * k) for r, a, k in ((2, 1, 1.6), (5.4, .3, 3.), (8.9, .12, 5.))], 0) * np.minimum(T(2.6) * 400, 1)
    for t, z in enumerate(K):
        s.zeile(t, z, lambda f: koto(f, 4.), .62, -.35, 1); s.zeile(t, "." * 6 + z[:10], glas, .16, .6); s.leg(chor(ton(W[t] - 10), 16 * s.s * 1.15, .9), t * 16, .2); s.leg(ODAIKO(), t * 16, .42)
        if t % 3 == 2: s.leg(floete(ton(W[t] + 5), 9 * s.s), t * 16 + 4, .2, .3)
    s.aus("pass_grund", 4.4, .46, 5200, .7)
    s = Stueck(BPM, N)
    for t in range(N):
        for i, g in ((0, 1.), (5, .5), (8, .8), (11, .55), (14, .4)): s.leg(ODAIKO(), t * 16 + i, .8 * g)
        for i in range(16): s.leg(schlagk(880 if i % 3 else 620, .1, 40, .2, .4), t * 16 + i, (.34 if i in (2, 5, 7, 10, 13, 15) else .1), .5 if i % 2 else -.5)
        for i in (4, 12): s.leg(SHIME(), t * 16 + i, .55, .15)
        if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .22 + .045 * i, 0) for i in range(8, 16)]
        for i, n in enumerate([0, 0, 3, 0, 1, 0, -1, 0]): s.leg(stoss(ton(W[t] + n - 10), .26), t * 16 + i * 2, .6 if i % 4 == 0 else .36, -.1)
        for i, l in ((0, 4.), (5, 3.), (8, 6.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .4)
    s.aus("pass_kampf", 1.6, .2, 4600, .74)
    s = Stueck(BPM, N); M = [(0, 0, 5, 2), (0, 2, 8, 2), (1, 0, 7, 4), (2, 0, 9, 3), (2, 3, 8, 1), (3, 0, 6, 4), (4, 0, 6, 2), (4, 2, 5, 2), (5, 0, 3, 4), (6, 0, 5, 3), (6, 3, 6, 1), (7, 0, 8, 4), (8, 0, 9, 2), (8, 2, 10, 2), (9, 0, 9, 4), (10, 0, 6, 2), (10, 2, 4, 2), (11, 0, 5, 3.8)]
    s.melodie(M, streich, .6, -.3); s.melodie(M, floete, .34, .3); s.melodie(M, streich, .32, .4, -1); s.aus("pass_weise", 3.4, .34, 5200, .72)
def zwilling():      # The Pale Twin: die Weise des Torwaechters rueckwaerts, Koto und Glas. Zweite Phase im doppelten Schritt
    BPM, N = 138, 16; W = [0, 0, -1, -1, 3, 3, 1, 1, 0, 0, -2, -2, 1, 3, -1, 0]; um = lambda c, w: "." if c == "." else "edcba0123456789"[max(0, min(14, "edcba0123456789".index(c) + w))]
    K = ["5.3.1.0.3.1.0.b.", "0.b.0.3.5.3.1.0.", "5.3.1.0.3.5.6.5.", "3.1.0.b.a.b.0..."]; M = [(0, 0, 8, 1), (0, 1, 7, 1), (0, 2, 5, 2), (1, 0, 6, 4), (2, 0, 5, 1), (2, 1, 4, 1), (2, 2, 3, 2), (3, 0, 4, 4), (4, 0, 8, 2), (4, 2, 10, 2), (5, 0, 9, 4), (6, 0, 7, 2), (6, 2, 6, 2), (7, 0, 5, 4)]; M = M + [(t + 8, v, min(n + (1 if t > 3 else 0), 11), l) for t, v, n, l in M]
    glas = lambda f: np.sum([a * np.sin(TAU * f * r * T(1.8)) * np.exp(-T(1.8) * k) for r, a, k in ((2, 1, 2.), (5.4, .3, 4.), (8.9, .14, 6.))], 0) * np.minimum(T(1.8) * 500, 1)
    for ph in (0, 1):
        s = Stueck(BPM, N)
        for t in range(N):
            z = "".join(um(c, W[t]) for c in K[t % 4]); s.zeile(t, z, koto if ph == 0 else shami, .62 if ph == 0 else .5, -.3, 0 if ph == 0 else -1); s.zeile(t, "." + z[:15], glas, .15, .55)
            if ph == 0:
                for i, g in ((0, 1.), (3, .5), (6, .7), (10, .8), (13, .5)): s.leg(ODAIKO(), t * 16 + i, .75 * g)
                for i in range(2, 16, 4): s.leg(SHIME(), t * 16 + i, .32, .35)
                for i, l in ((0, 3.), (3, 3.), (6, 4.), (10, 6.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .42)
            else:
                for i in range(16): s.leg(SHIME() if i % 4 else TAIKO(), t * 16 + i, .5 if i % 4 == 0 else (.3 if i % 2 == 0 else .15), -.35 if i % 2 else .35)
                if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .3 + .045 * i, 0) for i in range(8, 16)]
                if t % 2 == 0: [s.leg(chor(ton(W[t] + q), 32 * s.s * 1.03, .2, True), t * 16, .28, p) for q, p in ((-5, 0.), (0, -.4), (3, .4))]
        if ph == 0: s.melodie(M, floete, .32, .25)
        else: s.melodie(M, streich, .66, -.15); s.melodie(M, streich, .4, .4, -1); s.melodie(M, floete, .2, .2, 1)
        s.aus("zwilling_%d" % (ph + 1), 2.8 - .5 * ph, .3 - .05 * ph, 5600, .8)
def theater():      # The Shadow Theatre: Erzaehler-Shamisen, Holzklapper, eine Floete hinter dem Vorhang. Sechs Schlaege je Takt halb im Walzer, wie ein Uhrwerk
    BPM, N = 112, 12; W = [0, 0, -2, -2, 1, 1, 0, 0, -1, 3, -2, 0]; K = ["0..0..3.1.......", "0..0..b.0.......", "a..0..1.0.b.....", "b.....0.........", "0..3..5.3.......", "1..3..0.b.......", "0..0..3.1...0...", "b..a..0.........", "3..3..5.6.......", "5..3..1.3.......", "1..0..b.a.......", "0..............."]
    klack = lambda: schlagk(1150, .09, 60, .15, .5) + .7 * schlagk(1720, .09, 80, .1, .3)
    s = Stueck(BPM, N)
    for t, z in enumerate(K):
        s.zeile(t, z, shami, .5, -.2, -1); s.leg(chor(ton(W[t] - 10), 16 * s.s * 1.1, .9), t * 16, .2); s.leg(ODAIKO(), t * 16, .45)
        s.leg(klack(), t * 16 + 12, .3, .5); s.leg(klack(), t * 16 + 14, .2, .5) if t % 2 else None
        if t % 4 == 3: [s.leg(klack(), t * 16 + a, .12 + .03 * i, .5) for i, a in enumerate((4, 7, 9, 10.5, 11.5, 12.3, 13, 13.6, 14.2, 14.7, 15.1, 15.5))]
        if t % 3 == 1: s.leg(floete(ton(W[t] + 6), 7 * s.s), t * 16 + 6, .18, -.4)
    s.aus("theater_grund", 3.2, .36, 4300, .7)
    s = Stueck(BPM, N)
    for t in range(N):
        for i, g in ((0, 1.), (3, .55), (6, .8), (9, .5), (12, .75)): s.leg(ODAIKO(), t * 16 + i, .85 * g)
        for i in range(16): s.leg(SHIME() if i % 3 else TAIKO(), t * 16 + i, .46 if i % 3 == 0 else .16, .4 if i % 2 else -.4)
        for i in (5, 11, 14): s.leg(klack(), t * 16 + i, .38, .25)
        for i, n in enumerate([0, 1, 0, 3, 0, 1, 0, -1]): s.leg(stoss(ton(W[t] + n - 10), .28), t * 16 + i * 2, .6 if i % 3 == 0 else .36, .1)
        for i, l in ((0, 3.), (3, 3.), (6, 3.), (9, 3.), (12, 4.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .38)
    s.aus("theater_kampf", 1.5, .2, 4500, .74)
    s = Stueck(BPM, N); M = [(0, 0, 3, 1), (0, 1, 5, 1), (0, 2, 6, 2), (1, 0, 5, 3), (1, 3, 3, 1), (2, 0, 4, 4), (3, 0, 3, 2), (3, 2, 1, 2), (4, 0, 5, 1), (4, 1, 6, 1), (4, 2, 8, 2), (5, 0, 6, 4), (6, 0, 3, 2), (6, 2, 5, 2), (7, 0, 3, 4), (8, 0, 8, 2), (8, 2, 7, 2), (9, 0, 6, 4), (10, 0, 5, 1), (10, 1, 4, 1), (10, 2, 3, 2), (11, 0, 3, 3.8)]
    s.melodie(M, streich, .6, -.2); s.melodie(M, shami, .5, .2); s.melodie(M, streich, .36, .4, -1); s.aus("theater_weise", 2.6, .3, 4800, .72)
def spieler():      # The Puppeteer: ein Uhrwerk aus Holz, darueber die Geige, die immer einen Halbton danebengreift. Zweite Phase: Chor und doppelte Trommeln
    BPM, N = 132, 16; W = [0, 0, 1, 0, 3, 3, 1, 1, 0, 0, -1, -1, 1, 3, -1, 0]; um = lambda c, w: "." if c == "." else "edcba0123456789"[max(0, min(14, "edcba0123456789".index(c) + w))]
    K = ["0.0.1.0.3...1...", "0.0.1.0.b...a...", "0.0.3.0.5...3...", "1.1.0.b.0.1.3.1."]; klack = lambda f=1150: schlagk(f, .08, 65, .12, .5)
    M = [(0, 0, 5, 2), (0, 2, 6, 2), (1, 0, 5, 4), (2, 0, 8, 2), (2, 2, 7, 2), (3, 0, 6, 4), (4, 0, 8, 1), (4, 1, 9, 1), (4, 2, 10, 2), (5, 0, 8, 4), (6, 0, 6, 2), (6, 2, 4, 2), (7, 0, 5, 4)]; M = M + [(t + 8, v, min(n + (1 if t > 3 else 0), 11), l) for t, v, n, l in M]
    for ph in (0, 1):
        s = Stueck(BPM, N)
        for t in range(N):
            z = "".join(um(c, W[t]) for c in K[t % 4]); s.zeile(t, z, shami, .6, -.25, -1); s.zeile(t, z, lambda f: koto(f, 1.2), .3, .4)
            for i in range(0, 16, 2): s.leg(klack(1150 if i % 4 else 860), t * 16 + i, .26, .55 if i % 4 else -.55)
            if ph == 0:
                for i, g in ((0, 1.), (6, .6), (8, .8), (11, .5)): s.leg(ODAIKO(), t * 16 + i, .8 * g)
                for i, l in ((0, 5.), (6, 2.), (8, 6.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .4)
            else:
                for i in range(16): s.leg(SHIME() if i % 4 else TAIKO(), t * 16 + i, .55 if i % 4 == 0 else (.28 if i % 2 == 0 else .16), -.3 if i % 2 else .3)
                for i in (0, 3, 6, 10, 12): s.leg(stoss(ton(W[t] - 10), .3), t * 16 + i, .7)
                if t % 2 == 0: [s.leg(chor(ton(W[t] + q), 32 * s.s * 1.03, .2, True), t * 16, .3, p) for q, p in ((-10, 0.), (-5, -.3), (0, .4), (1, -.4))]
                if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .3 + .045 * i, 0) for i in range(8, 16)]
        if ph == 0: s.melodie(M, streich, .5, .2, -1)
        else: s.melodie(M, streich, .66, -.15); s.melodie(M, streich, .34, .4); s.melodie(M, floete, .18, .2, 1)
        s.aus("spieler_%d" % (ph + 1), 2.4 - .5 * ph, .27 - .04 * ph, 5000, .8)
def brand():      # The Burning Library: eine Lesemelodie, der das Papier unter den Fingern wegbrennt. Koto und tiefer Chor, im Kampf Trommeln wie stuerzende Regale
    BPM, N = 120, 12; W = [0, 0, 3, 3, -2, -2, 1, 1, 0, 0, -1, -1]
    K = ["0.3.5.3.0.3.5.3.", "0.3.6.3.0.3.5...", "1.3.5.3.1.3.5.3.", "1.3.6.5.3...1...", "b.0.3.0.b.0.3.0.", "b.0.5.3.0...b...", "0.3.5.3.0.3.6.3.", "0.5.6.5.3.1.0...", "3.5.8.5.3.5.8.5.", "3.5.6.5.3...1...", "b.1.3.1.b.1.3.1.", "a.b.1.b.a......."]
    s = Stueck(BPM, N)
    for t, z in enumerate(K):
        s.zeile(t, z, koto, .42, -.25, -1 if t % 4 > 1 else 0); s.leg(chor(ton(W[t] - 10), 16 * s.s * 1.1, .9), t * 16, .26); s.leg(ODAIKO(), t * 16, .5)
        if t % 2: s.leg(ODAIKO(), t * 16 + 10, .28); s.leg(streich(ton(W[t] - 5), 12 * s.s, .5), t * 16 + 4, .14, .4)
        if t % 4 == 2: s.leg(floete(ton(W[t] + 5), 9 * s.s), t * 16 + 5, .16, .5)
    s.aus("brand_grund", 3., .34, 4300, .7)
    s = Stueck(BPM, N)
    for t in range(N):
        for i, g in ((0, 1.), (3, .7), (6, .85), (8, .5), (11, .8), (14, .6)): s.leg(ODAIKO(), t * 16 + i, .9 * g)
        for i in range(16): s.leg(SHIME() if i % 4 else TAIKO(), t * 16 + i, .5 if i % 4 == 0 else (.24 if i % 2 == 0 else .13), .4 if i % 2 else -.4)
        for i in (0, 3, 6, 8, 11, 14): s.leg(stoss(ton(W[t] - 10), .3), t * 16 + i, .6, .1)
        for i, l in ((0, 6.), (6, 5.), (11, 5.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .42)
        if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .28 + .05 * (i - 8), -.2) for i in range(8, 16)]
    s.aus("brand_kampf", 1.5, .2, 4600, .76)
    s = Stueck(BPM, N); M = [(0, 0, 5, 3), (0, 3, 6, 1), (1, 0, 8, 4), (2, 0, 8, 1), (2, 1, 6, 1), (2, 2, 5, 2), (3, 0, 3, 4), (4, 0, 5, 3), (4, 3, 3, 1), (5, 0, 1, 2), (5, 2, 3, 2), (6, 0, 5, 2), (6, 2, 6, 2), (7, 0, 5, 4), (8, 0, 8, 2), (8, 2, 10, 2), (9, 0, 9, 1), (9, 1, 8, 1), (9, 2, 6, 2), (10, 0, 6, 1), (10, 1, 5, 1), (10, 2, 3, 2), (11, 0, 1, 3.8)]
    s.melodie(M, streich, .6, .2); s.melodie(M, koto, .5, -.3); s.melodie(M, streich, .34, -.3, -1); s.melodie(M, floete, .2, .1); s.aus("brand_weise", 2.6, .3, 4900, .72)
def archivar():      # The Archivist: er zaehlt. Ein Ostinato, das jede Runde eine Note mehr verzeichnet. Zweite Phase: das Verzeichnis brennt, alles doppelt
    BPM, N = 140, 16; W = [0, 0, 0, 1, 3, 3, 1, 0, -2, -2, -1, -1, 1, 1, 3, 1]
    M = [(0, 0, 5, 3), (0, 3, 6, 1), (1, 0, 8, 4), (2, 0, 9, 2), (2, 2, 8, 2), (3, 0, 6, 4), (4, 0, 8, 2), (4, 2, 10, 2), (5, 0, 9, 4), (6, 0, 6, 1), (6, 1, 5, 1), (6, 2, 3, 2), (7, 0, 5, 4)]; M = M + [(t + 8, v, n + (1 if t < 3 else 0), l) for t, v, n, l in M]
    for ph in (0, 1):
        s = Stueck(BPM, N)
        for t in range(N):
            z = ["0..0..1.0..0....", "0..0..1.0..3..1.", "0..0..1.0..3.5..", "0..0..1.3..5..6."][t % 4]; z = "".join(c if c == "." else "edcba0123456789"[max(0, min(14, "edcba0123456789".index(c) + W[t]))] for c in z)
            s.zeile(t, z, shami, .62, -.2, -1); s.zeile(t, z, lambda f: koto(f, 1.), .3, .35); s.leg(bass(ton(W[t] - 10), 7 * s.s), t * 16, .42); s.leg(bass(ton(W[t] - 10), 6 * s.s), t * 16 + 8, .36)
            for i, g in ((0, 1.), (3, .55), (8, .85), (11, .6)): s.leg(ODAIKO(), t * 16 + i, .95 * g)
            if ph == 0: [s.leg(schlagk(900 if i % 8 else 620, .06, 80, .2, .5), t * 16 + i, .2, .5) for i in range(0, 16, 4)]
            else:
                for i in range(16): s.leg(SHIME() if i % 4 else TAIKO(), t * 16 + i, .58 if i % 4 == 0 else (.3 if i % 2 == 0 else .17), -.35 if i % 2 else .35)
                for i in (0, 3, 6, 8, 11, 14): s.leg(stoss(ton(W[t] - 10), .28), t * 16 + i, .7)
                if t % 2 == 0: [s.leg(chor(ton(W[t] + q), 32 * s.s * 1.03, .2, True), t * 16, .3, p) for q, p in ((-10, 0.), (-5, -.35), (0, .4))]
            if t % 8 == 7: [s.leg(TAIKO(), t * 16 + i, .26 + .05 * (i - 6), 0) for i in range(6, 16)]
        if ph == 0: s.melodie(M, streich, .5, .2, -1); s.melodie(M, chor, .2, -.2)
        else: s.melodie(M, streich, .66, -.15); s.melodie(M, streich, .36, .4, -1); s.melodie(M, shami, .4, .3)
        s.aus("archivar_%d" % (ph + 1), 2.4 - .5 * ph, .27 - .04 * ph, 5000, .8)
def hof():      # The Court of Masks: Hofmusik. Stehende Akkorde wie aus einer Mundorgel, darueber eine Floete, die sich verbeugt. Im Kampf ein Tanz, der zu genau sitzt
    BPM, N = 108, 12; W = [0, 0, -2, -2, 1, 1, 0, 0, 3, 3, 1, -2]
    K = ["5...8...6.5.....", "....3.5...3.1...", "3...5...3.1.....", "....0.1...b.....", "4...6...8.6.....", "....4.6...4.3...", "5...8...9.8.6...", "..5...3...1.0...", "8...10"[:5] + "6...5......", "....6.8...6.5...", "4...6...4.3.....", "....1.0...b....."]
    s = Stueck(BPM, N)
    for t, z in enumerate(K):
        s.zeile(t, z, koto, .4, -.3)
        for q, p in ((0, -.5), (2, .5), (4, -.2), (5, .3)): s.leg(floete(ton(W[t] + q + 5), 15.5 * s.s), t * 16, .05, p)
        s.leg(chor(ton(W[t] - 10), 16 * s.s * 1.1, .9), t * 16, .2); s.leg(ODAIKO(), t * 16, .42); [s.leg(schlagk(980, .05, 90, .2, .5), t * 16 + i, g, .35) for i, g in ((8, .2), (11, .14), (13, .14), (14, .18))]
        if t % 4 == 3: s.leg(streich(ton(W[t]), 12 * s.s, .6), t * 16 + 4, .14, .4)
    s.aus("hof_grund", 3.4, .36, 5200, .68)
    s = Stueck(BPM, N)
    for t in range(N):
        for i, g in ((0, 1.), (4, .5), (6, .8), (10, .75), (12, .5)): s.leg(ODAIKO(), t * 16 + i, .85 * g)
        for i in range(16): s.leg(SHIME() if i % 2 else schlagk(980, .05, 90, .2, .5), t * 16 + i, .2 if i % 2 else (.34 if i % 4 == 0 else .2), .45 if i % 2 else -.45)
        for i, l in ((0, 5.), (6, 4.), (10, 6.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .44)
        for i in (0, 6, 10): s.leg(stoss(ton(W[t] - 10), .3), t * 16 + i, .5, -.1)
        s.zeile(t, "0.0.3.0.5.0.3.0.".replace("0", "a" if t % 2 else "0"), shami, .3, .3, -1 if t % 4 > 1 else 0)
        if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .26 + .05 * (i - 8), .2) for i in range(8, 16)]
    s.aus("hof_kampf", 1.5, .2, 4800, .74)
    s = Stueck(BPM, N); M = [(0, 0, 5, 2), (0, 2, 8, 2), (1, 0, 6, 1), (1, 1, 5, 3), (2, 0, 3, 2), (2, 2, 5, 2), (3, 0, 1, 4), (4, 0, 4, 2), (4, 2, 6, 2), (5, 0, 8, 1), (5, 1, 6, 3), (6, 0, 5, 2), (6, 2, 9, 2), (7, 0, 8, 4), (8, 0, 10, 2), (8, 2, 8, 2), (9, 0, 6, 1), (9, 1, 8, 1), (9, 2, 5, 2), (10, 0, 4, 2), (10, 2, 3, 2), (11, 0, 0, 3.8)]
    s.melodie(M, floete, .42, .15); s.melodie(M, koto, .5, -.3); s.melodie(M, streich, .4, .35, -1); s.aus("hof_weise", 2.8, .32, 5200, .72)
def regent():      # The Faceless Regent: eine Verbeugung in drei Takten, dann der Schlag. Zweite Phase: dieselbe Weise, aber niemand haelt mehr den Takt fuer ihn
    BPM, N = 132, 16; W = [0, 0, -2, -2, 1, 1, 0, 0, 3, 3, 1, 1, -2, -2, -1, 0]
    M = [(0, 0, 5, 2), (0, 2, 8, 2), (1, 0, 9, 1), (1, 1, 8, 3), (2, 0, 6, 2), (2, 2, 5, 2), (3, 0, 3, 4), (4, 0, 4, 2), (4, 2, 8, 2), (5, 0, 6, 4), (6, 0, 5, 1), (6, 1, 6, 1), (6, 2, 8, 2), (7, 0, 5, 4)]; M = M + [(t + 8, v, n + (2 if t in (0, 1, 4) else 0), l) for t, v, n, l in M]
    for ph in (0, 1):
        s = Stueck(BPM, N)
        for t in range(N):
            for i, g in (((0, 1.), (6, .7), (12, .8)) if ph == 0 else ((0, 1.), (3, .6), (6, .85), (9, .6), (12, .9), (14, .6))): s.leg(ODAIKO(), t * 16 + i, .95 * g); s.leg(stoss(ton(W[t] - 10), .3), t * 16 + i, .5 + .15 * ph)
            s.leg(bass(ton(W[t] - 10), 6 * s.s), t * 16, .44); s.leg(bass(ton(W[t] - 10), 5 * s.s), t * 16 + 6, .38); s.leg(bass(ton(W[t] - 5), 4 * s.s), t * 16 + 12, .32)
            for q, p in ((0, -.5), (2, .5), (5, 0.)): s.leg(floete(ton(W[t] + q + 5), 15.5 * s.s), t * 16, .045, p)
            s.zeile(t, ["0...3.0.5...3...", "0...3.0.6.5.3.1."][t % 2], lambda f: koto(f, 1.), .36, .35); [s.leg(schlagk(980, .05, 90, .2, .5), t * 16 + i, .3 if i == 0 else .18, -.5) for i in (0, 4, 8, 10, 12, 13, 14)]
            if ph:
                for i in range(16): s.leg(SHIME() if i % 4 else TAIKO(), t * 16 + i, .56 if i % 4 == 0 else (.3 if i % 2 == 0 else .16), -.35 if i % 2 else .35)
                s.zeile(t, "0.00.0.00.0.00.0" if t % 2 else "0.0.00.0.0.00.00", shami, .5, -.25, -1)
                if t % 2 == 0: [s.leg(chor(ton(W[t] + q), 32 * s.s * 1.03, .2, True), t * 16, .28, p) for q, p in ((-10, 0.), (-5, .35), (1, -.4))]
            if t % 8 == 7: [s.leg(TAIKO(), t * 16 + i, .26 + .05 * (i - 6), 0) for i in range(6, 16)]
        if ph == 0: s.melodie(M, floete, .4, .2); s.melodie(M, streich, .46, -.2, -1)
        else: s.melodie(M, streich, .66, -.15); s.melodie(M, floete, .3, .4, 1); s.melodie(M, chor, .22, 0.)
        s.aus("regent_%d" % (ph + 1), 2.6 - .5 * ph, .29 - .04 * ph, 5200, .8)
def hofraum():      # Der Palast: Holz arbeitet, Seide streift, irgendwo schlaegt eine Klapper. Im Thronsaal atmet etwas, das keinen Mund hat
    D_ = 16; n = D_ * SR; t = np.arange(n) / SR; well = lambda k, ph=0.: .5 + .5 * np.sin(TAU * k * t / D_ + ph)
    def feld(L, m=.3, raum=1.8, hell=8000): b = np.zeros((2, n)); [[leg(b[c], x, tt, g * (1 + (p if c else -p)), True) for c in (0, 1)] for x, tt, g, p in L]; return hall(b, raum, m, hell, True)
    zug = lambda a, lo=70, hi=480: np.array([filt(R(n), lo, hi) * (.5 + .5 * well(3, c)) * (.7 + .3 * well(7, c * 2)) for c in (0, 2)]) * a
    seide = lambda: filt(R(int(.9 * SR)), 2200, 7000) * huell(int(.9 * SR), .35, .5); balken = lambda: filt(saege(Z.uniform(60, 90), .7, 2, .02, .05), 140, 900) * huell(int(.7 * SR), .2, .4); klapper = lambda h=980: schlagk(h, .09, 70, .2, .5); wasser = lambda: np.array(filt(R(n), 500, 3200) * (.6 + .4 * well(9)))
    schreib("ort_maskengang", zug(.4) + feld([(klapper(700), a, .5, p) for a, p in ((2.1, -.6), (2.4, -.58), (9.3, .6))] + [(seide(), a, .3, p) for a, p in ((5.2, .5), (12.7, -.4))] + [(balken(), 7.4, .4, .2)], .5, 2.6), .28)
    schreib("ort_innenhof", zug(.45, 120, 900) + np.array([wasser(), wasser()]) * .12 + feld([(klapper(420), a, .9, -.5) for a in (4., 12.)] + [(floete(ton(8), 2.2), 6.5, .12, .6), (floete(ton(6), 2.6), 14., .1, .6)], .45, 2.2), .3)
    schreib("ort_ankleide", zug(.3) + feld([(seide(), a, .5, p) for a, p in ((1.4, -.6), (4.9, .5), (8.1, -.2), (11.6, .7), (14.3, -.5))] + [(glock, a, .1, p) for glock, a, p in ((schlagk(2400, .3, 8, .1, .2), 6.6, .4), (schlagk(2100, .3, 8, .1, .2), 13.2, -.4))], .4, 1.8), .28)
    schreib("ort_thronsaal", zug(.7, 45, 300) + feld([(chor(ton(-10), 8., 2.8), 0., .26, 0.), (chor(ton(-12), 8., 2.8), 8., .28, 0.)] + [(klapper(600), a, .6, p) for a, p in ((5.5, .5), (13.4, -.5))], .55, 3.8), .32); print("hofraum")
def feuer():      # Brennende Regale: Glut, die knistert, ein Zug durch lange Gaenge, Seiten, die irgendwo herunterfallen
    D_ = 16; n = D_ * SR; t = np.arange(n) / SR; well = lambda k, ph=0.: .5 + .5 * np.sin(TAU * k * t / D_ + ph)
    def feld(L, m=.3, raum=1.8, hell=8000): b = np.zeros((2, n)); [[leg(b[c], x, tt, g * (1 + (p if c else -p)), True) for c in (0, 1)] for x, tt, g, p in L]; return hall(b, raum, m, hell, True)
    knist = lambda a, dicht=.9996: np.array([filt((Z.random(n) > dicht) * R(n) * 40 + (Z.random(n) > .9985) * R(n) * 4, 800, 8000) for _ in (0, 1)]) * a
    zug = lambda a, lo=70, hi=480: np.array([filt(R(n), lo, hi) * (.5 + .5 * well(5, c)) * (.7 + .3 * well(11, c * 2)) for c in (0, 2)]) * a
    seite = lambda: filt(R(int(.35 * SR)), 1800, 8000) * huell(int(.35 * SR), .1, .2) * (.4 + .6 * np.abs(np.sin(TAU * 9 * T(.35)))); balken = lambda: filt(saege(Z.uniform(50, 75), .9, 2, .02, .05), 140, 1000) * huell(int(.9 * SR), .25, .45); sturz = lambda: filt(ODAIKO(), 0, 260)
    schreib("ort_regale", knist(.55) + zug(.5) + feld([(balken(), a, .6, p) for a, p in ((3.4, -.6), (11.2, .5))] + [(seite(), a, .4, p) for a, p in ((1.6, .7), (6.9, -.4), (13.1, .2))], .4, 2.2), .32)
    schreib("ort_lesesaal", knist(.28, .9998) + zug(.3) + feld([(seite(), a, .5, p) for a, p in ((2.2, -.5), (2.6, -.45), (8.8, .6), (14.1, .1))] + [(schlagk(620, .06, 90, .2, .5), 1. + 2 * i, .16, .5) for i in range(7)], .5, 3.), .28)
    schreib("ort_zettelkasten", knist(.4) + zug(.3, 120, 900) + feld([(schlagk(300, .1, 30, .4, .4), a, .6, p) for a, p in ((1.2, -.6), (1.5, -.55), (5.9, .5), (9.4, -.2), (9.6, -.2), (9.8, -.15), (14.2, .7))] + [(seite(), 12., .4, 0.)], .45, 2.4), .3)
    schreib("ort_archiv", knist(.6) + zug(.8, 50, 380) + feld([(sturz(), a, 1.3, p) for a, p in ((4.2, -.5), (12.6, .5))] + [(chor(ton(-10), 8., 2.5), 0., .3, 0.), (chor(ton(-9), 8., 2.5), 8., .26, 0.)], .5, 3.6), .34); print("feuer")
def dunkel():      # Ein Haus ohne Zuschauer: Kerzen, knarrende Balken, Seile, ferne Klapper, Atem im Parkett
    D_ = 16; n = D_ * SR; t = np.arange(n) / SR; well = lambda k, ph=0.: .5 + .5 * np.sin(TAU * k * t / D_ + ph)
    def feld(L, m=.3, raum=1.8, hell=8000): b = np.zeros((2, n)); [[leg(b[c], x, tt, g * (1 + (p if c else -p)), True) for c in (0, 1)] for x, tt, g, p in L]; return hall(b, raum, m, hell, True)
    luft = lambda a: np.array([filt(R(n), 60, 260) * (.6 + .4 * well(3, c)) for c in (0, 2)]) * a; knack = lambda: np.array([filt((Z.random(n) > .99985) * R(n) * 40, 700, 6000) for _ in (0, 1)])
    knarr = lambda lo=48, hi=70: filt(saege(Z.uniform(lo, hi), .9, 2, .02, .05), 140, 1000) * huell(int(.9 * SR), .25, .45); kl = lambda: schlagk(1150, .09, 60, .15, .5)
    atem = np.array([filt(R(n), 300, 1400) * (well(4, c * .4) ** 4) for c in (0, 1)])
    schreib("ort_saal", luft(.3) + atem * .22 + knack() * .05 + feld([(kl(), a, .5, .6) for a in (5., 5.7, 6.2, 6.5)] + [(knarr(), 11., .5, -.5)], .5, 3.), .26)
    schreib("ort_kulissen", luft(.3) + np.array([filt(R(n), 1800, 6000) * well(3, c) ** 6 for c in (0, 2)]) * .3 + knack() * .06 + feld([(knarr(90, 120), 3., .3, .7), (knarr(80, 110), 10.4, .35, -.7), (shami(ton(0)), 7., .25, .5), (shami(ton(-2)), 7.9, .2, .5)], .5, 3.), .26)
    schreib("ort_schnuerboden", luft(.35) + feld([(knarr(), a, .9, p) for a, p in ((.8, -.6), (3.9, .5), (7.3, -.2), (10.6, .7), (13.4, -.7))] + [(schlagk(240, .2, 20, .3, .6), a, .6, p) for a, p in ((5.5, .4), (12.2, -.4))], .45, 2.8), .3)
    schreib("ort_buehne", luft(.5) + atem * .3 + feld([(chor(ton(-10), 7., 2.), 0., .3, -.3), (chor(ton(-9), 7., 2.), 8., .26, .3), (kl(), 4., .4, -.6), (kl(), 12., .4, .6)], .5, 4.), .26); print("dunkel")
def ungemalt():      # The Unpainted: fast nichts. Ein Koto, das seine Melodie erst sucht, Atem, Bleistift. Die Weise ist die des Titels, unfertig
    BPM, N = 92, 12; W = [0, 0, -2, -2, -4, -4, -2, 0, 1, 1, -2, 0]; K = ["0.....3.........", "....5.....3.....", "1.....0.........", "......a.........", "b.....1...3.....", "........0.......", "0.....3...5.....", "......8.........", "6.....5.........", "....3.....1.....", "a.....b...0.....", "................"]
    stift = lambda: filt(R(int(.22 * SR)), 2200, 7000) * huell(int(.22 * SR), .05, .15) * .5
    s = Stueck(BPM, N)
    for t, z in enumerate(K):
        s.zeile(t, z, lambda f: koto(f, 2.6), .52, -.2); s.leg(chor(ton(W[t] - 10), 16 * s.s * 1.15, 1.1), t * 16, .17); s.leg(stift(), t * 16 + 6, .16, .5); s.leg(stift(), t * 16 + 7.4, .12, .5)
        if t % 3 == 2: s.leg(floete(ton(W[t] + 5), 10 * s.s), t * 16 + 4, .16, .35)
    s.aus("ungemalt_grund", 3.6, .42, 4600, .66)
    s = Stueck(BPM, N)
    for t in range(N):
        for i, g in ((0, 1.), (4, .5), (7, .7), (10, .85)): s.leg(ODAIKO(), t * 16 + i, .85 * g)
        for i in range(0, 16, 2): s.leg(SHIME(), t * 16 + i, .3 if i % 4 else .16, .4 if i % 4 else -.4)
        for i in range(16): s.leg(stift(), t * 16 + i, .22 if i % 4 == 2 else .07, -.5 if i % 2 else .5)
        for i, n in enumerate([0, 0, 1, 0, 3, 1, 0, -1]): s.leg(stoss(ton(W[t] + n - 10), .26), t * 16 + i * 2, .6 if i % 3 == 0 else .34, .1)
        for i, l in ((0, 4.), (4, 3.), (7, 3.), (10, 6.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .38)
    s.aus("ungemalt_kampf", 1.8, .24, 4500, .74)
    s = Stueck(BPM, N); M = [(0, 0, 5, 3), (0, 3, 6, 1), (1, 0, 8, 4), (2, 0, 7, 2), (2, 2, 5, 2), (3, 0, 6, 4), (4, 0, 3, 2), (4, 2, 5, 2), (5, 0, 6, 3), (5, 3, 5, 1), (6, 0, 3, 4), (7, 0, 8, 2), (7, 2, 10, 2), (8, 0, 9, 3), (8, 3, 8, 1), (9, 0, 6, 4), (10, 0, 5, 2), (10, 2, 3, 2), (11, 0, 5, 3.8)]
    s.melodie(M, streich, .56, -.2); s.melodie(M, lambda f, d: koto(f, 1.6), .4, .3); s.melodie(M, streich, .36, .4, -1); s.aus("ungemalt_weise", 2.8, .32, 4800, .72)
def shogun():      # The Shogun: Marsch. Auf jeden vierten Takt bleibt alles stehen, wie auf seinen Befehl
    BPM, N = 100, 16; W = [0, 0, -2, -2, 1, 1, 0, 0, 3, 3, 1, 1, -1, -1, 0, 0]
    M = [(0, 0, 3, 2), (0, 2, 5, 2), (1, 0, 6, 4), (2, 0, 5, 1), (2, 1, 6, 1), (2, 2, 8, 2), (4, 0, 9, 2), (4, 2, 8, 2), (5, 0, 6, 4), (6, 0, 5, 2), (6, 2, 3, 2), (8, 0, 8, 2), (8, 2, 10, 2), (9, 0, 11, 4), (10, 0, 9, 1), (10, 1, 8, 1), (10, 2, 6, 2), (12, 0, 8, 3), (12, 3, 9, 1), (13, 0, 10, 4), (14, 0, 8, 2), (14, 2, 6, 2)]
    for ph in (0, 1):
        s = Stueck(BPM, N)
        for t in range(N):
            if t % 4 == 3: s.leg(ODAIKO(), t * 16, 1.1); s.leg(chor(ton(W[t] - 10), 15 * s.s, .05), t * 16, .5); [s.leg(KANTE(), t * 16 + 12 + i, .5 + .1 * i) for i in (0, 2, 3)] if ph else None; continue
            for i, g in ((0, 1.), (3, .5), (4, .7), (8, .9), (11, .5), (12, .7), (14, .6)): s.leg(ODAIKO() if i % 4 == 0 else TAIKO(), t * 16 + i, .85 * g)
            for i in range(0, 16, 1 if ph else 2): s.leg(SHIME(), t * 16 + i, .34 if i % 4 == 0 else .18, .35 if i % 2 else -.35)
            for i in ((0, 4, 8, 12) if not ph else (0, 3, 4, 7, 8, 11, 12, 14)): s.leg(stoss(ton(W[t] - 10), .34), t * 16 + i, .72)
            for i, l in ((0, 4.), (4, 4.), (8, 3.), (11, 5.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .42)
            if t % 4 == 0: [s.leg(chor(ton(W[t] + q), 46 * s.s, .25, bool(ph)), t * 16, .26, p) for q, p in (((-5, -.3), (0, .3)) if not ph else ((-10, 0.), (-5, -.35), (0, .35), (3, 0.)))]
        s.melodie(M, streich, .56, .1, -1 if not ph else 0); s.melodie(M, shami, .5, -.3, -1)
        if ph: s.melodie(M, streich, .4, .4, -1); s.melodie(M, floete, .2, .2, 1)
        s.aus("shogun_%d" % (ph + 1), 2.5 - .4 * ph, .28 - .04 * ph, 4900, .8)
def maler():      # The Painter: das Lied des Titels, von allen Werkzeugen gespielt. Erst Solo, dann bricht es auf
    BPM, N = 120, 16; W = [0, 0, -2, -2, -4, -4, -2, -2, 1, 1, 0, 0, -1, -1, -2, 0]; um = lambda c, w: "." if c == "." else "edcba0123456789"[max(0, min(14, "edcba0123456789".index(c) + w))]
    K = ["0.3.5.3.6.5.3.5.", "0.3.5.8.6.5.3.1."]; M = [(0, 0, 5, 3), (0, 3, 6, 1), (1, 0, 8, 4), (2, 0, 7, 2), (2, 2, 5, 2), (3, 0, 6, 4), (4, 0, 3, 2), (4, 2, 5, 2), (5, 0, 6, 3), (5, 3, 5, 1), (6, 0, 3, 2), (6, 2, 5, 2), (7, 0, 6, 4), (8, 0, 8, 2), (8, 2, 10, 2), (9, 0, 11, 3), (9, 3, 10, 1), (10, 0, 8, 2), (10, 2, 6, 2), (11, 0, 8, 4), (12, 0, 9, 2), (12, 2, 8, 2), (13, 0, 6, 2), (13, 2, 5, 2), (14, 0, 3, 2), (14, 2, 4, 2), (15, 0, 5, 3.8)]
    for ph in (0, 1):
        s = Stueck(BPM, N)
        for t in range(N):
            z = "".join(um(c, W[t]) for c in K[t % 2]); s.zeile(t, z, lambda f: koto(f, 1.4), .48, .35)
            for i, l in ((0, 6.), (6, 4.), (10, 6.)): s.leg(bass(ton(W[t] - 10), l * s.s), t * 16 + i, .4)
            if not ph:
                for i, g in ((0, 1.), (6, .55), (10, .7)): s.leg(ODAIKO(), t * 16 + i, .8 * g)
                for i in range(2, 16, 4): s.leg(SHIME(), t * 16 + i, .24, .35)
            else:
                s.zeile(t, z, shami, .4, -.35, -1)
                for i in range(16): s.leg(SHIME() if i % 4 else TAIKO(), t * 16 + i, .55 if i % 4 == 0 else (.28 if i % 2 == 0 else .15), -.3 if i % 2 else .3)
                for i in (0, 3, 6, 8, 11, 14): s.leg(stoss(ton(W[t] - 10), .3), t * 16 + i, .66)
                if t % 2 == 0: [s.leg(chor(ton(W[t] + q), 32 * s.s * 1.03, .2, True), t * 16, .3, p) for q, p in ((-10, 0.), (-5, -.35), (0, .35), (3, 0.))]
                if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .3 + .045 * i, 0) for i in range(8, 16)]
        if not ph: s.melodie(M, floete, .4, -.1); s.melodie(M, streich, .3, .3, -1)
        else: s.melodie(M, streich, .68, -.1); s.melodie(M, streich, .36, .4, -1); s.melodie(M, floete, .22, .2, 1)
        s.aus("maler_%d" % (ph + 1), 2.8 - .7 * ph, .32 - .07 * ph, 5200, .8)
def leer():      # Ein Blatt auf einem Tisch: Bleistift, Papier, eine Uhr im Nebenzimmer, Kerze
    D_ = 16; n = D_ * SR; t = np.arange(n) / SR; well = lambda k, ph=0.: .5 + .5 * np.sin(TAU * k * t / D_ + ph)
    def feld(L, m=.3, raum=1.8, hell=8000): b = np.zeros((2, n)); [[leg(b[c], x, tt, g * (1 + (p if c else -p)), True) for c in (0, 1)] for x, tt, g, p in L]; return hall(b, raum, m, hell, True)
    luft = lambda a: np.array([filt(R(n), 80, 420) * (.6 + .4 * well(2, c)) for c in (0, 2)]) * a; st = lambda d=.5: filt(R(int(d * SR)), 1800, 6500) * huell(int(d * SR), .08, d * .5) * (.6 + .4 * np.sin(TAU * 9 * np.arange(int(d * SR)) / SR)); rasch = lambda: filt(R(int(.5 * SR)) * (Z.random(int(.5 * SR)) > .8), 900, 7000) * huell(int(.5 * SR), .1, .3); uhr_ = lambda: schlagk(1900, .05, 120, .05, .4)
    schreib("ort_skizze", luft(.24) + feld([(st(.4 + .2 * (i % 3)), a, .3, .6) for i, a in enumerate((1., 1.7, 2.2, 6.1, 6.9, 11., 11.5, 12.3))] + [(rasch(), 9., .5, -.6)], .4, 2.4), .24)
    schreib("ort_linien", luft(.24) + feld([(st(1.3), a, .26, p) for a, p in ((.6, -.6), (4.6, .6), (8.6, -.6), (12.6, .6))] + [(koto(ton(0), 3.), 6.8, .3, .2), (koto(ton(3), 3.), 14.8, .24, -.2)], .45, 3.), .24)
    schreib("ort_zelt", luft(.3) + np.array([filt((Z.random(n) > .9997) * R(n) * 40, 700, 6000) for _ in (0, 1)]) * .07 + feld([(ODAIKO(), a, .3, .2) for a in (0., 1.1, 8., 9.1)] + [(filt(R(int(1.6 * SR)), 120, 700) * huell(int(1.6 * SR), .6, .8), a, .5, p) for a, p in ((3., -.5), (11.5, .5))], .5, 3.2), .28)
    schreib("ort_pult", luft(.2) + feld([(uhr_(), i * 1., .3 if i % 2 == 0 else .2, .7) for i in range(16)] + [(rasch(), 5.3, .35, -.5), (st(.9), 10.4, .2, -.2)], .4, 2.6), .2); print("leer")
def kalt():      # Wind ueber Schnee, Eis das arbeitet, Glocken eines Klosters, und fast nichts auf dem Gipfel
    D_ = 16; n = D_ * SR; t = np.arange(n) / SR; well = lambda k, ph=0.: .5 + .5 * np.sin(TAU * k * t / D_ + ph)
    def feld(L, m=.3, raum=1.8, hell=8000): b = np.zeros((2, n)); [[leg(b[c], x, tt, g * (1 + (p if c else -p)), True) for c in (0, 1)] for x, tt, g, p in L]; return hall(b, raum, m, hell, True)
    wind = lambda a, lo=250, hi=1500: np.array([filt(R(n), lo, hi) * (.25 + well(2, c) * well(3, 1.7 + c) * 1.3) + filt(R(n), 2500, 6000) * .12 * well(5, c) ** 2 for c in (0, .9)]) * a
    gl = lambda f, d=3.: np.sum([a * np.sin(TAU * f * r * T(d)) * np.exp(-T(d) * k) for r, a, k in ((1, 1, 1.2), (2.76, .4, 2.2), (5.4, .2, 4.))], 0) * np.minimum(T(d) * 300, 1)
    eis = lambda f: np.sin(TAU * np.cumsum(f * (.35 + .65 * np.exp(-T(.9) * 9))) / SR) * np.exp(-T(.9) * 6)
    schreib("ort_hang", wind(1.2), .32); schreib("ort_kloster", wind(.7, 200, 1100) + feld([(gl(392), a, .5, p) for a, p in ((1.2, -.5), (6.9, .5), (12.1, -.2))] + [(gl(523, 2.), 7.3, .25, .6), (gl(98, 4.), 2., .7, 0)], .5, 3.4), .3)
    schreib("ort_eissee", wind(.6) + feld([(eis(f), a, g, p) for f, a, g, p in ((900, 2., .8, -.7), (620, 5.3, 1., .5), (1400, 8.8, .4, -.3), (480, 11.6, 1., .8), (1100, 11.9, .4, .6), (760, 14.1, .6, -.5))], .6, 4.), .3)
    schreib("ort_gipfel", wind(.5, 120, 600) + feld([(chor(ton(-5), 7., 2.), 0., .3, -.3), (chor(ton(-2), 7., 2.), 8., .3, .3)], .5, 4.), .24); print("kalt")
def nass_():      # Regen auf Stroh, Wasser unter Planken, eine Glocke irgendwo unten, und die stille Werkstatt
    D_ = 16; n = D_ * SR; t = np.arange(n) / SR; well = lambda k, ph=0.: .5 + .5 * np.sin(TAU * k * t / D_ + ph)
    def feld(L, m=.3, raum=1.8, hell=8000): b = np.zeros((2, n)); [[leg(b[c], x, tt, g * (1 + (p if c else -p)), True) for c in (0, 1)] for x, tt, g, p in L]; return hall(b, raum, m, hell, True)
    def tropf(z, lo, hi, a, lang=.03): return [(np.sin(TAU * (f * T(d) + f * 7 * T(d) ** 2)) * np.sin(np.pi * T(d) / d), Z.uniform(0, D_), Z.uniform(.2, 1.) * a, Z.uniform(-.9, .9)) for f, d in zip(Z.uniform(lo, hi, z), Z.uniform(lang * .5, lang * 1.6, z))]
    regen = lambda a: np.array([filt(R(n), 700, 9000) * .5 + filt(R(n), 120, 700) * .3 for _ in (0, 1)]) * a; platsch = lambda k: np.array([filt(R(n), 90, 520) * (well(k, c) ** 3) for c in (0, 1.3)])
    G = lambda f: np.sum([a * np.sin(TAU * f * r * T(4.)) * np.exp(-T(4.) * k) for r, a, k in ((1, 1, .9), (1.2, .5, 1.2), (2, .5, 1.6), (3, .2, 2.4))], 0) * np.minimum(T(4.) * 30, 1)
    knarr = lambda: filt(saege(Z.uniform(55, 80), .7, 2, .02, .05), 160, 1100) * huell(int(.7 * SR), .2, .4)
    schreib("ort_gasse", regen(.55) + feld(tropf(420, 700, 2600, .5)), .3)
    schreib("ort_steg", regen(.38) + platsch(6) * 1.3 + feld(tropf(160, 400, 1500, .6, .05) + [(knarr(), a, .8, p) for a, p in ((1.8, -.5), (6.4, .6), (11.9, -.2))]), .32)
    schreib("ort_schrein", regen(.3) + feld([(G(147), 2., .5, .3), (G(147), 10., .35, .3)] + tropf(260, 600, 2200, .45), .45, 3.2), .28)
    schreib("ort_glocke", platsch(4) * 1.1 + regen(.22) + feld([(G(73), 1., 1., 0), (G(73), 9., .8, 0)] + tropf(90, 300, 1100, .7, .07), .5, 3.4), .32)
    knack = np.array([filt((Z.random(n) > .99985) * R(n) * 40, 700, 6000) for _ in (0, 1)]); schreib("ort_werkstatt", knack * .06 + np.array([filt(R(n), 60, 300) * (.6 + .4 * well(5, c)) for c in (0, 2)]) * .22 + feld([(koto(ton(k), 3.), a, .22, p) for k, a, p in ((0, 1., -.4), (3, 2.4, .3), (5, 6.2, .1), (4, 9.5, -.3), (1, 12.8, .4))], .45, 3.), .26); print("nass")
def titel():
    s = Stueck(66, 12); K = ["0.3.5...3.4.....", "2.3.5.7...6.5...", "1.3.6...4.3.....", "b.0.3...2.1.....", "0.3.5...7.5.....", "4.5.7.9...8.7...", "1.4.6...7.6.....", "b.1.3.6.....5...", "0.3.5.8...7.5...", "a.2.4...3.2.....", "b.0.3...1.b.....", "0..............."]
    for t, z in enumerate(K): s.zeile(t, z, lambda f: koto(f, 3.2), .75, -.3); s.zeile(t, z[0] + "." * 15, lambda f: koto(f, 4.), .8, -.1, -1)
    s.melodie([(1, 0, 5, 3), (1, 3, 6, .5), (1, 3.5, 5, .5), (2, 0, 3, 4), (3, 1, 2, 1), (3, 2, 3, 2), (4, 0, 5, 3.5), (5, 0, 7, 3), (5, 3, 8, 1), (6, 0, 6, 4), (7, 0, 5, 1), (7, 1, 4, 1), (7, 2, 3, 2), (8, 0, 8, 3), (8, 3, 7, 1), (9, 0, 4, 2), (9, 2, 5, 2), (10, 0, 3, 3), (10, 3, 1, 1), (11, 0, 0, 3.5)], floete, .34, .35)
    for t, n, l in ((0, 0, 2), (2, 1, 1), (3, -2, 1), (4, 0, 1), (5, -1, 1), (6, 1, 1), (7, -2, 1), (8, 0, 1), (9, -1, 1), (10, -2, 1), (11, 0, 1)): [s.leg(chor(ton(n + q), l * 16 * s.s * 1.1, .9), t * 16, .22, p, 0.) for q, p in ((-10, 0.), (-5, -.4), (-2, .4))]
    for t in range(0, 12, 2): s.leg(ODAIKO(), t * 16, .7); s.leg(ODAIKO(), t * 16 + 3, .35)
    s.aus("musik_titel", 3.6, .38, 5000, .72)
    def einmal(name, d, L): b = np.zeros((2, int(d * SR))); [[leg(b[c], x, t, g * (1 + (p if c else -p))) for c in (0, 1)] for x, t, g, p in L]; schreib(name, hall(b, 3.2, .34, 5000), .85); print(name)
    G = lambda: np.sum([a * np.sin(TAU * f * T(5.)) * np.exp(-T(5.) * k) for f, a, k in ((73.4, 1, .6), (110, .7, .8), (146.8, .5, 1.), (220, .3, 1.5))], 0)
    einmal("sieg", 6.5, [(koto(ton(n), 2.6), .05 + i * .07, .5, -.5 + i * .09) for i, n in enumerate(range(-5, 11))] + [(ODAIKO(), 1.2, 1.4, 0), (G(), 1.2, .5, 0)] + [(streich(ton(n), 4.2, .15), 1.2, g, p) for n, g, p in ((-5, .6, 0), (-2, .5, -.4), (0, .5, .4), (5, .5, -.2), (8, .4, .3))] + [(floete(ton(8), 1.), 1.3, .3, .3), (floete(ton(10), 2.8), 2.3, .34, .3)])
    einmal("tod", 6.5, [(ODAIKO(), 0, 1.5, 0), (ODAIKO(), .55, .8, 0), (ODAIKO(), 2.4, 1., 0)] + [(chor(ton(n), 4.6, .3), 0, .5, p) for n, p in ((-10, 0), (-9, .3), (-5, -.3), (-3, .2))] + [(floete(ton(n), l), t, .34, .2) for n, t, l in ((6, .5, .9), (5, 1.35, .9), (3, 2.2, .8), (1, 2.95, 1.), (0, 3.9, 2.2))] + [(koto(ton(-10), 3.5), 2.4, .8, -.2)])
# Was man an jedem Ort hoert, wenn die Klingen schweigen. Nahtlose Schleifen
def natur():
    D_ = 16; n = D_ * SR; t = np.arange(n) / SR; well = lambda k, ph=0.: .5 + .5 * np.sin(TAU * k * t / D_ + ph)
    def feld(L, m=.3, raum=1.8, hell=8000): b = np.zeros((2, n)); [[leg(b[c], x, tt, g * (1 + (p if c else -p)), True) for c in (0, 1)] for x, tt, g, p in L]; return hall(b, raum, m, hell, True)
    blaetter = lambda a: np.array([filt(R(n), 1400, 7500) * (well(3, c) * well(5, 1 + c)) ** 1.5 * a for c in (0, 1.1)])
    def vogel(f, art=0): d = .09; x = T(d); s_ = [np.sin(TAU * np.cumsum(f * (1 + (.25 if (i + art) % 2 else -.18) * x / d)) / SR) * np.sin(np.pi * x / d) for i in range(3 + art)]; return np.concatenate([np.append(q, np.zeros(int(.045 * SR))) for q in s_])
    def grille(f): x = T(.028); q = np.append(np.sin(TAU * f * x) * np.sin(np.pi * x / .028), np.zeros(int(.018 * SR))); return np.concatenate([q] * 4)
    zik = np.array([filt(R(n), 4200, 7200) * (.35 + .65 * np.abs(np.sin(np.pi * 43 * t))) * (.25 + .75 * well(2, c) ** 2) for c in (0, .8)])
    schreib("ort_arena", zik * .5 + blaetter(.5) + feld([(vogel(Z.uniform(2300, 3000)), a, .5, Z.uniform(-.7, .7)) for a in (3.1, 9.4, 13.2)]), .3)
    knarr = lambda: filt(saege(Z.uniform(70, 95), .5, 2, .02, .05), 200, 1400) * huell(int(.5 * SR), .15, .3) * .6; schreib("ort_hain", blaetter(1.3) + feld([(vogel(Z.uniform(2800, 4200), i % 2), Z.uniform(0, 15), Z.uniform(.3, .8), Z.uniform(-.9, .9)) for i in range(9)] + [(knarr(), a, 1., p) for a, p in ((2.2, -.6), (7.9, .5), (12.6, -.2))] + [(schlagk(310, .12, 34, .3, .5), a, .35, p) for a, p in ((5.1, .7), (5.32, .7), (10.8, -.5))]), .34)
    ruf = lambda f: np.sin(TAU * np.cumsum(f * (1 - .08 * T(.7))) / SR) * huell(int(.7 * SR), .1, .35)
    schreib("ort_graeber", np.array([filt(R(n), 500, 9000) * .5 + filt(R(n), 90, 500) * .35 for _ in (0, 1)]) + feld([(np.sin(TAU * (f * T(.02) + f * 9 * T(.02) ** 2)) * np.sin(np.pi * T(.02) / .02), Z.uniform(0, 16), Z.uniform(.1, .6), Z.uniform(-.9, .9)) for f in Z.uniform(1200, 3800, 500)] + [(ruf(392), 4.2, .5, .4), (ruf(349), 5., .55, .4), (ruf(392), 11.7, .3, -.6)], .4, 3.), .28)
    rinnt = feld([(np.sin(TAU * (f * T(d) + f * 5 * T(d) ** 2)) * np.sin(np.pi * T(d) / d), Z.uniform(0, 16), Z.uniform(.05, .3), Z.uniform(-.2, .9)) for f, d in zip(Z.uniform(500, 1700, 420), Z.uniform(.015, .05, 420))], .25)
    tock = lambda: schlagk(420, .5, 13, .2, .5) + .6 * schlagk(655, .5, 20, .1, .2); schreib("ort_garten", rinnt * .8 + blaetter(.22) + feld([(tock(), 6., 1.6, .5), (tock(), 6.21, .4, .5), (vogel(3300), 1.7, .5, -.6), (vogel(3650, 1), 12.4, .4, -.4)], .4, 2.6), .34)
    knack = np.array([filt((Z.random(n) > .99975) * R(n) * 40 + (Z.random(n) > .998) * R(n) * 5, 700, 7000) for _ in (0, 1)]); schreib("ort_burg", knack * .5 + np.array([filt(R(n), 60, 420) * (.6 + .4 * well(7, c)) for c in (0, 2)]) * .5 + feld([(filt(ODAIKO(), 0, 300), a, 1.1, -.5) for a in (1., 1.9, 9., 9.9)], .5, 3.), .34); print("natur")
def meer():      # The Ink Sea: 92 Schlaege, wiegend. Ein Bordun wie ein Nebelhorn, Koto in Dreiern, im Kampf rudern Trommeln im Takt
    BPM, N = 92, 12; W = [0, 0, -4, -4, -2, -2, 0, 0, 3, 3, -2, -2]
    K = ["0..3..5..7..5.3.", "....5..3..0.....", "3..5..8..7..5...", "..3...1..0......", "0..3..7..8..7.5.", "....7..5..3.....", "5..8..10" + "..8.."[:5] + "...", "..7...5..3......", "8..7..5..3..5.7.", "....8..7..3.....", "3..5..7..5..3...", "..1...0........."]
    s = Stueck(BPM, N)
    for t, z in enumerate(K):
        s.zeile(t, z, koto, .4, -.25); s.leg(chor(ton(W[t] - 12), 16 * s.s * 1.15, 1.2), t * 16, .3); s.leg(streich(ton(W[t] + 7 - 12), 14 * s.s, .8), t * 16 + 2, .1, .4); s.leg(ODAIKO(), t * 16, .38); s.leg(ODAIKO(), t * 16 + 6, .2)
        if t % 2: s.leg(floete(ton(W[t] + 12), 9 * s.s), t * 16 + 4, .07, .5)
    s.aus("meer_grund", 4., .42, 4600, .68)
    s = Stueck(BPM, N)
    for t in range(N):
        for i, g in ((0, 1.), (3, .55), (6, .85), (8, .9), (11, .55), (14, .8)): s.leg(ODAIKO(), t * 16 + i, .9 * g)
        for i in range(16): s.leg(SHIME() if i % 3 else TAIKO(), t * 16 + i, .18 if i % 3 else .36, .4 if i % 2 else -.4)
        for i, l in ((0, 6.), (6, 5.), (11, 5.)): s.leg(bass(ton(W[t] - 12), l * s.s), t * 16 + i, .46)
        for i in (0, 6, 8, 14): s.leg(stoss(ton(W[t] - 12), .3), t * 16 + i, .46, .1)
        s.zeile(t, ["0..0..3..0..5.3.", "0..0..7..5..3.1."][t % 2], shami, .32, -.3, -1 if t % 4 > 1 else 0)
        if t % 4 == 3: [s.leg(TAIKO(), t * 16 + i, .26 + .05 * (i - 8), .2) for i in range(8, 16)]
    s.aus("meer_kampf", 1.6, .22, 4800, .74)
    s = Stueck(BPM, N); M = [(0, 0, 7, 3), (0, 3, 5, 1), (1, 0, 3, 4), (2, 0, 8, 2), (2, 2, 7, 2), (3, 0, 5, 4), (4, 0, 7, 1), (4, 1, 8, 1), (4, 2, 10, 2), (5, 0, 8, 2), (5, 2, 7, 2), (6, 0, 12, 3), (6, 3, 10, 1), (7, 0, 7, 4), (8, 0, 8, 2), (8, 2, 7, 2), (9, 0, 5, 2), (9, 2, 3, 2), (10, 0, 5, 2), (10, 2, 1, 2), (11, 0, 0, 3.8)]
    s.melodie(M, floete, .46, .1); s.melodie(M, koto, .42, -.35); s.melodie(M, streich, .42, .3, -1); s.aus("meer_weise", 3.4, .38, 5000, .72)
def faehrmann():      # The Ferryman: ein Ruderschlag je Takt, schwer und ohne Eile. Zweite Phase: derselbe Schlag, aber das Wasser steigt
    BPM, N = 112, 16; W = [0, 0, -4, -4, -2, -2, 0, 0, 3, 3, 1, 1, -4, -4, -1, 0]
    M = [(0, 0, 0, 2), (0, 2, 3, 2), (1, 0, 7, 3), (1, 3, 5, 1), (2, 0, 8, 2), (2, 2, 7, 2), (3, 0, 3, 4), (4, 0, 5, 2), (4, 2, 8, 2), (5, 0, 10, 4), (6, 0, 7, 2), (6, 2, 5, 2), (7, 0, 0, 4)]; M = M + [(t + 8, v, n + (3 if t in (0, 1, 2) else 0), l) for t, v, n, l in M]
    for ph in (0, 1):
        s = Stueck(BPM, N)
        for t in range(N):
            for i, g in (((0, 1.), (3, .5), (8, .9), (11, .5)) if ph == 0 else ((0, 1.), (3, .6), (6, .8), (8, .95), (11, .6), (14, .8))): s.leg(ODAIKO(), t * 16 + i, g); s.leg(stoss(ton(W[t] - 12), .35), t * 16 + i, .5 + .15 * ph)
            s.leg(bass(ton(W[t] - 12), 8 * s.s), t * 16, .48); s.leg(bass(ton(W[t] - 12), 7 * s.s), t * 16 + 8, .42); s.leg(chor(ton(W[t] - 12), 16 * s.s * 1.05, .3 if ph else .9, bool(ph)), t * 16, .3)
            s.zeile(t, ["0..3..7..3..5...", "0..3..8..7..3.1."][t % 2], lambda f: koto(f, 1.), .36, .35); s.leg(schlagk(620, .5, 12, .2, .4), t * 16 + 4, .3, -.5); s.leg(schlagk(620, .5, 12, .2, .4), t * 16 + 12, .3, .5)
            if ph:
                for i in range(16): s.leg(SHIME() if i % 4 else TAIKO(), t * 16 + i, .5 if i % 4 == 0 else (.28 if i % 2 == 0 else .15), -.35 if i % 2 else .35)
                s.zeile(t, "0..0..0.0..0..0." if t % 2 else "0.00..0.0.00..0.", shami, .5, -.25, -1)
            if t % 8 == 7: [s.leg(TAIKO(), t * 16 + i, .26 + .05 * (i - 6), 0) for i in range(6, 16)]
        s.melodie(M, streich, .5, .2, -1); s.melodie(M, floete if ph == 0 else koto, .42, -.2); s.aus(f"faehrmann_{ph + 1}", 2.2, .26, 5000 + 800 * ph, .76)
def seeraum():      # Wasser unter Planken, Taue, Moewen weit weg, eine Boje, die niemand laeutet
    D_ = 16; n = D_ * SR; t = np.arange(n) / SR; well = lambda k, ph=0.: .5 + .5 * np.sin(TAU * k * t / D_ + ph)
    def feld(L, m=.3, raum=1.8, hell=8000): b = np.zeros((2, n)); [[leg(b[c], x, tt, g * (1 + (p if c else -p)), True) for c in (0, 1)] for x, tt, g, p in L]; return hall(b, raum, m, hell, True)
    see = lambda a, k=4: np.array([filt(R(n), 180, 2600) * well(k, c * 1.3) ** 2 + .5 * filt(R(n), 60, 300) * (.5 + .5 * well(3, c)) for c in (0, 1)]) * a; tau = lambda: filt(saege(Z.uniform(45, 70), 1.1, 2, .03, .06), 120, 800) * huell(int(1.1 * SR), .3, .6); boje = lambda h=640: schlagk(h, 1.6, 3.2, .1, .2); vogel = lambda f: np.sin(TAU * np.cumsum(f * (1 - .35 * T(.55) / .55 + .05 * np.sin(TAU * 7 * T(.55)))) / SR) * np.sin(np.pi * T(.55) / .55) ** 1.5; platsch = lambda: filt(R(int(.4 * SR)), 400, 3000) * huell(int(.4 * SR), .03, .3)
    schreib("ort_kai", see(.6) + feld([(tau(), a, .5, p) for a, p in ((2.6, -.5), (9.9, .5))] + [(vogel(2100), a, .25, p) for a, p in ((5.2, .6), (5.9, .65), (13.1, -.6))] + [(platsch(), 7.7, .5, .3)], .4, 2.4), .32)
    schreib("ort_flotte", see(.4, 5) + feld([(tau(), a, .7, p) for a, p in ((1.2, -.6), (4.1, .4), (7.3, -.2), (10.8, .6), (14., -.4))] + [(schlagk(300, .2, 16, .3, .3), a, .7, p) for a, p in ((3., .5), (3.3, .5), (11.6, -.5))], .4, 2.2), .3)
    schreib("ort_wrack", see(.8, 6) + np.array([filt(R(n), 300, 900) * well(2, c * 2) ** 2 for c in (0, 1)]) * .3 + feld([(tau(), a, 1., p) for a, p in ((3.4, -.4), (11.1, .5))] + [(boje(420), 6.5, .5, .6)], .5, 3.), .32)
    schreib("ort_faehre", see(.5, 3) + feld([(boje(), a, .5, p) for a, p in ((2., -.5), (10., .5))] + [(chor(ton(-12), 8., 2.8), 0., .22, 0.), (chor(ton(-16), 8., 2.8), 8., .24, 0.)], .55, 3.8), .32); print("seeraum")
for n in sys.argv[sys.argv.index("--") + 1:]: {"natur": natur, "kampf": kampf, "boss": boss, "reiher": reiher, "titel": titel, "glocke": glocke, "dorf": dorf, "nass": nass_, "pass": pass_, "zwilling": zwilling, "kalt": kalt, "theater": theater, "spieler": spieler, "dunkel": dunkel, "ungemalt": ungemalt, "shogun": shogun, "maler": maler, "leer": leer, "brand": brand, "archivar": archivar, "feuer": feuer, "hof": hof, "regent": regent, "hofraum": hofraum, "meer": meer, "faehrmann": faehrmann, "seeraum": seeraum}[n]()
