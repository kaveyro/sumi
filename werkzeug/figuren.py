# Baut Ninja und Samurai.   blender -b --factory-startup -P werkzeug/figuren.py
# Entwurf: klare, spitze Silhouetten. Ninja mit Fuchsmaske, Oni im Helm, Ronin mit offenem Gesicht, Tengu mit Federn und weisser Maehne.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bau import *
from math import sin, cos, pi, radians as rad
from mathutils.bvhtree import BVHTree
KN = ["becken", "bauch", "brust", "kopf", "armR", "unterR", "handR", "armL", "unterL", "handL", "beinR", "schienR", "fussR", "beinL", "schienL", "fussL", "schossV", "schossH", "schossR", "schossL", "sodeR", "sodeL"]
AR = V(sin(rad(40)), 0, -cos(rad(40)))
def gelenke(sch=.2, hue=.1):
    J = {"becken": V(0, 0, .93), "bauch": V(0, 0, 1.06), "brust": V(0, 0, 1.24), "kopf": V(0, .005, 1.5)}
    for n, s in (("R", 1), ("L", -1)):
        S = V(s, 1, 1); a = V(sch, 0, 1.42); e = a + AR * .285 + V(0, -.012, 0); h = e + AR * .265 + V(0, .012, 0)
        for k, p in (("arm", a), ("unter", e), ("hand", h), ("bein", V(hue, 0, .89)), ("schien", V(hue + .015, .02, .48)), ("fuss", V(hue + .02, -.01, .085)), ("sode", a)): J[k + n] = p * S
    for k, p in (("V", V(0, .12, .98)), ("H", V(0, -.12, .98)), ("R", V(.15, 0, .98)), ("L", V(-.15, 0, .98))): J["schoss" + k] = p
    return J
fest = lambda k: (lambda p: {k: 1.})
def kette(ks, Js, r=.05):
    """weicher Uebergang an Gelenken: ks Knochen, Js die Punkte dazwischen samt Richtung"""
    def f(p):
        w = {ks[0]: 1.}
        for i, (j, d) in enumerate(Js):
            t = float(glatt(-r, r, (p - j) @ (d / np.linalg.norm(d))))
            w[ks[i]] *= 1 - t; w[ks[i + 1]] = t if i == 0 else t * w.get("_", 1)
            w["_"] = t
        w.pop("_"); return w
    return f
GR = {"rumpf": 0, "kopf": 1, "armR": 2, "armL": 3, "beinR": 4, "beinL": 5}
SEITEN = (("R", 1), ("L", -1))
def fein(pts, r, n):
    """Punkte und Radien auf n Ringe verteilen"""
    pts = np.array(pts, float); r = np.array(r, float); r = r[:, None] * [1, 1] if r.ndim == 1 else r; m = len(pts) - 1; t = np.linspace(0, m, n)
    return np.stack([np.interp(t, range(m + 1), pts[:, i]) for i in range(3)], 1), [tuple(np.interp(x, range(m + 1), r[:, i]) for i in range(2)) for x in t]

# ---------- Bausteine der neuen Formen
def straehne(a, m, b, breit, dick, quer=(1, 0, 0), n=8, voll=.55, spitz=.75):
    """Spitz zulaufender Keil mit rautenfoermigem Querschnitt: Haar, Federn, Hoerner, Hauer"""
    a, m, b = (np.array(x, float) for x in (a, m, b)); t = np.linspace(0, 1, n); P = [a * (1 - u) ** 2 + 2 * m * u * (1 - u) + b * u * u for u in t]
    f = [min(1, voll + 2.2 * u) * (1 - u) ** spitz + .02 for u in t]; return rohr(P, [(breit * x, dick * x) for x in f], 4, seite=quer)
def stufen(B, P, n, ton, rand, G, K, dick=.012, nv=9, hub=.007, nu=4, anteil=.76, art=0, kv=lambda v: 0):
    """Geschiftete Platten mit heller Kante. P(u, v) liefert Punkt und Aussenrichtung, u 0..1 abwaerts, v -1..1"""
    for k in range(n):
        for a, b, t, h, d in ((0, anteil, ton, 0, dick), (anteil - .03, 1, rand, .003, dick * 1.25)):
            Q = np.zeros((nu, nv, 3))
            for i in range(nu):
                x = a + (b - a) * i / (nu - 1)
                for j in range(nv): v = j / (nv - 1) * 2 - 1; p, o = P((k + x) / n + kv(v) * (x if k == n - 1 else 0), v); Q[i, j] = p + o * (hub * x + h)
            B.teil(platte(Q, d), t, art, G, K, winkel=30)
class Kopf:
    """Baut am Kopf in Kopfkoordinaten (Mitte = Augenhoehe) und vergroessert ihn etwas"""
    def __init__(s, B, mass=1.13): s.B = B; s.m = mass; s.K = fest("kopf")
    def teil(s, vf, ton, art=0, kante=None, winkel=35, gew=None, schatten=0.): s.B.teil((np.array(vf[0]) * s.m + V(0, .01, 1.652), vf[1]), ton, art, 1, gew or s.K, kante, winkel=winkel, schatten=schatten)
def vorn(vf):
    """Tastet eine Flaeche von vorn ab: (x, z) -> Punkt darauf"""
    T = BVHTree.FromPolygons([tuple(v) for v in vf[0]], [tuple(f) for f in vf[1]])
    def f(x, z):
        for d in (0, .004, -.004, .01, -.01):
            o = T.ray_cast((x * (1 - abs(d) * 9), 1, z + d), (0, -1, 0))[0]
            if o is not None: return V(x, o[1], z)
        return V(x, 0, z)
    return f
def strich(H, F, a, b, dick, ton, kante=None, bogen=0., form="spitz", ab=.0022, art=0, n=11, schatten=0.):
    """Aufgemalter Strich zwischen zwei Punkten (x, z) auf der Flaeche F. form: spitz = Mandel, keil = vorn dick, gleich"""
    a, b = np.array(a, float), np.array(b, float); d = b - a; q = np.array([-d[1], d[0]]) / (np.linalg.norm(d) + 1e-9); P = np.zeros((3, n, 3))
    if q[1] < 0: q = -q
    for j in range(n):
        t = j / (n - 1); w = {"spitz": max(0, sin(pi * t)) ** .75, "keil": (1 - t) ** .8 * min(1, .35 + t * 6), "gleich": 1.}[form]; o = a + d * t + q * bogen * 4 * t * (1 - t)
        for i in range(3): p = o + q * dick * (w + .03) * (i - 1); P[i, j] = F(p[0], p[1]) + V(0, ab, 0)
    H.teil(platte(P, .003), ton, art, kante, 60, schatten=schatten)
def gesichtsplatte(z, b, t, w1, relief=lambda w, z: 0., nw=33, nz=22, dick=.008):
    """Maske: Hoehen z, halbe Breite b, Tiefe t (Stuetzstellen von oben nach unten), Relief nach vorn"""
    zz = np.linspace(z[0], z[-1], nz); x = lambda w: np.interp
    P = [[V(sin(w) * np.interp(-q, [-a for a in z], b), cos(w) * np.interp(-q, [-a for a in z], t) + relief(w, q), q) for w in np.linspace(-w1, w1, nw)] for q in zz]; return platte(P, dick)

# ---------- Koerperteile
def faust(B, J, n, s, ton, haut):
    h = J["hand" + n]; g = V(0, 1, 0); d = AR * V(s, 1, 1); q = np.cross(d, g); R = np.stack([q, g, d], 1); K = fest("hand" + n); G = GR["arm" + n]
    B.teil(quader(h + d * .05, (.046, .086, .082), R), ton, .55 if ton < .5 else 0, G, K, fase=.014, seg=2)
    for i in range(4): B.teil(quader(h + d * .075 + g * (-.034 + .023 * i) - q * .028, (.034, .02, .056), R), haut, 0, G, K, kante=.3, fase=.006, seg=2)
    B.teil(rohr([h + d * .03 + g * .035, h + d * .06 + g * .058 - q * .02, h + d * .085 + g * .05 - q * .045], [.016, .016, .01], 8), haut, 0, G, K, kante=.3)
def beine(B, J, weit, ton, falten=7, unten=.3, tief=.1, knie=1.):
    """Hose mit wenigen, scharfen Falten"""
    for n, s in SEITEN:
        b, k, f = J["bein" + n], J["schien" + n], J["fuss" + n]; W = kette(["becken", "bein" + n, "schien" + n], [(b + V(0, 0, .03), V(0, 0, -1)), (k, V(0, 0, -1))], .07)
        pts = [b + V(-s * .012, 0, .1), b + V(0, 0, .02), b * .7 + k * .3, b * .35 + k * .65, k + V(s * .008, .01, .02), k * .75 + f * .25 + V(s * .014, -.012, 0), k * .5 + f * .5 + V(s * .012, -.018, 0), k * (unten + .1) + f * (.9 - unten), k * unten + f * (1 - unten)]
        r = np.array([(.086, .108), (.108, .118), (.116, .122), (.114, .122), (.106, .12), (.112, .13), (.11, .128), (.07, .08), (.045, .05)]); r[2:7] *= weit; r[4] *= knie
        P, R = fein(pts, r, 22); ph = s * .7
        B.teil(rohr(P, R, 36, mod=lambda w, v: 1 + tief * float(glatt(.08, .5, v)) * (abs(((falten * w / TAU + ph + .5 * v) % 1) * 2 - 1) - .5)), ton, .3, GR["bein" + n], W, winkel=26)
def fuss(B, J, n, s, ton, sohle):
    f = J["fuss" + n]; G = GR["bein" + n]; K = fest("fuss" + n)
    pts = [f + V(0, -.07, -.035), f + V(0, -.05, -.03), f + V(0, .02, -.022), f + V(s * .004, .09, -.042), f + V(s * .006, .15, -.054), f + V(s * .006, .19, -.06)]
    B.teil(rohr(pts, [(.026, .03), (.036, .044), (.04, .05), (.045, .034), (.042, .022), (.02, .012)], 12, seite=(1, 0, 0)), ton, 0, G, K)
    B.teil(quader(f + V(s * .004, .055, -.077), (.1, .28, .016)), sohle, 0, G, K, fase=.006); B.teil(rohr([f + V(0, -.005, -.02), f + V(0, 0, .02)], [.05, .046], 12), sohle, 0, G, K)
def wickel(B, a, b, u0, u1, r0, r1, ton, G, K, n=5):
    """Bandage: schraeg ueberlappende Lagen"""
    d = (b - a) / np.linalg.norm(b - a)
    for i in range(n):
        u = u0 + (u1 - u0) * i / n; v = u0 + (u1 - u0) * (i + 1.12) / n; ra, rb = r0 + (r1 - r0) * i / n, r0 + (r1 - r0) * (i + 1) / n; B.teil(rohr([a + (b - a) * u, a + (b - a) * (u * .1 + v * .9), a + (b - a) * v], [(ra + .001, ra + .003), (rb + .006, rb + .008), (rb, rb + .002)], 14), ton - .06 * (i % 2), 0, G, K, kante=.62 + .05 * (i % 2), winkel=30)
def bandring(B, z, r, h, ton, K, G=0, n=28, rau=0.):
    zs = [z - h / 2, z - h / 2 + .005, z, z + h / 2 - .005, z + h / 2]; f = [.97, 1.03, 1.05, 1.03, .97]; B.teil(rohr([(0, 0, q) for q in zs], [(r[0] * a, r[1] * a) for a in f], n), ton, 0, G, K, winkel=30)
def seil(B, z, r, dick, ton, K, dreh=26):
    vs, fs = [], []; N = 84; M = 7
    for k in range(N):
        a = TAU * k / N; ax = V(cos(a), sin(a), 0); p = V(cos(a) * r[0], sin(a) * r[1], z)
        for m in range(M): b = TAU * m / M; q = dick * (1 + .3 * abs(sin(b * 1.0 + a * dreh / 2)) - .15); vs.append(p + ax * cos(b) * q + V(0, 0, 1) * sin(b) * q)
    fs = [(k * M + m, k * M + (m + 1) % M, ((k + 1) % N) * M + (m + 1) % M, ((k + 1) % N) * M + m) for k in range(N) for m in range(M)]; B.teil((np.array(vs), fs), ton, 0, 0, K, winkel=35)
SCH = lambda k, z0: (lambda p: {"schoss" + k: float(glatt(z0, z0 - .1, p[2])) + .001, "becken": 1 - float(glatt(z0, z0 - .1, p[2]))})
W0 = {"V": pi / 2, "H": -pi / 2, "R": 0, "L": pi}
def bahn(B, ton, wo, dreh, r0, r1, z0, z1, breite, spitze=.05, zack=0., dick=.012, saum=None, welle=.0, zu=.0, nv=13, nu=8, art=None):
    """Stoffbahn am Guertel: unten spitz oder ausgefranst, optional mit hellem Saum"""
    w0 = W0[wo] + dreh; P = np.zeros((nu, nv, 3))
    for i in range(nu):
        u = i / (nu - 1)
        for k in range(nv):
            v = k / (nv - 1) * 2 - 1; w = w0 + v * breite / 2 * (1 - zu * u); R = r0 + (r1 - r0) * u ** .85 + welle * u * cos(v * 7 + w0 * 3); P[i, k] = (cos(w) * R * 1.08, sin(w) * R * .94, z0 + (z1 - z0) * u - spitze * u * u * (1 - abs(v)) - (zack * u ** 3 if k % 2 else 0) * (.6 + .4 * sin(k * 2.3 + w0)))
    K = SCH(wo, z0); B.teil(platte(P, dick), ton, (0 if ton > .35 else .3) if art is None else art, 0, K, winkel=26)
    if saum is not None: Q = P[-3:].copy(); Q[0] = Q[0] * .35 + Q[1] * .65; Q[1] = Q[1] * .5 + Q[2] * .5; o = V(1, 1, 0) * .5; Q[..., :2] *= 1.012; B.teil(platte(Q, dick * 1.2), saum, 0, 0, K, winkel=26)
def scheide(B, pts, ton, band): B.teil(rohr(pts, [(.016, .026)] * (len(pts) - 1) + [(.01, .018)], 8), ton, 0, 0, fest("becken")); a, b = np.array(pts[1]), np.array(pts[2]); B.teil(rohr([a * .75 + b * .25, a * .6 + b * .4], [(.02, .031)] * 2, 8), band, 0, 0, fest("becken"))
def rumpf(B, J, ton, brust=1., art=.3):
    W = kette(["becken", "bauch", "brust"], [(J["bauch"], V(0, 0, 1)), (J["brust"], V(0, 0, 1))], .07)
    P, R = fein([(0, 0, z) for z in (.82, .88, .97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48, 1.51)], [(.115, .098), (.15, .12), (.142, .114), (.132, .108), (.15 * brust, .12), (.184 * brust, .134), (.19 * brust, .13), (.165, .11), (.088, .078), (.06, .064)], 24)
    B.teil(rohr(P, R, 30), ton, art, 0, W, winkel=34); return W
