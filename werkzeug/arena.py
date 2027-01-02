# Baut alle Raeume und das Tor.   blender -b --factory-startup -P werkzeug/arena.py -- [raum ...]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from math import sin, cos, pi, radians as rad
Z = np.random.default_rng(7); W0 = rad(33); EU, EV = V(cos(W0), sin(W0), 0), V(-sin(W0), cos(W0), 0); UP = V(0, 0, 1)
F = lambda u, v, z=0.: EU * u + EV * v + UP * z            # Wegrichtung u, quer v
KREIS = []; frei = lambda p, r: all(math.hypot(p[0] - k[0], p[1] - k[1]) > r + k[2] for k in KREIS)
RM = np.stack([EU, EV, UP], 1)
LICHT = []      # Orte der Lampen und Feuer: x, y, Hoehe, Staerke
def licht(p, z, st=1.): LICHT.append([float(p[0]), float(p[1]), float(z), float(st)])
HAUFEN = []
def haufen(p, r): HAUFEN.append([float(p[0]), -float(p[1]), float(r)]); zyl(p, r)      # gemeinsames Hindernis mehrerer Dinge, faellt mit dem letzten
def zyl(p, r): KREIS.append([float(p[0]), float(p[1]), float(r)])

# ---- Zerstoerbare Gegenstaende. Jedes Ding merkt sich, welche Punkte und Dreiecke der Raumnetze ihm gehoeren; scripts/welt.gd blendet sie aus und laesst Stuecke fallen.
# art: bambus, stab, kiefer (ein Stumpf bleibt), holz, ton, papier, stein, schnur (faellt nur mit ihren Pfaehlen), schilf.  mit: was mitfaellt
import functools; from contextlib import contextmanager
DINGE = []; BAUE = []; ROHE = []; _IN = [0]
class Bau(Bau):
    def __init__(s, *a): super().__init__(*a); BAUE.append(s)
def _stand():
    b, r, l = BAUE[0], ROHE[0], ROHE[1] if len(ROHE) > 1 else ROHE[0]; return [b.n, 3 * sum(len(i) for i in b.idx), r.k, 3 * len(r.i), l.k, 3 * len(l.i)]
@contextmanager
def ding(art, p, r, h, achse=None, **x):
    """p Fuss, r Radius, h Hoehe, achse [Hoehe, Versatz x, y, Hochzahl] der Mittellinie fuer alles, was einen Stumpf behaelt"""
    if _IN[0]: yield None; return
    a, k, l = _stand(), len(KREIS), len(LICHT); d = {"art": art, "p": [float(p[0]), float(p[2]), -float(p[1])], "r": float(r), "h": float(h), "mit": [], **x}; _IN[0] = 1
    try: yield d
    finally: _IN[0] = 0
    e = _stand(); d["b"], d["f"], d["l"] = [[a[i], e[i], a[i + 1], e[i + 1]] for i in (0, 2, 4)]; d["k"] = [[c[0], -c[1], c[2]] for c in KREIS[k:]]; d["licht"] = list(range(l, len(LICHT)))
    if achse: d["achse"] = [float(achse[0]), float(achse[1]), -float(achse[2]), float(achse[3])]
    DINGE.append(d)
def als(art, wo, r, h):
    """Macht aus einer Baufunktion ein Ding. wo = Stelle des Ortes in den Angaben, r und h Zahl oder Funktion der Angaben"""
    def w(f):
        @functools.wraps(f)
        def g(*a, **k):
            z = lambda q: q(*a, **k) if callable(q) else q
            with ding(art, a[wo], z(r), z(h)): return f(*a, **k)
        return g
    return w
def dinge_kopf(B):
    """Nach R.in_bau: die Bereiche der flachen Stuecke liegen hinter allem anderen"""
    v, i = ROHE[0].k, 3 * len(ROHE[0].i); gi = 3 * sum(len(x) for x in B.idx) - i
    for n, d in enumerate(DINGE):
        f = d["f"]; d["f"] = [f[0] + B.n - v, f[1] + B.n - v, f[2] + gi, f[3] + gi]
        if d["p"][1] > .5 and d["art"] != "schnur":      # was oben auf liegt, faellt mit
            for e in DINGE:
                if e is not d and e["p"][1] < d["p"][1] and math.hypot(e["p"][0] - d["p"][0], e["p"][2] - d["p"][2]) < .8: e["mit"].append(n)
    return [{k: ([round(x, 3) if isinstance(x, float) else x for x in y] if isinstance(y, list) and y and not isinstance(y[0], list) else y) for k, y in d.items()} for d in DINGE]

class Roh:
    """viele kleine flache Stuecke ohne den Umweg ueber Blender-Netze"""
    def __init__(s): s.p, s.n, s.c, s.i, s.k = [], [], [], [], 0; ROHE.append(s)
    def viel(s, pts, ton, art=0., kante=None, wind=None, n=None):
        pts = np.array(pts, float); m = np.cross(pts[1] - pts[0], pts[2] - pts[0]) if n is None else np.array(n, float); m = m / (np.linalg.norm(m) + 1e-9); N = len(pts); kante = Z.random() if kante is None else kante
        for j, q in enumerate(pts): s.p.append(q); s.n.append(m); s.c.append((ton, art, kante, 0. if wind is None else wind[j]))
        for j in range(1, N - 1): s.i.append((s.k, s.k + j + 1, s.k + j))
        s.k += N
    def in_bau(s, B):
        if not s.p: return
        p, n = np.array(s.p), np.array(s.n); B.L["pos"].append(p[:, [0, 2, 1]] * [1, 1, -1]); B.L["nrm"].append(n[:, [0, 2, 1]] * [1, 1, -1]); B.L["col"].append(np.array(s.c)); M = len(p)
        B.L["bone"].append(np.zeros((M, 4), int)); B.L["gew"].append(np.zeros((M, 4))); B.L["teil"].append(np.full(M, len(B.teile))); B.teile.append(0); B.gruppen.append(0); B.idx.append(np.array(s.i) + B.n); B.n += M
def stein(R, P, h, ton, fase=.03, tief=-.03):
    """Platte aus Umriss P (gegen den Uhrzeiger) mit Fase"""
    P = np.array(P); m = P.mean(0); I = np.array([q + (m - q) / np.linalg.norm(m - q) * fase * 1.4 for q in P]); k = Z.random(); kipp = Z.normal(0, .006, 2)
    H = lambda q, z: V(q[0], q[1], z + (q - m)[:2] @ kipp); n = len(P)
    R.viel([H(q, h) for q in I], ton, .1, k)
    for i in range(n):
        j = (i + 1) % n; R.viel([H(P[i], h - fase * .8), H(P[j], h - fase * .8), H(I[j], h), H(I[i], h)], ton, .1, k); R.viel([H(P[i], tief), H(P[j], tief), H(P[j], h - fase * .8), H(P[i], h - fase * .8)], ton * .7, .1, k)

def pflaster(R, voll=False):
    v = -11.5 if voll else -7.2
    while v < (11.5 if voll else 7.2):
        hv = Z.uniform(.62, .98); u = -17 + Z.uniform(0, .8)
        while u < 15:
            lu = Z.uniform(.75, 1.55); mu, mv = u + lu / 2, v + hv / 2; platz = max(abs(mu + .5) / 7.6, abs(mv) / 6.2); weg = abs(mv) / 2.7; rand = min(platz, weg if mu > -12.2 else 9)
            if voll: rand = math.hypot(mu, mv) / 11.2
            if rand < 1 - .16 * Z.random() and not (rand > .72 and Z.random() < .22) and Z.random() > .025:
                g = .022; j = lambda: Z.normal(0, .012, 2); E = [V(u + g, v + g, 0), V(u + lu - g, v + g, 0), V(u + lu - g, v + hv - g, 0), V(u + g, v + hv - g, 0)]
                for e in E: e[:2] += j()
                R.viel([RM @ (V(*(q + (q - np.mean(E, 0)) * .06)[:2], .014)) for q in E], .3, .1, .02); h = .05 + Z.normal(0, .009); t = Z.uniform(.8, .95); fl = lambda Q: [RM @ q for q in Q]
                if Z.random() < .2:         # gesprungene Platte
                    a, b = Z.uniform(.25, .75, 2); A, C = E[0] * (1 - a) + E[1] * a, E[3] * (1 - b) + E[2] * b; M = (A + C) / 2 + V(*Z.normal(0, .07, 2), 0); d = V(.011, 0, 0)
                    stein(R, fl([E[0], A - d, M - d, C - d, E[3]]), h, t, .018); stein(R, fl([A + d, E[1], E[2], C + d, M + d]), h - .008, t, .018)
                else: stein(R, fl(E), h, t)
            u += lu
        v += hv

def gras(R, p, n, h, ton=.12):
    for _ in range(n):
        w = Z.uniform(0, TAU); l = h * Z.uniform(.5, 1.15); d = V(cos(w), sin(w), 0); q = np.cross(d, UP); f = p + d * Z.uniform(0, .07); b = .009 + .006 * Z.random(); n0 = d * .4 + UP
        m = f + UP * l * .6 + d * l * .22; R.viel([f - q * b, f + q * b, m + q * b * .8, m - q * b * .8], ton, 0, .5, [0, 0, .4, .4], n0); R.viel([m - q * b * .8, m + q * b * .8, f + UP * l * .9 + d * l * .62], ton, 0, .5, [.4, .4, 1], n0)

def fels(B, p, r, ton=.62, hoch=.8, kappe=9):
    n = Z.normal(size=(17, 3)); n /= np.linalg.norm(n, axis=1, keepdims=True); d = Z.uniform(.72, 1.05, 17)
    def form(v):
        s = n @ v; q = np.min(np.where(s > .05, d / np.maximum(s, .05), kappe)); w = sin(v[0] * 7 + r * 9) * sin(v[1] * 6) * sin(v[2] * 8 + r); return v * (q + .05 * w)
    a, c = Z.uniform(.8, 1.25, 2); B.teil(kugel(p + UP * r * hoch * .35, (r * a, r * c, r * hoch), 34, 22, form), ton, .2, winkel=17)

@als("stein", 1, .32, lambda B, p, s=1., *_: 1.95 * s)
def laterne(B, p, s=1., schief=0.):
    R = rot((cos(1), sin(1), 0), schief) @ rot(UP, W0 + .2); T = lambda q: ((q[0] * s) @ R.T + p, q[1]); n = 6; r = lambda zz, rr, m=6, e=1.: T(rohr([(0, 0, z) for z in zz], rr, m, eck=e)); t = .7
    B.teil(r([0, .1, .16], [.34, .34, .27]), t, .2, winkel=20); B.teil(r([.16, .2, .55, .62, .66, .96, 1.0], [.15, .125, .11, .125, .11, .125, .15], 14), t, .2); B.teil(r([1.0, 1.1, 1.17], [.17, .29, .29]), t, .2, winkel=20)
    B.teil(r([1.17, 1.42], [.17, .17]), .8, .95, winkel=20); licht(p, p[2] + 1.05 * s, .8)
    for i in range(6): w = TAU * i / 6; B.teil(T(quader((cos(w) * .19, sin(w) * .19, 1.295), (.06, .07, .26), rot(UP, w))), t, .2)
    B.teil(r([1.41, 1.45, 1.52, 1.64, 1.7], [.42, .43, .3, .13, .08]), t * .92, .2, winkel=18)
    for i in range(6): w = TAU * i / 6; B.teil(T(rohr([V(cos(w) * a, sin(w) * a, z) for a, z in ((.2, 1.6), (.34, 1.51), (.45, 1.48), (.48, 1.545))], [.03, .035, .035, .02], 8, seite=(0, 0, 1))), t * .92, .2)
    B.teil(r([1.69, 1.73, 1.8, 1.88, 1.95], [.07, .11, .1, .06, .008], 12), t, .2); zyl(p, .36 * s)

def torii(B, u):
    H = 5.0; ab = 2.75; rt = .3; ART = .15
    for s in (1, -1):
        a, o = F(u, s * ab), F(u, s * (ab - .22), H); B.teil(rohr([a + (o - a) * t for t in np.linspace(0, 1, 9)], np.linspace(.27, .225, 9), 26), rt, ART); B.teil(rohr([a + (o - a) * t for t in (0, .015, .12, .135)], [.36, .37, .33, .3], 26), .1, .2, winkel=25); zyl(a, .42)
    w = np.linspace(-1, 1, 17); kr = lambda t: .42 * abs(t) ** 2.6
    for z, l, br, ho, ton, art in ((H + .16, 3.85, .17, .15, rt, ART), (H + .43, 4.15, .24, .12, rt, ART), (H + .6, 4.35, .31, .07, .1, .2)): B.teil(rohr([F(u, t * l, z + kr(t)) for t in w], [(ho, br)] * 17, 4 * 5, seite=(0, 0, 1), eck=.35), ton, art, winkel=30)
    B.teil(quader(F(u, 0, H - .82), (.2, 6.5, .34), RM), rt, ART, fase=.02); B.teil(quader(F(u, 0, H - .32), (.16, .5, .72), RM), .12, .2, fase=.02); B.teil(quader(F(u - .1, 0, H - .32), (.03, .36, .56), RM), .85, .2, fase=.01)
    B.teil(rohr([F(u - .22, t * 2.3, H - 1.1 - .3 * (1 - t * t)) for t in w], [.05 + .07 * (1 - t * t) for t in w], 12, mod=lambda a, v: 1 + .16 * abs(sin(a * 1.5 + v * 60))), .75, .6, winkel=60)
def zickzack(R, u, v, z):
    q = F(u, v, z); b = .1
    for i in range(4): s = (i % 2) * .07; R.viel([q + EV * (s - b), q + EV * (s + b), q + EV * (s + b) - UP * .2, q + EV * (s - b) - UP * .2], .97, 0, Z.random(), [i * .25, i * .25, i * .25 + .25, i * .25 + .25], -EU); q = q - UP * .2 - EU * .03
def tuch(R, o, breit, l, ton, art, ri=None, zer=.5):
    ri = EV if ri is None else ri; nx = 9; nz = 14; k = Z.random(); L = np.array([l * (1 - zer * Z.random()) for _ in range(nx)]); L = np.convolve(np.pad(L, 1, "edge"), [.25, .5, .25], "valid"); f = lambda i, j: o + ri * breit * (i / (nx - 1) - .5) * (1 - .15 * j / nz) - UP * min(j / nz * l, L[i]) + np.cross(ri, UP) * (.05 * sin(i * 1.7) * (j / nz))
    for i in range(nx - 1):
        for j in range(nz):
            P = [f(i, j), f(i + 1, j), f(i + 1, j + 1), f(i, j + 1)]
            if np.linalg.norm(P[0] - P[3]) + np.linalg.norm(P[1] - P[2]) > .02: R.viel(P, ton, art, k, [j / nz, j / nz, (j + 1) / nz, (j + 1) / nz], np.cross(P[1] - P[0], UP) + V(0, 0, .15 * sin(i * 1.7)))

def mauer(B, R, a, b):
    d = b - a; L = np.linalg.norm(d); d /= L; q = np.cross(UP, d); M = np.stack([d, q, UP], 1); m = (a + b) / 2; h = 2.0
    B.teil(quader(m + UP * (h / 2 + .2), (L, .34, h - .4), M), .9, .25); x = 0.
    while x < L: l = min(Z.uniform(.4, .85), L - x + .05); B.teil(quader(a + d * (x + l / 2) + UP * .2, (l - .02, .46, .44 + Z.uniform(-.05, .05)), M), Z.uniform(.55, .75), .2, fase=.04, winkel=50); x += l
    for s in np.arange(1.6, L - .3, 2.1): B.teil(quader(a + d * s + UP * (h / 2 + .2), (.13, .38, h - .3), M), .28, .2)
    B.teil(quader(m + UP * (h + .02), (L + .1, .62, .09), M), .3, .2)
    for s in (1, -1):
        P = [[a + d * x + q * s * (.06 + .62 * t) + UP * (h + .46 - .36 * t ** .85) for x in (-.1, L + .1)] for t in (0, .5, 1)]; B.teil(platte(P, .04), .3, 0)
        for x in np.arange(0, L + .01, .23): B.teil(rohr([a + d * x + q * s * (.04 + .66 * t) + UP * (h + .5 - .36 * t ** .85) for t in np.linspace(0, 1, 11)], [.052 + .012 * (i % 3 == 0) for i in range(11)], 8), .34, .2, winkel=25)
    B.teil(rohr([a - d * .16 + UP * (h + .56), b + d * .16 + UP * (h + .56)], [.11, .11], 12), .26, .2); B.teil(rohr([a - d * .14 + UP * (h + .68), b + d * .14 + UP * (h + .68)], [.06, .06], 10), .32, .2)
    for t in np.arange(.3, L, .7): zyl(a + d * t, .45)

def kiefer(B, R, p, kahl=False):
    with ding("kiefer", p, .55, 4.3, (4.3, .86, .37, 1), dick=.31):
        ax = [p + V(*k) for k in ((0, 0, -.2), (.05, .05, .5), (.35, .1, 1.2), (.3, .2, 1.9), (-.15, .25, 2.5), (-.5, .15, 3.1), (-.35, 0, 3.8), (.1, .05, 4.3))]; t = np.linspace(0, 7, 30); A = np.stack([np.interp(t, range(8), np.array(ax)[:, i]) for i in range(3)], 1)
        for _ in range(3): A[1:-1] = (A[:-2] + 2 * A[1:-1] + A[2:]) / 4
        rinde = lambda w, v: 1 + .13 * abs(sin(4 * w + 9 * v)) + .09 * sin(23 * v + 3 * w) + .05 * sin(60 * v - 5 * w); B.teil(rohr(A, np.interp(t, [0, .7, 3, 7], [.52, .33, .25, .1]), 26, mod=rinde), .3, .35, winkel=24)
        for i in range(6): w = TAU * i / 6 + .3; d = V(cos(w), sin(w), 0); B.teil(rohr([p + d * .15 + UP * .35, p + d * .5 + UP * .12, p + d * .95 + V(.05, .05, .02), p + d * 1.3 - UP * .08], [.16, .13, .08, .03], 10, mod=rinde), .3, .35, winkel=26)
        KR = []
        for t0, w, l, dz in ((9, 3.4, 2.4, .25), (12, -.2, 2.5, .3), (15, 2.6, 1.9, .5), (18, 4.6, 2.2, .35), (20, .6, 2.0, .4), (23, 3.5, 1.9, .4), (25, 5.4, 1.5, .5), (28, 1.8, 1.0, .5), (13, 4.4, 1.7, .1)):
            o = A[t0]; d = V(cos(w), sin(w), 0); s = np.cross(d, UP); Q = [o, o + d * l * .3 + UP * dz * .7 + s * .15, o + d * l * .6 + UP * dz * .55 - s * .12, o + d * l * .85 + UP * dz + s * .08, o + d * l + UP * dz * 1.15]; B.teil(rohr(Q, [.12, .1, .075, .05, .02], 10, mod=rinde), .28, .35, winkel=26)
            KR += [(Q[4], .8), (Q[3] + s * .4, .65), (Q[2] - s * .45 + UP * .1, .6), (Q[3] - s * .5 + UP * .05, .6)]
        if kahl: zyl(p, .75); return
        KR += [(A[-1] + UP * .15, .9), (A[-3] + V(.4, .3, .2), .7)]
        for m, r in KR:
            for _ in range(int(34 * r)):
                a, q = Z.uniform(0, TAU), math.sqrt(Z.random()) * r; o = m + V(cos(a) * q, sin(a) * q * .9, .2 * r * (1 - (q / r) ** 2) + Z.normal(0, .03)); g = Z.uniform(.05, .2)
                for _ in range(17):
                    w = Z.uniform(0, TAU); el = Z.uniform(-.1, 1.3); d = V(cos(w) * cos(el), sin(w) * cos(el), sin(el)); s = np.cross(d, UP); s /= np.linalg.norm(s) + 1e-6; l = Z.uniform(.13, .25); R.viel([o - s * .0085, o + s * .0085, o + d * l], g, 0, .5, [.3, .3, .5], d * .3 + UP)
        zyl(p, .75)

def bambus(B, R, p, h, neig, w):
    with ding("bambus", p, .1, h, (h, cos(w) * neig * h, sin(w) * neig * h, 2.2), dick=.08):
        d = V(cos(w), sin(w), 0) * neig; N = int(h / .42); P, r = [], []; r0 = Z.uniform(.045, .07); q = lambda t: p + UP * h * t + d * h * t ** 2.2
        for i in range(N):
            for a, m in ((.02, 1.), (.93, .97), (.96, 1.22), (.995, 1.22)): P.append(q((i + a) / N)); r.append(r0 * m * (1 - .55 * i / N))
        B.teil(rohr(P, r, 10), Z.uniform(.62, .8), .3, winkel=25)
        for i in range(int(N * .35), N):
            for _ in range(3):
                o = q((i + .96) / N); a = Z.uniform(0, TAU); z = V(cos(a), sin(a), .55); e = o + z * Z.uniform(.25, .6); s = np.cross(z, UP); s /= np.linalg.norm(s); R.viel([o - s * .007, o + s * .007, e], .2, 0, .5, [.4, .4, .6], UP)
                for _ in range(6): blatt(R, e + Z.normal(0, .06, 3), a + Z.normal(0, .9), Z.uniform(.18, .34), Z.choice([.08, .15, .35]))
        zyl(p, .12)
def blatt(R, o, w, l, ton, fall=.55, wind=1.):
    d = V(cos(w), sin(w), -fall + Z.normal(0, .25)); s = np.cross(d, UP); s = s / np.linalg.norm(s) * l * .1; R.viel([o, o + d * l * .35 + s, o + d * l, o + d * l * .35 - s], ton, 0, .5, [.5 * wind, .8 * wind, wind, .8 * wind], np.cross(s, d) * -1 + UP * .3)
def liegend(B, a, b, r):
    n = int(np.linalg.norm(b - a) / .4); P, rr = [], []
    for i in range(n):
        for t, m in ((.02, 1.), (.93, 1.), (.96, 1.2), (.995, 1.2)): P.append(a + (b - a) * (i + t) / n); rr.append(r * m)
    B.teil(rohr(P, rr, 12), .78, .3, winkel=25)
    for e, s in ((a, -1), (b, 1)): d = (b - a) / np.linalg.norm(b - a); B.teil(rohr([e + d * s * .003, e + d * s * .012], [r * .7, r * .7], 10), .08, 0)

def boden(B, pfad=True):
    nu, nr = 160, 60; vs = [V(0, 0, 0)]; h = lambda x, y: (lambda r: glatt(10.5, 17, r) * (.9 * sin(x * .31 + 1) * sin(y * .27) + .5 + .35 * sin(x * .8 + y * .6)) + .012 * sin(x * 2.3 + sin(y * 1.7)) * sin(y * 2.1))(math.hypot(x, y))
    def H(x, y): u, v = V(x, y, 0) @ EU, V(x, y, 0) @ EV; weg = glatt(3.1, 5.5, abs(v)) if pfad else 1.; z = h(x, y) * (weg if math.hypot(x, y) > 9 else 1); return z - max(0, -u - 12.2) * .42 * (1 - weg)
    for j in range(1, nr + 1):
        r = 34 * (j / nr) ** 1.35
        for i in range(nu): w = TAU * i / nu; vs.append(V(cos(w) * r, sin(w) * r, H(cos(w) * r, sin(w) * r)))
    k = lambda j, i: 1 + (j - 1) * nu + i % nu; fs = [(0, k(1, i), k(1, i + 1)) for i in range(nu)] + [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for j in range(1, nr) for i in range(nu)]
    B.teil((np.array(vs), fs), .97, .05, kante=.02, winkel=80, wieder=False); return H

def anfang(saat): global Z; Z = np.random.default_rng(saat); [x.clear() for x in (KREIS, LICHT, DINGE, BAUE, ROHE, HAUFEN)]
def fertig(B, R, L, name, laub): R.in_bau(B); B.schreib(name, {"dinge": dinge_kopf(B), "haufen": HAUFEN, "kreise": [[x, -y, r] for x, y, r in KREIS], "lichter": [[x, z, -y, s] for x, y, z, s in LICHT]}); B2 = Bau(); L.in_bau(B2); B2.schreib(laub)

def schrein():
    anfang(7)
    B, R, L = Bau(), Roh(), Roh(); H = boden(B); auf = lambda x, y: V(x, y, H(x, y))
    pflaster(R); torii(B, 10.4)
    for i, v in enumerate((-1.7, -.9, 0, .9, 1.7)): zickzack(L, 10.15, v, 3.72 - .1 * (2 - abs(v)))
    tuch(L, F(10.2, -2.25, 4.2), .7, 2.3, .33, .15); tuch(L, F(10.2, 2.15, 4.2), .55, 1.5, .33, .15); tuch(L, F(10.2, -4.0, 5.3), .5, 1.7, .33, .15)
    for i in range(6):      # Treppe unten links
        B.teil(quader(F(-12.4 - i * .55, 0, -.1 - .17 * i), (.56, 5.7, .3), RM), .82, .1, fase=.03)
    for s in (1, -1): mauer(B, R, F(11.2, s * 3.7), F(11.2, s * 11.5))
    mauer(B, R, F(2.2, 11.9), F(10.6, 11.9))
    kiefer(B, L, F(4.4, 8.8)); laterne(B, F(7.6, 4.3), 1.05); laterne(B, F(7.8, -4.4), 1.05); laterne(B, F(-7.9, 4.6), .95, .07); laterne(B, F(-8.4, -4.4), 1., -.05)
    for x, y, r in ((-11.2, 2.6, 1.5), (-12.6, .4, 1.1), (-10.2, 4.6, 1.0), (-9.3, 6.4, 1.4), (-7.4, 8.4, 1.2), (-5.2, 9.7, 1.7), (-2.6, 10.8, 1.3), (-13.3, 3.6, 2.2), (2.4, -11.2, 1.0), (4.2, -10.7, .7), (-3.5, -11.0, .8), (12.4, -4.6, .9), (-10.9, -5.9, .9), (-.2, 11.4, 1.6), (9.6, -8.4, .8)): fels(B, auf(x, y), r, Z.uniform(.55, .75)); zyl((x, y), r * .92)
    for x, y, n, st in ((-10.4, -1.8, 13, 1.0), (-8.9, -8.1, 12, 1.1), (11.8, -1.6, 9, .9), (9.8, -6.3, 11, 1.0), (-4.2, 11.8, 9, 1.2), (13.2, 1.8, 7, .8), (6.4, -10.2, 6, .8)):
        for _ in range(n): q = auf(x + Z.normal(0, st), y + Z.normal(0, st)); bambus(B, L, q, Z.uniform(2.2, 4.6) * (.55 if y < -5 else 1), Z.uniform(.03, .22), Z.uniform(0, TAU)) if math.hypot(q[0], q[1]) > 9.3 else None
    for a, b, r in (((-9.1, -4.0), (-7.3, -6.6), .075), ((-9.6, -5.9), (-7.0, -5.2), .07), ((8.6, -6.6), (6.7, -8.3), .075), ((6.5, -7.1), (9.0, -7.6), .065), ((-7.9, 5.6), (-6.2, 6.9), .07)): liegend(B, auf(*a) + UP * .08, auf(*b) + UP * .17, r)
    # Kriegsreste: Banner, Pfeile, Klingengraeber
    for u, v, w in ((-6.4, 7.0, .2), (6.6, -7.3, -.3), (-9.5, -7.6, .5)):
        o = F(u, v); s = V(cos(w) * .08, 0, 1); B.teil(rohr([o, o + s * 3.3], [.028, .022], 8), .25, .3); B.teil(rohr([o + s * 3.2 - V(.04, 0, 0), o + s * 3.2 + V(.75, 0, .03)], [.016, .012], 8), .25, .3); tuch(L, o + s * 3.18 + V(.36, 0, 0), .68, 2.4, .93, .22, V(1, 0, 0), .7); zyl(o, .12)
    for _ in range(34):
        w = Z.uniform(0, TAU); r = Z.uniform(6.5, 11); o = auf(cos(w) * r, sin(w) * r)
        if not frei(o, .1): continue
        d = V(Z.normal(0, .35), Z.normal(0, .35), 1); d /= np.linalg.norm(d); B.teil(rohr([o - d * .05, o + d * .78], [.009, .009], 6), .15, 0)
        for k in range(3): a = TAU * k / 3; s = np.cross(d, V(cos(a), sin(a), .1)); s /= np.linalg.norm(s); R.viel([o + d * .56, o + d * .6 + s * .045, o + d * .74 + s * .045, o + d * .78], .85 if k else .3, 0)
    for _ in range(620):
        w = Z.uniform(0, TAU); r = 4 + 11 * math.sqrt(Z.random()); p = V(cos(w) * r, sin(w) * r, 0); u, v = p @ EU, p @ EV; pf = min(max(abs(u + .5) / 7.6, abs(v) / 6.2), abs(v) / 2.7)
        if pf > .9 and frei(p, -.1): gras(L, auf(p[0], p[1]), Z.integers(5, 13), Z.uniform(.12, .42), Z.uniform(.06, .4))
    for k in KREIS:
        for _ in range(7): w = Z.uniform(0, TAU); gras(L, auf(k[0] + cos(w) * k[2] * 1.02, k[1] + sin(w) * k[2] * 1.02), 7, Z.uniform(.15, .38), .1) if k[2] > .3 else None
    for _ in range(260): w = Z.uniform(0, TAU); r = 13 * math.sqrt(Z.random()); p = auf(cos(w) * r, sin(w) * r) + UP * .066; blatt(R, p, Z.uniform(0, TAU), Z.uniform(.1, .2), Z.choice([.1, .25, .5]), 0, 0)
    for _ in range(240): w = Z.uniform(0, TAU); r = Z.uniform(5.5, 13); p = auf(cos(w) * r, sin(w) * r); s = Z.uniform(.03, .1); stein(R, [p + V(cos(a) * s, sin(a) * s * .8, 0) for a in np.sort(Z.uniform(0, TAU, 5)) ] if 0 else [p + V(cos(a + w) * s, sin(a + w) * s * .75, 0) for a in np.linspace(0, TAU, 6)[:-1]], s * .7, Z.uniform(.5, .85), s * .3)
    schnur(B, F(10.15, -2.3, 3.9), F(10.15, 2.3, 3.9), 4, .35, False); schnur(B, V(-8.6, 8.2, 3.2), V(-3.6, 10.3, 3.2), 4)
    fertig(B, R, L, "arena", "laub")

