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
def zyl(p, r): KREIS.append([float(p[0]), float(p[1]), float(r)])

class Roh:
    """viele kleine flache Stuecke ohne den Umweg ueber Blender-Netze"""
    def __init__(s): s.p, s.n, s.c, s.i, s.k = [], [], [], [], 0
    def viel(s, pts, ton, art=0., kante=None, wind=None, n=None):
        pts = np.array(pts, float); m = np.cross(pts[1] - pts[0], pts[2] - pts[0]) if n is None else np.array(n, float); m = m / (np.linalg.norm(m) + 1e-9); N = len(pts); kante = Z.random() if kante is None else kante
        for j, q in enumerate(pts): s.p.append(q); s.n.append(m); s.c.append((ton, art, kante, 0. if wind is None else wind[j]))
        for j in range(1, N - 1): s.i.append((s.k, s.k + j + 1, s.k + j))
        s.k += N
    def in_bau(s, B):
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

def anfang(saat): global Z; Z = np.random.default_rng(saat); KREIS.clear(); LICHT.clear()
def fertig(B, R, L, name, laub): R.in_bau(B); B.schreib(name, {"kreise": [[x, -y, r] for x, y, r in KREIS], "lichter": [[x, z, -y, s] for x, y, z, s in LICHT]}); B2 = Bau(); L.in_bau(B2); B2.schreib(laub)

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
    f = lambda t: a + (b - a) * t - UP * haengt * 4 * t * (1 - t); B.teil(rohr([f(t) for t in np.linspace(0, 1, 17)], [.013] * 17, 6), .1, 0)
    for i in range(n): t = (i + .5) / n; lampion(B, f(t) - UP * .36, .9 + .16 * (i % 2))
    for q in (a, b) if pfahl else (): g = V(q[0], q[1], 0); B.teil(rohr([g - UP * .3, g + UP * (q[2] + .15)], [.06, .05], 10), .22, .35); zyl(g, .14)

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
    s = V(cos(w) * .05, 0, 1); B.teil(rohr([o, o + s * h], [.03, .022], 8), .25, .3); B.teil(rohr([o + s * (h - .1) - V(.04, 0, 0), o + s * (h - .1) + V(.75, 0, .03)], [.016, .012], 8), .25, .3); tuch(L, o + s * (h - .12) + V(.36, 0, 0), .68, h * .72, ton, .22, V(1, 0, 0), .6); zyl(o, .12)

def hain():
    """Bambushain: dichter Ring, drei Staemmegruppen im Feld, Trittsteine"""
    anfang(21); B, R, L = Bau(), Roh(), Roh(); H = boden(B, False); auf = lambda x, y: V(x, y, H(x, y)); pfade(R)
    for x, y in ((-4.6, .9), (4.3, -1.9), (.9, 4.6), (-2.6, -4.7)):
        for _ in range(6): bambus(B, L, auf(x + Z.normal(0, .27), y + Z.normal(0, .27)), Z.uniform(3., 4.8), Z.uniform(.02, .14), Z.uniform(0, TAU))
        zyl((x, y), .62)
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

def grabstein(B, p, s=1., art=0):
    M = rot((cos(Z.uniform(0, TAU)), sin(Z.uniform(0, TAU)), 0), Z.uniform(0, .11)) @ rot(UP, Z.normal(0, .12)); q = lambda z, m, t, f=.03: B.teil(quader(p + M @ V(0, 0, z * s), V(*m) * s, M), t, .2, fase=f, winkel=50); t = Z.uniform(.58, .8)
    q(.08, (.92, .74, .24), t * .9); q(.29, (.66, .52, .2), t)
    if art == 0: q(.86, (.36, .31, .98), t, .045); q(.9, (.17, .325, .6), .22, 0); zyl(p, .5 * s)
    elif art == 1:
        for z, r in ((.52, .22), (.86, .12), (1.06, .17)): B.teil(kugel(p + M @ V(0, 0, z * s), (r * s, r * s, r * .85 * s), 18, 12), t, .2)
        q(.76, (.5, .5, .1), t); zyl(p, .5 * s)
    else: B.teil(rohr([p + M @ V(0, 0, z * s) for z in (.38, .5, .9, 1.25, 1.36)], [(.2 * s, .11 * s), (.27 * s, .13 * s), (.28 * s, .13 * s), (.2 * s, .11 * s), (.07 * s, .05 * s)], 20, eck=.8), t, .2, winkel=30); zyl(p, .48 * s)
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
    p = V(8.9, 6.3, 0); B.teil(rohr([p + V(0, y, 1.05) for y in (-.42, -.4, 0, .4, .42)], [.5, .56, .66, .56, .5], 28, seite=(1, 0, 0)), .22, .35, winkel=40)      # grosse Trommel
    for s in (1, -1): B.teil(rohr([p + V(0, s * .425, 1.05), p + V(0, s * .44, 1.05)], [.5, .49], 28), .95, 0); B.teil(quader(p + V(0, s * .3, .3), (1.1, .1, .6)), .3, .35)
    zyl(p, .75); streu(R, L, auf, 160, 150, 60, lambda x, y: math.hypot(x, y) > 11); pfeile(B, R, auf, 26); schnur(B, V(-2.7, 9.9, 3.25), V(2.7, 9.9, 3.25), 4, .3, False); fertig(B, R, L, "burg", "burg_laub")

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

ALLE = {"schrein": schrein, "hain": hain, "graeber": graeber, "garten": garten, "burg": burg, "tor": tor}
for n in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ALLE): ALLE[n]()