VORN = lambda x, z: math.sqrt(max(0, 1 - (x / .2) ** 2)) * float(np.interp(z, [.97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48], [.114, .108, .12, .134, .13, .11, .078]))
def kragen(B, W, ton, breit=.026, tief=.42, saum=None):
    for s, z0 in ((1, 0), (-1, .005)):
        for b, t, h in ((breit, ton, 0),) + (((breit * .3, saum, .005),) if saum is not None else ()):
            P = []
            for u in np.linspace(0, 1, 10): x = s * (.088 - .15 * u); z = 1.492 - tief * u; y = VORN(x, z) + .012 + z0 + h + .02 * (1 - u); P.append([V(x - b, y - .003, z - .014 * s), V(x, y + .003, z), V(x + b, y - .003, z + .014 * s)])
            B.teil(platte(P, .012), t, 0, 0, W, winkel=30)
def aermel(B, J, n, s, ton, r=(.05, .08, .08, .074, .066, .052, .038), bis=1., falte=.05, art=.3):
    a, e, h = J["arm" + n], J["unter" + n], J["hand" + n]; d = AR * V(s, 1, 1); W = kette(["brust", "arm" + n, "unter" + n], [(a - d * .02, d), (e, d)], .045); z = e + (h - e) * bis
    P, R = fein([a - d * .065, a - d * .005, a * .55 + e * .45, a * .2 + e * .8, e, e * .5 + z * .5, z], r, 18); B.teil(rohr(P, R, 18, mod=lambda w, v: 1 + falte * (abs(((9 * v + .3 * sin(w)) % 1) * 2 - 1) - .5)), ton, art, GR["arm" + n], W, winkel=28)
def armschiene(B, J, n, s, ton, rand, dorn=.07):
    e, h = J["unter" + n], J["hand" + n]; d = AR * V(s, 1, 1); q = np.cross(d, V(0, 1, 0)) * -s; K = fest("unter" + n); G = GR["arm" + n]
    def P(u, v): w = v * 1.25; o = q * cos(w) + V(0, 1, 0) * sin(w); return e + (h - e) * (.12 + .8 * u) + o * (.066 - .02 * u), o
    stufen(B, P, 3, ton, rand, G, K, nv=9, nu=3)
    if dorn: B.teil(straehne(e + q * .045 + d * .06, e + q * .08, e + q * .075 - d * (.02 + dorn), .032, .014, (0, 1, 0)), ton, 0, G, K)
def beinschiene(B, J, n, s, ton, rand, knie=True, stoffe=None):
    k, f = J["schien" + n], J["fuss" + n]; K = fest("schien" + n); G = GR["bein" + n]
    P = [[k + (f - k) * u + V(sin(w) * (.074 - .022 * u), .02 + cos(w) * (.092 - .034 * u) + .012 * math.exp(-(w / .35) ** 2), 0) for w in np.linspace(-1.35, 1.35, 13)] for u in np.linspace(.22, .97, 6)]; B.teil(platte(P, .013), ton, 0, G, K, winkel=22)
    for u in (.42, .78): q = k + (f - k) * u + V(0, .006, 0); r = .08 - .024 * u; B.teil(rohr([q - V(0, 0, .009), q + V(0, 0, .009)], [(r, r + .014)] * 2, 16), rand, 0, G, K)
    if knie:      # spitze Knieplatte
        Q = [[k + V(x * (1 - abs(z) ** 1.6) * .062, .11 + .035 * (1 - x * x) - .02 * abs(z), .02 + z * .085) for x in np.linspace(-1, 1, 7)] for z in np.linspace(-.97, .97, 9)]; B.teil(platte(Q, .012), rand if rand < .5 else ton, 0, G, kette(["bein" + n, "schien" + n], [(k, V(0, 0, -1))], .1), winkel=20)

# ---------- Koepfe
def kopfform(v):
    """Anime-Kopf: glatte Wangen, spitzes Kinn, kleine scharfe Nase"""
    x, y, z = v; r = v.copy(); k = float(glatt(.05, -1., z)); r[0] *= 1 - .5 * k; r[2] *= 1 + .06 * k
    if y > 0:
        r[1] *= 1 - .06 * (1 - abs(x)); r[1] -= .05 * math.exp(-((z - .02) / .16) ** 2) * (1 - math.exp(-(x / .2) ** 2))
        r[1] += .2 * math.exp(-(x / .1) ** 2) * math.exp(-((z + .2) / .13) ** 2) + .07 * math.exp(-(x / .1) ** 2) * math.exp(-((z + .02) / .14) ** 2); r[1] += .1 * math.exp(-(x / .25) ** 2 - ((z + .85) / .14) ** 2)
    return r
def schaedel(B, J, haut, schatten=0.):
    H = Kopf(B); B.teil(rohr([(0, -.002, 1.44), (0, 0, 1.5), (0, .006, 1.58)], [(.064, .064), (.05, .054), (.05, .058)], 12), haut, 0, 1, kette(["brust", "kopf"], [(J["kopf"], V(0, 0, 1))], .03), kante=.2, schatten=.35)
    f = kugel((0, 0, 0), (.084, .104, .124), 36, 26, kopfform); H.teil(f, haut, 0, .2, 60, schatten=schatten); return H, vorn(f)
def maehne(H, L, ton, kante, breit=.02, dick=.01, art=.7, schritt=.03):
    """L: Wurzel (Azimut 0 = vorn, Hoehe in Grad), Ziel, Bauch nach aussen, Breite"""
    for i, (az, el, ziel, bauch, b) in enumerate(L):
        d = V(sin(rad(az)) * cos(rad(el)), cos(rad(az)) * cos(rad(el)), sin(rad(el))); a = d * V(.086, .106, .128) * .94; z = np.array(ziel, float); m = (a + z) / 2 + d * bauch; q = np.cross(z - a, d); q /= np.linalg.norm(q) + 1e-9
        H.teil(straehne(a, m, z, breit * b, dick * b, q), ton, art, kante + schritt * (i % 3), 24)