# Papierlaternen an einer durchhaengenden Schnur zwischen zwei Punkten
def lampion(B, p, s=1.):
    k = lambda t: math.sqrt(max(0., 1 - (t * 2 - 1) ** 2 * .82)); t = np.linspace(0, 1, 15); B.teil(rohr([p + UP * (.52 * s * (x - .5)) for x in t], [.19 * s * k(x) * (1 + .035 * (i % 2)) for i, x in enumerate(t)], 18), .72, .95, winkel=50)
    for z in (-.29, .29): B.teil(rohr([p + UP * (z - .025) * s, p + UP * (z + .025) * s], [.1 * s, .1 * s], 14), .08, .2)
    B.teil(rohr([p - UP * .3 * s, p - UP * .52 * s], [.012, .022], 6), .2, 0); licht(p, p[2] - .3, .75)
def schnur(B, a, b, n, haengt=.45, pfahl=True):
    f = lambda t: a + (b - a) * t - UP * haengt * 4 * t * (1 - t); nr = len(DINGE); ort = lambda q: [float(q[0]), float(q[2]), -float(q[1])]
    with ding("schnur", (a + b) / 2, 0, 0, kerne=[ort(f((i + .5) / n) - UP * .36) for i in range(n)]):
        B.teil(rohr([f(t) for t in np.linspace(0, 1, 17)], [.013] * 17, 6), .1, 0)
        for i in range(n): t = (i + .5) / n; lampion(B, f(t) - UP * .36, .9 + .16 * (i % 2))
    for q in (a, b) if pfahl else ():
        g = V(q[0], q[1], 0)
        with ding("stab", g, .1, q[2] + .15, (q[2] + .15, 0, 0, 1), dick=.062) as d: B.teil(rohr([g - UP * .3, g + UP * (q[2] + .15)], [.06, .05], 10), .22, .35); zyl(g, .14)
        if d: d["mit"].append(nr)

# ---- Weitere Raeume. Oben links und rechts (TORE) sowie unten in der Mitte bleibt frei: dort stehen die Ausgaenge und der Eingang.
TORE = [V(-5.4, 6.7), V(5.4, 6.7), V(0, -6.5)]
offen = lambda p, r: all(math.hypot(p[0] - t[0], p[1] - t[1]) > 1.6 + r for t in TORE) and math.hypot(p[0], p[1]) > 2.3 + r
ring = lambda a, b: (lambda w, r: (cos(w) * r, sin(w) * r))(Z.uniform(0, TAU), Z.uniform(a, b))
def trittstein(R, p, r, ton=.8):
    w0 = Z.uniform(0, TAU); n = 8; stein(R, [p + V(cos(w0 + TAU * k / n) * r * Z.uniform(.88, 1.08), sin(w0 + TAU * k / n) * r * Z.uniform(.75, .95), 0) for k in range(n)], .075, ton, .04)
def pfade(R, abst=.95, r=.36):
    for z in TORE:
        q = V(Z.normal(0, .3), Z.normal(0, .3)); N = int(np.linalg.norm(z - q) / abst)
        for i in range(1, N + 2): t = i * abst / np.linalg.norm(z - q); p = q + (z - q) * t + V(-(z - q)[1], (z - q)[0]) * .07 * sin(t * 5); trittstein(R, V(p[0], p[1], 0), r * Z.uniform(.8, 1.15), Z.uniform(.72, .9))
def streu(R, L, auf, gras_n, laub_n, kiesel_n, wo=lambda x, y: True, ab=2.5):
    for _ in range(gras_n):
        x, y = ring(ab, 15.)
        if wo(x, y) and frei((x, y), -.1): gras(L, auf(x, y), Z.integers(5, 13), Z.uniform(.12, .42), Z.uniform(.06, .4))
    for k in list(KREIS):
        for _ in range(6 if k[2] > .3 else 0): w = Z.uniform(0, TAU); gras(L, auf(k[0] + cos(w) * k[2] * 1.02, k[1] + sin(w) * k[2] * 1.02), 7, Z.uniform(.15, .38), .1)
    for _ in range(laub_n): x, y = ring(0, 13); blatt(R, auf(x, y) + UP * .03, Z.uniform(0, TAU), Z.uniform(.1, .22), Z.choice([.1, .25, .5]), 0, 0)
    for _ in range(kiesel_n): x, y = ring(3, 13.5); p = auf(x, y); s = Z.uniform(.03, .1); w = Z.uniform(0, TAU); stein(R, [p + V(cos(a + w) * s, sin(a + w) * s * .75, 0) for a in np.linspace(0, TAU, 6)[:-1]], p[2] + s * .7, Z.uniform(.5, .85), s * .3, p[2] - .03)
def pfeile(B, R, auf, n):
    for _ in range(n):
        x, y = ring(5, 11); o = auf(x, y)
        if not frei(o, .1): continue
        d = V(Z.normal(0, .35), Z.normal(0, .35), 1); d /= np.linalg.norm(d); B.teil(rohr([o - d * .05, o + d * .78], [.009, .009], 6), .15, 0)
        for k in range(3): a = TAU * k / 3; s = np.cross(d, V(cos(a), sin(a), .1)); s /= np.linalg.norm(s); R.viel([o + d * .56, o + d * .6 + s * .045, o + d * .74 + s * .045, o + d * .78], .85 if k else .3, 0)
def banner(B, L, o, w=0., ton=.93, h=3.3):
    with ding("stab", o, .1, h, (h, cos(w) * .05 * h, 0, 1), dick=.032):
        s = V(cos(w) * .05, 0, 1); B.teil(rohr([o, o + s * h], [.03, .022], 8), .25, .3); B.teil(rohr([o + s * (h - .1) - V(.04, 0, 0), o + s * (h - .1) + V(.75, 0, .03)], [.016, .012], 8), .25, .3); tuch(L, o + s * (h - .12) + V(.36, 0, 0), .68, h * .72, ton, .22, V(1, 0, 0), .6); zyl(o, .12)

def hain():
    """Bambushain: dichter Ring, drei Staemmegruppen im Feld, Trittsteine"""
    anfang(21); B, R, L = Bau(), Roh(), Roh(); H = boden(B, False); auf = lambda x, y: V(x, y, H(x, y)); pfade(R)
    for x, y in ((-4.6, .9), (4.3, -1.9), (.9, 4.6), (-2.6, -4.7)):
        for _ in range(6): bambus(B, L, auf(x + Z.normal(0, .27), y + Z.normal(0, .27)), Z.uniform(3., 4.8), Z.uniform(.02, .14), Z.uniform(0, TAU))
        haufen((x, y), .62)
        for _ in range(3): fels(B, auf(x + Z.normal(0, .5), y + Z.normal(0, .5)), Z.uniform(.16, .3), Z.uniform(.55, .7))
    n = 0
    while n < 150:
        x, y = ring(9.9, 14.8)
        if any(math.hypot(x - t[0] * 1.35, y - t[1] * 1.35) < 1.9 for t in TORE): continue
        bambus(B, L, auf(x, y), Z.uniform(2.6, 5.2) * (.42 if y < -4 else 1), Z.uniform(.03, .2), Z.uniform(0, TAU)); n += 1
    laterne(B, auf(-7.6, 3.4), .95, .08); laterne(B, auf(7.4, -4.6), .9, -.1)
    for a, b, r in (((-8.2, -3.0), (-5.6, -6.6), .075), ((6.6, 2.0), (8.6, 4.6), .075), ((7.4, 1.4), (8.9, 4.2), .06), ((2.2, -8.3), (5.2, -7.6), .07)): liegend(B, auf(*a) + UP * .08, auf(*b) + UP * .14, r)
    for x, y, r in ((-9.4, .2, .9), (9.6, -.6, 1.1), (0, 9.6, 1.2), (1.6, 10.2, .8), (-9.8, -6.2, .7)): fels(B, auf(x, y), r, Z.uniform(.55, .7)); zyl((x, y), r * .92)
    streu(R, L, auf, 380, 900, 150); pfeile(B, R, auf, 14); schnur(B, V(-9.6, 6.4, 3.), V(-7.2, 9.6, 3.), 3); schnur(B, V(7.4, 9.6, 3.), V(9.9, 6.2, 3.), 3); schnur(B, V(-1.9, 10.3, 3.1), V(2.3, 10.3, 3.1), 3); fertig(B, R, L, "hain", "hain_laub")

@als("stein", 1, .42, lambda B, p, s=1., *_: 1.35 * s)
def grabstein(B, p, s=1., art=0):
    M = rot((cos(Z.uniform(0, TAU)), sin(Z.uniform(0, TAU)), 0), Z.uniform(0, .11)) @ rot(UP, Z.normal(0, .12)); q = lambda z, m, t, f=.03: B.teil(quader(p + M @ V(0, 0, z * s), V(*m) * s, M), t, .2, fase=f, winkel=50); t = Z.uniform(.58, .8)
    q(.08, (.92, .74, .24), t * .9); q(.29, (.66, .52, .2), t)
    if art == 0: q(.86, (.36, .31, .98), t, .045); q(.9, (.17, .325, .6), .22, 0); zyl(p, .5 * s)
    elif art == 1:
        for z, r in ((.52, .22), (.86, .12), (1.06, .17)): B.teil(kugel(p + M @ V(0, 0, z * s), (r * s, r * s, r * .85 * s), 18, 12), t, .2)
        q(.76, (.5, .5, .1), t); zyl(p, .5 * s)
    else: B.teil(rohr([p + M @ V(0, 0, z * s) for z in (.38, .5, .9, 1.25, 1.36)], [(.2 * s, .11 * s), (.27 * s, .13 * s), (.28 * s, .13 * s), (.2 * s, .11 * s), (.07 * s, .05 * s)], 20, eck=.8), t, .2, winkel=30); zyl(p, .48 * s)
@als("holz", 1, .3, 1.5)
def sotoba(B, p):
    for i in range(Z.integers(2, 5)): M = rot((1, 0, 0), Z.normal(0, .09)) @ rot((0, 1, 0), Z.normal(0, .1)); h = Z.uniform(1.3, 1.9); o = p + V(i * .15 - .2, 0, 0); B.teil(quader(o + M @ V(0, 0, h / 2), (.1, .02, h), M), Z.uniform(.5, .8), .35); B.teil(quader(o + M @ V(0, -.012, h * .62), (.035, .01, h * .5), M), .15, 0)
def graeber():
    """Friedhof: Grabsteine als Deckung im Feld, kahler Baum, Mauer"""
    anfang(33); B, R, L = Bau(), Roh(), Roh(); H = boden(B, False); auf = lambda x, y: V(x, y, H(x, y)); pfade(R, .8, .3)
    for x, y in ((-3.3, 1.5), (-5.2, 2.6), (-3.6, -1.9), (3.4, 2.2), (4.9, .6), (3.1, -2.7), (5.4, -3.6), (0, 4.4), (-1.6, 5.4), (-5.9, -4.2), (1.8, 5.8)): grabstein(B, auf(x, y), Z.uniform(.95, 1.2), Z.integers(0, 3))
    n = 0
    while n < 34:
        x, y = ring(8.4, 14)
        if y < -8 or y > 10 or any(math.hypot(x - t[0], y - t[1]) < 2.4 for t in TORE) or not frei((x, y), .35): continue
        grabstein(B, auf(x, y), Z.uniform(.8, 1.25), Z.integers(0, 3)); n += 1
        if Z.random() < .45: sotoba(B, auf(x, y) + V(0, .55, 0))
    for x, y in ((-3.3, 2.15), (3.4, 2.85), (0, 5.05)): sotoba(B, auf(x, y))
    kiefer(B, L, auf(-8.3, 1.2), True); mauer(B, R, V(-13.5, 10.9, 0), V(-6.9, 10.9, 0)); mauer(B, R, V(-4.2, 10.9, 0), V(4.2, 10.9, 0)); mauer(B, R, V(6.9, 10.9, 0), V(13.5, 10.9, 0))
    laterne(B, auf(-2.9, 8.7), 1.); laterne(B, auf(2.9, 8.7), 1., .06); laterne(B, auf(8.2, -1.2), .95, -.12)
    for x, y, r in ((9.8, 2.6, .8), (-10.6, -5.2, 1.), (7.6, -7.4, .8), (-7.2, -7.6, .6)): fels(B, auf(x, y), r, Z.uniform(.5, .65)); zyl((x, y), r * .92)
    streu(R, L, auf, 700, 420, 160); pfeile(B, R, auf, 10); fertig(B, R, L, "graeber", "graeber_laub")

def garten():
    """Steingarten: geharkter Sand um Felsinseln, Kiefer, Holzsteg"""
    anfang(45); B, R, L = Bau(), Roh(), Roh(); H = boden(B, False); auf = lambda x, y: V(x, y, H(x, y)); pfade(R, .9, .34); INS = [(V(-4.5, .7), 1.15), (V(4.7, -1.5), 1.3), (V(.5, 5.0), .85), (V(-2.4, -5.6), .6)]
    for m, r in INS:
        for i in range(3): w = TAU * i / 3 + Z.uniform(0, 1); q = m + V(cos(w), sin(w)) * r * .42; fels(B, V(q[0], q[1], 0), r * Z.uniform(.45, .72), Z.uniform(.45, .62), 1.45 if i == 0 else .8, 1.18)
        zyl(m, r * .98)
    def linie(P, ton=.5):
        for a, b in zip(P[:-1], P[1:]):
            d = b - a; q = V(-d[1], d[0]); q = q / (np.linalg.norm(q) + 1e-9) * .016; R.viel([V(*(a - q), .02), V(*(b - q), .02), V(*(b + q), .02), V(*(a + q), .02)], ton, .05, .02, n=UP)
    zone = lambda p: min(np.linalg.norm(p - m) - r for m, r in INS)
    for k, (m, r) in enumerate(INS):
        for j in range(6):
            rr = r + .16 + j * .19; P = [m + V(cos(w), sin(w)) * (rr + .03 * sin(w * 5 + k)) for w in np.linspace(0, TAU, 56)]
            for a, b in zip(P[:-1], P[1:]): linie([a, b]) if min([np.linalg.norm(a - m2) - r2 for i2, (m2, r2) in enumerate(INS) if i2 != k]) > 1.2 else None
    for y in np.arange(-9.4, 9.5, .21):
        w = math.sqrt(max(0, 9.7 ** 2 - y * y)); X = np.arange(-w, w, .36); P = [V(x, y + .05 * sin(x * .8 + y * .5)) for x in X]
        for a, b in zip(P[:-1], P[1:]): linie([a, b]) if min(zone(a), zone(b)) > 1.24 else None
    kiefer(B, L, auf(-9.6, 5.0)); mauer(B, R, V(-13, 11.2, 0), V(13, 11.2, 0)); mauer(B, R, V(12, -3, 0), V(12, 10.6, 0)); laterne(B, auf(8.6, 3.4), 1.05); laterne(B, auf(-8.6, -4.8), 1., .05)
    for i in range(18): B.teil(quader(V(-11.9, -7.2 + i * .52, .42), (3., .49, .09), rot(UP, 0)), Z.uniform(.5, .66), .35, fase=.012)      # Holzsteg links
    for y in (-7, -4.2, -1.4, 1.4): B.teil(rohr([V(-10.6, y, -.1), V(-10.6, y, .4)], [.1, .1], 12), .3, .35)
    for y in np.arange(-7.2, 2, .55): zyl((-10.6, y), .4)
    for x, y, r in ((9.9, -4.6, 1.), (8.9, -6.4, .7), (-9.9, 7.6, .9), (10.4, 6.6, .9)): fels(B, auf(x, y), r, Z.uniform(.5, .65)); zyl((x, y), r * .92)
    for x, y, n in ((10.6, 8.6, 12), (-12.2, 8.6, 9), (10.9, -7.6, 9)):
        for _ in range(n): bambus(B, L, auf(x + Z.normal(0, .8), y + Z.normal(0, .7)), Z.uniform(2.4, 4.6) * (.5 if y < 0 else 1), Z.uniform(.03, .2), Z.uniform(0, TAU))
    streu(R, L, auf, 260, 130, 60, lambda x, y: math.hypot(x, y) > 10); schnur(B, V(-4.4, 10.5, 3.), V(3.8, 10.5, 3.), 6, .55); schnur(B, V(-10.1, -7.6, 2.8), V(-10.1, -1.6, 2.8), 4); fertig(B, R, L, "garten", "garten_laub")

def dach(B, a, b, z, br, h):
    d = b - a; Lg = np.linalg.norm(d); d /= Lg; q = np.cross(UP, d)
    for s in (1, -1):
        f = lambda x, t: a + d * x + q * s * br * t + UP * (z + h * (1 - t ** .72) + .22 * (abs(x / Lg - .5) * 2) ** 4 * t); B.teil(platte([[f(x, t) for x in np.linspace(-.5, Lg + .5, 15)] for t in np.linspace(.02, 1, 7)], .07), .26, 0)
        for x in np.arange(-.45, Lg + .46, .26): B.teil(rohr([f(x, t) + UP * .06 for t in np.linspace(.03, 1.02, 11)], [.06 + .014 * (i % 3 == 0) for i in range(11)], 8), .32, .2, winkel=25)
    B.teil(rohr([a - d * .6 + UP * (z + h + .08), b + d * .6 + UP * (z + h + .08)], [.16, .16], 14), .22, .2); B.teil(rohr([a - d * .55 + UP * (z + h + .26), b + d * .55 + UP * (z + h + .26)], [.09, .09], 12), .3, .2)
@als("holz", 2, .42, 1.3)
def feuerkorb(B, L, p):
    for i in range(3): w = TAU * i / 3; d = V(cos(w), sin(w), 0); B.teil(rohr([p + d * .42, p + d * .1 + UP * .8, p - d * .2 + UP * 1.12], [.028, .028, .024], 8), .15, 0)
    B.teil(rohr([p + UP * z for z in (.78, .82, 1.08, 1.12)], [.2, .27, .36, .37], 16), .16, .2, winkel=25); zyl(p, .42); licht(p, 1.15, 1.25)
    for i in range(9): w = TAU * i / 9; B.teil(rohr([p + V(cos(w) * .2, sin(w) * .2, 1.), p + V(-cos(w) * .1, -sin(w) * .1, 1.3)], [.035, .03], 7), .1, .35)
    for _ in range(46): w = Z.uniform(0, TAU); r = .22 * math.sqrt(Z.random()); o = p + V(cos(w) * r, sin(w) * r, 1.08); h = Z.uniform(.35, .95) * (1 - r * 2); s = V(cos(w + 1.6), sin(w + 1.6), 0) * .055; L.viel([o - s, o + s, o + UP * h * .5 + s * .8, o + UP * h, o + UP * h * .5 - s * .8], Z.choice([.98, .98, .7]), .95, .5, [.1, .1, .7, 1.6, .7], V(0, -1, .6))
def burg():
    """Burghof: letzter Raum, ganz gepflastert, Torhaus, Banner, Feuerkoerbe"""
    anfang(58); B, R, L = Bau(), Roh(), Roh(); H = boden(B, False); auf = lambda x, y: V(x, y, H(x, y)); pflaster(R, True); n = 11.
    mauer(B, R, V(-13, n, 0), V(-3.1, n, 0)); mauer(B, R, V(3.1, n, 0), V(13, n, 0)); mauer(B, R, V(-12.2, -6, 0), V(-12.2, 10.5, 0)); mauer(B, R, V(12.2, -6, 0), V(12.2, 10.5, 0))
    for x in (-2.7, 2.7):
        for y in (n - .7, n + .9): B.teil(rohr([V(x, y, -.1), V(x, y, 3.3)], [.24, .22], 22), .3, .35); B.teil(rohr([V(x, y, 0), V(x, y, .22)], [.34, .31], 22), .6, .2)
        zyl((x, n - .7), .4)
    B.teil(quader(V(0, n - .7, 3.1), (6.6, .3, .42)), .28, .35, fase=.03); B.teil(quader(V(0, n + .9, 3.1), (6.6, .3, .42)), .28, .35, fase=.03); B.teil(quader(V(0, n - .92, 3.12), (.9, .08, .62)), .9, .2, fase=.01); dach(B, V(-3.7, n + .1, 0), V(3.7, n + .1, 0), 3.4, 2.3, 1.35)
    for i in range(12): B.teil(quader(V(-2.35 + i * .427, n + .55, 1.45), (.41, .1, 2.9)), Z.uniform(.22, .34), .35, fase=.01)
    for z in (.7, 2.2): B.teil(quader(V(0, n + .48, z), (4.8, .06, .18)), .1, .2)
    for x in np.arange(-2.3, 2.4, .5): zyl((x, n + .5), .35)
    for x in (-9.6, -8., -3.6, 3.6, 8., 9.6): banner(B, L, V(x, 9.9, 0), 0., .3 if abs(x) > 9 else .93, 3.7)
    for y in (-3.4, .4, 4.2): banner(B, L, V(-11.2, y, 0), .1, .93, 3.5); banner(B, L, V(10.3, y, 0), -.1, .93, 3.5)
    for x, y in ((-4.7, .6), (4.7, .6), (-7.4, -4.6), (7.4, -4.6), (-1.9, 8.9), (1.9, 8.9)): feuerkorb(B, L, V(x, y, 0))
    p = V(8.9, 6.3, 0)
    with ding("holz", p, .7, 1.6):
        B.teil(rohr([p + V(0, y, 1.05) for y in (-.42, -.4, 0, .4, .42)], [.5, .56, .66, .56, .5], 28, seite=(1, 0, 0)), .22, .35, winkel=40)      # grosse Trommel
        for s in (1, -1): B.teil(rohr([p + V(0, s * .425, 1.05), p + V(0, s * .44, 1.05)], [.5, .49], 28), .95, 0); B.teil(quader(p + V(0, s * .3, .3), (1.1, .1, .6)), .3, .35)
        zyl(p, .75)
    streu(R, L, auf, 160, 150, 60, lambda x, y: math.hypot(x, y) > 11); pfeile(B, R, auf, 26); schnur(B, V(-2.7, 9.9, 3.25), V(2.7, 9.9, 3.25), 4, .3, False); fertig(B, R, L, "burg", "burg_laub")

def tor():
    """Ausgang: kleines Torii mit Seil, Blick nach vorn (+y in Blender)"""
    anfang(3); B, R, L = Bau(), Roh(), Roh(); H = 2.7; w = np.linspace(-1, 1, 13); kr = lambda t: .2 * abs(t) ** 2.6
    for s in (1, -1): a, o = V(s * 1.2, 0, -.05), V(s * 1.08, 0, H); B.teil(rohr([a, (a + o) / 2, o], [.13, .12, .11], 20), .2, .35); B.teil(rohr([a, a + (o - a) * .1], [.19, .18], 20), .6, .2)
    for z, l, br, ho, ton in ((H + .08, 1.65, .09, .08, .2), (H + .22, 1.85, .14, .06, .12)): B.teil(rohr([V(t * l, 0, z + kr(t)) for t in w], [(ho, br)] * 13, 20, seite=(0, 0, 1), eck=.35), ton, .35, winkel=30)
    B.teil(quader(V(0, 0, H - .42), (2.7, .1, .17)), .2, .35, fase=.015); B.teil(rohr([V(t * 1.05, -.1, H - .62 - .16 * (1 - t * t)) for t in w], [.03 + .04 * (1 - t * t) for t in w], 12, mod=lambda a, v: 1 + .16 * abs(sin(a * 1.5 + v * 40))), .8, .6, winkel=60)
    for x in (-.55, 0, .55):
        q = V(x, -.14, H - .74 - .1 * (1 - abs(x)))
        for i in range(3): s = (i % 2) * .05; R.viel([q + V(s - .07, 0, 0), q + V(s + .07, 0, 0), q + V(s + .07, 0, -.15), q + V(s - .07, 0, -.15)], .97, 0, .5, None, V(0, -1, .3)); q = q + V(0, -.02, -.15)
    R.in_bau(B); B.schreib("tor")

# ---- Zweites Gebiet: The Drowned Village. Wasser liegt als eigene Flaeche in den Raeumen: Muster 9 (art .45), ton = 0 tief .. 1 seicht, Deckkraft der Vertexfarbe = Abstand zum naechsten Hindernis (0 am Rand, 1 ab 1 m)
WASSER = .45

def wasser(B, z, tiefe, weg=None, r0=34., ringe=74, ufer=()):
    """Ebene Wasserflaeche. tiefe(x, y) gibt 0 tief .. 1 seicht, weg(x, y) laesst Loecher (unter Stegen)"""
    nu = 176; K = np.array([k for k in KREIS if math.hypot(k[0], k[1]) < 16] + list(ufer) + [[99, 99, .1]]); P = [(0., 0.)] + [(cos(TAU * i / nu) * r, sin(TAU * i / nu) * r) for r in (r0 * (j / ringe) ** 1.5 for j in range(1, ringe + 1)) for i in range(nu)]
    col = [(tiefe(x, y), WASSER, .05, float(np.clip(np.min(np.hypot(K[:, 0] - x, K[:, 1] - y) - K[:, 2]), 0, 1))) for x, y in P]; k = lambda j, i: 1 + (j - 1) * nu + i % nu
    D = [(0, k(1, i), k(1, i + 1)) for i in range(nu)]
    for j in range(1, ringe):
        for i in range(nu): D += [(k(j, i), k(j + 1, i), k(j + 1, i + 1)), (k(j, i), k(j + 1, i + 1), k(j, i + 1))]
    if weg: D = [d for d in D if not all(weg(*P[q]) for q in d)]
    M = len(P); B.L["pos"].append(np.array([(x, z, -y) for x, y in P])); B.L["nrm"].append(np.tile([0., 1., 0.], (M, 1))); B.L["col"].append(np.array(col)); B.L["bone"].append(np.zeros((M, 4), int)); B.L["gew"].append(np.zeros((M, 4))); B.L["teil"].append(np.full(M, len(B.teile))); B.teile.append(0); B.gruppen.append(0); B.idx.append(np.array(D)[:, ::-1] + B.n); B.n += M
def grund(B, h, ton=.9):
    """Boden mit eigener Hoehe h(x, y)"""
    nu, nr = 160, 64; vs = [V(0, 0, h(0, 0))] + [V(cos(TAU * i / nu) * r, sin(TAU * i / nu) * r, h(cos(TAU * i / nu) * r, sin(TAU * i / nu) * r)) for r in (34 * (j / nr) ** 1.35 for j in range(1, nr + 1)) for i in range(nu)]; k = lambda j, i: 1 + (j - 1) * nu + i % nu
    B.teil((np.array(vs), [(0, k(1, i), k(1, i + 1)) for i in range(nu)] + [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for j in range(1, nr) for i in range(nu)]), ton, .05, kante=.02, winkel=80, wieder=False)
huegel = lambda L_, tief: (lambda x, y: tief + sum(h * math.exp(-((x - a) ** 2 + (y - b) ** 2) / r ** 2) for a, b, r, h in L_) + .02 * sin(x * 2.3 + sin(y * 1.7)) * sin(y * 2.1))

def brett(G, m, mass, ton, M=None, art=.35, fase=.02, kante=None):
    """Bohle mit gebrochenen Kanten, ohne Umweg ueber Blender: Laenge x, Breite y, Dicke z"""
    M = np.eye(3) if M is None else M; a, b, c = np.array(mass) / 2; k = Z.random() if kante is None else kante; q = lambda x, y, z: M @ V(x, y, z) + m; f = fase; O = [(-a, -b), (a, -b), (a, b), (-a, b)]; I = [(-a + f, -b + f), (a - f, -b + f), (a - f, b - f), (-a + f, b - f)]
    G.viel([q(x, y, c) for x, y in I], ton, art, k, n=M @ UP); G.viel([q(x, y, -c) for x, y in O[::-1]], ton * .6, art, k, n=M @ -UP)
    for i in range(4):
        j = (i + 1) % 4; n = V((O[i][0] + O[j][0]) / 2 / a, (O[i][1] + O[j][1]) / 2 / b, 0); G.viel([q(*O[i], c - f), q(*O[j], c - f), q(*I[j], c), q(*I[i], c)], min(1., ton * 1.12), art, k, n=M @ (n + UP)); G.viel([q(*O[i], -c), q(*O[j], -c), q(*O[j], c - f), q(*O[i], c - f)], ton * .75, art, k, n=M @ n)
def kiesel(G, m, r, ton=.7, flach=.75):
    n = Z.normal(size=(9, 3)); n /= np.linalg.norm(n, axis=1, keepdims=True); d = Z.uniform(.72, 1., 9); G.teil(kugel(m, (r * Z.uniform(.9, 1.25), r, r * flach), 9, 6, lambda v: v * np.min(np.where(n @ v > .05, d / np.maximum(n @ v, .05), 1.1))), ton, .2, winkel=20)
def pfosten(G, a, b, r=.1, ton=.3, n=10, art=.35): G.teil(rohr([a, (V(*a) + V(*b)) / 2, b], [r * 1.05, r, r * .95], n), ton, art, winkel=30)
def seil_(G, P, r=.05, ton=.8, fein=8):
    P = [V(*p) for p in P]; n = len(P); t = np.linspace(0, n - 1, (n - 1) * fein + 1); A = np.stack([np.interp(t, range(n), np.array(P)[:, i]) for i in range(3)], 1)
    for _ in range(3): A[1:-1] = (A[:-2] + 2 * A[1:-1] + A[2:]) / 4
    G.teil(rohr(A, [r] * len(A), 7, mod=lambda w, v: 1 + .22 * abs(sin(w * 1.5 + v * len(A) * 2.2))), ton, .6, winkel=60)

def schindeln(G, w, br, z, h, reihen=6, ton=.42, steine=True, fehlt=.03):
    """Bretterdach mit Steinen: First laeuft in x, Traufen bei y = -br und br"""
    for s in (1, -1):
        nei = math.atan2(h, br); M = np.stack([V(1, 0, 0), V(0, s * cos(nei), -sin(nei)), V(0, s * sin(nei), cos(nei))], 1)
        if s < 0: M[:, 0] *= -1
        lg = math.hypot(br, h); G.teil(quader(V(0, s * br / 2, z + h / 2 - .06), (w - .1, lg, .05), M), .14, 0)
        for r in range(reihen):
            u = (r + .5) / reihen; x = -w / 2 + Z.uniform(-.1, .05)
            while x < w / 2:
                b = Z.uniform(.2, .42); 
                if Z.random() > fehlt: brett(G, V(x + b / 2, s * br * u, z + h * (1 - u) + .025), (b - .02, lg / reihen * 1.3 * Z.uniform(.92, 1.08), .03), ton * Z.uniform(.72, 1.25), M @ rot((1, 0, 0), .07) @ rot(UP, Z.normal(0, .025)), .1, .008)
                x += b
        for r in (1.05, reihen * .52, reihen - .7):
            u = r / reihen; G.teil(rohr([V(q * w * .5, s * br * u, z + h * (1 - u) + .1 + .02 * sin(q * 9)) for q in np.linspace(-1.02, 1.02, 7)], [.032] * 7, 7), ton * 1.5, .3)
            for q in np.arange(-w / 2 + .3, w / 2, .95) if steine else (): kiesel(G, V(q + Z.normal(0, .12), s * (br * u - .02), z + h * (1 - u) + .15), Z.uniform(.1, .16), Z.uniform(.62, .85))
    G.teil(rohr([V(-w / 2 - .12, 0, z + h + .06), V(0, 0, z + h + .02), V(w / 2 + .12, 0, z + h + .06)], [.12, .11, .12], 10), ton * .8, .35)
    for q in np.linspace(-w / 2 + .3, w / 2 - .3, max(2, int(w / 1.3))): 
        for s in (1, -1): G.teil(quader(V(q, s * .13, z + h + .16), (.07, .07, .52), rot((1, 0, 0), s * .65)), ton * .7, .35)
def haus(B, R, L, p, w, d, dreh=0., nick=0., roll=0., front="tlgp", h=2.35, first=1.35, licht_=None):
    """Fischerhaus auf Pfaehlen, Front nach -y: t Tuer mit Vorhang, l leuchtendes Papier, g Gitter, p Bretter"""
    G = Lage(B, R, L, p, kippen(dreh, nick, roll)); f = -d / 2; n = len(front); b = w / n
    for x in np.linspace(-w / 2, w / 2, n + 1):
        for y in (f, d / 2): pfosten(G, (x, y, -1.2), (x, y, h), .1, .24)
        pfosten(G, (x, f - .95, -1.2), (x, f - .95, .42), .08, .26)
    G.teil(quader(V(0, 0, .34), (w + .2, d + .2, .14)), .3, .35); G.teil(quader(V(0, f - .95, .3), (w + .3, .1, .14)), .28, .35, fase=.01)
    for i in range(int(w / .3) + 1): brett(G, V(-w / 2 + (i + .5) * .3, f - .45, .4), (.28, 1.15 + Z.uniform(-.06, .06), .05), Z.uniform(.42, .62), rot(UP, Z.normal(0, .015)))      # Veranda, Dielen laufen nach vorn
    for x, s in ((-w / 2, -1), (w / 2, 1)):
        for i in range(int(d / .3)): brett(G, V(x + s * .03, f + (i + .5) * .3, .4 + (h - .4) / 2), (h - .4, .28, .05), Z.uniform(.34, .56), rot((0, 1, 0), pi / 2 * s), .1, .012)
    G.teil(quader(V(0, d / 2, h / 2 + .2), (w, .06, h - .4)), .3, .35)
    for z in (.52, h - .06): G.teil(quader(V(0, f, z), (w + .3, .14, .15)), .22, .35, fase=.012)
    G.teil(quader(V(0, f + .5, h / 2 + .2), (w - .1, .04, h - .5)), .05, 0)
    for i, a in enumerate(front):
        x = -w / 2 + (i + .5) * b; zu, zo = .6, h - .14; m = (zu + zo) / 2; hh = zo - zu
        if a == "p":
            for j in range(int(b / .26)): brett(G, V(x - b / 2 + (j + .5) * .26 + .05, f, m), (hh * Z.uniform(.94, 1.), .24, .04), Z.uniform(.4, .62), rot(UP, 0) @ np.stack([V(0, 0, 1), V(1, 0, 0), V(0, -1, 0)], 1) @ rot(UP, Z.normal(0, .012)), .1, .01)
        elif a in "lg":
            G.teil(quader(V(x, f + .02, m), (b - .16, .03, hh)), .85 if a == "l" else .12, .95 if a == "l" else 0)
            for j in range(1, 6): G.teil(quader(V(x - b / 2 + .08 + j * (b - .16) / 6, f - .015, m), (.03, .035, hh)), .18, 0)
            for z in np.linspace(zu, zo, 5)[1:-1]: G.teil(quader(V(x, f - .02, z), (b - .16, .035, .03)), .18, 0)
            if a == "l": q = G(V(x, f - .7, 1.1)); licht(q, q[2], .95)
        else:
            for j in range(3): tuch(G.laub_(), V(x + (j - 1) * (b - .2) / 3, f - .08, zo), (b - .2) / 3 * 1.04, .95, .24, .3, V(1, 0, 0), .12)
    schindeln(G, w + 1.1, d / 2 + 1.15, h + .02, first)
    for s in (1, -1):      # Giebel
        G.teil((np.array([V(s * w / 2, -d / 2, h), V(s * w / 2, d / 2, h), V(s * w / 2, 0, h + first * .8), V(s * (w / 2 - .06), -d / 2, h), V(s * (w / 2 - .06), d / 2, h), V(s * (w / 2 - .06), 0, h + first * .8)]), [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)]), .3, .1)
    return G
class LaubL:
    """tuch() ruft R.viel mit fertigen Punkten, hier werden sie vorher in die Lage gesetzt"""
    def __init__(s, G): s.G = G
    def viel(s, pts, ton, art=0., kante=None, wind=None, n=None): s.G.viel(pts, ton, art, kante, wind, n, s.G.L)
Lage.laub_ = lambda s: LaubL(s)

def zaun(B, R, a, b, h=1., fehlt=.12):
    a, b = V(*a), V(*b); d = b - a; l = np.linalg.norm(d); d /= l; n = int(l / .17); q = np.cross(UP, d)
    m = max(1, round(l)); quer = lambda t, z: a + (b - a) * t + UP * (z * h - .03 * (1 - abs(t * 2 - 1))) + q * .05
    for j in range(m):
        with ding("holz", a + d * l * (j + .5) / m, .5 * l / m, h):
            for i in range(n + 1):
                if min(m - 1, int(i * m / n)) != j: continue
                if Z.random() < fehlt: continue
                o = a + d * i * l / n; k = V(Z.normal(0, .03), Z.normal(0, .03), 1); hh = h * Z.uniform(.72, 1.08); B.teil(rohr([o - UP * .3, o + k * hh], [.034, .03], 7), Z.uniform(.5, .72), .3)
            for z in (.3, .72): B.teil(rohr([quer(t / m, z) for t in (j, j + .5, j + 1)], [.03] * 3, 7), .36, .35)
@als("holz", 2, lambda B, R, p, r=.45, *_, **k: r, lambda B, R, p, r=.45, h=.4, *_, **k: h)
def zuber(B, R, p, r=.45, h=.4, wasser_=True, tuch_=None, L=None, kreis=True):
    n = 18; G = Lage(B, R, L, p, kippen(Z.uniform(0, 6), Z.normal(0, .03))); G.teil(dreher([(r * .88, 0), (r, h), (r * .92, h), (r * .82, .06), (.01, .06), (.01, 0)], n * 2, lambda w, z: 1 - .025 * (int(w / TAU * n * 2 + .5) % 2)), .58, .35, winkel=25)
    for z in (.18, .78): e = r * (.88 + .12 * z) + .012; G.teil(rohr([V(cos(w) * e, sin(w) * e, z * h) for w in np.linspace(0, TAU, 25)], [(.03, .012)] * 25, 6, seite=(0, 0, 1)), .2, .2)
    if wasser_: G.viel([V(cos(w) * r * .9, sin(w) * r * .9, h * .78) for w in np.linspace(0, TAU, 19)[:-1]], .8, WASSER, .05, [1.] * 18, UP)
    if tuch_ is not None:
        for i in range(5): w = tuch_ + i * .16; P = [V(cos(w) * r * a, sin(w) * r * a, z) for a, z in ((.55, h * .8), (.9, h + .03), (1.05, h + .01), (1.1, h * .5), (1.13, h * .12))]; w2 = w + .17; Q = [V(cos(w2) * r * a, sin(w2) * r * a, z) for a, z in ((.55, h * .8), (.9, h + .05), (1.05, h + .02), (1.1, h * .5), (1.13, h * .1 + .06 * (i % 2)))]; [G.viel([P[j], P[j + 1], Q[j + 1], Q[j]], .93, .3, .4 + .03 * i) for j in range(4)]
    if kreis: zyl(p, r + .06)
@als("holz", 1, lambda B, p, r=.34, h=.85, liegt=None, *_: r if liegt is None else h * .5, lambda B, p, r=.34, h=.85, liegt=None, *_: h if liegt is None else r)
def fass(B, p, r=.34, h=.85, liegt=None, ton=.5):
    G = Lage(B, None, None, p, kippen(Z.uniform(0, 6)) if liegt is None else rot(UP, liegt) @ rot((0, 1, 0), pi / 2)); z = np.linspace(0, 1, 9); G.teil(rohr([V(0, 0, h * q) for q in z], [r * (.84 + .16 * sin(pi * q)) for q in z], 24, mod=lambda w, v: 1 - .02 * (int(w / TAU * 24 + .5) % 2)), ton, .35, winkel=25)
    for q in (.12, .3, .7, .88): e = r * (.84 + .16 * sin(pi * q)) + .008; G.teil(rohr([V(0, 0, h * q - .025), V(0, 0, h * q + .025)], [e, e], 24), .18, .2)
    G.teil(rohr([V(0, 0, h), V(0, 0, h + .02)], [r * .76] * 2, 20), ton * 1.25, .35); zyl(G(V(0, 0, h / 2 if liegt is not None else 0)), r + .05 if liegt is None else h * .5)
@als("holz", 2, lambda B, R, p, m=.62, *_, **k: m * .6, lambda B, R, p, m=.62, *_, **k: m)
def kiste(B, R, p, m=.62, dreh=0., ton=.55, kreis=True):
    G = Lage(B, R, R, p, kippen(dreh)); G.teil(quader(V(0, 0, m / 2), (m * .96, m * .96, m * .96)), ton * .5, .35)
    for s in (0, 1, 2, 3):
        M = rot(UP, s * pi / 2)
        for i in range(3): brett(G, M @ V(0, -m / 2, (i + .5) * m / 3), (m, m / 3 - .02, .04), ton * Z.uniform(.85, 1.15), M @ np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)], 1), .1, .01)
        for x in (-1, 1): brett(G, M @ V(x * (m / 2 - .05), -m / 2 - .03, m / 2), (m, .09, .04), ton * .75, M @ np.stack([V(0, 0, 1), V(1, 0, 0), V(0, -1, 0)], 1), .1, .01)
    for i in range(3): brett(G, V(0, (i - 1) * m / 3, m), (m + .06, m / 3 - .02, .05), ton * Z.uniform(.95, 1.25), None, .1, .012)
    if kreis: zyl(p, m * .62)
def boot(B, R, L, p, l=4.2, br=.62, dreh=0., nick=0., roll=0., ton=.4, ruder=True, kreis=True, dach_=False):
    """Flacher Fischerkahn, Bug nach +x"""
    G = Lage(B, R, L, p, kippen(dreh, roll, nick)); W = lambda u: br * (1 - max(0, (u - .45) / .55) ** 2.4 * .92) * (1 - max(0, (.12 - u) / .12) ** 2 * .25); H_ = lambda u: .42 + .34 * max(0, (u - .55) / .45) ** 2 + .1 * max(0, (.2 - u) / .2) ** 2; X = lambda u: -l / 2 + l * u; U = np.linspace(0, 1, 19)
    for s in (1, -1):
        for k in range(3):      # drei Planken je Seite, jede mit eigener Linie
            a, b = k / 3, (k + 1) / 3; f = lambda u, t: V(X(u) + .28 * t * max(0, u - .7) / .3, s * W(u) * (.62 + .38 * t ** .8), -.12 + (H_(u) + .12) * t); G.teil(platte([[f(u, a + .01), f(u, (a + b) / 2) + V(0, s * .015, 0), f(u, b + .02) + V(0, s * .03, 0)] for u in U], .045), ton * (1. + .14 * (k - 1)), .1, winkel=40)
        G.teil(rohr([V(X(u) + .28 * max(0, u - .7) / .3, s * (W(u) + .02), H_(u) + .02) for u in U], [(.035, .05)] * 19, 6), ton * .6, .35)
    G.teil(platte([[V(X(u), v * W(u) * .66, -.08) for v in (-1, 0, 1)] for u in U], .05), ton * .8, .35)
    for x0 in np.linspace(.08, .8, 9): brett(G, V(X(x0), 0, -.02), (l / 11, W(x0) * 1.25, .03), ton * Z.uniform(1.1, 1.5), None, .1, .01)
    for u in (.2, .5, .76): G.teil(quader(V(X(u), 0, H_(u) - .08), (.2, W(u) * 1.92, .045)), ton * 1.3, .1, fase=.008)
    G.teil(quader(V(X(0) - .01, 0, .2), (.06, W(0) * 1.9, .66)), ton * .8, .35); G.teil(rohr([V(X(1) + .1, 0, -.12), V(X(1) + .3, 0, .5), V(X(1) + .36, 0, .98)], [.06, .055, .04], 8), ton * .6, .35)
    if ruder: G.teil(rohr([V(-l * .56, .15, .62), V(l * .25, -.2, .38)], [.025, .022], 7), .62, .3); brett(G, V(-l * .66, .19, .67), (.8, .14, .03), .6, rot(UP, -.12), .1, .01)
    if dach_:
        for s in (-.55, .1):
            G.teil(rohr([V(s, cos(w) * br * .92, .4 + sin(w) * .75) for w in np.linspace(0, pi, 13)], [.02] * 13, 6), .3, .35)
        G.teil(platte([[V(x, cos(w) * br * (.95 + .02 * (i % 2)), .42 + sin(w) * .78) for w in np.linspace(0, pi, 17)] for i, x in enumerate(np.linspace(-.7, .25, 9))], .03), .68, .6, winkel=40)
    if kreis:
        for u in np.linspace(.08, .95, max(3, int(l / .7))): zyl(G(V(X(u), 0, 0)), br * .95)
    return G
def netz(G, a, b, h, masche=.17, zipfel=0.):
    """Netz zwischen zwei Punkten, haengt durch; duenne Streifen nach zwei Seiten, dazu Schwimmer"""
    a, b = V(*a), V(*b); l = np.linalg.norm(b - a); n = int(l / masche); m = int(h / masche); q = np.cross((b - a) / l, UP); f = lambda u, v: a + (b - a) * u - UP * (v * h * (1 + .22 * sin(u * 7 + zipfel)) + .28 * 4 * u * (1 - u) * (1 - .4 * v)) + q * .22 * sin(u * 11 + v * 3 + zipfel) * v
    for s in (0, 1):
        for i in range(-m, n + 1):
            P = [f(np.clip(((i + j) if s == 0 else (i + m - j)) / n, 0, 1), j / m) for j in range(m + 1) if 0 <= ((i + j) if s == 0 else (i + m - j)) <= n]
            for c, d in zip(P[:-1], P[1:]): t = np.cross(d - c, q); t = t / (np.linalg.norm(t) + 1e-9) * .0065; G.viel([c - t, c + t, d + t, d - t], .22, 0, .5, None, q)
    for v, r in ((0, .02), (1, .014)): G.teil(rohr([f(u, v) for u in np.linspace(0, 1, 25)], [r] * 25, 6), .75 if v == 0 else .3, 0)
    for u in np.linspace(.04, .96, max(3, int(l / .38))): G.teil(kugel(f(u, 1), (.05, .05, .065), 10, 7), .72, .2)
@als("schilf", 1, lambda L, p, n, h=1.5, st=.5, *_: st * 1.5, lambda L, p, n, h=1.5, *_: h)
def schilf(L, p, n, h=1.5, st=.5, kolben=.25):
    for _ in range(n):
        o = p + V(Z.normal(0, st), Z.normal(0, st), 0); w = Z.uniform(0, TAU); d = V(cos(w), sin(w), 0); q = np.cross(d, UP) * Z.uniform(.012, .022); l = h * Z.uniform(.55, 1.15); a, b, c = o + UP * l * .5 + d * l * .04, o + UP * l * .85 + d * l * .16, o + UP * l * .92 + d * l * .4; n0 = d * .4 + UP * .5; t = Z.uniform(.35, .95)
        L.viel([o - q, o + q, a + q, a - q], t, 0, .5, [.0, .0, .5, .5], n0); L.viel([a - q, a + q, b + q * .8, b - q * .8], t, 0, .5, [.5, .5, .9, .9], n0); L.viel([b - q * .8, b + q * .8, c], t, 0, .5, [.9, .9, 1.2], n0)
        if Z.random() < kolben:
            e = o + UP * l * 1.02; [L.viel([o + UP * l * .3 - v * .006, o + UP * l * .3 + v * .006, e + v * .006, e - v * .006], .4, 0, .5, [.2, .2, .7, .7], n0) for v in (V(1, 0, 0),)]
            for v in (V(1, 0, 0), V(0, 1, 0)): L.viel([e - v * .028 - UP * .12, e + v * .028 - UP * .12, e + v * .028 + UP * .1, e - v * .028 + UP * .1], .1, 0, .2, [0, 0, 0, 0], V(0, -1, .4))
def seerose(L, x, y, z, r, bluete=False):
    w0 = Z.uniform(0, TAU); n = 14; t = Z.uniform(.4, 1.); P = [V(x + cos(w0 + .35 + (TAU - .7) * i / n) * r * Z.uniform(.95, 1.03), y + sin(w0 + .35 + (TAU - .7) * i / n) * r * Z.uniform(.95, 1.03), z + .012 + .012 * (i % 3 == 0)) for i in range(n + 1)]; m = V(x, y, z + .006); k = Z.random()
    for i in range(n): L.viel([m, P[i], P[i + 1]], t * (.86 if i % 2 else 1.), 0, k, [.09, .09, .09], UP + V(cos(w0 + i), sin(w0 + i), 0) * .06)
    if bluete:
        for ring_, (m_, l, h) in enumerate(((8, .2, .05), (7, .16, .12), (5, .1, .17))):
            for i in range(m_): w = TAU * i / m_ + ring_ * .4; d = V(cos(w), sin(w), 0); q = np.cross(d, UP) * .045; o = m + UP * .03; e = o + d * l + UP * h; mi = o + d * l * .5 + UP * h * .35; L.viel([o, mi + q, e, mi - q], .98 if ring_ else .86, 0, .3 + .2 * ring_, None, UP - d * .5)
        L.viel([m + UP * .1 + V(cos(w), sin(w), 0) * .035 for w in np.linspace(0, TAU, 8)[:-1]], .5, 0, .9, None, UP)
def wasserpflanzen(L, z, n, ab, bis, wo=lambda x, y: True, bl=.12):
    i = 0
    while i < n:
        x, y = ring(ab, bis)
        if not wo(x, y): i += .2; continue
        for _ in range(Z.integers(2, 6)): 
            a, b = x + Z.normal(0, .5), y + Z.normal(0, .45)
            if frei((a, b), .1): seerose(L, a, b, z, Z.uniform(.13, .32), Z.random() < bl)
        i += 1
def waesche(B, L, a, b, n, h=1.):
    a, b = V(*a), V(*b); f = lambda t: a + (b - a) * t - UP * .18 * 4 * t * (1 - t); d = (b - a) / np.linalg.norm(b - a); l = np.linalg.norm(b - a); nr = len(DINGE); ort = lambda q: [float(q[0]), float(q[2]), -float(q[1])]
    with ding("schnur", (a + b) / 2, 0, 0, kerne=[ort(f((i + .5) / n) - UP * .5) for i in range(n)]):
        B.teil(rohr([f(t) for t in np.linspace(0, 1, 13)], [.012] * 13, 6), .1, 0)
        for i in range(n): t = (i + .5) / n; w = l / n * Z.uniform(.6, .85); tuch(L, f(t), w, h * Z.uniform(.7, 1.1), Z.choice([.93, .85, .3, .6]), .3, d, .1)
    for q in (a, b):
        with ding("stab", V(q[0], q[1], 0), .1, q[2], (q[2], 0, 0, 1), dick=.052) as e: B.teil(rohr([V(q[0], q[1], -.4), q + UP * .12], [.05, .04], 8), .3, .35); zyl(q, .14)
        if e: e["mit"].append(nr)
def laternenpfahl(B, p, h=2.2, dreh=0.):
    with ding("stab", p, .14, h, (h, 0, 0, 1), dick=.068):
        d = V(cos(dreh), sin(dreh), 0); B.teil(rohr([p - UP * .5, p + UP * h], [.065, .05], 8), .24, .35); B.teil(rohr([p + UP * (h - .08) - d * .16, p + UP * (h - .02) + d * .5], [.03, .025], 7), .24, .35); lampion(B, p + UP * (h - .46) + d * .42, .95); zyl(p, .14)

@als("holz", 3, .8, 2.4)
def brunnen(B, R, L, p):
    G = Lage(B, R, L, p, kippen(.25)); 
    for s in range(4):
        M = rot(UP, s * pi / 2)
        for i in range(4): brett(G, M @ V(0, -.55, -.05 + i * .2), (1.24, .19, .09), Z.uniform(.42, .66), M @ np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)], 1), .1, .015)
        G.teil(rohr([M @ V(.6, -.6, -.3), M @ V(.6, -.6, .78)], [.07, .065], 8), .28, .35)
    G.viel([V(-.5, -.5, .52), V(.5, -.5, .52), V(.5, .5, .52), V(-.5, .5, .52)], .15, WASSER, .05, [.6] * 4, UP)
    for s in (1, -1): G.teil(rohr([V(s * .72, 0, -.3), V(s * .7, 0, 2.05)], [.07, .06], 9), .26, .35)
    G.teil(rohr([V(-.85, 0, 1.62), V(.85, 0, 1.62)], [.06, .06], 10), .32, .35); G.teil(rohr([V(-.2, 0, 1.62), V(.2, 0, 1.62)], [.1, .1], 10), .8, .6); seil_(G, [(.1, -.1, 1.6), (.1, -.12, 1.), (.1, -.14, .82)], .018)
    zuber(B, R, G(V(.1, -.14, .62)), .17, .22, True, kreis=False); schindeln(G, 1.9, .72, 2., .42, 3, .4, False); zyl(p, .82)
@als("holz", 3, 1., 1.1)
def karren(B, R, L, p, dreh):
    G = Lage(B, R, L, p, kippen(dreh, .1, .13)); 
    for i in range(6): brett(G, V(0, -.5 + i * .2, .62), (2., .185, .05), Z.uniform(.4, .66), None, .1, .012)
    for s in (1, -1):
        G.teil(rohr([V(-1.1, s * .52, .56), V(1.1, s * .52, .56), V(2., s * .4, .5)], [.045, .045, .035], 8), .26, .35); brett(G, V(0, s * .56, .82), (1.9, .24, .04), .5, rot((1, 0, 0), pi / 2 + s * .2), .1, .012); q = V(-.15, s * .74, .42)
        G.teil(rohr([q + V(cos(w) * .5, 0, sin(w) * .5) for w in np.linspace(0, TAU, 29)], [(.05, .06)] * 29, 6, seite=(0, 1, 0)), .3, .35); G.teil(rohr([q - V(0, .09, 0), q + V(0, .09, 0)], [.1, .1], 12), .24, .35)
        for i in range(8): w = TAU * i / 8 + .2; G.teil(rohr([q, q + V(cos(w) * .48, 0, sin(w) * .48)], [.026, .022], 6), .4, .35)
    for x, y, r in ((-.5, .1, .26), (.15, -.16, .24), (.25, .3, .2)): G.teil(kugel(V(x, y, .62 + r * .7), (r * 1.15, r, r * .8), 16, 10, lambda v: v * (1 + .05 * sin(v[0] * 6) * sin(v[1] * 5))), .78, .3); G.teil(rohr([V(x, y, .62 + r * 1.45), V(x, y, .62 + r * 1.75)], [.05, .08], 8), .7, .3)      # Saecke
    zyl(p, .95)
@als("stein", 1, lambda B, p, s=1.: .28 * s, lambda B, p, s=1.: 1.1 * s)
def jizo(B, p, s=1.):
    t = Z.uniform(.6, .78); G = Lage(B, None, None, p, kippen(Z.normal(0, .3), Z.normal(0, .08), Z.normal(0, .06)) * s); G.teil(rohr([(0, 0, z) for z in (-.3, .05, .12)], [.3, .3, .24], 14), t * .8, .2); G.teil(rohr([(0, 0, z) for z in (.1, .3, .55, .72, .78)], [(.19, .16), (.2, .17), (.19, .15), (.13, .11), (.07, .07)], 16), t, .2); G.teil(kugel((0, -.01, .93), (.15, .15, .175), 18, 12), t * 1.05, .2)
    G.teil(rohr([V(cos(w) * .16, -.02 + sin(w) * .14, .76) for w in np.linspace(0, TAU, 15)], [(.05, .02)] * 15, 6, seite=(0, 0, 1)), .3, .3); G.teil(platte([[V(x * (1 + .4 * u), -.155 - .02 * u, .76 - .24 * u) for x in (-.11, 0, .11)] for u in (0, .5, 1)], .02), .3, .3); zyl(p, .32 * s)