def fuchskopf(B, J, hut="kasa"):
    H, F0 = schaedel(B, J, .1, .5)
    # Fuchsmaske: weiss, spitze Schnauze, schwarze Zeichnung, gluehende Schlitze. Dahinter ist nichts (die Figur wurde nie fertig gemalt).
    f = gesichtsplatte([.085, .05, .0, -.04, -.075, -.105, -.13], [.07, .086, .094, .084, .062, .04, .014], [.098, .112, .116, .113, .108, .102, .09], 1.32, lambda w, z: .062 * math.exp(-(w / .36) ** 2) * math.exp(-((z + .06) / .034) ** 2) + .024 * math.exp(-(w / .2) ** 2) * math.exp(-((z + .01) / .05) ** 2) + .01 * math.exp(-((abs(w) - .55) / .25) ** 2) * math.exp(-((z - .045) / .02) ** 2), 41, 30)
    H.teil(f, .97, 0, .5, 60); F = vorn(f); M = .5
    for s in (1, -1):
        strich(H, F, (s * .012, -.014), (s * .08, .036), .0125, .04, M, .004); strich(H, F, (s * .024, -.004), (s * .068, .026), .0052, .97, M, .003, ab=.0045, art=.65)
        strich(H, F, (s * .018, .03), (s * .07, .064), .006, .05, M, .006, "keil")      # Brauen
        for i in range(3): strich(H, F, (s * (.034 + .004 * i), -.05 - .017 * i), (s * (.082 - .013 * i), -.03 - .021 * i), .0042, .05, M, -.003, "keil")
        strich(H, F, (s * .001, -.085), (s * .042, -.07), .0028, .05, M, -.006, "keil")      # Mund
        for i in range(2): H.teil(straehne((s * .078, .035, .0 - .04 * i), (s * .105, .03, -.005 - .045 * i), (s * (.135 - .02 * i), -.005, .03 - .055 * i), .02, .008, (0, .3, 1)), .95, 0, .5)      # Backenspitzen
    for a, b, d in (((0, .034), (0, .082), .007), ((.012, .044), (.02, .072), .0035), ((-.012, .044), (-.02, .072), .0035)): strich(H, F, a, b, d, .05, M)
    H.teil(kugel((0, .176, -.052), (.011, .008, .008), 10, 8), .04, 0, .5)      # Nasenspitze
    H.teil(kugel((0, -.012, .006), (.093, .108, .13), 26, 18), .07, .7, .8, 60)      # Haar am Kopf
    maehne(H, [(a, 5, (sin(rad(a)) * .13, cos(rad(a)) * .15, -.1 - .03 * (i % 2)), .02, 1.) for i, a in enumerate((72, 95, 118, 142, 166, 190, 214, 238, 262, 288))], .06, .82, .024, .011)
    if hut == "fuchs":      # ohne Hut: Fuchsohren, hoher Zopf
        for s in (1, -1):
            H.teil(straehne((s * .058, -.005, .085), (s * .1, -.02, .17), (s * .088, -.05, .262), .062, .026, (1, 0, 0), 9, .8, .6), .97, 0, .5); H.teil(straehne((s * .06, .012, .1), (s * .096, .0, .165), (s * .087, -.035, .228), .032, .016, (1, 0, 0), 9, .8, .6), .3, 0, .4)
        for i, a in enumerate((-46, -24, 0, 24, 46)): H.teil(straehne((sin(rad(a)) * .02, -.09, .105), (sin(rad(a)) * .1, -.25, .17 - .02 * abs(i - 2)), (sin(rad(a)) * .2, -.36, -.12 - .05 * (i % 2)), .036, .018, (1, 0, 0), 10), .07, .7, .8 + .03 * (i % 3), 24)
        H.teil(rohr([(0, -.07, .09), (0, -.115, .118)], [.03, .034], 12), .9, 0, .3); return
    if hut == "kapuze":      # tiefe Kapuze, vorn spitz, hinten faellt sie in den Nacken
        for d, t, k in ((0, .1, .35), (.012, .085, .45)):
            P = [[V(sin(w) * (.128 + d) * (1 - .35 * u ** 3), -cos(w) * (.15 + d) * (1 - .25 * u ** 2) + .02 * u, -.16 + .36 * u ** .8 + .03 * (1 - abs(w) / 2.3) * u) for w in np.linspace(-2.25, 2.25, 31)] for u in np.linspace(0, .94, 12)]; H.teil(platte(P, .012), t, .3, k, 30)
        P = [[V(sin(w) * .1 * (1 - u) , -cos(w) * .118 * (1 - u) + .012, .178 + .05 * u) for w in np.linspace(-pi, pi, 31)] for u in np.linspace(0, 1, 5)]; H.teil(platte(P, .014), .1, .3, .35, 30)
        H.teil(straehne((0, -.05, .2), (0, -.14, .235), (0, -.25, .12), .06, .03, (1, 0, 0), 9, .9, .5), .1, .3, .35)
        for s in (1, -1): H.teil(rohr([(s * .1, .096, -.15), (s * .112, .088, -.02), (s * .09, .088, .1), (s * .04, .09, .178), (0, .092, .192)], [.011] * 5, 8), .9, 0, .6)
        return
    if hut == "horn":      # zwei geschwungene Hoerner und eine lange Maehne
        for s in (1, -1):
            H.teil(rohr([(s * .05, .05, .09), (s * .105, .07, .15), (s * .135, .05, .225), (s * .11, .01, .31), (s * .07, -.02, .36)], [.027, .025, .02, .012, .003], 12), .93, .55, .5); [H.teil(rohr([(s * x, y, z), (s * (x + .007), y, z + .012)], [r, r], 12), .12, 0, .3) for x, y, z, r in ((.088, .064, .13, .029), (.122, .063, .18, .0265))]
        maehne(H, [(a, 30 - 8 * (i % 3), (sin(rad(a)) * (.24 + .03 * (i % 2)), cos(rad(a)) * .26 - .05, -.2 - .07 * (i % 3)), .05, 1.4) for i, a in enumerate((64, 84, 104, 124, 144, 164, 184, 204, 224, 244, 264, 284, 298))], .93, .7, .034, .016); maehne(H, [(a, 62, (sin(rad(a)) * .17, cos(rad(a)) * .18 - .04, .1 - .04 * (i % 2)), .07, 1.3) for i, a in enumerate((40, 90, 140, 190, 240, 290, 330))], .9, .6, .034, .016); return
    if hut in ("bluete", "reiher", "kabuto", "krone"):      # Haar am Hinterkopf, darauf Kranz, Federschopf oder Helm
        for i, a in enumerate((-46, -24, 0, 24, 46)):
            if hut != "kabuto": H.teil(straehne((sin(rad(a)) * .02, -.09, .105), (sin(rad(a)) * .1, -.25, .17 - .02 * abs(i - 2)), (sin(rad(a)) * .2, -.36, -.12 - .05 * (i % 2)), .036, .018, (1, 0, 0), 10), .07, .7, .8 + .03 * (i % 3), 24)
        if hut == "bluete":      # Kranz aus Blueten und Blaettern
            for i, w in enumerate(np.linspace(0, TAU, 12)[:-1]):
                o = V(cos(w) * .122, -.012 + sin(w) * .142, .062 + .012 * sin(w * 3)); aus = V(cos(w), sin(w), .55); aus = aus / np.linalg.norm(aus); a_ = np.cross(aus, UP); a_ = a_ / np.linalg.norm(a_); b_ = np.cross(aus, a_); gr = .034 + .008 * (i % 3)
                for k in range(5): q = a_ * cos(k * TAU / 5 + i) + b_ * sin(k * TAU / 5 + i); H.teil(straehne(o, o + q * gr * .6 + aus * .014, o + q * gr + aus * .006, .03, .008, np.cross(aus, q), 6, .6, .9), .5 if i % 3 else .97, .9 if i % 3 else 0, .5)
                H.teil(kugel(o + aus * .014, (.011, .011, .011), 8, 6), .97 if i % 3 else .62, 0 if i % 3 else .55, .5)
                if i % 2 == 0: H.teil(straehne(o, o + a_ * .04 + aus * .02, o + a_ * .075 - UP * .02, .024, .006, b_, 7), .22, 0, .5)
        elif hut == "krone":      # gefaltete Papierkrone: Zacken, doppelter Rand, rotes Siegel vorn
            W = np.linspace(0, TAU, 57); r = lambda w, d=0.: V(cos(w) * (.128 + d), -.012 + sin(w) * (.15 + d), 0)
            zack = lambda w: .07 + .085 * abs(((w - pi / 2) / TAU * 7 + .5) % 1 * 2 - 1) ** .9
            H.teil(platte([[r(w, .018 * k) + V(0, 0, .055 + zack(w) * k) for w in W] for k in (0, .5, 1)], .006), .97, .2, .4, 25); H.teil(platte([[r(w, .007) + V(0, 0, .052 + .03 * k) for w in W] for k in (0, 1)], .007), .9, .2, .4, 25)
            for k in range(7): w = pi / 2 + (k + .5) * TAU / 7; H.teil(kugel(r(w, .02) + V(0, 0, .055 + .16), (.013, .013, .013), 8, 6), .62, .55, .5)
            H.teil(quader((0, .149, .1), (.05, .006, .05)), .5, .55, .5)
        elif hut == "reiher":      # drei lange Schmuckfedern und ein Stirnband
            H.teil(rohr([V(cos(w) * .1, -.01 + sin(w) * .128, .058 - .01 * sin(w)) for w in np.linspace(0, TAU, 33)], [.011] * 33, 8), .95, 0, .5)
            for x, l, h in ((0, .56, .1), (.03, .48, .06), (-.03, .5, .03), (.055, .36, .0), (-.055, .38, -.02)): H.teil(straehne((x, -.05, .1), (x * 2.6, -.22, .24 + h), (x * 4.5, -.14 - l, .1 + h), .03, .01, (1, 0, 0), 14, .9, .7), .97 if abs(x) < .05 else .1, 0, .6, 30)
            H.teil(kugel((0, -.02, .112), (.034, .03, .024), 12, 8), .62, .55, .5)
        else:      # Helm mit Nackenschirm und goldener Mondsichel
            z = np.linspace(0, 1, 10); H.teil(rohr([(0, -.012 - .01 * u, .035 + .16 * u) for u in z], [(.118 * math.sqrt(max(0, 1 - (u * .98) ** 2.6)) + .004, .138 * math.sqrt(max(0, 1 - (u * .98) ** 2.6)) + .004) for u in z], 36), .14, 0, .1, 26)
            for k in range(9): w = k * TAU / 9 + .2; H.teil(rohr([(cos(w) * .12 * math.sqrt(max(0, 1 - (u * .98) ** 2.6)), -.012 + sin(w) * .14 * math.sqrt(max(0, 1 - (u * .98) ** 2.6)), .037 + .163 * u) for u in np.linspace(0, .96, 8)], [.005] * 8, 6), .62, .55, .5)
            for i in range(4): P = [[V(sin(w) * (.125 + .022 * i + d), -cos(w) * (.145 + .024 * i + d) - .01, .045 - .05 * i - h) for w in np.linspace(-1.95, 1.95, 25)] for h, d in ((0, 0), (.034, .014), (.056, .026))]; H.teil(platte(P, .01), .15, 0, .3, 30); P = [[V(sin(w) * (.151 + .022 * i), -cos(w) * (.171 + .024 * i) - .01, .045 - .05 * i - h) for w in np.linspace(-1.95, 1.95, 25)] for h in (.046, .06)]; H.teil(platte(P, .008), .62, .55, .4, 30)
            P = [[V(sin(w) * (.125 + d), cos(w) * (.14 + d * 1.4) - .01, .05 - .012 * k) for w in np.linspace(-1.05, 1.05, 15)] for k, d in enumerate((0, .03, .05))]; H.teil(platte(P, .01), .16, 0, .3, 30)
            H.teil(rohr([V(sin(w) * .17, .15 + .02 * abs(sin(w)), .27 - cos(w) * .15) for w in np.linspace(-2.1, 2.1, 25)], [(.006 + .022 * cos(w * .72), .007) for w in np.linspace(-2.1, 2.1, 25)], 8, seite=(0, 1, 0)), .62, .55, .5); H.teil(kugel((0, .14, .1), (.022, .014, .022), 10, 8), .62, .55, .5)
        return
    if hut == "laterne":      # Papierlaterne statt Hut: leuchtet, Rippen, zwei dunkle Schlitze als Augen
        o = V(0, .02, .02); pr = [(z, .165 * math.sqrt(max(.0, 1 - (z / .235) ** 2)) + .035) for z in np.linspace(-.2, .2, 15)]; H.teil(rohr([o + V(0, 0, z) for z, r in pr], [(r, r * 1.02) for z, r in pr], 32), .97, .65, .3, 60)
        for z, r in pr[1:-1:2]: H.teil(rohr([o + V(cos(w) * r, sin(w) * r * 1.02, z) for w in np.linspace(0, TAU, 33)], [.005] * 33, 6), .2, 0, .4)
        for z, s in ((-.205, 1), (.205, -1)): H.teil(rohr([o + V(0, 0, z - .016), o + V(0, 0, z + .016)], [.095, .095], 28), .08, 0, .5, 30)
        H.teil(rohr([o + V(0, 0, .22), o + V(0, -.01, .28), o + V(0, .0, .3)], [.012, .012, .02], 8), .1, 0, .5)
        for s in (1, -1): P = [[o + V(sin(w) * .197, cos(w) * .2, zz + .045 * (w * s - .2)) for w in np.linspace(.16, .56, 7) * s] for zz in (-.012, .034)]; H.teil(platte(P, .008), .03, 0, .6)
        P = [[o + V(sin(w) * .196, cos(w) * .199, zz - .05 * abs(w)) for w in np.linspace(-.34, .34, 11)] for zz in (-.075, -.062)]; H.teil(platte(P, .008), .03, 0, .6)
        for s in (1, -1): H.teil(rohr([o + V(s * .05, -.07, -.21), o + V(s * .07, -.1, -.3), o + V(s * .065, -.1, -.36)], [.008, .018, .004], 8), .5, .9, .5)
        return
    if hut in ("pilz", "kerzen", "krabbe", "sonne", "schiff"):      # offenes Haar, darauf etwas, das dort nichts verloren hat
        for i, a in enumerate((-46, -24, 0, 24, 46)): H.teil(straehne((sin(rad(a)) * .02, -.09, .085), (sin(rad(a)) * .1, -.22, .1 - .02 * abs(i - 2)), (sin(rad(a)) * .17, -.27, -.16 - .05 * (i % 2)), .036, .018, (1, 0, 0), 10), .07, .7, .8 + .03 * (i % 3), 24)
        if hut == "pilz":      # Fliegenpilz: Hut, Punkte, Lamellen
            pr = [(-.012, .2), (.012, .232), (.05, .222), (.1, .18), (.14, .118), (.165, .05), (.17, .006)]; o = V(0, -.012, .075); H.teil(rohr([o + V(0, -.02 * (z / .17), z) for z, r in pr], [(r, r * 1.04) for z, r in pr], 36), .5, .9, .35, 50)
            H.teil(rohr([o + V(0, 0, -.05), o + V(0, 0, -.006)], [(.1, .11), (.19, .2)], 36), .93, 0, .4, 20); H.teil(rohr([o + V(0, 0, -.02), o + V(0, 0, -.012)], [(.215, .224)] * 2, 36), .12, 0, .4)
            for i in range(17): w = 2.4 * i; z = .024 + .128 * ((i * .618) % 1); r = float(np.interp(z, [q[0] for q in pr], [q[1] for q in pr])); g_ = .014 + .009 * (i % 3); H.teil(kugel(o + V(cos(w) * r, sin(w) * r * 1.04 - .02 * z / .17, z), (g_, g_, g_ * .8), 9, 7), .97, 0, .35, 60)
        elif hut == "kerzen":      # eiserner Reif mit drei Kerzen, wie um die Stunde des Ochsen
            ringe = [V(cos(w) * .122, -.012 + sin(w) * .142, .07) for w in np.linspace(0, TAU, 41)]; H.teil(rohr(ringe, [(.011, .016)] * 41, 8), .1, 0, .45)
            for i, w in enumerate((pi / 2, pi / 2 + 1.35, pi / 2 - 1.35)):
                p = V(cos(w) * .125, -.012 + sin(w) * .145, .075); h = .13 - .03 * (i > 0) + .012 * (i == 2); H.teil(rohr([p + V(0, 0, -.01), p + V(0, 0, .008)], [.03, .034], 12), .1, 0, .45); H.teil(rohr([p, p + V(0, 0, h * .6), p + V(0, 0, h)], [.021, .018, .019], 12), .96, 0, .4)
                for k in range(4): q = V(cos(k * 1.7 + i), sin(k * 1.7 + i), 0); H.teil(straehne(p + q * .018 + V(0, 0, h), p + q * .022 + V(0, 0, h * .8), p + q * .02 + V(0, 0, h * (.35 + .12 * k)), .012, .01, np.cross(q, UP), 5, .9, .7), .93, 0, .4)
                H.teil(rohr([p + V(0, 0, h + .004), p + V(0, 0, h + .028), p + V(.002, 0, h + .05), p + V(.006, 0, h + .088)], [.008, .018, .013, .001], 10), .97, .65, .1, 60)
            for s in (1, -1): H.teil(straehne((s * .1, .02, .07), (s * .14, .03, -.03), (s * .13, .02, -.16), .026, .006, (0, 1, 0), 9, .9, .9), .5, .9, .5)
        elif hut == "krabbe":      # eine Krabbe, die nicht gefragt hat
            o = V(0, .0, .135); H.teil(kugel(o, (.108, .078, .046), 20, 12), .5, .9, .35, 50); H.teil(kugel(o + V(0, .004, -.018), (.1, .074, .034), 20, 10), .95, 0, .4, 50)
            for s in (1, -1):
                H.teil(rohr([o + V(s * .03, .066, .02), o + V(s * .036, .08, .058)], [.007, .006], 8), .5, .9, .4); H.teil(kugel(o + V(s * .037, .082, .07), (.017, .017, .017), 10, 8), .04, 0, .3, 60); H.teil(kugel(o + V(s * .04, .096, .075), (.006, .005, .006), 8, 6), .97, 0, .3, 60)
                for k in range(3): y = .02 - .035 * k; H.teil(rohr([o + V(s * .09, y, .0), o + V(s * .15, y * 1.3, .03 - .008 * k), o + V(s * .168, y * 1.5, -.05), o + V(s * .15, y * 1.5, -.08)], [.011, .01, .007, .003], 8), .5, .9, .4)
                H.teil(rohr([o + V(s * .08, .05, .01), o + V(s * .15, .09, .03), o + V(s * .165, .13, .075)], [.015, .014, .018], 10), .5, .9, .4); p = o + V(s * .165, .14, .105)
                H.teil(kugel(p, (.034, .024, .042), 12, 9), .5, .9, .35, 50)
                for q_, l in ((.5, .1), (-.5, .08)): H.teil(straehne(p + V(s * q_ * .03, 0, .02), p + V(s * q_ * .1, .006, .055), p + V(s * q_ * .02, .01, .03 + l * .75), .026, .02, (1, 0, 0), 8, .9, .6), .5 if q_ > 0 else .95, .9 if q_ > 0 else 0, .4)
        elif hut == "sonne":      # Strahlenkranz hinter dem Kopf
            o = V(0, -.11, .06); [H.teil(rohr([o + V(cos(w) * r, 0, sin(w) * r) for w in np.linspace(0, TAU, 49)], [(d, .008)] * 49, 8, seite=(0, 1, 0)), t_, a_, .4) for r, d, t_, a_ in ((.2, .01, .62, .55), (.225, .004, .97, .65))]
            for i in range(24): w = TAU * i / 24 + pi / 2; l = (.14, .05, .09, .05)[i % 4]; q = V(cos(w), 0, sin(w)); H.teil(straehne(o + q * .23, o + q * (.23 + l * .5), o + q * (.24 + l), .024 if i % 2 == 0 else .013, .008, np.cross(q, V(0, 1, 0)), 6, .9, .9), .62 if i % 2 == 0 else .97, .55 if i % 2 == 0 else .65, .4)
            H.teil(rohr([V(cos(w) * .112, -.012 + sin(w) * .136, .066) for w in np.linspace(0, TAU, 33)], [.009] * 33, 8), .62, .55, .5); H.teil(rohr([(0, -.11, .0), (0, -.13, .07)], [.012, .012], 8), .1, 0, .4)
        else:      # gefaltetes Papierschiff
            o = V(0, .02, .085); D = lambda x, y, z: o + V(-y * 1.25, x, z)      # quer zum Kopf, damit man es von vorn erkennt
            for s in (1, -1):
                P = [[D(s * (.03 + .075 * v * (1 - abs(u) ** 2.2)), u * (.16 + .1 * v), .012 + .11 * v * (.75 + .5 * u * u)) for v in (0, .5, 1)] for u in np.linspace(-1, 1, 13)]; H.teil(platte(P, .006), .97, .1, .4, 24)
                P = [[D(s * .012 * (1 - v), u * .11 * (1 - v), .02 + .21 * v) for v in (0, .5, .96)] for u in np.linspace(-1, 1, 7)]; H.teil(platte(P, .006), .9, .1, .4, 24)
                for k in range(3): P = [[D(s * (.03 + .075 * v + .005), y_ + .03 * (k - 1), .02 + .1 * v) for v in (.35, .8)] for y_ in (-.008, .008)]; H.teil(platte(P, .003), .06, 0, .4, 24)
            H.teil(rohr([o + V(0, 0, .2), o + V(0, 0, .29)], [.004, .003], 6), .1, 0, .4); P = [[o + V(.1 * u, .003, .285 - .05 * v - .01 * sin(u * 5)) for v in (0, 1)] for u in np.linspace(0, 1, 6)]; H.teil(platte(P, .004), .5, .9, .4, 24)
        return
    o_ = .032
    if hut == "korb":      # Komuso: geflochtener Korb bis zum Kinn, hinter dem Schlitz glimmt es
        pr = [(z, float(np.interp(z, [-.175, -.1, .02, .1, .15, .185, .2], [.15, .155, .15, .136, .112, .07, .012]))) for z in np.linspace(-.175, .2, 17)]; vs = [V(cos(TAU * k / 48) * r * m, o_ + sin(TAU * k / 48) * r * m * 1.1, z) for i, (z, r) in enumerate(pr) for k in range(48) for m in (1 + .022 * (1 if (k // 2 + i) % 2 else -1),)]
        for g, tn in ((0, .84), (1, .52)): H.teil((np.array(vs), [(i * 48 + k, i * 48 + (k + 1) % 48, (i + 1) * 48 + (k + 1) % 48, (i + 1) * 48 + k) for i in range(16) for k in range(48) if (k // 3 + i // 2) % 2 == g]), tn, 0, .4, 40)
        H.teil(rohr([(0, o_, -.19), (0, o_, -.165)], [(.158, .174)] * 2, 36), .2, 0, .6, 30)
        P = [[V(sin(w) * .168, o_ + cos(w) * .18, z) for w in np.linspace(-.62, .62, 13)] for z in (-.005, .035)]; H.teil(platte(P, .008), .04, 0, .2)
        for s in (1, -1): P = [[V(sin(w) * .176, o_ + cos(w) * .189, z) for w in np.linspace(.17, .42, 5) * s] for z in (.006, .024)]; H.teil(platte(P, .006), .97, .65, .5)
        H.teil(rohr([(0, o_, .19), (0, o_, .212)], [.03, .02], 12), .12, 0); return
    # Kasa: spitz, geschwungen, hinten breit, vorn eingerissen, damit die Maske von oben zu sehen ist
    R = rot((1, 0, 0), .35); o = V(0, -.012, .066); n = 72; pr = [(1, 0), (.97, .008), (.8, .03), (.6, .058), (.4, .092), (.22, .135), (.1, .175), (.03, .2)]
    riss = lambda w: 1 - .5 * math.exp(-((w - pi / 2 - .1) / .5) ** 2) + .03 * sin(9 * w) * math.exp(-((w - pi / 2) / .7) ** 2) - .13 * max(0, 1 - abs(w - 3.9) / .1) - .1 * max(0, 1 - abs(w - 5.75) / .07)
    rad_ = lambda w, a: .262 * a * (1 + (riss(w) - 1) * float(glatt(.45, 1, a))) + .004 * (cos(18 * w) > 0) * a
    for innen in (0, 1):
        vs = []; fs = []
        for a, z in pr:
            for k in range(n): w = TAU * k / n; q = rad_(w, a); vs.append(R @ V(cos(w) * q, sin(w) * q, z - .012 * innen) + o)
        fs = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(len(pr) - 1) for k in range(n)] + [tuple(range(n))[::-1], tuple((len(pr) - 1) * n + k for k in range(n))]
        if not innen: vs0, fs0 = np.array(vs), fs
    m = len(vs0); ob = [f_ for f_ in fs0[:-2]]; inn = np.array(vs); fa = ob + [tuple(m + k for k in f_[::-1]) for f_ in ob] + [(k, m + k, m + (k + 1) % n, (k + 1) % n) for k in range(n)] + [fs0[-1], tuple(m + k for k in fs0[-1][::-1])]
    H.teil((np.vstack([vs0, inn]), fa), .93, .8, .35, 28)
    for a0, a1, t in ((.9, .97, .12), (.36, .44, .12)):      # schwarze Baender
        Q = [[R @ V(cos(w) * rad_(w, a) , sin(w) * rad_(w, a), np.interp(-a, [-x[0] for x in pr], [x[1] for x in pr]) + .003) + o for w in np.linspace(0, TAU, n + 1)] for a in (a1, (a0 + a1) / 2, a0)]; H.teil(platte(Q, .004), t, 0, .35, 40)
    H.teil(rohr([R @ V(0, 0, z) + o for z in (.188, .206, .222)], [.02, .016, .004], 8), .12, 0)
    for s in (1, -1): H.teil(rohr([(s * .1, .0, .05), (s * .092, .03, -.04), (s * .05, .055, -.12), (0, .07, -.142)], [.005] * 4, 6), .12, 0)

def onikopf(B, J):
    H, _ = schaedel(B, J, .08, .5)
    bra = lambda w, z: .026 * math.exp(-((z - .03 - .03 * (abs(w) - .3)) / .013) ** 2) * float(glatt(.0, .25, abs(w))) * float(glatt(1.1, .8, abs(w)))
    f = gesichtsplatte([.06, .02, -.02, -.06, -.1, -.14], [.092, .098, .1, .096, .08, .05], [.112, .116, .118, .12, .118, .104], 1.4, lambda w, z: bra(w, z) + .042 * math.exp(-(w / .2) ** 2) * math.exp(-((z + .028) / .02) ** 2) + .02 * math.exp(-((abs(w) - .55) / .2) ** 2) * math.exp(-((z + .035) / .02) ** 2) + .018 * math.exp(-(w / .3) ** 2) * math.exp(-((z + .125) / .015) ** 2) - .012 * math.exp(-(w / .45) ** 4) * math.exp(-((z + .08) / .016) ** 2), 41, 34)
    H.teil(f, .36, 0, .5, 60); F = vorn(f); M = .5
    for s in (1, -1):
        strich(H, F, (s * .014, -.006), (s * .074, .02), .012, .03, M); strich(H, F, (s * .022, -.002), (s * .064, .015), .0062, .97, M, .002, ab=.005, art=.65)
        for i in range(2): strich(H, F, (s * (.05 + .012 * i), -.035 - .012 * i), (s * (.09 - .004 * i), -.015 - .02 * i), .004, .75, M, 0, "keil")      # Zeichnung
        H.teil(straehne((s * .042, .112, -.098), (s * .056, .15, -.09), (s * .05, .142, -.03), .0095, .009), .97, 0)      # Hauer
        H.teil(straehne((s * .022, .118, -.066), (s * .024, .136, -.08), (s * .023, .13, -.11), .007, .006), .97, 0)
        H.teil(straehne((s * .012, .15, -.048), (s * .06, .15, -.05), (s * .12, .1, -.095), .011, .007, (0, 0, 1)), .95, 0)      # Schnurrbart
    strich(H, F, (-.052, -.082), (.052, -.082), .017, .03, M, -.004, "spitz", ab=.003, n=17)
    for i in range(7): x = (i - 3) * .0118; p = F(x, -.076); H.teil(rohr([p + V(0, .006, .008), p + V(0, .007, -.006)], [(.0052, .003), (.004, .003)], 4), .97, 0, .9)
    for i in range(5): x = (i - 2) * .018; H.teil(straehne((x, .11, -.13), (x * 1.3, .125, -.16), (x * 1.5, .11, -.2 + abs(x)), .012, .008), .93, .7, .7)      # Bart
    # Helm: Grate, tiefer Schirm, ausgestellter Nackenschutz, breite Sichelhoerner
    z = np.linspace(0, 1, 11); r = [math.sqrt(max(0, 1 - (u * .97) ** 2.4)) for u in z]; H.teil(rohr([(0, -.008 - .016 * u, .034 + .15 * u) for u in z], [(.12 * q + .004, .14 * q + .004) for q in r], 48, mod=lambda w, v: 1 + .05 * max(0, cos(8 * w)) ** 10 * (1 - v)), .15, 0, .1, 24)
    H.teil(straehne((0, -.024, .17), (0, -.03, .215), (0, -.035, .26), .02, .02), .95, 0)
    P = [[V(sin(w) * (.122 + .05 * u), -.008 + cos(w) * (.142 + .048 * u) + .018 * u * math.exp(-(w / .25) ** 2), .058 - .012 * u - .035 * u * abs(w)) for w in np.linspace(-1.0, 1.0, 17)] for u in (0, .33, .66, 1)]; H.teil(platte(P, .01), .1, 0, .15, 30)
    P = [[V(sin(w) * (.122 + .05 * u), -.008 + cos(w) * (.142 + .048 * u) + .018 * u * math.exp(-(w / .25) ** 2), .06 - .012 * u - .035 * u * abs(w)) for w in np.linspace(-1.0, 1.0, 17)] for u in (.86, .95, 1.04)]; H.teil(platte(P, .013), .9, 0, .9, 30)
    def N(u, v): w = pi + v * (pi - 1.08); o = V(sin(w), cos(w), 0); return V(sin(w) * (.128 + .125 * u ** 1.25), -.012 + cos(w) * (.144 + .115 * u ** 1.25), .034 - .15 * u + .05 * u * u + .03 * u * abs(v) ** 6), o
    stufen(H_(H), N, 4, .15, .85, 1, None, nv=27, nu=3, hub=.01, dick=.009)
    for s in (1, -1):
        P = [[V(s * (.13 + .085 * u), .07 + .03 * v + .045 * u, .032 - .034 * v * (1 - .6 * u) + .035 * u) for v in (-1, 0, 1)] for u in (0, .5, 1)]; H.teil(platte(P, .01), .9, 0)
        w = np.linspace(0, 1, 14); H.teil(rohr([(s * (.014 + .215 * sin(u * 2.0) ** 1.0), .15 - .03 * u, .07 + .36 * u ** 1.35) for u in w], [(.036 * min(1, .5 + 2 * u) * (1 - u) ** .65 + .001, .009 * (1 - .6 * u)) for u in w], 4, seite=(.75, 0, -.6)), .97, 0, None, 20)
    H.teil(kugel((0, .158, .072), (.034, .012, .034), 14, 10), .97, 0); H.teil(kugel((0, .166, .072), (.018, .01, .018), 10, 8), .06, 0)
class H_:
    """stufen() ruft teil mit Gruppe und Gewichten auf, am Kopf stehen beide fest"""
    def __init__(s, H): s.H = H
    def teil(s, vf, ton, art, G, K, winkel=30): s.H.teil(vf, ton, art, None, winkel)

def roninkopf(B, J, angst=False):
    H, F = schaedel(B, J, .86); M = .2
    for s in (1, -1):
        H.teil(kugel((s * .084, -.006, -.008), (.01, .022, .03), 10, 8), .84, 0, M)
        strich(H, F, (s * .013, -.007), (s * .063, .004), .0165 if angst else .0095, .98, M, .001, ab=.0014)                       # Auge
        strich(H, F, (s * (.032 if angst else .0295), -.0065), (s * (.043 if angst else .0465), -.0025), .0052 if angst else .0078, .05, M, 0, "spitz", ab=.0026); strich(H, F, (s * .036, .0005), (s * .0405, .0015), .0014 if angst else .0018, .98, M, 0, "spitz", ab=.0038, art=.65)
        strich(H, F, (s * .011, .004 if angst else -.003), (s * .072, .0165), .0038 if angst else .0046, .03, M, .0125 if angst else .0045, "spitz", ab=.0036)            # Lidstrich
        strich(H, F, (s * .02, -.0165), (s * .063, -.007), .0016, .1, M, -.0085 if angst else -.002, "spitz", ab=.0024)
        strich(H, F, (s * .011, .041 if angst else .0125), (s * .076, .034 if angst else .04), .0068, .04, M, .003, "keil", ab=.004)                  # Braue
        strich(H, F, (s * .058, -.028), (s * .036, -.062), .0022, .55, M, .003, "spitz")                       # Wange
    strich(H, F, (.004, -.036), (.0125, -.022), .0032, .42, M, 0, "spitz"); strich(H, F, (-.019, -.071), (.024, -.067), .0024, .05, M, .0015, "keil"); strich(H, F, (-.008, -.082), (.009, -.081), .0014, .5, M)
    strich(H, F, (.052, .058), (.024, -.052), .0032, .35, M, .004); strich(H, F, (.052, .058), (.024, -.052), .0011, .97, M, .004, ab=.0038)      # Narbe
    if angst:      # offener Mund
        strich(H, F, (-.022, -.0745), (.024, -.072), .0125, .04, M, -.002, ab=.0034); strich(H, F, (-.016, -.067), (.018, -.065), .0026, .97, M, .0, "gleich", ab=.0044)
    H.teil(kugel((0, -.02, .014), (.091, .108, .129), 28, 20), .06, .7, .8, 60)
    L = [(-62, 30, (-.108, .07, -.045), .022, 1.1), (-42, 48, (-.082, .118, .0), .03, 1.15), (-24, 55, (-.046, .138, .028), .034, 1.1), (-8, 58, (-.03, .15, .05), .036, 1.), (6, 58, (.016, .152, .012), .036, 1.15), (24, 55, (.056, .136, .034), .034, 1.1), (44, 46, (.092, .108, .0), .03, 1.1), (64, 28, (.112, .06, -.06), .022, 1.1)]
    L += [(s * a, e, (s * x, y, z), .025, 1.2) for s in (1, -1) for a, e, x, y, z in ((88, 20, .128, .0, -.075), (112, 25, .14, -.06, -.045), (138, 15, .1, -.13, -.09), (164, 10, .04, -.15, -.115), (80, 48, .15, .03, .055), (112, 55, .14, -.07, .1))]
    maehne(H, L, .06, .82, .024, .012)
    w = V(0, -.1, .112); H.teil(rohr([w + V(0, .016, -.012), w + V(0, -.012, .02)], [.03, .03], 10), .96, 0)      # Zopf, wild nach hinten
    for i, (x, y, z, b) in enumerate(((0, -.27, .13, 1.2), (.09, -.24, .16, 1.), (-.09, -.25, .15, 1.), (.15, -.19, .06, .95), (-.15, -.2, .07, .95), (.05, -.3, .03, 1.1), (-.06, -.3, .04, 1.1), (.0, -.27, -.05, 1.1), (.1, -.24, -.03, .9), (-.1, -.24, -.04, .9), (.04, -.15, .25, .8), (-.05, -.17, .24, .8))):
        z_ = V(x, y, z); d = z_ - w; q = np.cross(d, V(0, .3, 1)); H.teil(straehne(w + V(x * .1, -.012, .012), w + V(x * .45, -.075, .095), z_, .027 * b, .014 * b, q / np.linalg.norm(q)), .06, .7, .82 + .03 * (i % 3), 24)

def tengukopf(B, J):
    H, _ = schaedel(B, J, .1, .5)
    f = gesichtsplatte([.075, .03, -.01, -.05, -.09, -.13], [.08, .093, .096, .09, .068, .03], [.104, .114, .117, .115, .11, .096], 1.36, lambda w, z: .024 * math.exp(-((z - .034 - .035 * (abs(w) - .3)) / .014) ** 2) * float(glatt(.0, .2, abs(w))) * float(glatt(1.0, .7, abs(w))) + .016 * math.exp(-((abs(w) - .5) / .2) ** 2) * math.exp(-((z + .03) / .022) ** 2) + .012 * math.exp(-(w / .3) ** 2) * math.exp(-((z + .105) / .014) ** 2), 41, 30)
    H.teil(f, .42, 0, .5, 60); F = vorn(f); M = .5
    H.teil(rohr([(0, .1, -.026), (0, .14, -.02), (0, .19, -.006), (0, .24, .012), (0, .262, .021), (0, .27, .025)], [(.024, .02), (.018, .017), (.0155, .015), (.0165, .016), (.013, .013), (.004, .004)], 12), .42, 0, .5, 60)
    for s in (1, -1):
        strich(H, F, (s * .018, -.004), (s * .074, .018), .012, .03, M); strich(H, F, (s * .026, .0), (s * .064, .0135), .0062, .97, M, .002, ab=.005, art=.65)
        H.teil(straehne((s * .014, .128, .024), (s * .05, .15, .044), (s * .115, .095, .1), .016, .009, (0, 0, 1)), .97, .7, .9)      # Brauen
        H.teil(straehne((s * .008, .125, -.056), (s * .045, .145, -.055), (s * .1, .1, -.12), .013, .008, (0, 0, 1)), .97, .7, .9)
        strich(H, F, (s * .05, -.03), (s * .085, -.05), .003, .1, M, .002, "keil")
    strich(H, F, (-.036, -.078), (.036, -.078), .0065, .03, M, -.006, ab=.003)
    for i in range(5): x = (i - 2) * .016; H.teil(straehne((x, .1, -.105), (x * 1.4, .13, -.15), (x * 1.2, .1, -.225 + abs(x) * 1.6), .014, .009), .97, .7, .9 - .03 * (i % 2))
    H.teil(kugel((0, -.02, .012), (.092, .108, .13), 28, 20), .93, .7, .9, 60)
    L = [(s * a, e, (s * x, y, z), .03, b) for s in (1, -1) for a, e, x, y, z, b in ((62, 42, .13, .06, .0, 1.1), (84, 26, .155, .005, -.1, 1.25), (106, 30, .175, -.07, -.13, 1.3), (128, 22, .15, -.14, -.19, 1.3), (152, 18, .085, -.18, -.23, 1.3), (66, 62, .15, .03, .11, 1.), (100, 60, .17, -.07, .08, 1.1), (134, 56, .13, -.17, .05, 1.15), (164, 62, .05, -.2, .1, 1.1))] + [(180, 20, (0, -.2, -.26), .03, 1.4), (180, 85, (0, -.12, .2), .03, .9)]
    maehne(H, L, .95, .9, .027, .013, schritt=0)
    H.teil(rohr([(0, .075, .098), (0, .092, .122), (0, .1, .15)], [(.027, .02), (.03, .022), (.012, .01)], 6), .05, 0)      # Tokin
    H.teil(rohr([(0, -.004, .062), (0, -.004, .076)], [(.096, .118), (.093, .115)], 28), .08, 0)

# ---------- Koerper
def ninja(B, J, kleid="ninja"):
    dk = .1; voll = kleid == "ninja"; beine(B, J, 1.45 if kleid == "hakama" else .98, dk + .02, 6, .34, .12, .94)
    for n, s in SEITEN:
        k, f = J["schien" + n], J["fuss" + n]; fuss(B, J, n, s, .08, .75); wickel(B, k, f, .72 if kleid == "hakama" else .42, 1.0, .066 if kleid != "hakama" else .05, .04, .9, GR["bein" + n], fest("schien" + n), 6)
        if kleid in ("hakama", "moench"): continue
        Q = [[k + V(x * (1 - abs(z) ** 1.6) * .056, .108 + .03 * (1 - x * x) - .02 * abs(z), .02 + z * .078) for x in np.linspace(-1, 1, 7)] for z in np.linspace(-.97, .97, 9)]; B.teil(platte(Q, .012), .3, 0, GR["bein" + n], kette(["bein" + n, "schien" + n], [(k, V(0, 0, -1))], .1), winkel=20)
    W = rumpf(B, J, dk, .98); kragen(B, W, .3, .026, .42, .93)
    P = [[V(x, VORN(x, z) + .016 + d, z + .022 * q) for q, d in ((-1, 0), (0, .006), (1, 0))] for x, z in zip(np.linspace(.14, -.13, 11), np.linspace(1.4, 1.13, 11))]; B.teil(platte(P, .01), .22, 0, 0, W, winkel=30)      # Schwertgurt
    bandring(B, 1.035, (.146, .12), .105, .93, W); bandring(B, 1.035, (.154, .128), .022, .1, W)
    for s, l in ((1, .3), (-1, .24)):      # Knoten mit spitzen Enden
        B.teil(straehne((.0, -.125, 1.04), (s * .09, -.175, 1.11), (s * .15, -.16, 1.05), .032, .014, (0, 0, 1)), .93, 0, 0, fest("bauch")); B.teil(straehne((s * .01, -.135, 1.02), (s * .05, -.2, .9), (s * .1, -.2, 1.02 - l), .03, .008), .93, 0, 0, fest("schossH"))
    if kleid == "mantel":      # langer Mantel, vorn offen, hinten geschlitzt bis fast zum Boden, hoher Kragen
        for wo, d, br, r1, z1 in (("H", -.42, .9, .4, .2), ("H", .42, .9, .4, .2), ("R", 0, 1.05, .33, .24), ("L", 0, 1.05, .33, .24), ("V", -.72, .5, .27, .27), ("V", .72, .5, .27, .27)): bahn(B, dk + .03, wo, d, .15, r1, 1.02, z1, br, .03, .015, saum=.5, welle=.014)
        for s in (1, -1):
            P = [[V(s * (.1 + .05 * u) * cos(.25 + .9 * v), -.02 + (.12 + .03 * u) * (.9 - 1.9 * v), 1.44 + .15 * u - .05 * v) for u in np.linspace(0, 1, 5)] for v in np.linspace(0, 1, 8)]; B.teil(platte(P, .014), dk + .02, .3, 0, fest("brust"), winkel=30)
            P = [[V(x * s + d, VORN(x, z) + .022, z) for d in (-.03, .03)] for x, z in ((.045, 1.03), (.07, 1.15), (.095, 1.28), (.1, 1.4))]; B.teil(platte(P, .014), .5, 0, 0, W, winkel=30)
    elif kleid == "hakama":      # weite Hose, Bahnen wie Panzerlaschen, beide Schultern gepanzert
        for wo, d, br, r1, z1 in (("R", 0, .9, .24, .7), ("L", 0, .9, .24, .7), ("H", 0, 1., .25, .62)): bahn(B, .5, wo, d, .15, r1, 1.0, z1, br, .03, .0, saum=.93)
        for z in (1.1, 1.17, 1.24, 1.31): bandring(B, z, (float(np.interp(z, [1.06, 1.31], [.142, .2])), float(np.interp(z, [1.06, 1.31], [.118, .148]))), .05, .17, W); bandring(B, z + .027, (float(np.interp(z, [1.06, 1.31], [.146, .204])), float(np.interp(z, [1.06, 1.31], [.121, .151]))), .012, .9, W)
        seil(B, 1.0, (.166, .138), .026, .95, W)
    elif kleid == "moench":      # Robe bis zur Wade, helle Kesa quer ueber die Brust, grosse Gebetskette
        for wo, d, br, r1, z1 in (("V", -.4, .9, .27, .24), ("V", .4, .9, .27, .24), ("R", 0, 1., .29, .24), ("L", 0, 1., .29, .24), ("H", -.4, .9, .3, .2), ("H", .4, .9, .3, .2)): bahn(B, dk + .03, wo, d, .15, r1, 1.02, z1, br, .02, .0, saum=.3, welle=.01)
        P = []
        for u in np.linspace(0, 1, 15): x = .15 - .3 * u; z = 1.47 - .42 * u; P.append([V(x + a * .7, VORN(min(abs(x + a * .7), .17), z + a) + .028, z + a) for a in (-.07, -.035, 0, .035, .07)])
        B.teil(platte(P, .014), .9, 0, 0, W, winkel=30); P = [[V(-q[0] * .96, -abs(q[1]) * .98 - .012, q[2]) for q in r] for r in P]; B.teil(platte(P, .014), .9, 0, 0, W, winkel=30)
        ring = np.linspace(0, TAU, 17)[:-1]; [B.teil(kugel((cos(w) * .135, sin(w) * .115 + .045, 1.44 - .1 * sin(w) - .02), (.031, .031, .031), 10, 8), .2 if i % 4 else .95, 0, 0, fest("brust"), winkel=60) for i, w in enumerate(ring)]
    elif kleid == "feder":      # Federmantel
        for reihe, (m, l, z, r0, t) in enumerate(((17, .62, 1.3, .2, .1), (16, .5, 1.36, .195, .16), (14, .36, 1.42, .165, .1), (12, .22, 1.46, .12, .5))):
            for i in range(m):
                w = -pi / 2 + (i / (m - 1) * 2 - 1) * 2.15; ri = V(cos(w), sin(w) * .8, 0); p = V(0, 0, z) + ri * r0; q = p + ri * (.1 + .16 * l) + V(0, 0, -l * (1 - .12 * (i % 2))); B.teil(straehne(p, (p + q) / 2 + ri * .1 + V(0, 0, .04), q, .046, .008, np.cross(ri, UP), 8, .5, .55), t, .3 if t < .3 else 0, 0, fest("brust"), kante=.1 + .06 * ((i + reihe) % 3), winkel=20)
        for wo, d, br in (("V", -.4, .62), ("V", .4, .62), ("R", 0, .8), ("L", 0, .8), ("H", 0, .9)): bahn(B, dk + .03, wo, d, .145, .21, 1.0, .7, br, .1, .02, saum=.5)
    elif kleid == "mino":      # Regenmantel aus Stroh, drei Lagen, mit Kordel
        for reihe, (m, l, z, r0) in enumerate(((34, .6, 1.27, .19), (30, .46, 1.36, .19), (26, .32, 1.45, .13))):
            for i in range(m):
                w = -pi / 2 + (i / (m - 1) * 2 - 1) * 2.86; ri = V(cos(w), sin(w) * .8, 0); p = V(0, 0, z) + ri * r0; L_ = l * (1 - .1 * (i * 7 % 4)); q = p + ri * (.09 + .2 * l) + V(.02 * sin(i * 3.), 0, -L_); B.teil(straehne(p, (p + q) / 2 + ri * .07 + V(0, 0, .03), q, .026, .012, np.cross(ri, UP), 7, .5, .6), (.72, .9, .6, .82)[(i + reihe) % 4], 0, 0, fest("brust"), kante=.1 + .05 * ((i + reihe) % 3), winkel=24)
        seil(B, 1.43, (.135, .11), .018, .9, W); seil(B, 1.0, (.166, .138), .024, .9, W)
        for wo, d, br in (("V", -.4, .62), ("V", .4, .62), ("R", 0, .8), ("L", 0, .8), ("H", 0, .9)): bahn(B, dk + .03, wo, d, .145, .22, 1.0, .66, br, .1, .02, saum=.5)
    elif kleid == "happi":      # kurzer Festmantel: offen, farbige Bahnen, helle Saeume, breite Aermel
        for wo, d, br, r1, z1 in (("H", -.42, .9, .32, .66), ("H", .42, .9, .32, .66), ("R", 0, 1.05, .3, .67), ("L", 0, 1.05, .3, .67), ("V", -.7, .5, .25, .68), ("V", .7, .5, .25, .68)): bahn(B, .42, wo, d, .155, r1, 1.05, z1, br, .0, .0, dick=.016, saum=.95, welle=.012); K_ = SCH(wo, 1.0); w0 = W0[wo] + d; B.teil(platte([[V(cos(w0 + v) * R_ * 1.08, sin(w0 + v) * R_ * .94, z) for v in np.linspace(-br * .48, br * .48, 7)] for R_, z in ((.155 + (r1 - .155) * .5 + .012, 1.05 + (z1 - 1.05) * .55), (.155 + (r1 - .155) * .66 + .012, 1.05 + (z1 - 1.05) * .7))], .012), .5, .9, 0, K_, winkel=26)
        for s in (1, -1): P = [[V(x * s + d, VORN(x, z) + .026, z) for d in (-.034, .034)] for x, z in ((.03, .98), (.06, 1.15), (.085, 1.28), (.095, 1.42))]; B.teil(platte(P, .016), .96, 0, 0, W, winkel=30)
        P = [[V(x, -abs(.12 * math.sqrt(max(0, 1 - (x / .2) ** 2))) - .03, z) for x in np.linspace(-.11, .11, 9)] for z in (1.16, 1.25, 1.36)]; B.teil(platte([[V(q[0], q[1] - .01, q[2]) for q in r] for r in P], .012), .5, .9, 0, W, winkel=30)      # Feld auf dem Ruecken
        seil(B, 1.02, (.162, .134), .026, .96, W)
    elif kleid == "zettel":      # Mantel aus beschriebenem Papier
        for reihe, (m, l, z, r0) in enumerate(((17, .5, 1.0, .165), (18, .42, 1.14, .178), (17, .34, 1.27, .2), (14, .26, 1.4, .175))):
            for i in range(m):
                w = -pi / 2 + (i / m * 2 - 1) * pi * (.93 if reihe else 1.); ri = V(cos(w) * 1.05, sin(w) * .86, 0); t = np.cross(UP, ri); t = t / np.linalg.norm(t); L_ = l * (1 - .1 * ((i * 5 + reihe) % 3)); K_ = SCH("VRHL"[int(((w + 3 * pi / 4) % TAU) / (pi / 2)) % 4], .95) if reihe == 0 else fest("brust") if reihe > 1 else W
                f = lambda u, v, h=0.: V(0, 0, z - L_ * u) + ri * (r0 + .012 + (.13 * l / .5) * u ** 1.3 + h) + t * v * .036 + V(0, 0, .01 * v); B.teil(platte([[f(u, v) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 5)], .006), (.97, .9, .94)[(i + reihe) % 3], .1, 0, K_, winkel=20)
                for a_, b_, br_ in ((.3, .42, .5), (.48, .56, .7), (.64, .8, .18), (.84, .9, .5)): B.teil(platte([[f(u, v, .006) for v in (-br_, br_)] for u in (a_, b_)], .003), .5 if (i + reihe) % 4 == 0 else .06, .9 if (i + reihe) % 4 == 0 else 0, 0, K_, winkel=20)
        seil(B, 1.01, (.18, .15), .022, .2, W)
    elif kleid == "kittel":      # Arbeitskittel des Malers: lang, hell, vorn offen, voller Tuschflecken, Schuerze mit Pinseln
        for wo, d, br, r1, z1 in (("H", -.42, .9, .34, .36), ("H", .42, .9, .34, .36), ("R", 0, 1.05, .31, .38), ("L", 0, 1.05, .31, .38), ("V", -.72, .5, .26, .4), ("V", .72, .5, .26, .4)): bahn(B, .9, wo, d, .155, r1, 1.05, z1, br, .01, .0, dick=.014, saum=.08, welle=.014)
        bahn(B, .3, "V", 0, .17, .24, 1.06, .5, .95, .0, .0, dick=.014, saum=.55, welle=.006)
        for s in (1, -1): P = [[V(x * s + d, VORN(x, z) + .026, z) for d in (-.045, .045)] for x, z in ((.05, .98), (.08, 1.15), (.1, 1.28), (.1, 1.42))]; B.teil(platte(P, .016), .93, 0, 0, W, winkel=30)
        P = [[V(x, -abs(.12 * math.sqrt(max(0, 1 - (x / .2) ** 2))) - .03, z) for x in np.linspace(-.14, .14, 9)] for z in (1.06, 1.2, 1.38)]; B.teil(platte(P, .014), .92, 0, 0, W, winkel=30)
        for i in range(9): w = 2.4 * i; x = .11 * cos(w); z = 1.1 + .28 * ((i * .618) % 1); y = -abs(.12 * math.sqrt(max(0, 1 - (x / .2) ** 2))) - .046 if i % 2 else VORN(x, z) + .046; B.teil(kugel((x, y, z), (.018 + .014 * (i % 3), .004, .02 + .012 * (i % 2)), 10, 6), .04, 0, 0, W)
        for i, x in enumerate((-.05, -.015, .02, .055)): B.teil(rohr([V(x, VORN(x, 1.1) + .05, 1.02), V(x + .006 * (i - 1), VORN(x, 1.1) + .065, 1.2 + .03 * (i % 2))], [.007, .006], 6), .5 if i % 2 else .8, .55 if i % 2 else 0, 0, W); B.teil(rohr([V(x + .006 * (i - 1), VORN(x, 1.1) + .065, 1.2 + .03 * (i % 2)), V(x + .008 * (i - 1), VORN(x, 1.1) + .068, 1.25 + .03 * (i % 2))], [.011, .002], 6), .05, 0, 0, W)
        seil(B, 1.03, (.165, .137), .024, .2, W)
    elif kleid == "platte":      # volle Ruestung: geschuppter Panzer, Rockplatten, beide Schultern, Goldraender
        for z in (1.08, 1.14, 1.2, 1.26, 1.32, 1.38): r_ = (float(np.interp(z, [1.06, 1.34, 1.4], [.15, .212, .2])), float(np.interp(z, [1.06, 1.34, 1.4], [.126, .158, .15]))); bandring(B, z, r_, .056, .14, W, rau=.0); bandring(B, z - .027, (r_[0] + .005, r_[1] + .005), .012, .62, W)
        for wo in "VRHL":
            for i in range(3):
                z = .97 - .115 * i; r_ = .175 + .042 * i; w0 = W0[wo]; br = 1.22 - .05 * i; [B.teil(platte([[V(cos(w0 + v) * (r_ + q_) * 1.08, sin(w0 + v) * (r_ + q_) * .94, z - h_) for v in np.linspace(-br / 2, br / 2, 9)] for h_, q_ in hs], .014), tn, ar, 0, SCH(wo, .97), winkel=26) for hs, tn, ar in ((((0, 0), (.06, .016), (.118, .034)), .15, 0), (((.1, .036), (.124, .044)), .62, .55))]
        P = [[V(x, VORN(x, z) + .05, z) for x in np.linspace(-.05, .05, 5)] for z in (1.36, 1.3, 1.22)]; B.teil(platte(P, .012), .62, .55, 0, W, winkel=30); seil(B, 1.01, (.176, .148), .026, .95, W)
    elif kleid == "kimono":      # langes Hofgewand: drei Lagen, breiter Guertel, grosse Schleife im Ruecken
        for r_, z_, t_, sm in ((.0, .1, .95, None), (.014, .17, .12, .5), (.03, .36, .5, .95)):
            for wo, d, br in (("V", -.42, .88), ("V", .42, .88), ("R", 0, 1.02), ("L", 0, 1.02), ("H", -.4, .9), ("H", .4, .9)): bahn(B, t_, wo, d, .152 + r_, .25 + r_ * 1.2, 1.03, z_, br, .0 if t_ != .5 else .05, .0, saum=sm, welle=.008, art=.9 if t_ == .5 else None)
        for s in (1, -1):
            for x_, t_ in ((.0, .95), (.026, .5)): P = [[V(x * s + s * x_ + d, VORN(x + x_, z) + .022 + .006 * (x_ > 0), z) for d in (-.02, .02)] for x, z in ((.02, 1.12), (.045, 1.2), (.075, 1.3), (.09, 1.43))]; B.teil(platte(P, .014), t_, .9 if t_ == .5 else 0, 0, W, winkel=30)
        bandring(B, 1.075, (.168, .14), .15, .12, W); bandring(B, 1.075, (.176, .148), .034, .62, W); seil(B, 1.075, (.18, .152), .014, .95, W)
        for s in (1, -1):
            for l, h, t_ in ((.2, .1, .5), (.17, -.02, .95)): B.teil(straehne((s * .01, -.165, 1.1), (s * (l * .7), -.24, 1.13 + h), (s * l, -.19, 1.08 + h * .4), .075, .03, (0, 0, 1), 9, .9, .9), t_, .9 if t_ == .5 else 0, 0, W)
            B.teil(straehne((s * .02, -.165, 1.07), (s * .06, -.24, .86), (s * .09, -.25, .6), .06, .014, (1, 0, 0), 9, .9, .9), .5, .9, 0, fest("schossH"), kante=.95)
        B.teil(kugel((0, -.185, 1.1), (.04, .035, .045), 12, 8), .95, 0, 0, W)
    elif kleid == "pelz":      # Wolfsfell ueber den Schultern, der Kopf haengt auf der Brust
        for reihe, (m, l, z, r0) in enumerate(((30, .5, 1.22, .19), (30, .4, 1.31, .2), (28, .3, 1.39, .18), (24, .2, 1.46, .13), (20, .11, 1.5, .1))):
            for i in range(m):
                w = -pi / 2 + (i / (m - 1) * 2 - 1) * (2.5 if reihe < 3 else 3.1); ri = V(cos(w), sin(w) * .82, 0); p = V(0, 0, z) + ri * r0; L_ = l * (1 - .25 * ((i * 7 + reihe) % 5) / 4); q = p + ri * (.08 + .12 * l) + V(.03 * sin(i * 2.3), 0, -L_); B.teil(straehne(p, (p + q) / 2 + ri * .085 + V(0, 0, .035), q, .03, .016, np.cross(ri, UP), 7, .5, .7), (.14, .3, .2, .78)[(i * 3 + reihe) % 4], .7, 0, fest("brust"), kante=.12, winkel=24)
        k_ = V(.1, VORN(.1, 1.34) + .07, 1.34); B.teil(kugel(k_, (.055, .05, .07), 14, 10), .3, .7, 0, fest("brust")); B.teil(straehne(k_ + V(0, .02, -.02), k_ + V(0, .055, -.07), k_ + V(0, .05, -.13), .05, .04, (1, 0, 0), 8, .9, .6), .78, 0, 0, fest("brust")); B.teil(kugel(k_ + V(0, .062, -.125), (.014, .012, .012), 8, 6), .04, 0, 0, fest("brust"))
        for s in (1, -1): B.teil(straehne(k_ + V(s * .035, 0, .04), k_ + V(s * .05, .005, .085), k_ + V(s * .045, .0, .12), .032, .014, (1, 0, 0), 7, .9, .6), .2, 0, 0, fest("brust")); B.teil(kugel(k_ + V(s * .03, .045, .008), (.01, .006, .006), 8, 6), .97, .65, 0, fest("brust"))
        for wo, d, br in (("V", -.4, .62), ("V", .4, .62), ("R", 0, .8), ("L", 0, .8), ("H", 0, .9)): bahn(B, .24, wo, d, .145, .22, 1.0, .68, br, .12, .03, saum=.78)
        for i in range(5): x = -.09 + .045 * i; B.teil(straehne((x, VORN(x, 1.2) + .03, 1.2), (x, VORN(x, 1.2) + .05, 1.17), (x * 1.05, VORN(x, 1.2) + .035, 1.13), .012, .01, (1, 0, 0), 6, .9, .5), .95, 0, 0, W)
        seil(B, 1.01, (.166, .138), .022, .5, W)
    elif kleid == "binden":      # nur Binden, von den Knien bis zum Hals, lose Enden wehen nach hinten
        for i, z in enumerate(np.linspace(1.06, 1.43, 11)): r_ = (float(np.interp(z, [1.06, 1.31, 1.43], [.15, .206, .175])), float(np.interp(z, [1.06, 1.31, 1.43], [.125, .153, .13]))); nk = .016 * (1 if i % 2 else -1); ringe = [V(cos(w) * r_[0], sin(w) * r_[1], z + nk * cos(w + i)) for w in np.linspace(0, TAU, 33)]; B.teil(rohr(ringe, [(.021, .0075)] * 33, 8, seite=(0, 0, 1)), (.95, .86, .91)[i % 3], .1, 0, W, winkel=40)
        for n, s in SEITEN: k, f = J["schien" + n], J["fuss" + n]; b_ = J["bein" + n]; wickel(B, b_, k, .35, 1.0, .1, .068, .92, GR["bein" + n], fest("bein" + n), 7)
        for wo, d, br, z1 in (("H", -.4, .3, .42), ("H", .1, .26, .55), ("H", .5, .3, .36), ("R", .2, .28, .6), ("L", -.1, .3, .5), ("V", -.5, .24, .66), ("V", .3, .22, .72)): bahn(B, .93, wo, d, .15, .26, 1.02, z1, br, .06, .03, saum=.5, welle=.02)
        for s, l in ((1, .5), (-1, .36)): B.teil(straehne((s * .12, -.13, 1.4), (s * .2, -.3, 1.34), (s * .22, -.3 - l * .4, 1.3 - l), .036, .007, (1, 0, 0), 11, .9, .9), .93, 0, 0, fest("brust"), kante=.5)
        P = [[V(x, VORN(x, z) + .034, z) for x in np.linspace(-.035, .035, 5)] for z in (1.34, 1.3, 1.26)]; B.teil(platte(P, .006), .5, .9, 0, W, winkel=30)
    elif kleid == "jaeger":      # Umhang ueber einer Schulter, hoher Kragen, drei Gurte, am Guertel die Zeichen der Meister
        for lage_, (r_, z1, t_) in enumerate(((.0, .52, .5), (.022, .74, .13))):
            P = []
            for u in np.linspace(0, 1, 11):
                reihe = []
                for v in np.linspace(0, 1, 17): w = .95 + v * 3.5; R_ = .135 + r_ + .17 * u ** .7 + .018 * u * cos(v * 21); reihe.append(V(cos(w) * R_ * 1.12, sin(w) * R_ * .95, 1.47 - (1.47 - z1) * u * (.8 + .2 * sin(v * pi)) - (.035 * u ** 4 if int(v * 16) % 2 else 0)))
                P.append(reihe)
            B.teil(platte(P, .012), t_, .3 if t_ < .3 else .9, 0, kette(["brust", "bauch"], [(V(0, 0, 1.15), V(0, 0, -1))], .25), winkel=26)
        for d0, t_ in ((.0, .22), (.075, .3), (.15, .22)): P = [[V(x, VORN(x, z) + .018, z + .018 * q) for q in (-1, 0, 1)] for x, z in zip(np.linspace(-.15, .14, 11), np.linspace(1.42 - d0, 1.24 - d0, 11))]; B.teil(platte(P, .012), t_, 0, 0, W, winkel=30); z = 1.33 - d0; B.teil(quader((-.005, VORN(0, z) + .03, z), (.034, .01, .034)), .62, .55, 0, W)
        for wo, d, br, z1 in (("V", -.4, .6, .68), ("V", .4, .6, .68), ("R", 0, .85, .66), ("L", 0, .85, .66), ("H", 0, .95, .58)): bahn(B, .13, wo, d, .145, .22, 1.0, z1, br, .06, .02, saum=.5)
        for i, t_ in enumerate((.95, .5, .95)): x = .05 + .05 * i; B.teil(kugel((x, VORN(x, 1.0) + .05, .94 - .02 * (i % 2)), (.02, .01, .027), 10, 8), t_, .9 if t_ == .5 else 0, 0, fest("bauch")); B.teil(rohr([(x, VORN(x, 1.03) + .03, 1.02), (x, VORN(x, 1.0) + .048, .96)], [.004, .004], 6), .1, 0, 0, fest("bauch"))
        P = [[V(cos(w) * (.1 + .035 * u), sin(w) * (.095 + .03 * u) + .005, 1.47 + .1 * u) for w in np.linspace(pi * .62, pi * 2.38, 19)] for u in np.linspace(0, 1, 5)]; B.teil(platte(P, .012), .13, .3, 0, fest("brust"), winkel=30)
    if kleid in ("ninja",):
      for wo, d, br, r1, z1, sp in (("V", -.42, .62, .2, .66, .1), ("V", .42, .62, .2, .66, .1), ("R", 0, .85, .21, .68, .07), ("L", 0, .85, .21, .68, .07), ("H", -.36, .74, .27, .5, .14), ("H", .36, .74, .27, .5, .14)): bahn(B, dk + .03, wo, d, .145, r1, 1.0, z1, br, sp, .02, saum=.5, welle=.01)
    scheide(B, [V(-.145, .15, 1.03), V(-.165, .0, 1.0), V(-.19, -.25, .955), V(-.205, -.45, .935), V(-.21, -.6, .935)], .16, .93)
    a, b = V(.17, -.155, 1.06), V(-.2, -.175, 1.0); B.teil(rohr([a, (a + b) / 2, b], [(.02, .014)] * 2 + [(.012, .01)], 8, seite=(0, 0, 1)), .2, 0, 0, fest("bauch")); B.teil(rohr([a + V(.012, 0, .002), a + V(.13, .012, .022)], [.012, .014], 8), .9, 0, 0, fest("bauch"))      # kurze Klinge quer
    for n, s in SEITEN:
        aermel(B, J, n, s, dk, (.05, .078, .07, .062, .056, .05, .044) if kleid not in ("mantel", "moench", "happi", "kittel", "kimono") else (.05, .085, .085, .085, .09, .105, .12) if kleid not in ("happi", "kimono") else (.055, .09, .1, .11, .125, .14, .15), .5 if kleid not in ("mantel", "moench", "happi", "kimono") else .78 if kleid != "happi" else .62, .07); e, h = J["unter" + n], J["hand" + n]; wickel(B, e, h, .2, 1.0, .05, .034, .9, GR["arm" + n], fest("unter" + n), 6); faust(B, J, n, s, .12, .86)
        q = np.cross(AR * V(s, 1, 1), V(0, 1, 0)) * -s; P = [[e + (h - e) * (.22 + .66 * u) + (q * cos(w) + V(0, 1, 0) * sin(w)) * (.062 - .016 * u) for w in np.linspace(-.8, .8, 7)] for u in (0, .5, 1)]; B.teil(platte(P, .01), .2, 0, GR["arm" + n], fest("unter" + n), winkel=25)
    if kleid == "hakama": [sode(B, J, n, s, .16, .9, .26, 3, .09, .0) for n, s in SEITEN]
    if kleid == "platte": [sode(B, J, n, s, .15, .62, .3, 4, .11, .12) for n, s in SEITEN]
    a = J["armL"]; ab, aus = V(-.55, 0, -.835), V(-.835, 0, .55)      # eine Schulter gepanzert
    def Pn(u, v): return a + V(-.018, 0, .05) + ab * (.2 * u) + V(0, 1, 0) * v * (.085 + .035 * u) + aus * (.045 + .03 * u * u - .045 * v * v), aus
    if voll or kleid == "mantel": stufen(B, Pn, 3, .16, .9, GR["armL"], fest("sodeL"), nv=9, kv=lambda v: .22 * (1 - abs(v)))
    for i, (z, r0, d) in enumerate(((1.468, .1, .033), (1.508, .084, .028))):      # Schalwulst
        ring = [V(cos(q) * r0 * 1.05, sin(q) * r0 + .004, z + .012 * sin(2 * q + i) + .008 * sin(q)) for q in np.linspace(0, TAU, 33)[:-1]]; vs = []
        for k, p in enumerate(ring):
            q = TAU * k / 32; ax = V(cos(q), sin(q), 0)
            for m in range(8): b = TAU * m / 8; x = d * (1 + .2 * sin(2 * b + 4 * q + i)); vs.append(p + ax * cos(b) * x + V(0, 0, 1) * sin(b) * x * .85)
        fs = [(k * 8 + m, k * 8 + (m + 1) % 8, ((k + 1) % 32) * 8 + (m + 1) % 8, ((k + 1) % 32) * 8 + m) for k in range(32) for m in range(8)]; B.teil((np.array(vs), fs), .96, .25, 1, kette(["brust", "kopf"], [(V(0, 0, 1.5), V(0, 0, 1))], .06), winkel=34)

def sode(B, J, n, s, ton, rand, lang=.3, zahl=4, breit=.1, horn=.17):
    a = J["arm" + n]; ab, aus = V(s * .5, 0, -.866), V(s * .866, 0, .5); G = GR["arm" + n]; K = fest("sode" + n)
    def P(u, v): return a + V(s * .02, 0, .062) + ab * (lang * u) + V(0, 1, 0) * v * (breit + .05 * u) + aus * (.05 + .075 * u ** 1.6 - .05 * v * v), aus
    stufen(B, P, zahl, ton, rand, G, K, nv=11, kv=lambda v: .1 * abs(v) ** 2)
    if horn: B.teil(straehne(a + V(s * .0, 0, .07), a + V(s * .13, 0, .11), a + V(s * (.1 + horn), 0, .1 + horn * .75), .085, .016, (0, 1, 0)), ton, 0, G, K); B.teil(straehne(a + V(s * .02, 0, .085), a + V(s * .13, 0, .125), a + V(s * (.09 + horn), 0, .105 + horn * .72), .022, .014, (0, 1, 0)), rand, 0, G, K)

def oni(B, J):
    dk = .15; beine(B, J, 1.02, .42, 7, .3, .11)
    for n, s in SEITEN: fuss(B, J, n, s, .14, .7); beinschiene(B, J, n, s, dk, .88)
    W = rumpf(B, J, .4, 1.); n = 6; z0, z1 = 1.0, 1.47; pts, r, prof = [], [], lambda t: (np.interp(t, [0, .25, .65, .85, 1], [.16, .164, .212, .204, .15]), np.interp(t, [0, .25, .6, .85, 1], [.132, .136, .172, .155, .115]))
    for i in range(n):
        for a, m in ((0, 1.055), (.24, 1.05), (.26, 1.035), (1, 1.)): t = (i + a) / n; q = prof(t); pts.append((0, 0, z0 + (z1 - z0) * t - .0006 * (a == 1))); r.append((q[0] * m, q[1] * m))
    B.teil(rohr(pts, r, 32, eck=.9), lambda p: .88 if ((p[2] - z0) / (z1 - z0) * n + 1e-6) % 1 < .25 else dk, 0, 0, W, winkel=24)
    P = [[V(x * (1 - .45 * abs(z - 1.36) / .1), VORN(x, 1.36) + .05 - abs(x) * .12, z) for x in np.linspace(-.12, .12, 9)] for z in np.linspace(1.255, 1.445, 7)]; B.teil(platte(P, .016), .1, 0, 0, W, winkel=24)      # Brustplatte mit Grat
    B.teil(straehne((0, .19, 1.43), (0, .215, 1.34), (0, .185, 1.23), .034, .012), .93, 0, 0, W)
    for s in (1, -1):
        P = [[V(s * (.115 + d), y, z) for d in (-.022, 0, .022)] for y, z in ((.15, 1.38), (.105, 1.455), (.03, 1.49), (-.05, 1.49), (-.12, 1.43))]; B.teil(platte(P, .014), dk, 0, 0, fest("brust"), winkel=30)
    seil(B, 1.0, (.178, .148), .032, .95, W)
    for s in (1, -1):      # Papierstreifen am Seil
        P = [[V(s * .075 + s * o + x, .187 + .004 * i, z) for x in (-.02, .02)] for i, (z, o) in enumerate(((.99, 0), (.955, 0), (.954, .02), (.915, .02), (.914, .0), (.87, 0)))]; B.teil(platte(P, .005), .97, 0, 0, fest("schossV"), winkel=20)
    for wo, d, br in (("V", -.45, .74), ("V", .45, .74), ("R", 0, .78), ("L", 0, .78), ("H", -.45, .74), ("H", .45, .74)):
        w0 = W0[wo] + d
        def P(u, v, w0=w0, br=br): w = w0 + v * br / 2; o = V(cos(w), sin(w), 0); q = .165 + .125 * u ** .9; return V(cos(w) * q * 1.08, sin(w) * q * .95, .985 - .33 * u), o
        stufen(B, P, 4, dk, .88, 0, SCH(wo, .985), nv=9, nu=3, kv=lambda v: .2 * (1 - abs(v)))
    scheide(B, [V(-.17, .17, .985), V(-.19, .0, .955), V(-.215, -.25, .915), V(-.235, -.48, .90), V(-.24, -.64, .905)], .1, .93)
    for n, s in SEITEN: aermel(B, J, n, s, .42); armschiene(B, J, n, s, dk, .88, .09); faust(B, J, n, s, .12, .3); sode(B, J, n, s, dk, .88)

def ronin(B, J):
    ki, hk = .62, .13; beine(B, J, 1.16, hk, 8, .16, .2, 1.05)
    for n, s in SEITEN: fuss(B, J, n, s, .9, .5); k, f = J["schien" + n], J["fuss" + n]; wickel(B, k, f, .74, 1.0, .046, .04, .92, GR["bein" + n], fest("schien" + n), 3)
    W = rumpf(B, J, .84, 1.0, 0)      # nackte Brust, Bauchbinde
    for i in range(5): bandring(B, 1.075 + .038 * i, (np.interp(i, [0, 4], [.139, .163]), np.interp(i, [0, 4], [.113, .13])), .044, .95 - .07 * (i % 2), W)
    # Kimono: links angezogen, rechts von der Schulter gerutscht
    P = [];
    for z, w0, w1, d in ((1.0, .9, 5.1, .014), (1.1, .95, 5.0, .016), (1.2, 1.05, 4.75, .018), (1.3, 1.25, 4.5, .02), (1.38, 1.5, 4.35, .022), (1.44, 1.75, 4.2, .022), (1.49, 1.95, 4.1, .022)):
        rx, ry = np.interp(z, [.97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48, 1.5], [.142, .132, .15, .184, .19, .165, .1, .085]), np.interp(z, [.97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48, 1.5], [.114, .108, .12, .134, .13, .11, .08, .075]); P.append([V(cos(w) * (rx + d), sin(w) * (ry + d), z) for w in np.linspace(w0, w1, 25)])
    B.teil(platte(P, .014), ki, 0, 0, W, winkel=34); [B.teil(platte([[r[j] * V(m, m, 1) for j, m in ((q, 1.045), (q + d, 1.05))] for r in P], .01), .1, 0, 0, W, winkel=34) for q, d in ((0, 1), (24, -1))]
    bandring(B, 1.0, (.156, .128), .075, .1, W); bandring(B, 1.0, (.162, .134), .018, .93, W)
    for i, (d, z1, zk) in enumerate(((-.9, .62, .05), (-.2, .56, .06), (.55, .6, .05))): bahn(B, ki, "L" if i == 1 else ("V" if i == 0 else "H"), {0: .62, 1: 0, 2: -.62}[i], .158, .27, 1.0, z1, .95, .02, zk, saum=None, welle=.012)      # zerfetzter Saum
    bahn(B, ki - .06, "H", .45, .158, .26, 1.0, .66, .8, .02, .06); bahn(B, ki - .06, "R", -.2, .158, .24, 1.0, .74, .8, .02, .05)
    for wo, d in (("V", -.25), ("V", .3)): bahn(B, hk, wo, d, .15, .21, 1.0, .62, .62, .02, .0)
    scheide(B, [V(-.16, .17, .995), V(-.18, .0, .965), V(-.21, -.25, .925), V(-.23, -.48, .91), V(-.235, -.64, .915)], .08, .93); scheide(B, [V(-.13, .2, 1.03), V(-.17, .05, 1.0), V(-.215, -.2, .97), V(-.24, -.38, .96)], .3, .93)
    aermel(B, J, "R", 1, .84, (.045, .066, .056, .048, .046, .044, .032), 1., 0, 0); e, h = J["unterR"], J["handR"]; wickel(B, e, h, .18, 1.0, .047, .035, .95, GR["armR"], fest("unterR"), 6); wickel(B, J["armR"], e, .45, .72, .056, .05, .1, GR["armR"], fest("armR"), 2); faust(B, J, "R", 1, .84, .84)
    # weiter Aermel links
    a, e, h = J["armL"], J["unterL"], J["handL"]; d = AR * V(-1, 1, 1); WL = kette(["brust", "armL", "unterL"], [(a - d * .02, d), (e, d)], .045); P, R = fein([a - d * .07, a, a * .5 + e * .5, e, e * .55 + h * .45, e * .2 + h * .8], [(.05, .05), (.09, .092), (.092, .1), (.1, .118), (.112, .15), (.118, .172)], 14)
    B.teil(rohr(P, R, 20, mod=lambda w, v: 1 + .07 * v * sin(5 * w) + .04 * (abs(((7 * v) % 1) * 2 - 1) - .5)), ki, 0, GR["armL"], WL, winkel=28); B.teil(rohr([P[-1] - d * .03, P[-1] + d * .004], [(R[-1][0] * 1.05, R[-1][1] * 1.05)] * 2, 20, mod=lambda w, v: 1 + .07 * sin(5 * w)), .1, 0, GR["armL"], WL, winkel=28)
    aermel(B, J, "L", -1, .84, (.04, .05, .05, .046, .045, .042, .032), 1., 0, 0); faust(B, J, "L", -1, .84, .84); sode(B, J, "L", -1, .16, .9, .24, 3, .09, .1)

def tengu(B, J):
    dk = .11; beine(B, J, 1.12, .9, 7, .3, .16)
    for n, s in SEITEN: fuss(B, J, n, s, .12, .4); beinschiene(B, J, n, s, .14, .3, False); J_ = J["fuss" + n]; B.teil(quader(J_ + V(s * .004, .03, -.074), (.085, .03, .03)), .3, 0, GR["bein" + n], fest("fuss" + n), fase=.004)
    W = rumpf(B, J, .3); kragen(B, W, .93, .03, .44, .12)
    P = [];
    for z in np.linspace(.98, 1.47, 9): rx, ry = np.interp(z, [.97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48], [.142, .132, .15, .184, .19, .165, .1]), np.interp(z, [.97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48], [.114, .108, .12, .134, .13, .11, .08]); o = np.interp(z, [.98, 1.47], [.18, .62]); P.append([V(cos(w) * (rx + .012), sin(w) * (ry + .012), z) for w in np.linspace(pi / 2 + o, pi / 2 + TAU - o, 33)])
    B.teil(platte(P, .014), dk, .3, 0, W, winkel=34)
    seil(B, 1.0, (.156, .128), .024, .95, W, 30)
    for s in (1, -1):      # Bommeln der Bergmoenche
        for z, x in ((1.36, .085), (1.24, .07)): B.teil(kugel((s * x, VORN(x, z) + .034, z), (.032, .03, .032), 12, 9, lambda v: v * (1 + .1 * sin(9 * v[0] + 5) * sin(8 * v[2]))), .96, .7, 0, W, winkel=50)
        B.teil(rohr([(s * .02, .165, .98), (s * .035, .19, .9), (s * .03, .2, .82)], [.01, .011, .009], 6), .95, 0, 0, fest("schossV")); B.teil(straehne((s * .03, .2, .83), (s * .03, .205, .78), (s * .035, .2, .72), .02, .02), .95, 0, 0, fest("schossV"))
    for wo, d, br, z1 in (("V", -.45, .8, .72), ("V", .45, .8, .72), ("R", 0, .85, .7), ("L", 0, .85, .7), ("H", -.4, .85, .62), ("H", .4, .85, .62)): bahn(B, dk, wo, d, .152, .25, 1.0, z1, br, .05, .03, saum=.88)
    scheide(B, [V(-.16, .17, .99), V(-.18, .0, .96), V(-.21, -.25, .92), V(-.23, -.48, .905), V(-.235, -.64, .91)], .85, .1)
    for n, s in SEITEN:
        a = J["arm" + n]; aermel(B, J, n, s, dk, (.05, .082, .086, .09, .09, .07, .04), .7, .08); wickel(B, J["unter" + n], J["hand" + n], .55, 1.0, .05, .036, .9, GR["arm" + n], fest("unter" + n), 4); faust(B, J, n, s, .1, .3)
        for reihe, (m, l, up, t) in enumerate(((7, .3, -.05, .1), (6, .23, .05, .16), (5, .15, .12, .1))):      # Federmantel an den Schultern
            for i in range(m):
                w = (i / (m - 1) * 2 - 1) * 1.45; r = V(s * cos(w), sin(w), 0); p = a + V(-s * .035, 0, .055 + .012 * reihe) + r * .035; z = p + r * l * (.8 + .2 * cos(w)) + V(0, 0, up - .13 + .02 * (i % 2)); B.teil(straehne(p, (p + z) / 2 + V(0, 0, .06), z, .034, .007, np.cross(r, V(0, 0, 1)), 7, .5, .6), t, 0, GR["arm" + n], fest("sode" + n), kante=.1 + .06 * ((i + reihe) % 3), winkel=20)
    for reihe, (m, l, z, t) in enumerate(((7, .42, 1.36, .1), (6, .3, 1.42, .16))):      # Federn am Ruecken
        for i in range(m): x = (i / (m - 1) * 2 - 1); p = V(x * .13, -.115 + .02 * abs(x), z); q = p + V(x * .13, -.09 - .02 * reihe, -l * (1 - .25 * abs(x))); B.teil(straehne(p, (p + q) / 2 + V(0, -.05, .02), q, .036, .007, (1, 0, 0), 7, .5, .6), t, 0, 0, fest("brust"), kante=.1 + .06 * ((i + reihe) % 3), winkel=20)
    ring = np.linspace(0, TAU, 19)[:-1]      # Gebetskette
    for i, w in enumerate(ring): B.teil(kugel((cos(w) * .115, sin(w) * .1 + .025, 1.475 - .055 * sin(w) - .012), (.02, .02, .02), 8, 6), .95 if i % 6 else .5, 0, 0, fest("brust"), winkel=60)

def daemon(B, J):
    """Die Daemonenform: nackte, pechschwarze Haut mit gluehenden Rissen, Knochenplatten, Stacheln am Ruecken, Klauen, zerfetzter Schurz"""
    dk = .07; beine(B, J, .92, dk + .02, 5, .3, .16, .9); W = rumpf(B, J, dk, 1.1, 0)
    for s in (1, -1):      # Brust und Bauch, darunter Rippen aus Knochen
        P = [[V(s * (.012 + .135 * u), VORN(.012 + .135 * u, z) + .02 + .022 * sin(pi * u) * sin(pi * v), z) for u in np.linspace(0, 1, 7)] for v, z in zip(np.linspace(0, 1, 6), np.linspace(1.425, 1.29, 6))]; B.teil(platte(P, .016), dk + .05, 0, 0, W, winkel=24)
        for i in range(3): z = 1.262 - .052 * i; B.teil(straehne((s * .018, VORN(.02, z) + .016, z - .012), (s * .11, VORN(.11, z) + .05, z + .01), (s * .185, -.03, z + .05), .017, .012, (0, 0, 1)), .9, 0, 0, W)
        for i in range(2): z = 1.235 - .052 * i; B.teil(straehne((s * .01, VORN(.01, z) + .013, z - .01), (s * .09, VORN(.09, z) + .028, z + .008), (s * .15, .0, z + .045), .008, .006, (0, 0, 1)), .97, .65, 0, W)
    B.teil(straehne((0, .158, 1.44), (0, .168, 1.3), (0, .135, 1.08), .014, .01), .97, .65, 0, W)      # Glut, wo das Herz sitzt
    for a, b in (((-.1, 1.42), (-.03, 1.33)), ((.11, 1.39), (.035, 1.34)), ((-.12, 1.33), (-.04, 1.31))): B.teil(straehne((a[0], VORN(a[0], a[1]) + .03, a[1]), ((a[0] + b[0]) / 2, VORN(b[0], 1.37) + .045, (a[1] + b[1]) / 2 - .01), (b[0], VORN(b[0], b[1]) + .04, b[1]), .008, .006), .97, .65, 0, W)
    for i, (z, l) in enumerate(((1.47, .17), (1.39, .24), (1.3, .25), (1.2, .2), (1.1, .14))):      # Stacheln am Ruecken
        B.teil(straehne((0, -.09, z), (0, -.15 - l * .5, z + .01), (0, -.11 - l, z + .13 + .02 * i), .034, .026), .16, 0, 0, W); B.teil(straehne((0, -.1, z - .012), (0, -.15 - l * .5, z - .006), (0, -.11 - l * .92, z + .11 + .02 * i), .012, .03), .97, .65, 0, W)
    bandring(B, 1.01, (.158, .13), .07, .5, W); bandring(B, 1.01, (.164, .136), .02, .9, W)
    for wo, d, br, r1, z1, sp, z_ in (("V", 0, .8, .2, .52, .2, .09), ("H", -.4, .7, .3, .36, .18, .12), ("H", .4, .7, .3, .36, .18, .12), ("R", 0, .7, .24, .66, .16, .1), ("L", 0, .7, .24, .66, .16, .1)): bahn(B, .5, wo, d, .15, r1, 1.0, z1, br, sp, z_, art=.9, welle=.02)
    for n, s in SEITEN:
        aermel(B, J, n, s, dk, (.055, .092, .082, .07, .07, .06, .046), 1., .1, 0); e, h = J["unter" + n], J["hand" + n]; a = J["arm" + n]; d = AR * V(s, 1, 1); q = np.cross(d, V(0, 1, 0)) * -s; G = GR["arm" + n]; K = fest("hand" + n); g = V(0, 1, 0)
        for i in range(3): u = .15 + .28 * i; p = e + (h - e) * u; B.teil(straehne(p + q * .04, p + q * .1 - d * .01, p + q * (.13 + .02 * (i == 0)) - d * (.1 + .03 * (2 - i)), .03, .018, (0, 1, 0)), .86, 0, G, fest("unter" + n))      # Dornen am Unterarm
        for w in (-.5, .55): B.teil(straehne(e + d * .02 + (q * cos(w) + g * sin(w)) * .064, e + d * .12 + (q * cos(w + .5) + g * sin(w + .5)) * .07, h + (q * cos(w) + g * sin(w)) * .045, .008, .006), .97, .65, G, fest("unter" + n))
        B.teil(quader(h + d * .05, (.05, .09, .085), np.stack([np.cross(d, g), g, d], 1)), dk, 0, G, K, fase=.016, seg=2)
        for i in range(4): o = h + d * .08 + g * (-.039 + .026 * i); B.teil(straehne(o, o + d * .075 + q * .018, o + d * .15 - q * .035, .016, .015, (0, 1, 0)), .9 if i % 2 else .84, 0, G, K)      # Klauen
        B.teil(straehne(h + d * .03 + g * .04, h + d * .07 + g * .085, h + d * .13 + g * .06 - q * .05, .016, .015), .88, 0, G, K)
        for i, (y, l) in enumerate(((-.055, .15), (.01, .24), (.07, .17))): o = a + V(s * .01, y, .055); B.teil(straehne(o, o + V(s * .07, 0, .05), o + V(s * (.06 + l * .55), y * .4, l), .045, .03, (0, 1, 0)), .9, 0, G, fest("sode" + n))      # Schulterhoerner
        b, k, f = J["bein" + n], J["schien" + n], J["fuss" + n]; B.teil(straehne(k + V(0, .08, -.06), k + V(0, .15, .0), k + V(0, .17, .12), .05, .022), .9, 0, GR["bein" + n], fest("schien" + n)); fuss(B, J, n, s, dk, .1)
        for x in (-.03, 0, .03): o = f + V(s * .006 + x, .15, -.055); B.teil(straehne(o, o + V(x * .4, .05, .018), o + V(x * .7, .105, -.03), .015, .014), .9, 0, GR["bein" + n], fest("fuss" + n))
        B.teil(straehne(f + V(0, -.06, .03), f + V(0, -.11, .06), f + V(0, -.15, .14), .02, .016), .9, 0, GR["bein" + n], fest("fuss" + n)); B.teil(straehne(k * .9 + f * .1 + V(s * .05, .07, 0), k * .5 + f * .5 + V(s * .055, .06, 0), k * .15 + f * .85 + V(s * .03, .05, 0), .009, .007), .97, .65, GR["bein" + n], fest("schien" + n))
def daemonkopf(B, J):
    H, _ = schaedel(B, J, .06, .3); M = .5
    bra = lambda w, z: .034 * math.exp(-((z - .036 - .05 * (abs(w) - .3)) / .013) ** 2) * float(glatt(.0, .2, abs(w))) * float(glatt(1.15, .8, abs(w)))
    f = gesichtsplatte([.085, .04, -.02, -.06, -.1, -.15], [.07, .095, .102, .094, .07, .03], [.108, .116, .118, .12, .124, .118], 1.35, lambda w, z: bra(w, z) + .03 * math.exp(-(w / .16) ** 2) * math.exp(-((z + .03) / .024) ** 2) + .016 * math.exp(-((abs(w) - .6) / .18) ** 2) * math.exp(-((z + .03) / .018) ** 2) - .02 * math.exp(-(w / .5) ** 4) * math.exp(-((z + .088) / .02) ** 2), 41, 34)
    H.teil(f, .95, 0, .5, 60); F = vorn(f)
    for s in (1, -1):
        strich(H, F, (s * .012, -.008), (s * .078, .03), .015, .03, M); strich(H, F, (s * .018, -.003), (s * .07, .024), .0085, .97, M, .002, ab=.005, art=.65)
        strich(H, F, (s * .05, -.03), (s * .062, -.125), .006, .5, M, .006, "keil", art=.9); strich(H, F, (s * .028, .05), (s * .016, .084), .006, .5, M, 0, "keil", art=.9); strich(H, F, (s * .07, -.03), (s * .085, -.07), .005, .5, M, 0, "keil", art=.9)      # Kriegsbemalung in Rot
        H.teil(straehne((s * .04, .114, -.11), (s * .058, .16, -.1), (s * .052, .15, -.015), .012, .011), .97, 0); H.teil(straehne((s * .024, .122, -.074), (s * .026, .142, -.095), (s * .024, .13, -.14), .009, .008), .97, 0)      # Hauer
        # grosse Hoerner: nach aussen, dann hoch und wieder zusammen, mit Ringen und Glut an der Wurzel
        w = np.linspace(0, 1, 18); P = [(s * (.045 + .2 * sin(u * 2.3)), .06 - .1 * u, .1 + .1 * u + .36 * u ** 1.7) for u in w]; H.teil(rohr(P, [((.04 * (1 - u) ** .7 + .001) * (1 + .09 * (i % 2)), (.036 * (1 - u) ** .7 + .001) * (1 + .09 * (i % 2))) for i, u in enumerate(w)], 8), .13, 0, None, 20); [H.teil(rohr([P[k], (np.array(P[k]) * .6 + np.array(P[k + 1]) * .4)], [(.043 - .0022 * k, .039 - .0022 * k)] * 2, 8), .5, .9, None, 20) for k in (1, 3, 5)]
        H.teil(straehne((s * .06, .03, .1), (s * .12, .05, .14), (s * .13, .09, .23), .018, .018), .13, 0)
        H.teil(straehne((s * .092, .02, .0), (s * .16, -.01, .01), (s * .23, -.05, .07), .03, .01, (0, 0, 1)), .95, 0)      # spitze Ohren
    strich(H, F, (-.05, -.09), (.05, -.09), .02, .03, M, -.006, "spitz", ab=.003, n=17); strich(H, F, (-.04, -.092), (.04, -.092), .007, .97, M, -.006, "spitz", ab=.0045, n=17, art=.65)
    for i in range(7): x = (i - 3) * .0125; p = F(x, -.08); H.teil(straehne(p + V(0, .006, .006), p + V(0, .01, -.004), p + V(0, .006, -.024), .006, .004), .97, 0)
    L = [(az, el, (sin(rad(az)) * r, cos(rad(az)) * r - .1, z), .09, b) for az, el, r, z, b in ((70, 50, .2, -.16, 1.1), (-70, 50, .2, -.18, 1.1), (100, 62, .27, -.28, 1.5), (-100, 62, .27, -.25, 1.5), (128, 55, .31, -.36, 1.8), (-128, 55, .31, -.33, 1.8), (155, 60, .34, -.46, 2.), (-155, 60, .34, -.42, 2.), (180, 64, .38, -.5, 2.2), (165, 30, .3, -.4, 1.7), (-165, 30, .3, -.36, 1.7), (30, 76, .1, .2, 1.), (-30, 76, .1, .22, 1.), (110, 78, .3, .1, 1.3), (-110, 78, .3, .07, 1.3), (180, 80, .36, .02, 1.5))]
    maehne(H, L[::2], .08, .3, .03, .016, 0); maehne(H, L[1::2], .5, .3, .022, .014, .9)

def schwert(name, L, griff):
    B = Bau(); kr = lambda t: V(0, .055 * t * t, 0)       # Klinge entlang +z (Godot +Y), Schneide nach -y (Godot +Z), Kruemmung zum Ruecken
    z = np.linspace(0, 1, 15); vs, fs = [], []
    for t in z:
        b = .023 * (1 - .15 * t) if t < .94 else .023 * .86 * (1 - (t - .94) / .06 * .93); o = kr(t) + V(0, 0, .035 + L * t)
        for x, y in ((0, -b), (.0045, .1 * b), (.003, b), (-.003, b), (-.0045, .1 * b)): vs.append(o + V(x * 2.2, y + (.012 * max(0, (t - .94) / .06)), 0))
    fs = [(i * 5 + k, i * 5 + (k + 1) % 5, i * 5 + 5 + (k + 1) % 5, i * 5 + 5 + k) for i in range(14) for k in range(5)] + [(4, 3, 2, 1, 0), tuple(70 + k for k in range(5))]
    B.teil((np.array(vs), fs), .97, 1., winkel=20)
    B.teil(rohr([(0, 0, .022), (0, 0, .026), (0, 0, .032), (0, 0, .036)], [.034, .04, .04, .034], 18, eck=.8), .15, 0)
    B.teil(rohr([(0, 0, q) for q in np.linspace(-griff, .02, 19)], [(.0135 + .003 * (i % 2), .018 + .003 * (i % 2)) for i in range(19)], 10), .22, .55, winkel=25)
    B.teil(rohr([(0, 0, -griff - .02), (0, 0, -griff)], [.017, .021], 10), .7)
    B.schreib(name)

WAS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv and os.path.basename(sys.argv[sys.argv.index("-P") + 1] if "-P" in sys.argv else "") == "figuren.py" else []
def alles():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; J = gelenke(.19)
    for kleid in ("ninja", "mantel", "hakama", "moench", "feder", "mino", "happi", "zettel", "platte", "kittel", "kimono", "pelz", "binden", "jaeger") if not WAS else [w[5:] for w in WAS if w.startswith("leib_")]: J = gelenke(.19); B = Bau(KN); ninja(B, J, kleid); B.schreib("leib_" + kleid, ex(J))
    for hut in ("kasa", "fuchs", "kapuze", "horn", "korb", "bluete", "reiher", "kabuto", "laterne", "krone", "pilz", "kerzen", "krabbe", "sonne", "schiff") if not WAS else [w[4:] for w in WAS if w.startswith("hut_")]: B = Bau(KN); fuchskopf(B, J, hut); B.schreib("hut_" + hut, ex(J))
    if not WAS or "daemon" in WAS:
        for name, bau in (("leib_daemon", daemon), ("hut_daemon", daemonkopf)): J = gelenke(.2); B = Bau(KN); bau(B, J); B.schreib(name, ex(J))
    if WAS: return
    for name, bau, sch in (("samurai_oni", oni, .205), ("samurai_ronin", ronin, .205), ("samurai_tengu", tengu, .205)): J = gelenke(sch); B = Bau(KN); bau(B, J); B.schreib(name, ex(J))
    for name, bau in (("kopf_oni", onikopf), ("kopf_ronin", roninkopf), ("kopf_tengu", tengukopf), ("kopf_ronin_angst", lambda B, J: roninkopf(B, J, True))): B = Bau(KN); bau(B, J); B.schreib(name, ex(J))
    schwert("katana", .74, .27)
if __name__ == "__main__": os.makedirs(ORT, exist_ok=True); alles()