def flecken(x, y, k=0): return sin(x * .74 + k) * sin(y * .63 + 1.3 * k + 1) + .55 * sin(x * 1.7 - y * 1.1 + k * 2) + .3 * sin(x * .9 + y * 2.3 + k)

def gasse():
    """Flooded Lane: ueberflutete Dorfgasse, Pflasterinseln im Wasser, schiefe Haeuser am Rand"""
    anfang(71); B, R, L = Bau(), Roh(), Roh(); WZ = .022
    MU = ((-10., 6.3, 1.5, .36), (10., 5.6, 1.5, .38), (-10., -5.6, 2., .4), (10.2, -5., 1.9, .42), (4., 11.2, 1.5, .34), (-4.6, 11.4, 1.6, .34), (-2., -11., 2.2, .3), (6., -10.6, 2., .34), (0, 24, 9, .7), (-22, 6, 6, .7), (22, 6, 6, .7)); h = huegel(MU, -.17); grund(B, h, .86); auf = lambda x, y: V(x, y, max(h(x, y), WZ - .01))
    # Pflaster: laeuft quer durch den Raum, einzelne Platten fehlen oder sind abgesackt
    M = rot(UP, -.1); v = -9.6
    while v < 10.:
        hv = Z.uniform(.6, .95); u = -14 + Z.uniform(0, .8)
        while u < 14:
            lu = Z.uniform(.7, 1.5); m = M @ V(u + lu / 2, v + hv / 2, 0); x, y = m[0], m[1]; weg = min(abs(y + .2 * sin(x * .4)) / 4.2, max(abs(x - .3) / 2.6, .0) if y > 0 else 9., math.hypot(x - 5.34 * y / 6.62, 0) / 1.5 if y > 2 else 9, math.hypot(x + 5.34 * y / 6.62, 0) / 1.5 if y > 2 else 9)
            if weg < 1.08 + .22 * flecken(x, y) and flecken(x, y, 2.) > -.62 and h(x, y) < 0:
                g = .024; E = [V(u + g, v + g, 0), V(u + lu - g, v + g, 0), V(u + lu - g, v + hv - g, 0), V(u + g, v + hv - g, 0)]
                for e in E: e[:2] += Z.normal(0, .014, 2)
                H_ = .058 + Z.normal(0, .008) - .022 * (Z.random() < .16); t = Z.uniform(.72, .95); fl = lambda Q: [M @ q for q in Q]
                if Z.random() < .22: a, b = Z.uniform(.25, .75, 2); A, C = E[0] * (1 - a) + E[1] * a, E[3] * (1 - b) + E[2] * b; K_ = (A + C) / 2 + V(*Z.normal(0, .07, 2), 0); d = V(.012, 0, 0); stein(R, fl([E[0], A - d, K_ - d, C - d, E[3]]), H_, t, .02, -.1); stein(R, fl([A + d, E[1], E[2], C + d, K_ + d]), H_ - .012, t, .02, -.1)
                else: stein(R, fl(E), H_, t, .026, -.1)
            u += lu
        v += hv
    haus(B, R, L, V(-9.3, 12., -.12), 6.3, 3.3, .1, .02, -.045, "ltg"); haus(B, R, L, V(.3, 12.95, -.05), 6.8, 3.4, -.03, -.015, .03, "pltl"); haus(B, R, L, V(9.7, 11.8, -.3), 6.2, 3.3, -.13, .03, .06, "gtlp")
    haus(B, R, L, V(-13.5, 2.6, -.1), 6.2, 3.3, pi / 2 + .05, .03, .03, "plt"); haus(B, R, L, V(13.6, 1.4, -.38), 6.6, 3.3, -pi / 2 - .06, .05, -.05, "tlg")
    brunnen(B, R, L, V(-4.5, 1.1, 0)); karren(B, R, L, V(4.7, -1., -.02), .5); haufen((5.3, -.7), .7)
    zuber(B, R, V(-3.1, -5., 0), .5, .42, True, .4); zuber(B, R, V(-4.15, -5.5, 0), .36, .34, True); zuber(B, R, V(-3.7, -4.3, -.02), .24, .26, True)
    fass(B, V(3.2, -6.1, -.06)); fass(B, V(3.95, -6.3, -.1), .3, .7); kiste(B, R, V(-8.9, 1., -.06), .66, .2); kiste(B, R, V(-9.2, .1, -.1), .56, -.3); kiste(B, R, V(-9., .7, .58), .46, .6, .5, False); fass(B, V(8.9, 4.1, -.1), .36, .9); fass(B, V(8.6, 3.2, .26), .3, .8, .7)
    for x, y, n in ((-2.9, 9.2, 1), (3., 9.3, 1)):
        for i in range(3 if x < 0 else 2): jizo(B, V(x + (i - 1) * .55, y + .12 * i, .0), Z.uniform(.72, 1.))
    laternenpfahl(B, V(-8.2, 5., 0), 2.3, -.5); laternenpfahl(B, V(8.5, -3.2, 0), 2.2, 2.6); laternenpfahl(B, V(-8.4, -3.9, 0), 2., .5); laternenpfahl(B, V(2.7, 9., 0), 2.3, 2.4)
    schnur(B, V(-6.4, 9.9, 3.05), V(-3.1, 10., 3.05), 3, .35); schnur(B, V(3.5, 10., 3.05), V(6.9, 9.6, 3.05), 3, .4)
    # Bretter ueber dem Wasser, vom Pflaster zu den Haeusern
    for a, b in (((-7.2, 7.7), (-8.4, 9.4)), ((-9.6, 2.), (-11.6, 2.6)), ((7.4, 7.4), (8.6, 9.2)), ((9.4, 1.2), (11.4, 1.6)), ((-1.6, 9.1), (-1.3, 10.4)), ((6.2, -7.2), (8.6, -5.8)), ((-6.4, -7.4), (-8.6, -6.2))):
        a, b = V(*a, .1), V(*b, .24); d = b - a; w = math.atan2(d[1], d[0]); M2 = rot(UP, w) @ rot((0, 1, 0), -math.atan2(d[2], math.hypot(d[0], d[1])))
        for s in (-.17, .15): brett(R, (a + b) / 2 + M2 @ V(Z.normal(0, .1), s, 0), (np.linalg.norm(d), .3, .055), Z.uniform(.5, .7), M2 @ rot(UP, Z.normal(0, .03)), .1, .014)
    waesche(B, L, (-10., 4.9, 2.2), (-9.2, 8.4, 2.2), 4, .95); waesche(B, L, (9.3, 8., 2.25), (10., 4.6, 2.2), 4, 1.)
    zaun(B, R, (-10.6, -7.6, 0), (-6.8, -10.1, 0), .8); zaun(B, R, (6.6, -10., 0), (10.4, -7.4, 0), .8); zaun(B, R, (-10.8, -1.4, 0), (-10.9, -6.6, 0), 1.); zaun(B, R, (10.9, -2.2, 0), (10.8, -6.8, 0), 1.); zaun(B, R, (-4., -10.9, 0), (3.6, -11., 0), .62, .2)
    for x, y, n, st in ((-10.9, 9.2, 8, .5), (5.2, 12.2, 9, .6), (-4.7, 12.6, 9, .6), (12., 6.4, 8, .6)):
        for _ in range(n): bambus(B, L, V(x + Z.normal(0, st), y + Z.normal(0, st), -.1), Z.uniform(3., 5.), Z.uniform(.03, .18), Z.uniform(0, TAU))
    for x, y, n in ((-9.6, 6.9, 26), (9.8, 6.2, 26), (-9.8, -5., 30), (10., -4.6, 30), (-1.6, -10., 24), (5.4, -9.6, 22), (3.9, 10.6, 18), (-4.8, 10.6, 18)): schilf(L, V(x, y, -.1), n, 1.1 if y > 0 else .7, .55)
    for _ in range(420):
        x, y = ring(5, 13)
        if h(x, y) > WZ and frei((x, y), 0): gras(L, V(x, y, h(x, y)), Z.integers(6, 13), Z.uniform(.14, .42), Z.uniform(.1, .4))
    for k in list(KREIS):
        if k[2] > .28: [gras(L, V(k[0] + cos(w) * k[2] * 1.02, k[1] + sin(w) * k[2] * 1.02, 0), 5, Z.uniform(.12, .3), .15) for w in Z.uniform(0, TAU, 4)]
    wasserpflanzen(L, WZ, 34, 4.5, 11, lambda x, y: flecken(x, y, 2.) < -.5 or math.hypot(x, y) > 8.5, .04)
    for _ in range(110): x, y = ring(1.5, 12); blatt(L, V(x, y, WZ + .045), Z.uniform(0, TAU), Z.uniform(.09, .18), Z.choice([.3, .6, .9]), 0, .08)
    wasser(B, WZ, lambda x, y: float(np.clip(.45 + .22 * flecken(x, y, 1.) + (h(x, y) + .17) * 2.2 - .25 * glatt(9, 16, math.hypot(x, y)), 0, 1))); fertig(B, R, L, "gasse", "gasse_laub")

def pfahl(B, p, h, r=.13, seil=True, tief=1.6):
    k = V(Z.normal(0, .03), Z.normal(0, .03), 1); B.teil(rohr([p - UP * tief, p + k * h * .5, p + k * h], [r * 1.08, r, r * .94], 14), Z.uniform(.26, .36), .35, winkel=25); B.teil(rohr([p + k * h, p + k * (h + .05)], [r * 1.0, r * .7], 14), .78, .2)
    if seil: B.teil(rohr([p + k * h * .62 + V(cos(w) * (r + .02), sin(w) * (r + .02), w * .012) for w in np.linspace(0, TAU * 4, 49)], [.024] * 49, 6), .82, .6, winkel=60)
def steg():
    """The Piers: grosse Bretterplattform ueber tiefem Wasser, Boote, Netze, Schilf"""
    anfang(83); B, R, L = Bau(), Roh(), Roh(); WZ = -.52
    grund(B, huegel(((-19, 13, 5, 1.6), (20, 15, 6, 1.7), (0, 32, 9, 1.8), (-20, -9, 5, 1.4), (20, -8, 5, 1.3)), -1.4), .86); rand_ = lambda x: math.sqrt(max(0., 10.25 ** 2 - x * x))
    # Hauptsteg quer, Dielen liegen in x
    y = -15.4
    while y < 14.6:
        b = Z.uniform(.24, .33); l = 5.3 + Z.uniform(-.1, .22); mm = Z.random()
        if not (y > 10.6 and Z.random() < .13): brett(R, V(Z.normal(0, .04), y + b / 2, -.03 + Z.normal(0, .004)), (l, b - .022, .07), Z.uniform(.62, .94), rot(UP, Z.normal(0, .006)) @ rot((0, 1, 0), Z.normal(0, .002)), .1, .013)
        for s in (1, -1): R.viel([V(s * 2.42 + cos(w) * .017, y + b / 2 + sin(w) * .017, .0085) for w in np.linspace(0, TAU, 7)[:-1]], .12, 0, .5, None, UP)
        y += b
    # Seitliche Plattformen, Dielen laufen nach Norden, unregelmaessig lang
    for s in (1, -1):
        x = 2.72
        while x < 10.4:
            b = Z.uniform(.25, .36); e = rand_(min(x, 10.2)); e0, e1 = -max(e, 1.) - Z.uniform(0, .7), max(e, 1.) + Z.uniform(0, .6); stosse = sorted(Z.choice([-6.6, -3.3, 0., 3.3, 6.6], 2, False)); K = [e0] + [q for q in stosse if e0 + 1 < q < e1 - 1] + [e1]
            for a, c in zip(K[:-1], K[1:]):
                if min(abs(a), 99) > 1 and Z.random() < .11 and x > 3.4: c = c - Z.uniform(.7, 1.3) if Z.random() < .5 else c; a = a + (Z.uniform(.6, 1.2) if Z.random() < .4 else 0)      # abgebrochene Diele, darunter das Wasser
                brett(R, V(s * (x + b / 2), (a + c) / 2, -.03 + Z.normal(0, .006)), (c - a - .02, b - .024, .07), Z.uniform(.55, .92), rot(UP, pi / 2 + Z.normal(0, .0016)), .1, .013)
            for q in (-6.6, -3.3, 0., 3.3, 6.6):
                if e0 < q < e1: [R.viel([V(s * (x + b / 2) + cos(w) * .016, q + o + sin(w) * .016, .0095) for w in np.linspace(0, TAU, 7)[:-1]], .12, 0, .5, None, UP) for o in (-.07, .07)]
            x += b
        for q in (-6.6, -3.3, 0., 3.3, 6.6): B.teil(quader(V(s * (2.7 + (rand_(abs(q)) - 2.7) / 2), q, -.18), (rand_(abs(q)) - 2.8, .2, .2)), .2, .35)
    for x in (-2.35, 2.35): B.teil(quader(V(x, -.4, -.18), (.22, 30, .2)), .2, .35)
    # Pfaehle am Rand mit Tauen dazwischen
    PF = []
    for w in np.linspace(0, TAU, 25)[:-1]:
        g = (math.degrees(w) + 360) % 360; r = 10.28; p = V(cos(w) * r, sin(w) * r, 0)
        if min(abs(p[0]), 99) < 3.2 and p[1] > 0: PF.append(None); continue
        h = Z.uniform(.75, 1.15) if p[1] > -5 else Z.uniform(.4, .6); pfahl(B, p, h, .13); zyl(p, .22); PF.append(p + UP * h * .74)
    for a, b in zip(PF, PF[1:] + PF[:1]):
        if a is not None and b is not None and Z.random() > .12: seil_(B, [a, (a + b) / 2 - UP * Z.uniform(.18, .42), b], .035, .78, 7)
    for s in (1, -1):
        for y in (11.8, 14.2): pfahl(B, V(s * 2.75, y, 0), 1.15, .15)
        seil_(B, [(s * 2.75, 11.8, .8), (s * 2.75, 13., .45), (s * 2.75, 14.2, .8)], .035, .78)
    for x, y in ((-6, -3.3), (6, 3.3), (-6, 3.3), (6, -3.3), (-8.6, 0), (8.6, 0)): pfosten(B, (x, y, -2), (x, y, -.2), .15, .22)
    boot(B, R, L, V(-5.7, 13.1, WZ + .02), 4.6, .68, .25, 0, .04, .46, dach_=True); boot(B, R, L, V(5.5, 12.9, WZ + .02), 4.2, .62, 2.85, 0, -.05, .36); boot(B, R, L, V(12.2, -.6, WZ + .02), 4.4, .66, 1.4, 0, .05, .44); boot(B, R, L, V(-12.3, -4.4, WZ + .02), 3.9, .6, 1.8, 0, .05, .5); boot(B, R, L, V(.6, 17.3, WZ), 4.4, .64, .1, 0, 0, .34, kreis=False)
    haus(B, R, L, V(-14.4, 3.4, -.1), 5.6, 3.3, pi / 2 - .05, 0, .03, "ltp"); haus(B, R, L, V(13.9, 8.6, -.15), 5.6, 3.3, -.55, .02, -.03, "tlg"); haus(B, R, L, V(-10.4, 17.6, -.1), 6., 3.3, .15, 0, .03, "lgt")
    for q in np.arange(-11.7, -10.2, .3): brett(R, V(q, 3.2, .0), (1.6, .28, .06), Z.uniform(.55, .8), rot(UP, pi / 2), .1, .013)
    # Netze zum Trocknen, Kisten, Faesser, Reusen
    for a, b, h in (((7.9, 2.9), (10.1, 5.2), 2.3), ((-9.9, 6.1), (-7.9, 8.1), 2.3)):
        a, b = V(*a, 0), V(*b, 0); [(pfosten(B, q - UP * .1, q + UP * (h + .15), .06, .3), zyl(q, .15)) for q in (a, b)]; G = Lage(B, R, L, (0, 0, 0)); netz(G, a + UP * h, b + UP * h, 1.5, .16, a[0]); B.teil(rohr([a + UP * h, b + UP * h], [.035, .035], 8), .45, .3); [zyl(a + (b - a) * t, .3) for t in (.25, .5, .75)]
    kiste(B, R, V(-5.1, 1.2, 0), .72, .25); kiste(B, R, V(-5.95, 1., 0), .62, -.2); kiste(B, R, V(-5.4, 1.1, .72), .54, .7, .5, False); fass(B, V(-5.2, .35, 0), .33, .8); fass(B, V(5., -1.7, 0), .36, .92); fass(B, V(5.7, -1.4, 0), .33, .84); fass(B, V(5.2, -2.6, .32), .32, .84, .5); kiste(B, R, V(-2.9, -5.8, 0), .6, .1); zuber(B, R, V(-3.7, -5.4, 0), .4, .34, True)
    def reuse(p, l, r, w):
        G = Lage(B, R, L, p, rot(UP, w)); [G.teil(rohr([V(x, cos(a) * r * k, r + sin(a) * r * k) for a in np.linspace(0, TAU, 17)], [.018] * 17, 6), .3, .35) for x, k in ((-l / 2, 1.), (-l / 5, .98), (l / 7, .85), (l / 2.6, .55))]
        for i in range(14): a = TAU * i / 14; G.teil(rohr([V(-l / 2, cos(a) * r, r + sin(a) * r), V(-l / 5, cos(a) * r * .98, r + sin(a) * r * .98), V(l / 7, cos(a) * r * .85, r + sin(a) * r * .85), V(l / 2, cos(a) * r * .3, r + sin(a) * r * .3)], [.011] * 4, 5), .68, .3)
        zyl(p, r + .12)
    reuse(V(8.7, -4.6, 0), 1.1, .3, .4); reuse(V(8.1, -5.4, 0), .95, .26, 1.1); reuse(V(-8.7, -3.6, 0), 1.1, .3, 2.); 
    for p, r in ((V(-8.6, 2.2, 0), .34), (V(3.9, -6.4, 0), .3)):      # Tauwerk
        [B.teil(rohr([p + V(cos(w) * (r - .05 * j), sin(w) * (r - .05 * j), .04 + .06 * j) for w in np.linspace(0, TAU, 25)], [.036] * 25, 7), .8, .6, winkel=60) for j in range(4)]; zyl(p, r + .06)
    G = Lage(B, R, L, (0, 0, 0)); H2 = lambda x, y: .04 + .16 * math.exp(-(x * x + y * y) / .3)      # Netzhaufen auf dem Steg
    for m in (V(6.9, -5.9, 0), V(-6.7, -5.6, 0)):
        for i in range(30): w = Z.uniform(0, TAU); c = Z.normal(0, .2, 2); r1, r2 = Z.uniform(.15, .46, 2); q = [m + V(c[0] + cos(w + t) * r1, c[1] + sin(w + t * 1.0) * r2, H2(c[0] + cos(w + t) * r1, c[1] + sin(w + t) * r2) + .012 + .012 * sin(i + t * 3)) for t in np.linspace(0, Z.uniform(3, 6), 13)]; B.teil(rohr(q, [.013] * 13, 5), Z.uniform(.18, .4), 0)
        for i in range(7): w = TAU * i / 7; B.teil(kugel(m + V(cos(w) * .62, sin(w) * .5, .09), (.07, .07, .08), 10, 7), .78, .2)
        zyl(m, .5)
    laternenpfahl(B, V(-2.9, 9.7, 0), 2.3, -.4); laternenpfahl(B, V(2.95, 9.8, 0), 2.3, 3.4); laternenpfahl(B, V(-9.2, -1.4, 0), 2.2, .3); laternenpfahl(B, V(9.4, -2.2, 0), 2.2, 2.9); laternenpfahl(B, V(8.6, 6.1, 0), 2.3, 2.6)
    schnur(B, V(-2.75, 14.2, 2.7), V(2.75, 14.2, 2.7), 4, .4)
    for x, y, n, h in ((-13.4, 10.2, 46, 1.7), (-10.6, 11.6, 30, 1.5), (10.2, 13.2, 40, 1.6), (15., 4.2, 40, 1.7), (-14., -1.4, 34, 1.4), (14., -6., 40, 1.2), (-12.6, -8.4, 40, 1.1), (-3.2, 18.6, 40, 1.8), (4.6, 18.4, 40, 1.8), (-7.8, -12.2, 40, .95), (7.8, -12.2, 40, .95), (-16, 14, 60, 2.2), (17, 13, 60, 2.2)): schilf(L, V(x, y, WZ - .1), n, h, .75)
    wasserpflanzen(L, WZ, 60, 11, 17, lambda x, y: y > -9, .1); wasser(B, WZ, lambda x, y: float(np.clip(.3 + .2 * flecken(x * .7, y * .7, 3.) + .25 * glatt(13, 19, math.hypot(x, y)), 0, 1)), None)
    for _ in range(90): x, y = ring(1.5, 10); blatt(R, V(x, y, .02), Z.uniform(0, TAU), Z.uniform(.09, .18), Z.choice([.2, .35, .5]), 0, 0)
    fertig(B, R, L, "steg", "steg_laub")

@als("stein", 1, .5, 1.5)
def fuchs(B, p, s=1., dreh=0., kipp=0.):
    """Sitzender Steinfuchs auf einem Sockel, Blick nach -y"""
    G = Lage(B, None, None, p, kippen(dreh, kipp, kipp * .6) * s); t = .74; G.teil(quader((0, 0, .12), (.86, 1.02, .5)), t * .8, .2, fase=.04); G.teil(quader((0, 0, .42), (.7, .86, .14)), t * .92, .2, fase=.03)
    G.teil(rohr([(0, .24, .48), (0, .2, .7), (0, .04, .98), (0, -.08, 1.2), (0, -.1, 1.34)], [(.2, .24), (.24, .28), (.19, .2), (.13, .14), (.09, .1)], 16), t, .2); 
    for q in (1, -1): G.teil(rohr([(q * .1, -.14, 1.04), (q * .1, -.24, .78), (q * .1, -.25, .5)], [.075, .055, .06], 10), t, .2); G.teil(kugel((q * .19, .16, .62), (.12, .22, .17), 12, 8), t * .95, .2); G.teil(rohr([(q * .075, -.09, 1.5), (q * .1, -.08, 1.62), (q * .11, -.07, 1.74)], [(.055, .03), (.04, .022), (.006, .006)], 8), t, .2)
    G.teil(kugel((0, -.14, 1.42), (.135, .16, .125), 16, 11), t * 1.05, .2); G.teil(rohr([(0, -.22, 1.4), (0, -.34, 1.36), (0, -.43, 1.33)], [(.075, .06), (.045, .038), (.018, .016)], 10), t * 1.05, .2)
    for q in (1, -1): G.teil(quader((q * .062, -.262, 1.45), (.05, .012, .012), rot((0, 1, 0), q * .4)), .1, 0)
    G.teil(rohr([(0, .4, .5), (.06, .56, .74), (.05, .56, 1.04), (0, .44, 1.32), (-.02, .4, 1.5)], [.07, .12, .14, .09, .012], 12), t, .2); G.teil(rohr([V(cos(w) * .15, -.1 + sin(w) * .15, 1.17 - .03 * sin(w)) for w in np.linspace(0, TAU, 17)], [(.05, .018)] * 17, 6, seite=(0, 0, 1)), .3, .3); zyl(p, .56 * s)
def ringplatten(R, r0, r1, seg, h, ton, lueck=.026, weg=None):
    n = max(5, round((r0 + r1) * pi / seg)); o = Z.uniform(0, TAU)
    for i in range(n):
        a, b = o + TAU * i / n, o + TAU * (i + 1) / n; g0, g1 = lueck / max(r0, .3), lueck / r1; m = V(cos((a + b) / 2), sin((a + b) / 2)) * (r0 + r1) / 2
        if weg and weg(m[0], m[1]): continue
        P = [V(cos(w) * (r0 + lueck), sin(w) * (r0 + lueck), 0) for w in np.linspace(a + g0, b - g0, 4)] ; Q = [V(cos(w) * (r1 - lueck), sin(w) * (r1 - lueck), 0) for w in np.linspace(b - g1, a + g1, 5)]; t = ton * Z.uniform(.84, 1.08); hh = h + Z.normal(0, .007)
        stein(R, (P + Q)[::-1], hh, t, .024, -.12)
def inselplatten(R, wo, h=.055, ton=.85, n=400, r=(.24, .5), bis=11.):
    F_ = []
    for _ in range(n):
        x, y = ring(0, bis); q = Z.uniform(*r)
        if wo(x, y) and all(math.hypot(x - a, y - b) > (q + c) * .94 for a, b, c in F_): F_.append((x, y, q)); trittstein_(R, V(x, y, 0), q, ton * Z.uniform(.82, 1.08), h + Z.normal(0, .008))
def trittstein_(R, p, r, ton, h):
    w0 = Z.uniform(0, TAU); n = 8; a = Z.uniform(.78, 1.); stein(R, [p + V(cos(w0 + TAU * k / n) * r * Z.uniform(.88, 1.06), sin(w0 + TAU * k / n) * r * a * Z.uniform(.9, 1.04), 0) for k in range(n)], h, ton, .035, -.12)

def versunken():
    """Sunken Shrine: ueberfluteter Schrein, versunkenes Torii, Steinlaternen, Seerosen"""
    anfang(97); B, R, L = Bau(), Roh(), Roh(); WZ = .022
    h = huegel(((10.4, 2.6, 2.1, .62), (-9.6, 8.8, 1.2, .3), (-10.4, -5.4, 2.2, .42), (9.6, -7., 1.9, .4), (0, 25, 9, .8), (-24, 4, 7, .8), (24, 8, 7, .8), (4.4, 11.8, 1.4, .34)), -.2); grund(B, h, .84); auf = lambda x, y: V(x, y, max(h(x, y), WZ - .02))
    ringplatten(R, .06, .95, .9, .062, .95); ringplatten(R, .95, 1.75, 1.1, .055, .8); ringplatten(R, 1.75, 2.05, .9, .066, .98); ringplatten(R, 2.05, 3.05, 1.25, .055, .84, weg=lambda x, y: Z.random() < .06); ringplatten(R, 3.05, 3.95, 1.3, .05, .78, weg=lambda x, y: flecken(x, y, 4.) < -.35)
    # Wege zu den Toren und zum Eingang
    for z, br in ((V(-5.6, 6.95), 1.5), (V(5.6, 6.95), 1.5), (V(0, 9.9), 2.3), (V(0, -9.6), 2.), (V(-9.4, -.6), 1.4), (V(9.2, -1.2), 1.4)):
        l = np.linalg.norm(z); d = z / l; M = np.stack([V(d[0], d[1], 0), V(-d[1], d[0], 0), UP], 1); u = 4.02
        while u < l:
            lu = Z.uniform(.55, .95); teile_ = [0, 1] if br < 1.7 else [0, 1, 2]; b = br / len(teile_); vs = Z.normal(0, .1)
            for i in teile_:
                v = -br / 2 + b * i + vs; g = .026
                if Z.random() < .1 + .16 * (u / l) ** 2: continue
                k = Z.normal(0, .02); E = [V(u + g, v + g, 0), V(u + lu - g, v + g + k, 0), V(u + lu - g, v + b - g + k, 0), V(u + g, v + b - g, 0)]; stein(R, [M @ q for q in E], .055 + Z.normal(0, .009), Z.uniform(.74, .96), .026, -.12)
            u += lu
    zd = lambda x, y: min(abs(x) - 1.1 if abs(y) > 3 else 9, abs(abs(x) - .8 * y) - .95 if y > 3 else 9, abs(y + .08 * abs(x)) - .85 if abs(x) > 3 else 9); inselplatten(R, lambda x, y: math.hypot(x, y) > 4.4 and zd(x, y) > .1 and flecken(x, y, 5.) > .15 and h(x, y) < 0, .05, .8, 900)
    # Torii bis unter den Querbalken im Wasser, eine Seite tiefer
    n = len(KREIS); T = Lage(B, R, L, V(.4, 10.7, -3.7), kippen(-.08, .05, -.1) @ rot(UP, pi / 2 - W0)); torii(T, 0.); del KREIS[n:]; [zyl((x, y), .5) for x, y in ((-2.3, 10.9), (3.1, 10.5))]; n = len(KREIS); torii(Lage(B, R, L, V(-10.7, -.9, -2.9), kippen(.12, .1, .06) @ rot(UP, pi - W0) * .82), 0.); del KREIS[n:]; [zyl((x, y), .45) for x, y in ((-10.5, -3.1), (-10.8, 1.3))]; TL = T.laub(); [zickzack(TL, -.24, v, 3.55 - .1 * (2 - abs(v))) for v in (-1.6, -.8, 0, .8, 1.6)]
    dach(Lage(B, R, L, V(-12.2, 5.8, -.5), kippen(1.2, .1, -.1)), V(-2.3, 0, 0), V(2.3, 0, 0), .25, 2.1, 1.25); [zyl((-11.6, y), 1.3) for y in (4.2, 5.8, 7.4)]; dach(Lage(B, R, L, V(9.8, 13., -.9), kippen(-.5, -.1, .12)), V(-2.3, 0, 0), V(2.3, 0, 0), .6, 2.2, 1.4); dach(Lage(B, R, L, V(-8.6, 13.6, -.4), kippen(.3, 0, .08)), V(-2.1, 0, 0), V(2.1, 0, 0), .5, 2., 1.3)
    kiefer(B, L, V(10.7, 2.9, .3)); fuchs(B, V(-2.9, 9.3, -.12), 1., .25, .06); fuchs(B, V(3.05, 9.2, -.22), 1., -.25, -.1)
    laterne(B, V(-4.6, 1.5, -.42), 1.05, .12); laterne(B, V(4.7, -1.7, -.62), 1.05, -.16); laterne(B, V(-7.9, 4.1, -.2), .95, .05); laterne(B, V(8.3, 5., -.35), .95, -.08); laterne(B, V(-8.2, -3.4, -.5), 1., .15); laterne(B, V(8.8, -4., -.3), .95, .06); laterne(B, V(-2.7, -5.7, -.86), 1., -.2); laterne(B, V(2.6, -8.8, -.8), .85, .1)
    G = Lage(B, R, L, V(3.4, -5.7, .02), kippen(.5, 0, 0)); fl = [(-.95, .2), (-.15, .17), (.6, .22)]      # umgestuerzte Saeule in Trommeln
    for x, k in fl: G.teil(rohr([V(x - .36, k * .3, .2), V(x - .33, k * .3, .2), V(x + .33, k * .3, .2), V(x + .36, k * .3, .2)], [.25, .29, .28, .25], 18, mod=lambda w, v: 1 - .04 * (cos(9 * w) > .3)), Z.uniform(.66, .84), .2, winkel=30); zyl(G(V(x, 0, 0)), .34)
    p = V(-4.9, -1.9, 0); B.teil(quader(p + UP * .12, (1.1, .8, .62), rot(UP, .3)), .7, .2, fase=.07); B.teil(rohr([p + UP * z for z in (.41, .44)], [(.4, .26)] * 2, 20, seite=(cos(.3), sin(.3), 0)), .2, .2); R.viel([p + rot(UP, .3) @ V(cos(w) * .37, sin(w) * .24, .447) for w in np.linspace(0, TAU, 17)[:-1]], .8, WASSER, .05, [1.] * 16, UP); zyl(p, .62)      # Waschbecken
    for x, y, r in ((9.4, .7, .6), (11.6, .9, .9), (12., 4.4, 1.), (-9.6, 8.8, .7), (-10.4, -4.6, .8), (-9.6, -6.6, .6), (9.8, -7., .8), (4.6, 10.6, .5), (-13.4, -4.6, 1.1), (13., -3.4, 1.), (6.4, 3.3, .26), (-6.2, -5.2, .3)): fels(B, V(x, y, h(x, y) if h(x, y) > 0 else -.1), r, Z.uniform(.5, .68)); zyl((x, y), r * .92)
    seil_(B, [V(-13.4, -4.6, .9) + V(cos(w) * 1.05, sin(w) * .95, 0) for w in np.linspace(0, TAU, 9)], .06, .84, 5)
    for x, y, n, s in ((-10.6, 9.6, 9, .7), (12.6, 8.4, 9, .7), (-13.2, 9.6, 7, .5)):
        for _ in range(n): bambus(B, L, V(x + Z.normal(0, s), y + Z.normal(0, s), -.1), Z.uniform(3., 5.), Z.uniform(.03, .18), Z.uniform(0, TAU))
    for x, y, n in ((-10.2, 6.6, 26), (-10., -5.8, 36), (9.4, -7.4, 36), (-5., 10.2, 24), (5.4, 10.4, 26), (-5., -10., 26), (6., -10.4, 26), (11.4, -1.6, 22), (-9.8, -1.6, 16)): schilf(L, V(x, y, -.1), n, 1.15 if y > 0 else .75, .5)
    for _ in range(420):
        x, y = ring(5, 14)
        if h(x, y) > WZ and frei((x, y), 0): gras(L, V(x, y, h(x, y)), Z.integers(6, 13), Z.uniform(.14, .42), Z.uniform(.1, .4))
    wasserpflanzen(L, WZ, 120, 4., 12.5, lambda x, y: zd(x, y) > .25 and h(x, y) < 0 and flecken(x, y, 5.) < .35, .3); schnur(B, V(-7.2, 9.5, 2.9), V(-3.7, 10.2, 2.9), 3, .3)
    for _ in range(90): x, y = ring(1.5, 12); blatt(L, V(x, y, WZ + .05), Z.uniform(0, TAU), Z.uniform(.09, .18), Z.choice([.3, .6, .9]), 0, .08)
    wasser(B, WZ, lambda x, y: float(np.clip(.52 + .2 * flecken(x, y, 1.) + (h(x, y) + .2) * 1.8 - .3 * glatt(9, 16, math.hypot(x, y)), 0, 1))); fertig(B, R, L, "schrein", "schrein_laub")

def saeule(B, p, h, r=.27, bruch_=False, neig=(0, 0)):
    k = V(*neig, 1); B.teil(rohr([p - UP * .4, p + UP * .16, p + UP * .2], [r * 1.75, r * 1.7, r * 1.45], 20), .62, .2, winkel=25); B.teil(rohr([p + k * z for z in np.linspace(.1, h, 6)], np.linspace(r * 1.04, r * .94, 6), 18), .3, .35)
    for z in (.5, h * .62): B.teil(rohr([p + k * (z - .06), p + k * (z + .06)], [r * 1.1] * 2, 18), .2, .2)
    if bruch_:
        for i in range(7): w = TAU * i / 7 + .2; q = p + k * (h - .05) + V(cos(w), sin(w), 0) * r * .6; B.teil(rohr([q, q + k * Z.uniform(.12, .4), q + k * Z.uniform(.42, .6)], [r * .36, r * .22, .008], 6), Z.uniform(.42, .7), .35, winkel=25)
    zyl(p, r * 1.7)
def balken_(B, a, b, d=.26, ton=.28): a, b = V(*a), V(*b); x = (b - a) / np.linalg.norm(b - a); y = np.cross(UP, x); y /= np.linalg.norm(y); B.teil(quader((a + b) / 2, (np.linalg.norm(b - a), d * .8, d), np.stack([x, y, np.cross(x, y)], 1)), ton, .35, fase=.02)
def kette_(B, a, b, r=.07):
    a, b = V(*a), V(*b); l = np.linalg.norm(b - a); n = int(l / (r * 2.3)); d = (b - a) / l; s = np.cross(d, V(.3, 1, .1)); s /= np.linalg.norm(s); t = np.cross(d, s)
    for i in range(n): q = s if i % 2 else t; m = a + d * (i + .5) * l / n; B.teil(rohr([m + d * cos(w) * r * 1.55 + q * sin(w) * r for w in np.linspace(0, TAU, 11)], [r * .28] * 11, 5), .24, .2)
def glockenhof():
    """Bell Hall: runder, ueberfluteter Tempelhof, Balkengeruest mit der letzten Glocke, zerbrochene Glocken am Rand"""
    anfang(113); B, R, L = Bau(), Roh(), Roh(); WZ = .022; h = huegel(((0, 26, 9, .8), (-24, 6, 7, .8), (24, 6, 7, .8), (-10.8, -6.4, 2., .3), (11., -6., 2., .3)), -.2); grund(B, h, .82)
    ringplatten(R, .05, .8, .8, .066, .98); r = .8
    for br, ton, hh, seg in ((.24, .55, .058, .7), (.95, .86, .055, 1.05), (1., .8, .055, 1.2), (.26, .52, .06, .8), (1.02, .88, .055, 1.35), (1.05, .8, .054, 1.45), (.28, .52, .06, .9), (1.1, .86, .052, 1.55), (1.1, .78, .05, 1.6), (1.15, .82, .05, 1.7), (1.2, .78, .046, 1.8)): ringplatten(R, r, r + br, seg, hh, ton, weg=lambda x, y: flecken(x, y, 7.) < -1.75 + .185 * math.hypot(x, y) or Z.random() < .015); r += br
    # Umlaufende Saeulen, oben durch Balken verbunden, im Sueden nur Stuempfe
    S = {}
    for g in range(-30, 211, 20):
        w = rad(g); p = V(cos(w) * 11.1, sin(w) * 11.1, 0)
        if 62 < g < 118: continue
        hoch = {-30: .9, -10: 2.3, 10: 4.2, 30: 4.2, 50: 4.2, 130: 4.2, 150: 4.2, 170: 3., 190: 1.7, 210: .8}.get(g, 4.2); S[g] = (p, hoch); saeule(B, p, hoch, .27, hoch < 4, (Z.normal(0, .02), Z.normal(0, .02)))
    for g in (230, 250, 290, 310): w = rad(g); saeule(B, V(cos(w) * 11., sin(w) * 11., 0), Z.uniform(.35, .7), .26, True)
    for a, b in ((10, 30), (30, 50), (130, 150)):
        for z in (4.05, 3.3): pa, pb = S[a][0], S[b][0]; d = (pb - pa) / np.linalg.norm(pb - pa) * .5; balken_(B, pa - d + UP * z, pb + d + UP * z, .3 if z > 4 else .2)
    for a, b in (((-10.9, 1.9, 2.9), (-9.4, 5.8, .1)), ((-12.2, -1.6, .1), (-8.9, -5.4, .16)), ((10.6, -2.2, 2.2), (9.5, -6.2, .08)), ((12.6, .4, .1), (9.9, 1.6, .5))): balken_(B, a, b, .28)
    # Glockengeruest im Norden
    for x in (-3.7, 3.7):
        for y in (9.9, 13.1): p = V(x, y, 0); saeule(B, p, 5., .33, False, (-x * .022, 0))
        balken_(B, (x * .93, 9.3, 3.7), (x * .93, 13.7, 3.7), .3); balken_(B, (x, 9.9, .9), (x * .99, 13.1, .9), .22)
    for y in (9.9, 13.1): balken_(B, (-4.5, y, 4.75), (4.5, y, 4.75), .36); balken_(B, (-4.1, y, 3.3), (4.1, y, 3.3), .24)
    balken_(B, (-4.2, 11.5, 4.95), (4.2, 11.5, 4.95), .46); bronze(Lage(B, R, L, V(.1, 11.5, .75), kippen(.3, .05, .06)), 1.55, None, 44, .4); [kette_(B, (x, 11.5, 3.35), (x * .4, 11.5, 4.8), .09) for x in (-.2, .3)]; [zyl((x, 9.9), .56) for x in (-3.7, 3.7)]
    for s in (1, -1): seil_(B, [(s * 3.6, 9.75, 3.2), (s * 2., 9.6, 2.55), (0, 9.55, 3.)], .06, .8)
    LZ = Lage(B, L, L, V(0, 0, 0)); [LZ.viel([V(x - .1 + o, 9.5 - .01 * i, 2.66 + .1 * abs(x) - .2 * i), V(x + .1 + o, 9.5 - .01 * i, 2.66 + .1 * abs(x) - .2 * i), V(x + .1 + o, 9.49 - .01 * i, 2.46 + .1 * abs(x) - .2 * i), V(x - .1 + o, 9.49 - .01 * i, 2.46 + .1 * abs(x) - .2 * i)], .97, 0, .5, [i * .25, i * .25, i * .25 + .25, i * .25 + .25], V(0, -1, .2)) for x in (-2.4, -1.5, 1.5, 2.4) for i, o in enumerate((0, .07, 0, .07))]
    # Zerbrochene Glocken am Rand
    zack = lambda w0, br, z1: (lambda w, z: None if abs((w - w0 + pi) % TAU - pi) < br * (1 - z / z1) + .1 * sin(z * 17 + w * 3) and z < z1 else 1.)
    bronze(Lage(B, R, L, V(-9.3, 3.3, -.32), kippen(.4, .2, .3)), 1.12, zack(5., 1.1, 1.25), 44); zyl((-9.3, 3.3), .95)
    G = Lage(B, R, L, V(8.7, -4.6, .5), kippen(.7, 1.42, 0)); bronze(G, 1.0, zack(1.2, .9, .9), 44, .46); zyl((8.7, -4.6), .85); zyl(G(V(0, 0, .9)), .75); bronze(Lage(B, R, L, V(9.4, 3.3, -.85), kippen(1., -.14, .1)), 1.05, None, 40, .38); zyl((9.4, 3.3), .8); bronze(Lage(B, R, L, V(-8.6, -5.2, .24), kippen(2.2, 1.7, 0)), .55, zack(3., .8, .5), 32, .5); zyl((-8.6, -5.2), .5)
    for x, y, s in ((-7.7, 4.6, .34), (-8.1, 1.7, .4), (8.2, -2.7, .42), (7.4, -5.6, .3), (-7.9, -4., .26), (8.7, 1.9, .3)):      # Scherben
        w0 = Z.uniform(0, TAU); P = platte([[V(cos(w) * .66, sin(w) * .66, z) for w in np.linspace(w0, w0 + s * 1.5, 5)] for z in np.linspace(0, s * 1.4, 4)], .06); q = np.mean(P[0], 0); M = rot((sin(w0), -cos(w0), 0), 1.35); B.teil(((P[0] - q) @ M.T + V(x, y, .06), P[1]), .44, .2, kante=.3)
    for g in (30, 50, 130, 150):      # kleine Glocken an den Balken
        p, hh = S[g]; q = p * .985; bronze(Lage(B, R, L, V(q[0] + .7 * (1 if g > 90 else -1), q[1] - .75, 2.35), kippen(1.)), .26, None, 16, .5); B.teil(rohr([V(q[0] + .7 * (1 if g > 90 else -1), q[1] - .75, 2.8), V(q[0] + .5 * (1 if g > 90 else -1), q[1] - .1, 4.)], [.014] * 2, 5), .2, 0)
    for g, o in ((-10, (8.6, .3)), (170, (-9., -1.2)), (30, (7.9, 5.)), (150, (-7.4, 5.5))): p, hh = S[g]; seil_(B, [p + UP * hh * .7, (p * .5 + V(*o, 0) * .5) + UP * hh * .18, V(*o, .05), V(o[0] * .93, o[1] - .6, .05)], .05, .78)
    for x, y in ((-6.6, 7.9), (6.8, 7.8), (-9.4, .4), (9.5, -.4), (-6.2, -7.6), (6.3, -7.7)): feuerkorb(B, L, V(x, y, 0))
    for x in (-2.95, 2.95): laterne(B, V(x * .93, 9.2, -.1), 1., .03 * x)
    for x, y, n in ((-11.6, 5.4, 26), (11.8, 5.2, 26), (-10.8, -6.6, 30), (10.8, -6.6, 30), (-6, 12, 30), (6.2, 12.2, 30), (0, -11.8, 24)): schilf(L, V(x, y, -.1), n, 1.2 if y > 0 else .7, .6)
    wasserpflanzen(L, WZ, 60, 8.4, 14, lambda x, y: h(x, y) < 0, .1); wasser(B, WZ, lambda x, y: float(np.clip(.4 + .2 * flecken(x, y, 1.) + (h(x, y) + .2) * 1.8 - .25 * glatt(9, 15, math.hypot(x, y)), 0, 1))); fertig(B, R, L, "glocke", "glocke_laub")

def rolle(B, a, b, r=.07, ton=.93, band=True):
    a, b = V(*a), V(*b); d = (b - a) / np.linalg.norm(b - a); B.teil(rohr([a, b], [r, r], 12), ton, .3); B.teil(rohr([a - d * .05, a + d * .001], [r * .5] * 2, 8), .2, .35); B.teil(rohr([b - d * .001, b + d * .05], [r * .5] * 2, 8), .2, .35)
    if band: m = (a + b) / 2; B.teil(rohr([m - d * .02, m + d * .02], [r * 1.05] * 2, 12), .25, .3)
def pinsel_(G, p, l, r, ton=.6, M=None):
    M = np.eye(3) if M is None else M; q = lambda z: V(*p) + M @ V(0, 0, z); G.teil(rohr([q(0), q(l * .7)], [r, r], 10), ton, .3); G.teil(rohr([q(-.02), q(.06)], [r * 1.35] * 2, 10), .2, .2); G.teil(rohr([q(-l * z) for z in (0, .06, .14, .22, .3)], [r * 1.2, r * 1.75, r * 1.7, r * 1.0, .003], 12), .93, .7, winkel=60); G.teil(rohr([q(-l * z) for z in (.15, .2, .25, .301)], [r * 1.72, r * 1.3, r * .7, .004], 12), .06, .7, winkel=60); G.teil(rohr([q(l * .7), q(l * .7 + .05)], [r * .5, r * .3], 6), .2, 0)
@als("ton", 1, lambda B, p, r=.2, *_: r, lambda B, p, r=.2, *_: r * 1.7)
def topf(B, p, r=.2, ton=.4, offen_=True):
    B.teil(rohr([p + UP * r * z for z in (0, .1, .7, 1.3, 1.6, 1.72)], [r * .6, r * .7, r, r * .82, r * .5, r * .58], 18), ton, .2, winkel=30); B.teil(rohr([p + UP * r * 1.70, p + UP * r * 1.735], [r * .45] * 2, 14), .05, 0) if offen_ else B.teil(rohr([p + UP * r * 1.7, p + UP * r * 1.9], [r * .62, r * .3], 14), .85, .3); zyl(p, r)
@als("holz", 3, lambda B, R, L, p, w, *_: w * .42, lambda B, R, L, p, w, h, *_: h)
def regal(B, R, L, p, w, h, dreh, faecher=4):
    G = Lage(B, R, L, p, kippen(dreh))
    for x in np.linspace(-w / 2, w / 2, max(2, int(w / 1.3) + 1)): G.teil(quader(V(x, 0, h / 2), (.07, .5, h)), .24, .35)
    for i in range(faecher + 1):
        z = .12 + (h - .16) * i / faecher; G.teil(quader(V(0, 0, z), (w + .1, .54, .05)), .3, .35)
        if i == faecher: continue
        x = -w / 2 + .14; hh = (h - .16) / faecher
        while x < w / 2 - .14:
            k = Z.random()
            if k < .62: r = Z.uniform(.05, .075); [G.teil(rohr([V(x + (j % 3) * r * 2.1 + (r if j > 2 else 0), -.27 + Z.normal(0, .02), z + .03 + r + (r * 1.75 if j > 2 else 0)), V(x + (j % 3) * r * 2.1 + (r if j > 2 else 0), .22, z + .03 + r + (r * 1.75 if j > 2 else 0))], [r, r], 9), Z.uniform(.8, .97), .3) for j in range(Z.integers(3, 6))]; x += r * 7
            elif k < .8: r = Z.uniform(.09, .13); G.teil(rohr([V(x + r, -.05, z + .025 + r * q) for q in (0, .1, .9, 1.4, 1.5)], [r * .6, r * .7, r, r * .6, r * .66], 12), Z.uniform(.25, .6), .2, winkel=30); x += r * 2.3
            elif k < .93: b = Z.uniform(.24, .34); [G.teil(quader(V(x + b / 2, -.03, z + .05 + .045 * j), (b, .34, .04), rot(UP, Z.normal(0, .05))), Z.choice([.9, .3, .55]), .3) for j in range(Z.integers(2, 5))]; x += b + .05
            else: x += .25
    d = G(V(1, 0, 0)) - G(V(0, 0, 0)); [zyl(G.p + d * t, .35) for t in np.arange(-w / 2 + .2, w / 2, .5)]
@als("papier", 1, .24, lambda B, p, h=1.05: h)
def andon(B, p, h=1.05):
    """Stehlaterne aus Papier"""
    B.teil(quader(p + UP * .05, (.46, .46, .1)), .2, .35, fase=.012); B.teil(quader(p + UP * (.12 + (h - .2) / 2), (.33, .33, h - .24)), .84, .95); licht(p, h * .75, .95)
    for x in (-1, 1):
        for y in (-1, 1): B.teil(quader(p + V(x * .18, y * .18, h / 2), (.035, .035, h)), .16, .35)
    for z in (.14, h * .5, h - .02): [B.teil(quader(p + V(x * .18, y * .18, z), (.03 if x else .38, .03 if y else .38, .03)), .16, .35) for x, y in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    zyl(p, .3)
@als("papier", 2, lambda B, R, p, d, n=4, b=.95, *_: n * b * .42, lambda B, R, p, d, n=4, b=.95, h=1.75, *_: h)
def stellwand(B, R, p, dreh, n=4, b=.95, h=1.75):
    G = Lage(B, R, R, p, kippen(dreh))
    for i in range(n):
        s = 1 if i % 2 else -1; w = s * .32; M = rot(UP, w); m = V((i - (n - 1) / 2) * b * cos(.32), 0, h / 2 + .03); G.teil(quader(m, (b, .04, h), M), .93, .3, kante=.3)
        for q in (-1, 1): G.teil(quader(m + M @ V(q * b / 2, 0, 0), (.045, .06, h + .04), M), .14, .35); G.teil(quader(m + UP * q * h / 2, (b, .06, .045), M), .14, .35)
        f = lambda x, z: m + M @ V(x, -.026, z)      # ein Tuschezug laeuft ueber alle Felder
        for k in range(3):
            y0 = lambda x: -.3 + .22 * k + .26 * sin((x + i * b) * 1.7 + k * 1.3) - .1 * k; X = np.linspace(-b / 2 + .04, b / 2 - .04, 7)
            for u, v in zip(X[:-1], X[1:]): d0, d1 = .03 + .11 * abs(sin(u * 2 + i + k)), .03 + .11 * abs(sin(v * 2 + i + k)); G.viel([f(u, y0(u) - d0), f(v, y0(v) - d1), f(v, y0(v) + d1 * .5), f(u, y0(u) + d0 * .5)], (.12, .4, .66)[k], 0, .3, None, M @ V(0, -1, 0))
        zyl(G(V(m[0], 0, 0)), .5)
def fleck(R, m, r, ton=.05, z=.012, zacken=11, arme=5):
    w0 = Z.uniform(0, TAU); n = 48; ph = Z.uniform(0, TAU, 3); f = lambda w: r * (1 + .13 * sin(3 * w + ph[0]) + .09 * sin(5 * w + ph[1]) + .06 * sin(zacken * w + ph[2])); P = [V(m[0] + cos(w) * f(w), m[1] + sin(w) * f(w) * .8, z) for w in np.linspace(0, TAU, n + 1)[:-1]]; c = V(m[0], m[1], z)
    for i in range(n): R.viel([c, P[i], P[(i + 1) % n]], ton, 0, .5, None, UP)
    for i in range(arme):
        w = Z.uniform(0, TAU); l = r * Z.uniform(1.25, 1.9); q = V(m[0] + cos(w) * l, m[1] + sin(w) * l * .8, z); s = r * Z.uniform(.05, .13); R.viel([q + V(cos(a) * s, sin(a) * s, 0) for a in np.linspace(0, TAU, 10)[:-1]], ton, 0, .5, None, UP)
def staender_(G, b=1.5):
    """Waffenstaender: zwei Gabeln auf einem Fuss, hinten eine dunkle Stoffbahn"""
    G.teil(quader(V(0, 0, .11), (b + .5, .62, .22)), .2, .35, fase=.03); G.teil(quader(V(0, 0, .24), (b + .3, .46, .05)), .62, .2, fase=.01)
    for s in (1, -1): G.teil(rohr([V(s * b * .36, .02, .2), V(s * b * .36, .02, 1.1)], [.05, .04], 9), .22, .35); [G.teil(rohr([V(s * b * .36, .02, 1.06), V(s * b * .36, q * .13, 1.24)], [.035, .025], 7), .22, .35) for q in (1, -1)]
def sockel_(G, r=.95, h=.5):
    G.teil(rohr([V(0, 0, z) for z in (0, .1, .12, h - .1, h - .08, h)], [r * 1.12, r * 1.12, r * .96, r * .92, r * 1.04, r * 1.04], 8), .66, .2, winkel=20); G.teil(rohr([V(0, 0, h), V(0, 0, h + .015)], [r * .84] * 2, 24), .2, .1)
WAFFEN_X = [-14.2, -16.25, -18.3, -20.35, -22.4, -24.45, -26.5]
STATUEN = [(14.6, 7.6, 0), (17.6, 7.6, 0), (20.6, 7.6, 0), (23.6, 7.6, 0), (26.6, 6.6, 0), (26.6, 3., 0), (26.6, -.6, 0), (26.6, -4.2, 0)]
def _matten(R, x0, y0, n, m, d=1.9):
    for i in range(n):
        for j in range(m):
            q0 = V(x0 + (i + .5) * d, y0 + (j + .5) * d, 0); quer = (i + j) % 2 == 0
            for k in (-.475, .475):
                M = np.eye(3) if quer else rot(UP, pi / 2); o = q0 + (V(0, k, 0) if quer else V(k, 0, 0)); t = Z.uniform(.8, .9); kk = Z.random(); brett(R, o + UP * .012, (1.885, .935, .05), t, M, .3, .008, kk); [R.viel([M @ V(a, s * .445, .0385) + o for a in ()] or [M @ V(-.94, s * .465 - .02, .0385) + o, M @ V(.94, s * .465 - .02, .0385) + o, M @ V(.94, s * .465 + .0, .0385) + o, M @ V(-.94, s * .465 + .0, .0385) + o], .2, .3, (kk + .4) % 1, None, UP) for s in (1, -1)]
def _fluegel(B, R, L, FW, NO):
    """Westen: die Waffenkammer mit Uebungsmatte. Osten: die Halle der Meister mit Sockeln und Aktenwand"""
    for x in WAFFEN_X: staender_(Lage(B, R, L, (x, 7.9, 0)), 1.35); [zyl((x + q, 7.9), .5) for q in (-.55, 0, .55)]
    _matten(R, -25.4, -5.2, 6, 4)
    for x in (-14.2, -19.2, -24.2): balken_(B, (x, NO, 4.3), (x, NO - 1.5, 4.3), .24)
    for i, (x, t) in enumerate(((-12.7, .22), (-15.4, .95), (-17.9, .22), (-20.4, .95), (-22.9, .22), (-25.4, .95), (-28., .22))): tuch(L, V(x, NO - .32, 3.6), .7, 2.1, t, .3, V(1, 0, 0), .05)
    G = Lage(B, R, L, (-27.9, 1.2, 0), kippen(pi / 2))      # Speere und Uebungsstoecke an der Westwand
    for z in (.5, 1.7): G.teil(quader(V(0, .1, z), (4., .09, .1)), .22, .35, fase=.01)
    for i in range(9): x = -1.8 + .45 * i; l = Z.uniform(2.3, 3.1); G.teil(rohr([V(x, 0, .05), V(x + .05, .12, l)], [.034, .03], 7), Z.uniform(.3, .7), .35); (G.teil(rohr([V(x + .05, .12, l), V(x + .055, .13, l + .14), V(x + .06, .14, l + .42)], [.03, .055, .003], 6), .86, .6) if i % 2 else None)
    [zyl((-27.9, 1.2 + q), .45) for q in np.arange(-1.9, 2, .6)]
    for x, y in ((-26.9, -4.6), (-26.2, -5.6), (-27.3, -5.9)): fass(B, V(x, y, 0))
    for x, y, d in STATUEN: sockel_(Lage(B, R, L, (x, y, 0))); zyl((x, y), 1.05)
    for a, b in ((13., 6.1), (16.1, 6.1), (19.1, 6.1), (22.1, 6.1), (25.1, 5.)): B.teil(rohr([V(a, b, 0), V(a, b, .9)], [.05, .035], 8), .24, .35); B.teil(kugel(V(a, b, .95), (.075, .075, .075), 10, 7), .75, .2)
    for a, b in (((13., 6.1), (16.1, 6.1)), ((16.1, 6.1), (19.1, 6.1)), ((19.1, 6.1), (22.1, 6.1)), ((22.1, 6.1), (25.1, 5.))): a, b = V(*a, .88), V(*b, .88); B.teil(rohr([a + (b - a) * t - UP * .2 * 4 * t * (1 - t) for t in np.linspace(0, 1, 11)], [.028] * 11, 7), .2, .35)      # Kordel vor den Sockeln
    bahn = lambda x0, x1, y0, y1: R.viel([V(x0, y0, .006), V(x1, y0, .006), V(x1, y1, .006), V(x0, y1, .006)], .2, .3, .4, None, UP); bahn(11.6, 25., -1.5, 1.5); [R.viel([V(11.6, y - .03, .01), V(25., y - .03, .01), V(25., y + .03, .01), V(11.6, y + .03, .01)], .86, .3, .4, None, UP) for y in (-1.3, 1.3)]
    regal(B, R, L, V(14.2, -5.9, 0), 2.6, 1.5, pi); regal(B, R, L, V(18.1, -5.9, 0), 2.6, 1.5, pi)
    G = Lage(B, R, L, (23., -5.4, 0)); G.teil(quader(V(0, 0, .46), (2.6, 1., .09)), .26, .35, fase=.02); [G.teil(quader(V(x, y, .22), (.1, .1, .44)), .22, .35) for x in (-1.1, 1.1) for y in (-.38, .38)]; [brett(G, V(-.6 + .55 * i, .02, .515), (.44, .62, .02), (.96, .88, .93)[i], rot(UP, .1 * (i - 1)), .3, .004) for i in range(3)]; [zyl((23 + q, -5.4), .55) for q in (-.9, 0, .9)]
def _rand(B, R, L):
    """The Edge of the Page: suedlich des Gartens hat der Maler aufgehoert. Weisses Papier, ein Riesenpinsel liegt noch da, Sonne und Berge malt das Spiel"""
    X = np.linspace(-46, 46, 93); riss = lambda x: -28.1 + .5 * sin(x * .9) + .28 * sin(x * 2.7 + 1) + .16 * sin(x * 6.1) + Z.normal(0, .07); Y = [riss(x) for x in X]
    for i in range(92): R.viel([V(X[i], -66, -.06), V(X[i + 1], -66, -.06), V(X[i + 1], Y[i + 1], -.06), V(X[i], Y[i], -.06)], .98, 0., .3, None, UP); R.viel([V(X[i], Y[i], -.06), V(X[i + 1], Y[i + 1], -.06), V(X[i + 1], Y[i + 1] + .3, -.1), V(X[i], Y[i] + .3, -.1)], .8, .2, .7, None, UP)      # abgerissene Kante
    for _ in range(26):      # Fetzen im Gras davor
        x, y = Z.uniform(-17, 17), Z.uniform(-28.2, -25.8); w, g = Z.uniform(0, TAU), Z.uniform(.1, .32); R.viel([V(x + cos(w + a) * g * Z.uniform(.6, 1.2), y + sin(w + a) * g * Z.uniform(.5, 1.), -.09) for a in (0, 1.3, 2.6, 3.9, 5.2)], .97, .2, .5, None, UP)
    # Der Rand des Bogens: an drei Seiten rollt sich das Papier auf. Da hoert Atelier.FLAECHE auf
    def wulst(a, b, r):
        a, b = V(*a), V(*b); d = (b - a) / np.linalg.norm(b - a); P = np.linspace(0, 1, 15); B.teil(rohr([a + (b - a) * t + UP * (r + .02 * sin(t * 17)) for t in P], [r * (1 + .05 * sin(t * 11 + a[0])) for t in P], 22, seite=(0, 1, 0) if abs(d[0]) > .5 else (1, 0, 0)), .97, .25, winkel=50)
        for q, s in ((a, -1), (b, 1)):      # an den Enden sieht man die Windungen
            for k, c in ((.8, .2), (.72, .95), (.5, .2), (.42, .95), (.2, .15)): B.teil(rohr([q + UP * r + d * s * .01, q + UP * r + d * s * (.03 + .02 * (1 - k))], [r * k] * 2, 18), c, .2)
    for s in (1, -1): wulst((s * 16.3, -29.2, -.06), (s * 16.3, -43.2, -.06), .42)
    wulst((-15.7, -43.5, -.06), (15.7, -43.5, -.06), .46)
    # Der Pinsel: Spitze auf dem Papier, der Stiel lehnt an seinem Halter
    a, b = V(6.1, -33.4, .1), V(15.6, -29.9, 4.4); d = (b - a) / np.linalg.norm(b - a); q = lambda t: a + d * t; l = np.linalg.norm(b - a)
    haar = lambda w, v: 1 + .05 * abs(sin(9 * w + 2 * v)) + .03 * sin(23 * w)
    B.teil(rohr([q(t) for t in (-.5, -.1, .35, .9, 1.5, 2.1)], [.03, .26, .5, .62, .58, .44], 30, mod=haar), .07, .5, kante=.9, winkel=40); B.teil(rohr([q(t) for t in (1.75, 2.1, 2.5)], [.56, .5, .44], 30, mod=haar), .9, .6, winkel=40)
    B.teil(rohr([q(2.35), q(2.5), q(3.1), q(3.2)], [.46, .52, .5, .4], 26), .2, .2, winkel=30); B.teil(rohr([q(3.1), q(l * .6), q(l)], [.36, .36, .33], 24), .55, .35, winkel=50); [B.teil(rohr([q(t), q(t + .12)], [.4, .4], 24), .16, .2) for t in (4.2, 4.5, l - .9)]; B.teil(rohr([q(l), q(l + .25), q(l + .5)], [.34, .4, .12], 20), .14, .2)
    c = q(l - 2.2); [B.teil(rohr([V(c[0] + s * .2, c[1] + s * 1.15, -.1), V(c[0] - s * .1, c[1] - s * .42, c[2] + .1)], [.13, .1], 10), .24, .35) for s in (1, -1)]; B.teil(kugel(V(c[0], c[1], c[2] - .42), (.16, .16, .16), 10, 7), .3, .3)
    for t in np.arange(.2, 3.4, .45): zyl(q(t), .5)
    for s in (1, -1): zyl((c[0] + s * .2, c[1] + s * 1.1), .4)
    # Teeplatz: niedrige Bank unter dem roten Schirm, Kessel ueber der Glut. Der Schirm selbst ist st_schirm, damit er rot sein kann
    G = Lage(B, R, L, (-10.2, -33.2, -.06), kippen(.2)); R.viel([G(V(x, y, .012)) for x, y in ((-2.5, -1.7), (2.5, -1.7), (2.5, 1.7), (-2.5, 1.7))], .24, .3, .4, None, UP); R.viel([G(V(x, y, .018)) for x, y in ((-2.35, -1.55), (2.35, -1.55), (2.35, 1.55), (-2.35, 1.55))], .5, .3, .6, None, UP)
    G.teil(quader(V(-.4, .45, .42), (2.6, 1., .1)), .2, .35, fase=.02); [G.teil(quader(V(x, y, .2), (.1, .1, .4)), .18, .35) for x in (-1.55, .75) for y in (.1, .8)]; G.teil(quader(V(-.4, .45, .485), (2.3, .9, .03)), .86, .5, fase=.01)
    G.teil(quader(V(1.7, .3, .18), (.9, .9, .36)), .2, .3, fase=.03); G.teil(quader(V(1.7, .3, .365), (.66, .66, .02)), .05, 0); G.teil(rohr([V(1.7, .3, z) for z in (.36, .42, .6, .74, .8)], [.14, .26, .3, .2, .1], 18), .1, .25, winkel=40); G.teil(rohr([V(1.7 + .24 * cos(w), .3, .78 + .26 * sin(w)) for w in np.linspace(0, pi, 11)], [.018] * 11, 6), .12, .2)
    for x in (-1.2, -.85): G.teil(rohr([V(x, .35, .5), V(x, .35, .53), V(x, .35, .64)], [.05, .08, .09], 14), .7, .2)
    for q0, r in (((-1.3, .45), .6), ((-.4, .45), .6), ((.5, .45), .6), ((1.7, .3), .6), ((-.5, 1.35), .2)): zyl(G(V(*q0, 0)), r)
    licht(G(V(1.7, .3, 0)), .7, .9)
    # Siegelschneider: Tisch mit Stempeln, dahinter ein Regal voller kleiner Steine
    G = Lage(B, R, L, (10.4, -38.6, -.06), kippen(-.25)); G.teil(quader(V(0, 0, .5), (2.4, .95, .1)), .24, .35, fase=.02); [G.teil(quader(V(x, y, .24), (.12, .12, .48)), .2, .35) for x in (-1., 1.) for y in (-.32, .32)]
    for i in range(7): x = -.95 + .3 * i; h = Z.uniform(.16, .34); G.teil(quader(V(x, .2, .55 + h / 2), (.14, .14, h)), Z.choice([.9, .66, .3, .78]), .15, fase=.015)
    G.teil(quader(V(.1, -.2, .56), (.8, .36, .02)), .95, .3, fase=.004); G.teil(rohr([V(-.75, -.2, .55), V(-.75, -.2, .6)], [.16, .17], 16), .16, .2)
    G.teil(quader(V(0, .95, .75), (2.6, .36, 1.5)), .2, .35, fase=.02); [G.teil(quader(V(-1.05 + .35 * i, .76, .3 + .42 * j), (.28, .06, .32)), .6 if (i + j) % 3 else .9, .3, fase=.02) for i in range(7) for j in range(3)]
    for q0, r in (((-.85, 0), .55), ((0, 0), .55), ((.85, 0), .55), ((-.9, .95), .5), ((0, .95), .5), ((.9, .95), .5)): zyl(G(V(*q0, 0)), r)
    andon(B, V(12.4, -38.9, -.05)); andon(B, V(-13.1, -34.6, -.05))
    # Wunschtafeln im Garten: Gestell mit Dach, daran haengen Holztaefelchen
    G = Lage(B, R, L, (7.4, -13.3, -.13))
    for x in (-1.5, 1.5): pfosten(G, (x, 0, 0), (x, 0, 2.1), .1, .24)
    for z in (.75, 1.25, 1.75): G.teil(rohr([V(-1.5, 0, z), V(1.5, 0, z)], [.03, .03], 8), .2, .35)
    schindeln(Lage(B, R, R, (7.4, -13.3, -.13)), 3.5, .7, 2.1, .34, 3, .3, False)
    for z in (.75, 1.25, 1.75):
        for i in range(8):
            if Z.random() < .86: x = -1.3 + .37 * i + Z.normal(0, .02); brett(G, V(x, -.07, z - .2), (.3, .25, .03), Z.uniform(.66, .9), np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)], 1) @ rot(UP, Z.normal(0, .08)), .2, .005)
    [zyl((7.4 + x, -13.3), .42) for x in (-1.3, -.65, 0, .65, 1.3)]
def nurrot(B, R, name):
    """Gefaerbt wird nur, was mit wind in R liegt, die festen Teile behalten ihren Ton"""
    for c in B.L["col"]: c[:, 3] = 0.
    R.in_bau(B); B.schreib(name)
def rotes(R, vf, ton=.8):
    """Ein Koerper, der im Spiel gefaerbt wird (Wind 1 = Laubfarbe des Stoffes)"""
    vs = np.asarray(vf[0], float); m = vs.mean(0)
    for f in vf[1]:
        P = [vs[i] for i in f]; n = np.cross(P[1] - P[0], P[2] - P[0]); c = np.mean(P, 0)
        if np.linalg.norm(n) < 1e-9: continue
        if n @ (c - m) < 0: P, n = P[::-1], -n
        R.viel(P, ton, .2, .4, [1.] * len(P), n)
def _stationen(B, R, L):
    """Was an den Stationen steht, damit nirgends nur ein Siegel in der Luft haengt"""
    # The Arms Book: schraeges Pult mit aufgeschlagenem Buch am Eingang der Waffenkammer
    G = Lage(B, R, L, (-14.4, 4.3, 0), kippen(.0)); K = rot((1, 0, 0), .42); G.teil(quader(V(0, .05, .06), (1.1, .7, .12)), .2, .35, fase=.02); [G.teil(quader(V(x, .08, .5), (.1, .3, .9)), .24, .35, fase=.015) for x in (-.38, .38)]; G.teil(quader(V(0, 0, .98), (1.3, .86, .07), K), .22, .35, fase=.02); G.teil(quader(V(0, -.4, .86), (1.3, .05, .12), K), .2, .35)
    for s in (1, -1): G.teil(quader(V(s * .29, .01, 1.035), (.56, .68, .05), K @ rot((0, 1, 0), s * .05)), .97, .2, fase=.006); [G.viel([K @ V(s * .29 + u, v, 0) + V(0, .01, 1.066) for u, v in ((-.2, .24 - .1 * i), (.2 - .05 * (i % 3), .24 - .1 * i), (.2 - .05 * (i % 3), .265 - .1 * i), (-.2, .265 - .1 * i))], .25, 0, .5, None, K @ UP) for i in range(1 if s > 0 else 3, 6)]
    G.viel([K @ V(-.29 + x, .2 + y, 0) + V(0, .01, 1.067) for x, y in ((-.2, -.05), (.17, .03), (.2, .06), (-.2, -.01))], .05, 0, .5, None, K @ UP); zyl((-14.4, 4.3), .7)
    # The Dye Chest: offene Truhe, daneben ein Gestell, ueber dem die Schals haengen (der gefaerbte ist st_schal), und drei Farbtoepfe
    G = Lage(B, R, L, (8.9, -2.9, 0), kippen(-.75)); G.teil(quader(V(-.55, .1, .26), (1., .62, .52)), .3, .35, fase=.03); G.teil(quader(V(-.55, .1, .525), (.88, .5, .02)), .04, 0); G.teil(quader(V(-.55, .5, .75), (1., .08, .6), rot((1, 0, 0), -.3)), .32, .35, fase=.02); [G.teil(quader(V(-.55 + x, -.215, .28), (.07, .03, .5)), .12, .2) for x in (-.36, .36)]; G.teil(kugel(V(-.55, -.24, .36), (.05, .03, .06), 8, 6), .8, .2)
    [G.teil(rohr([V(x, .15, 0), V(x, .15, 1.5)], [.045, .04], 9), .22, .35) for x in (.25, 1.45)]; G.teil(rohr([V(.15, .15, 1.48), V(1.55, .15, 1.48)], [.035, .035], 9), .2, .35); [topf(B, G(V(x, -.45, 0)), .12, t) for x, t in ((.35, .5), (.68, .35), (1., .62))]
    for x, t in ((.5, .94), (1.22, .3)): G.teil(platte([[V(x + u, .15 + .045 * s, 1.5 - .8 * abs(v) if s else 1.5) for u in (-.12, 0, .12)] for v, s in ((1, -1), (.5, -1), (0, 0), (.45, 1), (.9, 1))], .015), t, .3, winkel=60)
    [zyl(G(V(q, .15, 0)), .48) for q in (-.75, -.2, .35, .9, 1.3)]
    # The Mirror: runder Bronzespiegel im Gestell
    G = Lage(B, R, L, (8.9, -7.7, 0), kippen(-.9)); G.teil(quader(V(0, .05, .07), (1.3, .6, .14)), .2, .35, fase=.03); [G.teil(rohr([V(s * .62, .05, .1), V(s * .66, .05, .9), V(s * .52, .05, 1.62)], [.06, .05, .05], 9), .2, .35) for s in (1, -1)]; G.teil(rohr([V(0, .02, 1.02), V(0, .09, 1.02)], [(.56, .56)] * 2, 40) if False else rohr([V(.0 + .54 * cos(w), .04, 1.02 + .54 * sin(w)) for w in np.linspace(0, TAU, 41)], [.06] * 41, 8), .3, .2)
    G.viel([V(cos(w) * .52, .02, 1.02 + sin(w) * .52) for w in np.linspace(0, TAU, 41)[:-1]], .97, 0, .9, None, V(0, -1, .3)); G.viel([V(-.34, .012, .86), V(-.2, .012, .74), V(.24, .012, 1.3), V(.1, .012, 1.42)], .72, 0, .9, None, V(0, -1, .3)); [zyl(G(V(q, .05, 0)), .42) for q in (-.4, 0, .4)]
    # The Wall of Deeds: stehende Tafel zwischen den Regalen, fuer jede Tat ein Plaettchen
    G = Lage(B, R, L, (16.15, -5.9, 0)); [G.teil(quader(V(x, 0, .85), (.1, .14, 1.7)), .2, .35, fase=.015) for x in (-.62, .62)]; G.teil(quader(V(0, .02, .95), (1.16, .07, 1.3)), .3, .35); schindeln(Lage(B, R, R, (16.15, -5.9, 0)), 1.6, .4, 1.7, .22, 2, .3, False)
    for i in range(5):
        for j in range(5): brett(G, V(-.44 + .22 * i, -.045, .46 + .235 * j), (.17, .17, .025), Z.choice([.92, .84, .7, .6]), np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)], 1), .2, .006); brett(G, V(-.44 + .22 * i, .09, .46 + .235 * j), (.17, .17, .025), Z.choice([.92, .84, .7, .6]), np.stack([V(-1, 0, 0), V(0, 0, 1), V(0, 1, 0)], 1), .2, .006)
    zyl((16.15, -5.9), .6)
    # The Empty Court: Strohseil im Kreis, vier Pfosten
    o = V(15.4, -19.2, -.1); B.teil(rohr([o + V(cos(w) * 2., sin(w) * 1.7, .05 + .012 * sin(40 * w)) for w in np.linspace(0, TAU, 97)], [.085 + .018 * (i % 2) for i in range(97)], 8), .72, .8, winkel=60)
    for w in (.8, 2.34, 3.95, 5.48): p = o + V(cos(w) * 2.25, sin(w) * 1.95, 0); B.teil(rohr([p, p + UP * .95], [.07, .06], 10), .24, .35); B.teil(rohr([p + UP * .68, p + UP * .86], [.09, .09], 10), .95, .3); zyl(p, .15)
    zyl((12.9, -20.9), .6); [zyl((6.4 + q, 8.2), .55) for q in (-.25, .25)]
    # Die Galerie: langer Tisch in der Halle der Meister, zwei Reihen mit je acht Rahmen. Gefundene Bilder legt das Spiel hinein
    o = V(18.4, 0, 0); G = Lage(B, R, L, o); G.teil(quader(V(0, 0, .56), (9.7, 1.75, .1)), .22, .35, fase=.03); [G.teil(quader(V(x, y, .27), (.16, .16, .54)), .2, .35, fase=.02) for x in (-4.5, -1.5, 1.5, 4.5) for y in (-.66, .66)]; G.teil(quader(V(0, 0, .16), (9.2, .1, .08)), .2, .35)
    for i in range(8):
        for j in range(2): x, y = -4.13 + 1.18 * i, .41 - .8 * j; G.teil(quader(V(x, y, .625), (1.12, .68, .035)), .14, .2, fase=.01); G.teil(quader(V(x, y, .644), (1.02, .58, .004)), .93, 0)
    [zyl((18.4 + q, 0), .9) for q in np.arange(-4.2, 4.3, .7)]
    # Becken der heissen Quelle auf dem weissen Papier, das Wasser ist st_quelle
    o = V(-9.5, -40.4, -.06); B.teil(rohr([o + V(0, 0, .01), o + V(0, 0, .02)], [(1.95, 1.3)] * 2, 40), .5, .2)
    for i in range(17): w = TAU * i / 17; r = Z.uniform(.26, .42); p = o + V(cos(w) * 2.15, sin(w) * 1.48, .1); fels(B, p, r, Z.uniform(.45, .68), .8)
    for q in np.linspace(0, TAU, 15)[:-1]: zyl(o + V(cos(q) * 1.9, sin(q) * 1.25, 0), .5)
    zyl(o, 1.1); G = Lage(B, R, L, o + V(-2.9, .5, 0)); [G.teil(rohr([V(0, 0, 0), V(0, 0, 1.3)], [.05, .045], 9), .6, .35), G.teil(rohr([V(-.1, 0, 1.2), V(1.1, -.25, .95)], [.06, .055], 9), .62, .35)]; zyl(o + V(-2.9, .5, 0), .2)
def st_plan():
    """Entwurf auf einer Staffelei: steht, wo ein Ausbau noch fehlt"""
    anfang(271); B, R = Bau(), Roh(); G = Lage(B, R, R, (0, 0, 0)); K = rot((1, 0, 0), -.3); [G.teil(rohr([V(s * .42, -.18, 0), V(s * .12, .12, 1.5)], [.035, .03], 8), .3, .35) for s in (1, -1)]; G.teil(rohr([V(0, .5, 0), V(0, .12, 1.45)], [.035, .03], 8), .3, .35)
    brett(G, V(0, -.06, .92), (.98, .74, .03), .36, K @ rot((1, 0, 0), pi / 2), .3, .01); q = lambda x, z, d=.03: V(0, -.06, .92) + K @ V(x, -d, z); G.viel([q(-.43, -.31), q(.43, -.31), q(.43, .31), q(-.43, .31)], .97, 0, .5, None, K @ V(0, -1, 0))
    for P in (((-.3, -.2), (-.3, .1), (0, .22), (.3, .1), (.3, -.2), (-.3, -.2)), ((-.3, .1), (.3, .1)), ((-.1, -.2), (-.1, 0), (.1, 0), (.1, -.2))):
        for a, b in zip(P[:-1], P[1:]): d = np.array(b) - np.array(a); n = np.array((-d[1], d[0])) / np.linalg.norm(d) * .012; G.viel([q(*(a - n), .036), q(*(b - n), .036), q(*(b + n), .036), q(*(a + n), .036)], .12, 0, .5, None, K @ V(0, -1, 0))
    R.in_bau(B); B.schreib("st_plan")
def st_schal():
    anfang(239); B, R = Bau(), Roh(); G = Lage(B, R, R, (0, 0, 0), kippen(-.75)); n = 10
    for s, l in ((-1, .95), (1, .7)):
        for k in range(n):
            a, b = k / n, (k + 1) / n; f = lambda u, t: G(V(.86 + u * (.13 + .03 * t), .15 + s * (.05 + .05 * t) + .02 * sin(5 * t + 9 * u), 1.525 - l * t)); R.viel([f(-1, a), f(1, a), f(1, b), f(-1, b)], .95, .3, .4, [1.] * 4, G.M @ V(0, s, .25))
    nurrot(B, R, "st_schal")
def st_eid():
    """The Oath Scroll: niedriger Altar, darueber haengt die Schwurrolle mit roten Siegeln, zwei Kerzen"""
    anfang(241); B, R = Bau(), Roh(); G = Lage(B, R, R, (0, 0, 0), kippen(-1.35)); G.teil(quader(V(0, -.1, .3), (1.25, .55, .08)), .2, .35, fase=.02); [G.teil(quader(V(x, -.1, .14), (.1, .45, .28)), .2, .35) for x in (-.5, .5)]
    [G.teil(rohr([V(x, .3, 0), V(x, .3, 1.85)], [.055, .045], 9), .2, .35) for x in (-.56, .56)]; G.teil(rohr([V(-.72, .3, 1.82), V(.72, .3, 1.82)], [.05, .05], 10), .18, .35); fl = lambda x, z: V(x, .22 - .05 * sin(z * 2.4), z)
    G.teil(platte([[fl(x, z) for x in (-.42, 0, .42)] for z in np.linspace(1.78, .42, 9)], .015), .97, .2, winkel=60); G.teil(rohr([V(-.5, .19, .42), V(.5, .19, .42)], [.055, .055], 12), .18, .3)
    for i in range(4): x = .27 - .18 * i; [G.viel([fl(x - .022, z) - V(0, .03, 0), fl(x + .03, z) - V(0, .03, 0), fl(x + .018, z + .09) - V(0, .03, 0), fl(x - .03, z + .09) - V(0, .03, 0)], .06, 0, .5, None, V(0, -1, .2)) for z in np.arange(1.62, .95 + .12 * (i % 2), -.14)]
    for x, z in ((-.24, .72), (.02, .66), (.27, .74)): R.viel([G(fl(x + a * .09, z + b * .09) - V(0, .034, 0)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], .8, 0, .5, [1.] * 4, G.M @ V(0, -1, .2))
    for x in (-.48, .48): G.teil(rohr([V(x, -.2, .34), V(x, -.2, .58)], [.05, .042], 10), .95, .2); G.teil(rohr([V(x, -.2, .58), V(x, -.2, .64), V(x, -.2, .74)], [.012, .035, .003], 8), .86, .95)
    G.teil(quader(V(0, -.18, .36), (.42, .26, .02)), .95, .2); nurrot(B, R, "st_eid")
def st_trommel():
    """Signaltrommel am Empty Court"""
    anfang(243); B, R = Bau(), Roh(); m = V(0, 0, 1.05); D = V(-.55, -.83, 0) / np.linalg.norm(V(-.55, -.83, 0)); rotes(R, rohr([m + D * t for t in (-.5, -.25, 0, .25, .5)], [.5, .6, .63, .6, .5], 26), .75)
    for s in (1, -1): B.teil(rohr([m + D * s * .5, m + D * s * .54], [.53, .5], 26), .95, .2); B.teil(rohr([m + D * s * .45, m + D * s * .5], [.55, .55], 26), .12, .2); q = m + D * s * .546; u = np.cross(D, UP); [R.viel([q + u * cos(a) * r0 + UP * sin(a) * r0, q + u * cos(a + 1.3) * r0 + UP * sin(a + 1.3) * r0, q + u * cos(a + 1.3) * .07 + UP * sin(a + 1.3) * .07, q + u * cos(a) * .07 + UP * sin(a) * .07], .06, 0, .9, [0.] * 4, D * s) for a in (0, TAU / 3, 2 * TAU / 3) for r0 in (.2,)]
    u = np.cross(D, UP)
    for s in (1, -1):
        for t in (.32, -.32): B.teil(rohr([D * t + u * s * .62, D * t * .8 + u * s * .5 + UP * .72], [.07, .06], 9), .2, .35)
    B.teil(rohr([u * -.66 + UP * .1, u * .66 + UP * .1], [.06, .06], 9), .2, .35); nurrot(B, R, "st_trommel")
def st_marke():
    """Where You Left Off: halb ausgerollter Weg, Pinsel und Laterne daneben"""
    anfang(251); B, R = Bau(), Roh(); G = Lage(B, R, R, (0, 0, 0), kippen(.2)); G.teil(quader(V(0, 0, .22), (1.9, .8, .07)), .22, .35, fase=.02); [G.teil(quader(V(x, y, .1), (.1, .1, .2)), .2, .35) for x in (-.8, .8) for y in (-.3, .3)]; brett(G, V(-.1, 0, .265), (1.5, .6, .012), .97, None, .2, .004); G.teil(rohr([V(.68, -.32, .33), V(.68, .32, .33)], [.085, .085], 14), .95, .3)
    X = np.linspace(-.78, .25, 15); f = lambda x: .12 * sin(x * 6.); [G.viel([V(a, f(a) - .018, .274), V(b, f(b) - .018, .274), V(b, f(b) + .018, .274), V(a, f(a) + .018, .274)], .08, 0, .5, None, UP) for a, b in zip(X[:-1], X[1:])]
    for i, x in enumerate((-.72, -.46, -.2, .05)): R.viel([G(V(x + cos(w) * .055, f(x) + sin(w) * .055, .277)) for w in np.linspace(0, TAU, 11)[:-1]], .8, 0, .9, [1.] * 10, UP)
    pinsel_(G, V(.3, .1, .3), .5, .025, .7, rot((1, 0, 0), pi / 2) @ rot((0, 1, 0), .5)); nurrot(B, R, "st_marke")
def st_bogen():
    """Rotes Tor am Rand des Blattes"""
    anfang(257); B, R = Bau(), Roh()
    for s in (1, -1): rotes(R, rohr([V(s * 3., 0, .2), V(s * 2.9, 0, 2.2), V(s * 2.78, 0, 4.1)], [.24, .22, .19], 18), .8); B.teil(rohr([V(s * 3.02, 0, -.15), V(s * 3., 0, .5)], [.33, .3], 18), .12, .2)
    rotes(R, quader(V(0, 0, 3.3), (6.7, .2, .28)), .76); P = [V(x, 0, 4.1 + .34 * abs(x / 4.1) ** 2.3) for x in np.linspace(-4.1, 4.1, 17)]; rotes(R, rohr(P, [(.17, .15)] * 17, 8), .84); B.teil(rohr([p + UP * .2 for p in P], [(.25, .08)] * 17, 8), .12, .25); rotes(R, quader(V(0, 0, 3.7), (.5, .14, .56)), .7); B.teil(quader(V(0, -.09, 3.7), (.36, .03, .44)), .95, .2)
    fl = lambda t: V(-2.7 + 5.4 * t, -.16, 2.95 - .3 * 4 * t * (1 - t)); B.teil(rohr([fl(t) for t in np.linspace(0, 1, 33)], [.07 + .02 * (i % 2) for i in range(33)], 9), .78, .8, winkel=60)
    for t in (.2, .4, .6, .8): o = fl(t); [R.viel([o + V(-.07 + .03 * k, -.03, -.06 - .15 * k), o + V(.07 + .03 * k, -.03, -.06 - .15 * k), o + V(.1 + .03 * k, -.03, -.22 - .15 * k), o + V(-.04 + .03 * k, -.03, -.22 - .15 * k)], .97, .2, .5, [0.] * 4, V(0, -1, .3)) for k in range(3)]
    nurrot(B, R, "st_bogen")
def st_quelle():
    """Dampfendes Wasser der heissen Quelle"""
    anfang(263); B, R = Bau(), Roh(); B.teil(rohr([V(0, 0, .06), V(0, 0, .12)], [(1.95, 1.3)] * 2, 48), .7, WASSER, kante=.05, winkel=60)
    R.in_bau(B); B.schreib("st_quelle")
def st_schirm():
    """Der grosse rote Papierschirm ueber dem Teeplatz"""
    anfang(229); B, R = Bau(), Roh(); S = V(-.5, 1.35, 0); k = V(-.25, .05, 2.75); B.teil(rohr([S - UP * .05, S + UP * 1.5, k + UP * .25], [.055, .05, .04], 10), .12, .35); n = 24; r = 1.75
    f = lambda w, t: k + V(cos(w) * r * t, sin(w) * r * t, .22 - .62 * t ** 1.5)
    for i in range(n):
        a, b = TAU * i / n, TAU * (i + 1) / n
        for t0, t1, ton in ((.02, .3, .62), (.3, .72, .7), (.72, .8, .97), (.8, 1., .6)): P = [f(a, t0), f(a, t1), f(b, t1), f(b, t0)]; w_ = None if ton > .9 else [1.] * 4; R.viel(P, ton + .2 * (ton < .9), .2, .4 + .1 * (i % 2), w_, V(0, 0, 1)); R.viel([q - UP * .03 for q in P[::-1]], ton * .5, .2, .6, w_, V(0, 0, -1))
        B.teil(rohr([f(a, .05) + UP * .012, f(a, 1.02) + UP * .012], [.012, .012], 5), .1, .2)
    B.teil(rohr([k + UP * .18, k + UP * .42], [.1, .05], 12), .1, .2); R.in_bau(B); B.schreib("st_schirm")
def tor_pinsel():
    """Das Tor im Studio: zwei mannshohe Pinsel als Pfosten, darueber eine aufgerollte Bildrolle"""
    anfang(233); B, R, L = Bau(), Roh(), Roh(); haar = lambda w, v: 1 + .06 * abs(sin(8 * w + 3 * v)) + .03 * sin(21 * w)
    for s in (1, -1):
        q = lambda z: V(s * (1.75 - .05 * z), .02 * z, z); B.teil(rohr([q(z) for z in (-.02, .12, .4, .75, 1.05, 1.3)], [.05, .2, .36, .4, .34, .25], 26, mod=haar), .06, .5, kante=.9, winkel=40); B.teil(rohr([q(z) for z in (1.08, 1.3, 1.5)], [.33, .28, .25], 26, mod=haar), .92, .6, winkel=40)
        B.teil(rohr([q(1.42), q(1.5), q(1.9), q(1.98)], [.26, .3, .29, .22], 22), .18, .2, winkel=30); B.teil(rohr([q(1.9), q(3.2), q(4.5)], [.2, .2, .185], 20), .56, .35, winkel=50); [B.teil(rohr([q(z), q(z + .07)], [.225, .225], 20), .14, .2) for z in (2.3, 2.46, 4.2)]; B.teil(rohr([q(4.5), q(4.64), q(4.8)], [.2, .24, .07], 16), .14, .2)
        R.viel([V(s * 1.76 + cos(w) * .62 * (1 + .18 * sin(3 * w + s)), sin(w) * .5 * (1 + .2 * sin(5 * w)), .035) for w in np.linspace(0, TAU, 33)[:-1]], .03, 0, .9, None, UP)      # Tuschelache
    B.teil(rohr([V(-2.3, -.02, 3.62), V(2.3, -.02, 3.62)], [.2, .2], 20), .95, .3, winkel=50); [B.teil(rohr([V(s * 2.3, -.02, 3.62), V(s * 2.38, -.02, 3.62), V(s * 2.62, -.02, 3.62)], [.12, .17, .14], 14), .14, .2) for s in (1, -1)]
    for i in range(12): a, b = -1.2 + .2 * i, -1. + .2 * i; fl = lambda x, z: V(x, -.2 - .03 * sin(z * 3), z); [R.viel([fl(a, z), fl(b, z), fl(b, z + .15), fl(a, z + .15)], .97, .3, .4, None, V(0, -1, .2)) for z in np.arange(2.72, 3.6, .15)]      # das herabhaengende Stueck der Rolle
    B.teil(rohr([V(-1.3, -.2, 2.7), V(1.3, -.2, 2.7)], [.06, .06], 12), .2, .3); R.in_bau(B); L.in_bau(B); B.schreib("tor_pinsel", {"kreise": []})
def _garten(B, R, L):
    """Garten vor der Veranda: Steinweg, leerer Teichrand, Stumpf, Mauern, Bambus"""
    o = Lage(B, R, L, (0, 0, 0)); auf = lambda x, y: V(x, y, -.13)
    for s in (1, -1): mauer(B, R, V(s * 19.6, -12.2, -.15), V(s * 19.6, -27.2, -.15))
    G = Lage(B, R, L, (-18.95, -17.4, -.15), kippen(pi / 2))      # die niedrige Tuer in der Westmauer, offen zum Garten hin
    G.teil(quader(V(0, .1, .85), (1.5, .1, 1.7)), .03, 0); G.teil(quader(V(0, -.35, .08), (2.1, .8, .16)), .62, .2, fase=.03)
    for s in (1, -1): G.teil(quader(V(s * .86, -.02, .95), (.2, .3, 1.9)), .24, .35, fase=.015); brett(G, V(s * 1.2, -.42, .84), (1.6, .72, .05), .5, np.stack([V(0, 0, 1), V(s * .75, -.66, 0), V(.66, s * .75, 0)], 1), .1, .01); lampion(B, G(V(s * 1.15, -.35, 1.75)), .8)
    G.teil(quader(V(0, -.05, 1.95), (2.5, .42, .2)), .22, .35, fase=.015); schindeln(Lage(B, R, R, (-18.95, -17.4, -.15), kippen(pi / 2)), 2.9, .8, 2.1, .4, 3, .3, False); [tuch(L, G(V(-.45 + .45 * j, -.12, 1.84)), .4, .5, (.95, .2)[j % 2], .3, V(0, 1, 0), .06) for j in range(3)]; [zyl((-19., -17.4 + q), .5) for q in (-1.1, -.4, .4, 1.1)]
    for s in (1, -1): zaun(B, R, (s * 19.4, -27.2, -.13), (s * 4.6, -27.2, -.13), .7, .05); pfosten(o, (s * 4.3, -27.2, -.3), (s * 4.3, -27.2, 1.5), .13, .22); zyl((s * 4.3, -27.2), .3)
    weg = [(0, -12.6), (-.3, -13.7), (.2, -14.8), (-.1, -15.9)] + [(s * (1.3 + 1.2 * i), -16.6 - .25 * sin(i * 1.3)) for s in (1, -1) for i in range(12)] + [(.1 + .25 * sin(i), -17.6 - 1.1 * i) for i in range(7)]
    for x, y in weg: trittstein(R, auf(x, y), Z.uniform(.42, .52), Z.uniform(.66, .8))
    for i in range(30):      # Steine um den Teich
        w = TAU * i / 30 + Z.normal(0, .04); x, y = -7 + cos(w) * 4.35, -19 + sin(w) * 3.3; r = Z.uniform(.3, .5); kiesel(o, auf(x, y) + UP * .08, r, Z.uniform(.5, .68), .8); zyl((x, y), r * .8)
    [zyl((-7 + cos(w) * a * 3.9, -19 + sin(w) * a * 2.9), .9) for a, n in ((.75, 14), (.35, 6), (0, 1)) for w in np.linspace(0, TAU, n + 1)[:-1]]
    B.teil(rohr([V(8.5, -20.4, z) for z in (-.2, 0, .3, .42)], [.9, .62, .5, .46], 16), .3, .35, winkel=24); B.teil(rohr([V(8.5, -20.4, .42), V(8.5, -20.4, .43)], [.44, .44], 16), .8, .2); zyl((8.5, -20.4), .7)
    for x, y, k in ((-12.6, -13.9, 1.1), (4.3, -14.1, 1.), (-2.3, -24.6, 1.05), (13.2, -23.6, 1.1)): laterne(B, auf(x, y), k)
    for x, y, r in ((15.9, -13.9, .9), (17.4, -14.6, .6), (-16.8, -24.9, 1.), (-15.4, -25.6, .6), (3.4, -25.3, .7)): fels(B, auf(x, y), r, Z.uniform(.5, .65)); zyl((x, y), r * .92)
    for x, y, n in ((-17.8, -14., 9), (17.9, -25.4, 9), (-17.9, -21.6, 6), (18., -20.4, 5), (-11.5, -26., 6)):
        for _ in range(n): bambus(B, L, auf(x + Z.normal(0, .55), y + Z.normal(0, .6)), Z.uniform(1.8, 3.6), Z.uniform(.03, .16), Z.uniform(0, TAU))
    for _ in range(190):
        x, y = Z.uniform(-18.6, 18.6), Z.uniform(-26.6, -12.6)
        if frei((x, y), .15) and all(math.hypot(x - a, y - b) > .75 for a, b in weg): gras(L, auf(x, y), int(Z.integers(5, 12)), Z.uniform(.1, .26), Z.uniform(.15, .5))
    for _ in range(90):
        x, y = Z.uniform(-27, 27), Z.uniform(-26.6, -12.2)
        if frei((x, y), .15): kiesel(o, auf(x, y) + UP * .03, Z.uniform(.05, .13), Z.uniform(.55, .85))
def werkstatt():
    """The Studio: Malerwerkstatt innen, Matten in der Mitte, grosses Rollbild an der Nordwand"""
    anfang(131); B, R, L = Bau(), Roh(), Roh(); WO, NO, SU = 11., 10.15, -11.2; FW = 28.6      # FW: wie weit die Fluegel reichen
    teich = lambda x, y: glatt(1.12, .8, math.hypot((x + 7.) / 4., (y + 19.) / 3.)); B.teil(platte([[V(x, y, -.13 - .55 * teich(x, y) + .02 * sin(x * 1.3) * sin(y * 1.7)) for x in np.arange(-40, 40.1, .8)] for y in np.arange(-44, 14.1, .8)], .02), .98, .05, kante=.02, winkel=80)
    x = -FW
    while x < FW:      # Dielen, in der Halle und in beiden Fluegeln
        b = Z.uniform(.3, .42); K = [SU if abs(x) < WO else -8.] + sorted(Z.uniform(-7, 9, 3)) + [NO + .2]
        for a, c in zip(K[:-1], K[1:]): brett(R, V(x + b / 2, (a + c) / 2, -.035), (c - a - .012, b - .012, .07), Z.uniform(.42, .56), rot(UP, pi / 2), .3, .008)
        x += b
    for k, (x0, x1, y0, y1, t, h) in enumerate(((-6.9, 6.9, -7., 7., .2, .012), (-6.3, 6.3, -6.5, 6.5, .34, .018), (-6., 6., -6.25, 6.25, .97, .026))): R.viel([V(x0, y0, h), V(x1, y0, h), V(x1, y1, h), V(x0, y1, h)], t, 0. if k == 2 else .3, .3 + .2 * k, None, UP)      # das grosse Bild: Stoffrand, Borte, Papier. Gemalt wird darauf im Spiel, siehe bodenbild.gdshader
    for s in (1, -1): B.teil(rohr([V(-7.3, s * 7.08, .1), V(7.3, s * 7.08, .1)], [.11, .11], 16), .24, .3); [B.teil(rohr([V(q * 7.3, s * 7.08, .1), V(q * 7.62, s * 7.08, .1)], [.16, .14], 14), .1, .2) for q in (1, -1)]
    MA = []      # Raster 2 x 1: je Feld von 1.9 m zwei Matten, abwechselnd laengs und quer
    for i in range(-3, 3):
        for j in range(-3, 3):
            m = V((i + .5) * 1.9, (j + .5) * 1.9, 0); quer = (i + j) % 2 == 0
            continue
            for k in (-.475, .475): MA.append((m + (V(0, k, 0) if quer else V(k, 0, 0)), quer))
    for m, quer in MA:
        M = np.eye(3) if quer else rot(UP, pi / 2); t = Z.uniform(.82, .93); k = Z.random(); q = lambda x, y, z: M @ V(x, y, z) + m; brett(R, m + UP * .012, (1.885, .935, .05), t, M, .3, .008, k)
        for s in (1, -1): R.viel([q(-.94, s * .465 - .04, .0385), q(.94, s * .465 - .04, .0385), q(.94, s * .465 + .0, .0385), q(-.94, s * .465 + .0, .0385)][::1], .2, .3, (k + .4) % 1, None, UP)
        for i in range(17): y = -.4 + .05 * i; R.viel([q(-.935, y - .004, .0383), q(.935, y - .004, .0383), q(.935, y + .004, .0383), q(-.935, y + .004, .0383)], t * .87, .3, k, None, UP)
    # Waende: Pfosten, Riegel, Papierfenster, Putz
    def wand(a, b, felder, h=3.9):
        a, b = V(*a, 0), V(*b, 0); d = b - a; l = np.linalg.norm(d); d /= l; q = np.cross(d, UP); M = np.stack([d, -q, UP], 1); G = Lage(B, R, L, a, M); n = len(felder); f = l / n      # innen liegt lokal bei -y
        G.teil(quader(V(l / 2, .1, h / 2), (l, .1, h)), .8, .25)
        for i in range(n + 1): G.teil(quader(V(i * f, 0, h / 2), (.2, .24, h)), .24, .35, fase=.015)
        for z, s in ((.06, .2), (2.55, .16), (h - .05, .22)): G.teil(quader(V(l / 2, -.02, z), (l, .2, s)), .22, .35, fase=.012)
        for i, c in enumerate(felder):
            x = (i + .5) * f
            if c == "l":
                G.teil(quader(V(x, .02, 1.3), (f - .2, .03, 2.3)), .82, .95)
                for j in range(1, 6): G.teil(quader(V(x - f / 2 + .1 + j * (f - .2) / 6, -.02, 1.3), (.03, .04, 2.3)), .18, .35)
                for z in np.linspace(.3, 2.4, 7): G.teil(quader(V(x, -.025, z), (f - .2, .04, .03)), .18, .35)
                G.teil(quader(V(x, -.02, .42), (f - .2, .05, .5)), .3, .35); p = G(V(x, -.6, 0)); licht(p, 1.2, .85)
            if c == "b":
                for j in range(int((f - .2) / .24)): brett(G, V(x - f / 2 + .22 + j * .24, -.02, 1.3), (2.35, .22, .04), Z.uniform(.36, .5), np.stack([V(0, 0, 1), V(1, 0, 0), V(0, -1, 0)], 1) @ np.eye(3), .1, .01)
    wand((-WO, NO), (WO, NO), "blpppplb"); wand((-WO, 2.5), (-WO, NO), "blb"); wand((-WO, -7.6), (-WO, -2.5), "bl"); wand((WO, NO), (WO, 2.5), "blb"); wand((WO, -2.5), (WO, -7.6), "lb")
    for s in (1, -1): wand((-FW if s < 0 else WO, NO), (-WO if s < 0 else FW, NO), "blblblb"); wand(*(((-FW, -7.6), (-FW, NO)) if s < 0 else ((FW, NO), (FW, -7.6))), "lbblbl")
    for s in (1, -1):      # Durchgaenge in die Fluegel: Balken, Vorhang, Schwelle
        balken_(B, (s * WO, -2.7, 3.3), (s * WO, 2.7, 3.3), .3); B.teil(quader(V(s * WO, 0, .02), (.5, 5., .08)), .3, .35, fase=.015)
        for j in range(4): tuch(L, V(s * WO, -1.95 + 1.3 * j, 3.16), 1.1, .78, (.2, .3)[s > 0] if j % 2 else .96, .3, V(0, 1, 0), .06)
    # Veranda entlang der ganzen Front und Stufen in den Garten
    y = -7.9
    while y > -10.9: b = .36; [brett(R, V((a + c) / 2, y - b / 2, -.03), (c - a - .012, b - .012, .07), Z.uniform(.5, .66), None, .3, .01) for q0 in (-FW, WO) for a, c in zip([q0 + 2.2 * k for k in range(8)], [q0 + 2.2 * (k + 1) for k in range(8)])]; y -= b
    for i, z in enumerate((-.05, -.1)): B.teil(quader(V(0, -11.4 - .5 * i, z - .05), (9.6, .55, .12)), .6, .2, fase=.03)
    for x in np.arange(-FW + .2, FW, 4.4):
        if abs(x) > 19.: pfosten(Lage(B, R, L, (0, 0, 0)), (x, -10.8, -.4), (x, -10.8, .62), .09, .26); zyl((x, -10.8), .2)
    # Gelaender nur dort, wo es wirklich nicht weitergeht: aussen neben den Gartenmauern. Auf Gartenbreite (Atelier.FLAECHE) ist die Veranda offen
    G = Lage(B, R, L, (0, 0, 0))
    for s in (1, -1):
        E = [V(s * 19.5, -12.1, 0), V(s * 19.1, -10.8, 0), V(s * (FW - .2), -10.8, 0), V(s * (FW - .2), -8., 0)]
        for a, b in zip(E[:-1], E[1:]):
            for z, r in ((.34, .045), (.72, .06)): G.teil(rohr([a + UP * z, b + UP * z], [r, r], 8), .28, .35)
            n = max(1, round(np.linalg.norm(b - a) / .55))
            for i in range(n): p = a + (b - a) * (i + .5) / n; G.teil(rohr([p, p + UP * .7], [.028, .028], 6), .3, .35)
        for p in E[:3]: pfosten(G, p - UP * .4, p + UP * .9, .09, .26)
    for y in (4.2, -1.2): balken_(B, (-WO, y, 4.3), (-WO + 1.6, y, 4.3), .26); balken_(B, (WO - 1.6, y, 4.3), (WO, y, 4.3), .26)
    # Das grosse Rollbild
    BW, z0, z1 = 5.2, .42, 4.1; f = lambda x, z, d=.0: V(x, NO - .2 - .02 - d - .02 * sin(z * 2.), z); B.teil(platte([[f(x, z) for x in np.linspace(-BW / 2, BW / 2, 5)] for z in np.linspace(z1, z0, 12)], .02), .3, .3, winkel=60); B.teil(platte([[f(x, z, .02) for x in np.linspace(-BW / 2 + .32, BW / 2 - .32, 5)] for z in np.linspace(z1 - .3, z0 + .3, 12)], .015), .97, .3, winkel=60)
    for z in (z0, z1): B.teil(rohr([V(-BW / 2 - .2, NO - .26, z), V(BW / 2 + .2, NO - .26, z)], [.1, .1], 14), .2, .35); [B.teil(rohr([V(s * (BW / 2 + .18), NO - .26, z), V(s * (BW / 2 + .32), NO - .26, z)], [.13, .11], 14), .8, .2) for s in (1, -1)]
    nn = V(0, -1, .25); mal = lambda P, ton, d=.05: Lage(B, R, L, (0, 0, 0)).viel([f(x, z, d) for x, z in P], ton, 0, .5, None, nn)
    mx, mz, mr = .75, 2.95, .55; [mal([(mx, mz), (mx + cos(a) * mr, mz + sin(a) * mr), (mx + cos(a + .2) * mr, mz + sin(a + .2) * mr)], .74, .046) for a in np.linspace(0, TAU, 33)[:-1]]      # Mond
    for ton, zb, hg, ph, d in ((.7, 1.75, .95, .4, .05), (.46, 1.4, .8, 2.1, .054), (.16, 1.0, .72, 4., .058)):      # Berge, nach unten auslaufend
        X = np.linspace(-BW / 2 + .34, BW / 2 - .34, 40); g = lambda x: zb + hg * (.5 * sin(x * 1.25 + ph) + .28 * sin(x * 2.9 + ph * 2) + .12 * sin(x * 7 + ph)) * .8
        for a, b in zip(X[:-1], X[1:]): mal([(a, g(a) - .34 - .16 * sin(a * 5)), (b, g(b) - .34 - .16 * sin(b * 5)), (b, g(b)), (a, g(a))], ton, d)
    for i in range(9): x = -1.9 + .09 * i + .03 * sin(i * 3); mal([(x, 1.5 + .1 * i), (x + .05, 1.5 + .1 * i), (x + .16, 1.66 + .1 * i), (x + .1, 1.66 + .1 * i)], .1, .064)      # Kiefer am Rand
    for i in range(16): w = Z.uniform(0, TAU); x, z = -1.45 + Z.normal(0, .34), 2.35 + Z.normal(0, .2); l = Z.uniform(.12, .26); [mal([(x, z), (x + cos(a) * l, z + sin(a) * l), (x + cos(a + .16) * l, z + sin(a + .16) * l)], .12, .067) for a in np.arange(.2, 3., .32)]
    for x, z, s in ((-.2, 3.3, .16), (.1, 3.42, .12), (-.5, 3.2, .1)): mal([(x - s, z + s * .4), (x, z), (x, z + s * .16)], .12, .06); mal([(x, z), (x + s, z + s * .45), (x, z + s * .16)], .12, .06)      # Voegel
    for i in range(4): mal([(2.02, 1.35 - .16 * i), (2.16, 1.35 - .16 * i), (2.16, 1.46 - .16 * i), (2.02, 1.46 - .16 * i)], .3, .06)
    zyl((0, NO), .3); [zyl((q, NO), .5) for q in np.arange(-WO, WO + .1, .8)]; [zyl((s * WO, q), .5) for s in (1, -1) for q in np.arange(-7, NO, .8) if abs(q) > 2.4]
    # Regale, Pinselgestell, Tisch mit Reibstein
    regal(B, R, L, V(-9., 9.4, 0), 3.3, 2.5, 0); regal(B, R, L, V(9., 9.4, 0), 3.3, 2.5, 0); regal(B, R, L, V(10.4, 5.4, 0), 3., 2.2, -pi / 2); _fluegel(B, R, L, FW, NO); _garten(B, R, L); _rand(B, R, L); _stationen(B, R, L)
    p = V(-8.6, -8.2, 0); G = Lage(B, R, L, p, kippen(.6))
    for s in (1, -1): G.teil(rohr([V(s * 1.15, 0, 0), V(s * 1.1, 0, 2.05)], [.07, .06], 10), .22, .35); G.teil(quader(V(s * 1.15, 0, .06), (.2, .9, .12)), .22, .35, fase=.02)
    G.teil(rohr([V(q, 0, 1.98 + .16 * abs(q / 1.4) ** 2.4) for q in np.linspace(-1.4, 1.4, 13)], [(.06, .05)] * 13, 10), .2, .35); G.teil(quader(V(0, 0, 1.66), (2.2, .07, .09)), .24, .35)
    for i, (l, r) in enumerate(((.9, .035), (1.15, .06), (1., .045), (1.3, .08), (.95, .04), (1.1, .055), (.85, .03))): x = -.9 + .3 * i; pinsel_(G, V(x, -.03, 1.6 - l * .7), l, r, Z.uniform(.4, .75)); G.teil(rohr([V(x, -.03, 1.62), V(x, -.03, 1.68)], [.012] * 2, 5), .1, 0)
    [zyl(G(V(q, 0, 0)), .42) for q in (-.9, -.3, .3, .9)]
    p = V(-8.3, 5.4, 0); G = Lage(B, R, L, p, kippen(1.35)); G.teil(quader(V(0, 0, .42), (2.5, 1.05, .09)), .26, .35, fase=.02); [G.teil(quader(V(x, y, .2), (.1, .1, .4)), .22, .35) for x in (-1.1, 1.1) for y in (-.4, .4)]; brett(G, V(.1, -.06, .475), (1.5, .72, .012), .96, rot(UP, .05), .3, .004); [zyl(G(V(q, 0, 0)), .6) for q in (-.8, 0, .8)]
    for i in range(5): a = -.45 + .22 * i; q = [V(.1 + a + .02 * sin(j * 2.1 + i), .2 - .1 * j, .4825) for j in range(5)]; [G.viel([u - V(.028, 0, 0), v - V(.02, 0, 0), v + V(.022, 0, 0), u + V(.026, 0, 0)], .08, 0, .5, None, UP) for u, v in zip(q[:-1], q[1:])]
    G.teil(quader(V(-.95, .1, .51), (.36, .52, .1)), .16, .2, fase=.03); G.viel([V(-.95 + cos(w) * .12, .06 + sin(w) * .16, .5625) for w in np.linspace(0, TAU, 17)[:-1]], .02, 0, .9, None, UP); pinsel_(G, V(.98, -.2, .52), .5, .022, .7, rot((1, 0, 0), pi / 2 + .02) @ rot((0, 1, 0), .3)); [topf(B, G(V(x, y, .47)), r, t) for x, y, r, t in ((1.05, .32, .09, .35), (.86, .38, .07, .7))]
    # Grosser Reibstein auf dem Boden
    p = V(-6.6, -4.6, 0); G = Lage(B, R, L, p, kippen(.55)); G.teil(quader(V(0, 0, .16), (1.7, 1.15, .32)), .17, .2, fase=.06, seg=3); G.teil(rohr([V(0, 0, .315), V(0, 0, .335)], [(.72, .46)] * 2, 32, eck=.55), .3, .2); G.viel([V(cos(w) * abs(cos(w)) ** -.3 * .5 if abs(cos(w)) > .02 else 0, sin(w) * .42, .3385) for w in np.linspace(0, TAU, 33)[:-1]], .02, 0, .9, None, UP); G.teil(quader(V(.45, .1, .42), (.4, .14, .16), rot((0, 1, 0), .3)), .1, .2, fase=.02); zyl(p, .85); pinsel_(G, V(-.15, .1, .62), 1.35, .06, .5, rot((0, 1, 0), 1.05) @ rot((1, 0, 0), .5))
    for m, r in (((-5.7, -5.8), .55), ((-7.8, -3.4), .3), ((7.9, -3.1), .34), ((8.4, 3.2), .28), ((-8.2, 2.1), .22), ((2.9, 7.4), .3)): fleck(R, m, r)
    for x, y, r, t in ((-7.9, -5.6, .3, .4), (-8.5, -5.1, .22, .62), (-8.1, -6.3, .2, .3), (9.9, -7.3, .22, .6), (-9.8, 3.1, .26, .5), (9.7, 3.1, .24, .34), (-3.5, 9.5, .24, .4), (3.6, 9.5, .28, .55), (4.05, 9.2, .18, .32)): topf(B, V(x, y, 0), r, t, Z.random() < .6)
    # Papierrollen, geknuelltes Papier, Stellwand
    p = V(5.2, -9.4, 0); [rolle(B, p + V(-.75, (i - (3 - k) / 2) * .27 + .02 * k, .13 + .22 * k), p + V(.75 + Z.normal(0, .06), (i - (3 - k) / 2) * .27 + .02 * k + Z.normal(0, .03), .13 + .22 * k), .125) for k in range(3) for i in range(4 - k)]; [zyl(p + V(q, 0, 0), .5) for q in (-.5, 0, .5)]
    for a, b in (((-9.3, -6.9, .08), (-8.2, -7.3, .08)),): rolle(B, a, b, .08)
    for a, b in (((-3.2, -8.9, 0), (1.5, -.2)),):      # halb ausgerolltes Papier
        G = Lage(B, R, L, V(*a), kippen(b[1])); brett(G, V(0, 0, .012), (b[0], .62, .008), .96, None, .3, .003); G.teil(rohr([V(b[0] / 2, -.31, .07), V(b[0] / 2, .31, .07)], [.075] * 2, 12), .93, .3)
        for k in range(4): x0 = -b[0] / 2 + .2 + k * .25; [G.viel([V(x0 + u - .02, y0, .0175), V(x0 + u + .02, y0, .0175), V(x0 + v + .025, y1, .0175), V(x0 + v - .015, y1, .0175)][::-1], .08, 0, .5, None, UP) for u, v, y0, y1 in ((0, .05, .2, .08), (-.04, .04, .05, -.06), (.03, -.02, -.08, -.22))]
    for _ in range(26):
        x, y = ring(6.2, 10); 
        if frei((x, y), .12) and all(math.hypot(x - t[0], y - t[1]) > 1.5 for t in TORE): kiesel(Lage(B, R, L, (0, 0, 0)), V(x, y, .07), Z.uniform(.07, .12), .95, .9)
    stellwand(B, R, V(-10.25, 7.35, 0), 1.4, 3, .9, 1.35)
    for x, y in ((-7.3, 8.3), (4.5, 8.8), (-9.7, -3.), (10.2, -2.2), (-5.2, -9.6), (9.9, -9.5), (9.6, 7.2), (-12.2, 3.1), (12.2, 3.1), (-27.6, 9.), (27.6, 9.), (-20., -7.2), (20., -7.2), (-27.6, -5.), (27.6, -5.)): andon(B, V(x, y, 0))
    for a, b, n in (((-8.6, 8.6, 3.), (-3.1, 9.5, 3.1), 5), ((3.1, 9.5, 3.1), (8.6, 8.6, 3.), 5), ((-9.8, 7.9, 3.), (-9.8, 1.8, 3.), 5), ((9.8, 1.8, 3.), (9.8, 7.9, 3.), 5)):      # Blaetter zum Trocknen
        a, b = V(*a), V(*b); fl = lambda t: a + (b - a) * t - UP * .16 * 4 * t * (1 - t); B.teil(rohr([fl(t) for t in np.linspace(0, 1, 13)], [.011] * 13, 5), .12, 0); d = (b - a) / np.linalg.norm(b - a); q = np.cross(d, UP); q = q if q[1] < 0 or abs(q[1]) < .1 else -q
        for i in range(n):
            o = fl((i + .5) / n); w, hh = .34, Z.uniform(.75, 1.05); L.viel([o - d * w - UP * hh, o + d * w - UP * hh, o + d * w, o - d * w], .96, 0, .2 + .1 * i, [0, 0, 0, 0], q); 
            for k in range(3): x0 = -.2 + .2 * k; z0_ = Z.uniform(.12, .2); L.viel([o + d * (x0 - .03) - UP * (z0_ + .5) + q * .006, o + d * (x0 + .02) - UP * (z0_ + .5) + q * .006, o + d * (x0 + .04) - UP * z0_ + q * .006, o + d * (x0 - .025) - UP * z0_ + q * .006], .1, 0, .7, [0, 0, 0, 0], q)
    LICHT.sort(key=lambda l: (abs(l[0]) > 10, math.hypot(l[0], l[1]))); fertig(B, R, L, "werkstatt", "werkstatt_laub")

def st_teich():
    """Wasser, Seerosen und Schilf fuer den Teich im Garten, Ursprung in der Mitte"""
    anfang(211); B, R, L = Bau(), Roh(), Roh(); n = 48; rr = lambda w: 1 + .03 * sin(5 * w); B.teil(rohr([V(0, 0, -.36), V(0, 0, -.3)], [(4.15, 3.12)] * 2, 56), .12, WASSER, kante=.05, winkel=60)
    for k in range(7): a = Z.uniform(.25, .85); w0 = Z.uniform(0, TAU); P = [V(cos(w) * 3.9 * a, sin(w) * 2.9 * a, -.292) for w in np.linspace(w0, w0 + Z.uniform(.5, 1.3), 14)]; [R.viel([p, q, q * V(.985, .985, 1), p * V(.985, .985, 1)], .9, 0, .5, None, UP) for p, q in zip(P[:-1], P[1:])]
    for i in range(17): w, a = Z.uniform(0, TAU), Z.uniform(.35, .9); seerose(R, cos(w) * 3.7 * a, sin(w) * 2.7 * a, -.29, Z.uniform(.18, .38), i % 4 == 0)
    for w in (.5, .8, 2.6, 2.9, 3.3): schilf(R, V(cos(w) * 3.5, sin(w) * 2.55, -.35), 12, 1.5, .25)
    R.in_bau(B); B.schreib("st_teich")
def st_koi():
    """Ein Koi in zwei Teilen: Leib und Schwanz, damit er beim Schwimmen schlaegt. Gelenk bei y = .16. Flecken nehmen die Farbe aus akzent"""
    FL = .9      # art der Flecken: Akzentfarbe
    def flosse(R, P, ton=.92):      # von beiden Seiten sichtbar
        R.viel(P, ton, 0, .6, None, UP); R.viel(P[::-1], ton, 0, .6, None, UP)
    anfang(213); B, R = Bau(), Roh(); leib = ((-.42, .012), (-.39, .055), (-.32, .09), (-.2, .118), (-.05, .115), (.08, .08), (.19, .045)); B.teil(rohr([V(0, y, 0) for y, r in leib], [(r, r * .85) for y, r in leib], 14), .97, .25, winkel=80)
    for s in (1, -1):
        flosse(R, [V(s * .09, -.22, .0), V(s * .27, -.1, -.01), V(s * .25, -.02, -.01), V(s * .17, -.06, 0), V(s * .09, -.12, 0)]); flosse(R, [V(s * .07, .03, 0), V(s * .15, .13, 0), V(s * .05, .1, 0)])
        B.teil(kugel((s * .066, -.335, .05), (.016, .016, .016), 8, 6), .03, .2)
        R.viel([V(s * .03, -.41, .02), V(s * .09, -.46, .02), V(s * .035, -.395, .03)][::s], .5, 0, .5, None, UP)
    hoehe = lambda x, y: .85 * math.sqrt(max(0., np.interp(y, [a for a, r in leib], [r for a, r in leib]) ** 2 - x * x)) + .006
    for x0, y0, a, b, k in ((.0, -.33, .05, .05, 0), (.03, -.16, .08, .075, 1), (-.03, .0, .07, .08, 2)):
        for r0, r1 in ((0, .5), (.5, 1.)):
            for i in range(16):
                w0, w1 = TAU * i / 16, TAU * (i + 1) / 16; f = lambda w, r: (x0 + cos(w) * a * r * (1 + .18 * sin(3 * w + k)), y0 + sin(w) * b * r * (1 + .15 * sin(2 * w + k))); P = [f(w0, r0), f(w0, r1), f(w1, r1)] + ([f(w1, r0)] if r0 else []); R.viel([V(x, y, hoehe(x, y)) for x, y in P], .42, FL, .5, None, UP)
    R.in_bau(B); B.schreib("st_koi")
    anfang(213); B, R = Bau(), Roh(); B.teil(rohr([V(0, y, 0) for y in (-.05, .04, .12)], [.06, .034, .018], 10), .97, .25, winkel=80)
    for s in (1, -1): flosse(R, [V(0, .08, 0), V(s * .1, .2, 0), V(s * .17, .37, 0), V(s * .08, .33, 0), V(0, .24, 0)])
    R.in_bau(B); B.schreib("st_koi_schwanz")
def st_baum():
    """Der Kirschbaum: gewundener Stamm, flache Bluetenwolken"""
    anfang(217); B, R = Bau(), Roh(); rinde = lambda w, v: 1 + .1 * abs(sin(4 * w + 9 * v)) + .06 * sin(23 * v + 3 * w); A = [V(*q) for q in ((0, 0, -.3), (.05, .02, .5), (.3, .05, 1.2), (.15, .1, 1.9), (-.2, .05, 2.5), (-.1, 0, 3.2))]; B.teil(rohr(A, [.66, .44, .34, .29, .22, .1], 22, mod=rinde), .26, .35, winkel=24); KR = [(A[-1] + UP * .3, 1.15)]
    for t, w, l, h in ((2, .4, 2.3, .9), (2, 2.9, 2.5, 1.), (3, 4.4, 2., .8), (3, 1.5, 1.9, .9), (4, 5.5, 2.1, .6), (4, 3.5, 1.9, .7)): o = A[t]; d = V(cos(w), sin(w), 0); q = np.cross(d, UP); P = [o, o + d * l * .35 + UP * h * .6 + q * .12, o + d * l * .7 + UP * h * .8 - q * .1, o + d * l + UP * h * 1.1]; B.teil(rohr(P, [.16, .12, .08, .03], 10, mod=rinde), .26, .35, winkel=26); KR += [(P[3], 1.), (P[2] + q * .5, .75), (P[2] - q * .55 + UP * .15, .75)]
    for m, r in KR:
        kk = Z.random()
        for _ in range(int(95 * r)):
            a, q = Z.uniform(0, TAU), math.sqrt(Z.random()) * r; o = m + V(cos(a) * q, sin(a) * q, .42 * r * (1 - (q / r) ** 2) * Z.uniform(.2, 1.) + Z.normal(0, .05)); t = Z.choice([.98, .94, .86, .7]); w0 = Z.uniform(0, TAU); g = Z.uniform(.09, .16); n = V(Z.normal(0, .5), Z.normal(0, .5) - .3, 1.)
            n /= np.linalg.norm(n); u = np.cross(n, V(1, .2, 0)); u /= np.linalg.norm(u); v = np.cross(n, u)
            for i in range(5): c, c1 = w0 + TAU * i / 5, .42; f = lambda b, k: o + (u * cos(b) + v * sin(b)) * g * k; R.viel([o, f(c - c1, .8), f(c, 1.05), f(c + c1, .8)], t, 0, kk, [.3, .5, .6, .5], n)
    for _ in range(120): w, a = Z.uniform(0, TAU), math.sqrt(Z.random()) * 3.6; o = V(cos(w) * a, sin(w) * a, .012); k = Z.uniform(0, TAU); R.viel([o + V(cos(k + b) * c, sin(k + b) * c, 0) for b, c in ((0, .09), (1.6, .045), (3.1, .08), (4.7, .045))], Z.choice([.98, .85]), 0, .5, None, UP)
    R.in_bau(B); B.schreib("st_baum")
def st_lichter():
    """Zwei Laternenschnuere ueber den Garten"""
    anfang(219); B, R, L = Bau(), Roh(), Roh(); P = [V(-13.8, -15.2, 0), V(-4.6, -13., 0), V(4.6, -13., 0), V(13.8, -15.2, 0), V(13.8, -24.4, 0), V(0, -26., 0), V(-13.8, -24.6, 0)]; _IN[0] = 1
    for p in P: B.teil(rohr([p - UP * .4, p + UP * 3.3], [.07, .05], 9), .24, .35)
    for k, (a, b) in enumerate(zip(P, P[1:] + P[:1])): schnur(B, a + UP * 3.2, b + UP * 3.2, 4 if k == 2 else 6, .05 if k == 2 else .5)      # ueber den Gedenktafeln straff
    _IN[0] = 0; R.in_bau(B); B.schreib("st_lichter")
def st_koto():
    anfang(223); B, R = Bau(), Roh(); G = Lage(B, R, R, (0, 0, 0)); G.teil(quader(V(0, 0, .2), (2.6, .9, .06)), .2, .3, fase=.01); [G.teil(quader(V(x, 0, .1), (.1, .7, .2)), .22, .35) for x in (-.9, .9)]
    P = [[V(x, y, .44 + .06 * (1 - (y / .24) ** 2) + .03 * (1 - (x / 1.1) ** 2)) for x in np.linspace(-1.1, 1.1, 12)] for y in np.linspace(-.24, .24, 9)]; B.teil(platte(P, .09), .5, .35, winkel=50)
    for i in range(9): y = -.19 + .0475 * i; x = -.55 + .12 * i; R.viel([V(-1., y - .004, .545), V(1., y - .004, .545), V(1., y + .004, .545), V(-1., y + .004, .545)], .97, 0, .5, None, UP); G.teil(quader(V(x, y, .54), (.03, .035, .07)), .95, .2)
    for x in (-1.02, 1.02): G.teil(quader(V(x, 0, .5), (.07, .46, .12)), .14, .2, fase=.01)
    G.teil(quader(V(0, -.95, .06), (.7, .7, .1)), .25, .3, fase=.04); R.in_bau(B); B.schreib("st_koto")
def st_banner():
    """Banner und Trommel vor dem leeren Hof"""
    anfang(227); B, R, L = Bau(), Roh(), Roh(); _IN[0] = 1
    for x, t in ((-2.3, .2), (-1.5, .95), (1.5, .95), (2.3, .2)): banner(B, R, V(x, 0, 0), 0, t, 3.3)
    _IN[0] = 0; R.in_bau(B); B.schreib("st_banner")
def st_kasse():
    """Die Kasse des Ink Sellers: Lacktruhe mit Schlitz, ein Turm Muenzen, ein Schemel daneben"""
    anfang(229); B, R = Bau(), Roh(); G = Lage(B, R, R, (0, 0, 0)); G.teil(quader(V(0, 0, .3), (.95, .62, .48)), .16, .2, fase=.03); G.teil(quader(V(0, 0, .6), (1.03, .7, .14)), .2, .2, fase=.03); G.teil(quader(V(0, 0, .675), (.34, .05, .012)), .02, 0)
    for x in (-.4, .4): G.teil(quader(V(x, -.318, .32), (.07, .02, .46)), .8, .2); G.teil(quader(V(x, 0, .676), (.07, .7, .012)), .8, .2)
    G.teil(quader(V(0, -.325, .46), (.2, .03, .2)), .85, .2, fase=.01); G.viel([V(cos(w) * .03, -.342, .47 + sin(w) * .03) for w in np.linspace(0, TAU, 13)[:-1]][::-1], .03, 0, .5, None, V(0, -1, 0))
    muenze = lambda p, r=.085: [B.teil(rohr([p, p + UP * .022], [r, r], 14), .9, .2), R.viel([p + UP * .0235 + V(s * .022, t * .022, 0) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))], .05, 0, .5, None, UP)]
    for x, y, n in ((.36, .16, 5), (.3, -.06, 3), (-.34, .12, 7)): [muenze(V(x + Z.normal(0, .006), y + Z.normal(0, .006), .67 + .024 * i)) for i in range(n)]
    for x, y in ((.66, -.3), (.8, -.1), (.62, .05)): muenze(V(x, y, .0))
    for w in np.linspace(0, TAU, 5)[:-1] + .4: G.teil(rohr([V(-1.05 + cos(w) * .2, .05 + sin(w) * .2, 0), V(-1.05 + cos(w) * .14, .05 + sin(w) * .14, .34)], [.03, .03], 8), .24, .35)
    B.teil(rohr([V(-1.05, .05, .33), V(-1.05, .05, .4)], [.25, .25], 24), .42, .35, winkel=40); R.in_bau(B); B.schreib("st_kasse")
# Stufen im Studio (Ausbau.STUDIO), Ursprung wie der Ausbau, zu dem sie gehoeren
def st_koto_2():
    """Bemalte Stellwand hinter der Koto"""
    anfang(231); B, R = Bau(), Roh(); stellwand(B, R, V(0, 1.15, 0), 0, 4, .8, 1.25); R.in_bau(B); B.schreib("st_koto_2")
def st_koto_3():
    """Bluetenzweige in Vasen und eine Stehlaterne"""
    anfang(233); B, R = Bau(), Roh(); _IN[0] = 1
    for s in (1, -1):
        o = V(1.72 if s > 0 else -1.5, -.05, 0)
        if s > 0: andon(B, V(2.1, .75, 0))      # links steht schon das Pinselgestell
        o = o * 1.; topf(B, o, .17, .25)
        for k in range(4):
            w = Z.uniform(0, TAU); A = [o + UP * .28, o + V(cos(w) * .12, sin(w) * .1, .7), o + V(cos(w) * .32, sin(w) * .22, 1.02 + .1 * k)]; B.teil(rohr(A, [.018, .014, .006], 6), .22, .35)
            for j in range(7):
                p = A[1] + (A[2] - A[1]) * (j / 6) + V(Z.normal(0, .035), Z.normal(0, .035), .02); g = Z.uniform(.05, .075); [R.viel([p, p + V(cos(c - .4), sin(c - .4), .2) * g, p + V(cos(c), sin(c), .25) * g * 1.2, p + V(cos(c + .4), sin(c + .4), .2) * g], .97, 0, .5, None, UP) for c in np.linspace(0, TAU, 6)[:-1]]
    _IN[0] = 0; R.in_bau(B); B.schreib("st_koto_3")
PF = [(-13.8, -15.2), (-4.6, -13.), (4.6, -13.), (13.8, -15.2), (13.8, -24.4), (0, -26.), (-13.8, -24.6)]
def st_lichter_2():
    """Runde Laternen an jedem Pfosten"""
    anfang(235); B = Bau(); _IN[0] = 1
    for x, y in PF:
        d = V(-x, -19.5 - y, 0); d = d / np.linalg.norm(d); p = V(x, y, 0); B.teil(rohr([p + UP * 2.7, p + d * .42 + UP * 2.78], [.03, .025], 7), .24, .35); q = p + d * .4 + UP * 2.3; B.teil(rohr([q + UP * .24, q + UP * .48], [.008] * 2, 5), .1, 0); lampion(B, q, .95)
    _IN[0] = 0; B.schreib("st_lichter_2")
def st_lichter_3():
    """Schnuere quer ueber den ganzen Garten"""
    anfang(237); B = Bau(); _IN[0] = 1; P = [V(x, y, 3.25) for x, y in PF]
    for a, b in ((0, 4), (3, 6), (1, 5), (2, 5)): schnur(B, P[a], P[b], 7, .4)
    _IN[0] = 0; B.schreib("st_lichter_3")
TEICH2 = [(-2.4, 3.05), (2.4, 3.05), (-4.6, -.6)]
def st_teich_2():
    """Steinlaternen am Ufer"""
    anfang(239); B = Bau(); _IN[0] = 1
    for x, y in TEICH2: laterne(B, V(x, y, 0), .62)
    _IN[0] = 0; B.schreib("st_teich_2")
def st_teich_3():
    """Lotus: grosse Blaetter und offene Blueten"""
    anfang(241); B, R = Bau(), Roh()
    for w, a, r in ((.3, .62, .46), (1.5, .8, .38), (2.4, .7, .5), (3.7, .78, .42), (5.1, .72, .48)):
        x, y = cos(w) * 3.5 * a, sin(w) * 2.5 * a; seerose(R, x, y, -.285, r); o = V(x + .1, y + .05, -.26); B.teil(rohr([o, o + UP * .1], [.03, .05], 8), .8, .2)
        for k, (n, l, h) in enumerate(((9, .3, .1), (8, .24, .2), (6, .15, .27))):
            for i in range(n): c = TAU * i / n + .3 * k; d = V(cos(c), sin(c), 0); q = V(-sin(c), cos(c), 0); P = [o + UP * .03, o + d * l * .55 + q * .06 + UP * h * .5, o + d * l + UP * h, o + d * l * .55 - q * .06 + UP * h * .5][::-1]; R.viel(P, .98 - .05 * k, 0, .5, None, UP)
    R.in_bau(B); B.schreib("st_teich_3")
def st_baum_2():
    """Strohseil mit Papierstreifen um den Stamm"""
    anfang(243); B, R = Bau(), Roh(); f = lambda w: V(.22 + cos(w) * .47, .04 + sin(w) * .47, 1.02 + .04 * sin(3 * w)); W = np.linspace(0, TAU, 49)
    for v in (0, pi): B.teil(rohr([f(w) + V(cos(w), sin(w), 0) * .035 * cos(9 * w + v) + UP * .035 * sin(9 * w + v) for w in W], [.05] * 49, 8), .82, .3, winkel=50)
    for i in range(6):
        w = TAU * (i + .5) / 6; o = f(w) * V(1, 1, 1) + V(cos(w), sin(w), 0) * .07; d = V(-sin(w), cos(w), 0); n = V(cos(w), sin(w), 0)
        for k in range(3): p = o + d * (.05 if k % 2 else -.05) - UP * (.05 + .15 * k) + n * .004 * k; R.viel([p - d * .055 - UP * .17, p + d * .055 - UP * .14, p + d * .055, p - d * .055 - UP * .03], .97, 0, .5, None, n)
    R.in_bau(B); B.schreib("st_baum_2")
def st_baum_3():
    """Laternen in den Zweigen"""
    anfang(245); B = Bau(); _IN[0] = 1
    for x, y, z, s in ((1.9, -.7, 1.75, .8), (-1.7, -.9, 1.7, .9), (.5, -2.1, 1.55, .75), (-2.3, .9, 1.9, .7), (1.5, 1.5, 1.9, .7)): q = V(x, y, z); B.teil(rohr([q + UP * .2, q + UP * 1.15], [.008] * 2, 5), .1, 0); lampion(B, q, s)
    _IN[0] = 0; B.schreib("st_baum_3")
def st_banner_2():
    """Zwei weitere Paare Banner, nach aussen gestaffelt"""
    anfang(247); B, R = Bau(), Roh(); _IN[0] = 1
    for x, y, t in ((-3.1, .25, .95), (-3.85, .5, .2), (3.1, .25, .95), (3.85, .5, .2)): banner(B, R, V(x, y, 0), 0, t, 3.3)
    _IN[0] = 0; R.in_bau(B); B.schreib("st_banner_2")
def st_banner_3():
    """Feuerschalen auf drei Beinen"""
    anfang(249); B, R = Bau(), Roh()
    for s in (1, -1):
        o = V(s * 1.95, -.95, 0); [B.teil(rohr([o + V(cos(w) * .3, sin(w) * .3, 0), o + V(cos(w) * .12, sin(w) * .12, .72)], [.03, .03], 7), .12, .3) for w in np.linspace(0, TAU, 4)[:-1] + .5]
        B.teil(rohr([o + UP * z for z in (.62, .68, .82, .92, .9, .76)], [.06, .2, .32, .36, .32, .2], 20), .13, .25, winkel=40); [kiesel(Lage(B, R, R, (0, 0, 0)), o + V(Z.normal(0, .09), Z.normal(0, .09), .86), .08, .05, .2) for _ in range(6)]
        for k in range(9): w = TAU * k / 9; h = Z.uniform(.3, .55); d = V(cos(w), sin(w), 0); q = V(-sin(w), cos(w), 0); p = o + d * .12 + UP * .84; R.viel([p - q * .1, p + q * .1, p + d * .06 + q * .05 + UP * h * .55, p - d * .04 + UP * h, p + d * .05 - q * .07 + UP * h * .5], .99, 0, .5, None, d)
    R.in_bau(B); B.schreib("st_banner_3")
def haendlerstand():
    """Kleiner Stand der Tuschehaendlerin: Theke, Bretterdach, Laterne, Rollen und Toepfe. Vorderseite nach -y (im Spiel zur Kamera)"""
    anfang(151); B, R, L = Bau(), Roh(), Roh(); G = Lage(B, R, R, (0, 0, 0))
    for x in (-1.15, 1.15): pfosten(G, (x, -.55, -.05), (x, -.62, 2.42), .055, .26); pfosten(G, (x, .55, -.05), (x, .55, 2.6), .055, .26)
    for i in range(8): brett(G, V(-1.09 + i * .31, -.02, .06), (.3, 1.2, .05), Z.uniform(.42, .6), None, .1, .012)
    for i in range(4): brett(G, V(0, -.68, .24 + .2 * i), (2.3, .19, .045), Z.uniform(.42, .66), np.stack([V(1, 0, 0), V(0, 0, 1), V(0, -1, 0)], 1), .1, .012)
    for x in (-1.1, 0, 1.1): G.teil(quader(V(x, -.71, .52), (.09, .05, .86)), .24, .35, fase=.008)
    for i in range(3): brett(G, V(0, -.72 + .2 * i, .97), (2.5, .19, .055), Z.uniform(.6, .78), None, .1, .012)
    D = Lage(B, R, R, (0, -.08, 0), rot((1, 0, 0), .1)); schindeln(D, 2.7, .84, 2.42, .42, 3, .56, False); [kiesel(D, V(x, y, 2.86 - .5 * abs(y)), g, t) for x, y, g, t in ((-.9, -.5, .1, .8), (.1, -.52, .12, .7), (.95, -.46, .09, .85), (-.4, .45, .12, .7), (.6, .5, .1, .8))]; balken_(B, (-1.3, -.6, 2.4), (1.3, -.6, 2.4), .1); balken_(B, (-1.3, .55, 2.5), (1.3, .55, 2.5), .1)
    for j in range(5): tuch(LaubL(Lage(B, R, R, (0, 0, 0))), V(-1.04 + .52 * j, -.99, 2.36), .5, .3 + .04 * (j % 2), .24 if j % 2 else .97, .3, V(1, 0, 0), .06)
    for i in range(6): brett(G, V(-1. + i * .4, .6, 1.25), (2.3, .38, .04), Z.uniform(.66, .8), np.stack([V(0, 0, 1), V(1, 0, 0), V(0, -1, 0)], 1), .1, .012)
    for z in (1.25, 1.65):      # Bord hinten mit Rollen und Toepfen
        brett(G, V(0, .44, z), (2.2, .3, .04), .5, None, .1, .01); x = -.95
        while x < .95:
            if Z.random() < .55: r = Z.uniform(.05, .07); [rolle(B, (x + r * 2.1 * j, .3, z + .02 + r), (x + r * 2.1 * j, .56, z + .02 + r), r, Z.uniform(.85, .97), False) for j in range(3)]; x += r * 7
            else: r = Z.uniform(.07, .1); G.teil(rohr([V(x + r, .42, z + .02 + r * q) for q in (0, .1, .9, 1.4, 1.5)], [r * .6, r * .7, r, r * .6, r * .66], 12), Z.uniform(.25, .7), .2, winkel=30); x += r * 2.5
    for x, y, r, t in ((-.98, -.6, .09, .3), (-.76, -.52, .07, .66), (-.62, -.66, .055, .42)): B.teil(rohr([V(x, y, 1. + r * q) for q in (0, .1, .7, 1.3, 1.6, 1.72)], [r * .6, r * .7, r, r * .82, r * .5, r * .58], 14), t, .2, winkel=30); B.teil(rohr([V(x, y, 1. + r * 1.7), V(x, y, 1. + r * 1.74)], [r * .44] * 2, 12), .04, 0)
    brett(G, V(.0, -.58, 1.002), (.62, .34, .006), .97, rot(UP, .08), .3, .002); G.viel([V(cos(w) * .1 * (1 + .1 * sin(3 * w)) - .02, -.58 + sin(w) * .1, 1.0065) for w in np.linspace(0, TAU, 25)[:-1]], .06, 0, .5, None, UP); G.viel([V(cos(w) * .07, -.575 + sin(w) * .072, 1.0075) for w in np.linspace(0, TAU, 21)[:-1]], .97, .3, .4, None, UP); pinsel_(G, V(.42, -.68, 1.02), .34, .016, .6, rot((0, 1, 0), 1.4) @ rot(UP, .3))
    for k in range(3): [rolle(B, (.7 + .1 * i + .05 * k, -.72, 1.045 + .08 * k), (.7 + .1 * i + .05 * k, -.44, 1.045 + .08 * k), .046, .95) for i in range(4 - k)]
    for i in range(4): x = -.75 + .5 * i; pinsel_(G, V(x, -.48, 1.92), .42, (.018, .03, .024, .02)[i], .55)
    lampion(B, V(1.46, -.8, 1.66), .8); lampion(B, V(-.1, .05, 1.98), .62); B.teil(rohr([V(1.1, -.6, 2.14), V(1.48, -.8, 2.1)], [.025, .02], 7), .24, .35); B.teil(rohr([V(1.46, -.8, 2.12), V(1.46, -.8, 1.88)], [.008] * 2, 5), .1, 0)
    kiste(B, R, V(-1.55, -.35, 0), .5, .2); topf(B, V(1.62, -.2, 0), .22, .36); topf(B, V(1.5, .3, 0), .16, .62, False); KREIS[:0] = [[-.75, 0, .85], [0, 0, .85], [.75, 0, .85]]; R.in_bau(B); B.schreib("stand", {"kreise": [[x, -y, r] for x, y, r in KREIS], "lichter": [[x, z, -y, s] for x, y, z, s in LICHT]})


ALLE = {"schrein": schrein, "hain": hain, "graeber": graeber, "garten": garten, "burg": burg, "tor": tor, "gasse": gasse, "steg": steg, "schreinwasser": versunken, "glocke": glockenhof, "werkstatt": werkstatt, "stand": haendlerstand, "st_teich": st_teich, "st_koi": st_koi, "st_baum": st_baum, "st_lichter": st_lichter, "st_koto": st_koto, "st_banner": st_banner, "st_kasse": st_kasse, "st_koto_2": st_koto_2, "st_koto_3": st_koto_3, "st_lichter_2": st_lichter_2, "st_lichter_3": st_lichter_3, "st_teich_2": st_teich_2, "st_teich_3": st_teich_3, "st_baum_2": st_baum_2, "st_baum_3": st_baum_3, "st_banner_2": st_banner_2, "st_banner_3": st_banner_3, "st_schirm": st_schirm, "tor_pinsel": tor_pinsel, "st_plan": st_plan, "st_schal": st_schal, "st_eid": st_eid, "st_trommel": st_trommel, "st_marke": st_marke, "st_bogen": st_bogen, "st_quelle": st_quelle}
for n in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ALLE): ALLE[n]()
