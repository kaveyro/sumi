# Baut die drei Krieger mit eigenen Waffen und The Heron, den Boss zur Laufmitte.   blender -b --factory-startup -P werkzeug/krieger.py
# Entwurf: Speer = Gottesanbeterin (schmal, lange Fuehler), Bogen = Eule (runde Augen, Federkragen), Schild = Kroete (breit, Torfluegel als Schild), Heron = weisse Reiherin mit langem Schnabel und Federmantel.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from waechter import *      # bringt figuren, bau, schaft, GOLD und GLUT mit

def huefte(B, dk, saum, z1=.7, br=.8, r1=.25, spitze=.06):
    for wo, d in (("V", -.42), ("V", .42), ("R", 0), ("L", 0), ("H", -.4), ("H", .4)): bahn(B, dk, wo, d, .152, r1, 1.0, z1, br, spitze, .02, saum=saum)
def reihe(B, p0, G, K, m, l, up, t, kante, s=1, oeff=1.45, breit=.034):
    """Kranz aus Federn um einen Punkt an der Schulter"""
    for i in range(m):
        w = (i / (m - 1) * 2 - 1) * oeff; r = V(s * cos(w), sin(w), 0); p = p0 + r * .035; z = p + r * l * (.8 + .2 * cos(w)) + V(0, 0, up - .13 + .02 * (i % 2)); B.teil(straehne(p, (p + z) / 2 + V(0, 0, .06), z, breit, .007, np.cross(r, V(0, 0, 1)), 7, .5, .6), t, 0, G, K, kante=kante + .06 * (i % 3), winkel=20)

# ---------- Speer: Gottesanbeterin
def mantis(B, J):
    dk = .13; beine(B, J, .92, .5, 6, .34, .1, .95)
    for n, s in SEITEN: fuss(B, J, n, s, .1, .7); beinschiene(B, J, n, s, dk, .62)
    W = rumpf(B, J, .3, .96); kragen(B, W, .9, .024, .4, .12); bandring(B, 1.03, (.148, .122), .1, .92, W); bandring(B, 1.03, (.156, .13), .026, .1, W)
    for i in range(4):      # Rippen des Panzers, spitz nach unten
        z = 1.42 - .075 * i; P = [[V(x, VORN(x, z) + .03 + .01 * (1 - abs(x) / .17), z - .05 * u + .05 * (abs(x) / .17) ** 1.2) for x in np.linspace(-.165, .165, 11)] for u in (0, .5, 1, 1.35)]; B.teil(platte(P, .012), .62 if i % 2 else dk, GOLD if i % 2 else 0, 0, W, winkel=26)
    huefte(B, dk + .02, .62, .66, .7, .22, .12)
    for s in (1, -1): bahn(B, .9, "H", s * .22, .16, .34, 1.02, .34, .3, .14, .03, welle=.02)      # lange Schoesse wie Fluegeldecken
    for n, s in SEITEN:
        aermel(B, J, n, s, .32, (.045, .07, .062, .056, .052, .046, .036)); armschiene(B, J, n, s, dk, .62, .16); faust(B, J, n, s, .1, .3)
        a = J["arm" + n]; G = GR["arm" + n]; K = fest("sode" + n)
        for i in range(3): B.teil(straehne(a + V(s * .0, .0, .07 - .02 * i), a + V(s * (.14 + .02 * i), 0, .09 - .05 * i), a + V(s * (.27 - .03 * i), -.02, .02 - .1 * i), .085 - .01 * i, .014, (0, 1, 0)), .62 if i % 2 else dk, GOLD if i % 2 else 0, G, K)
def mantiskopf(B, J):
    H, _ = schaedel(B, J, .08, .5); f = gesichtsplatte([.08, .04, .0, -.05, -.1, -.15], [.085, .098, .096, .072, .04, .012], [.108, .118, .122, .124, .124, .112], 1.36, lambda w, z: .03 * math.exp(-(w / .3) ** 2) * math.exp(-((z + .08) / .06) ** 2), 41, 30)
    H.teil(f, .62, GOLD, .5, 60); F = vorn(f); M = .5
    for s in (1, -1):
        strich(H, F, (s * .02, -.012), (s * .092, .05), .024, .03, M, .006); strich(H, F, (s * .034, .002), (s * .08, .04), .012, .97, .9, .003, ab=.006, art=GLUT)      # grosse schraege Augen
        strich(H, F, (s * .008, -.06), (s * .05, -.03), .004, .08, M, -.004, "keil"); strich(H, F, (s * .004, .03), (s * .016, .075), .005, .08, M)
        H.teil(straehne((s * .012, .12, -.12), (s * .04, .16, -.15), (s * .012, .15, -.2), .012, .01), .95, 0)      # Zangen
        H.teil(straehne((s * .03, .09, .1), (s * .12, .16, .42), (s * .3, -.14, .56), .014, .012, (0, 1, 0), 14, .8, .5), .93, .7, .85)      # Fuehler
        H.teil(straehne((s * .085, .02, .06), (s * .16, -.02, .1), (s * .15, -.16, .2), .036, .012, (0, .3, 1)), .13, 0, .6)
    z = np.linspace(0, 1, 9); H.teil(rohr([(0, -.012 - .12 * u ** 2, .03 + .14 * u) for u in z], [(.108 * math.sqrt(max(0, 1 - (u * .96) ** 2.4)) + .004, .126 * math.sqrt(max(0, 1 - (u * .96) ** 2.4)) + .004) for u in z], 36), .13, 0, .1, 26)
    H.teil(straehne((0, .1, .09), (0, .02, .26), (0, -.24, .24), .02, .05), .62, GOLD, .9)      # Kamm
    maehne(H, [(180 + a, 0, (sin(rad(a)) * -.1, -.24 - .02 * cos(rad(a)), -.36 + .05 * abs(a) / 40), .04, 1.2) for a in (-40, -20, 0, 20, 40)], .06, .82, .024, .012)

# ---------- Bogen: Eule
def eule(B, J):
    dk = .12; beine(B, J, 1.0, dk + .03, 7, .32, .12)
    for n, s in SEITEN: k, f = J["schien" + n], J["fuss" + n]; fuss(B, J, n, s, .1, .6); wickel(B, k, f, .42, 1.0, .066, .04, .6, GR["bein" + n], fest("schien" + n), 6)
    W = rumpf(B, J, .55, .95); kragen(B, W, .14, .03, .42, .6); bandring(B, 1.03, (.147, .121), .085, .14, W); bandring(B, 1.03, (.155, .129), .02, .62, W)
    huefte(B, dk + .05, .6, .62, .82, .26)
    P = [[V(x, VORN(x, z) + .03, z) for x in np.linspace(-.15, .03, 7)] for z in np.linspace(1.42, 1.14, 7)]; B.teil(platte(P, .014), .2, .3, 0, W, winkel=26)      # Brustleder
    B.teil(rohr([(.1, -.17, .95), (-.02, -.19, 1.2), (-.13, -.18, 1.45)], [.052, .056, .06], 12), .2, .35, 0, fest("brust"))      # Koecher
    for i in range(6): p = V(-.13 + .022 * cos(i * 1.05), -.18 + .022 * sin(i * 1.05), 1.44); q = p + V(-.05, 0, .2 + .02 * (i % 2)); B.teil(rohr([p, q], [.005, .005], 5), .8, 0, 0, fest("brust")); B.teil(straehne(q - V(-.01, 0, .06), q + V(.0, .02, 0), q + V(-.02, 0, .06), .02, .006), .95, GOLD if i % 2 else 0, 0, fest("brust"))
    for n, s in SEITEN:
        aermel(B, J, n, s, .3, (.05, .078, .07, .064, .058, .05, .036)); armschiene(B, J, n, s, dk, .62, 0); faust(B, J, n, s, .1, .84); p = J["arm" + n] + V(-s * .035, 0, .06); G = GR["arm" + n]; K = fest("sode" + n)
        for m, l, up, t in ((9, .34, -.09, .5), (8, .26, .0, .72), (7, .18, .07, .92)): reihe(B, p, G, K, m, l, up, t, .1, s, 1.6, .042)
    for r, (m, l, z, t) in enumerate(((9, .62, 1.38, .5), (8, .46, 1.42, .72), (7, .28, 1.46, .92))):      # Umhang aus Federn
        for i in range(m): x = i / (m - 1) * 2 - 1; p = V(x * .15, -.12 + .03 * abs(x), z); q = p + V(x * .16, -.11 - .02 * r, -l * (1 - .2 * abs(x))); B.teil(straehne(p, (p + q) / 2 + V(0, -.06, .02), q, .044, .007, (1, 0, 0), 7, .5, .6), t, 0, 0, fest("brust"), kante=.1 + .06 * (i % 3), winkel=20)
def eulenkopf(B, J):
    H, _ = schaedel(B, J, .1, .5); f = gesichtsplatte([.1, .06, .0, -.06, -.1, -.13], [.085, .11, .122, .112, .08, .03], [.1, .112, .118, .116, .11, .096], 1.4, lambda w, z: .018 * math.exp(-(((abs(w) - .42) / .3) ** 2 + ((z - .005) / .05) ** 2) ** 3) , 45, 34)
    H.teil(f, .95, 0, .5, 60); F = vorn(f); M = .5
    for s in (1, -1):
        for r, t, a, h, k in ((.047, .62, GOLD, .003, M), (.038, .05, 0, .005, M), (.026, .97, GLUT, .007, .9), (.009, .04, 0, .009, M)):      # runde Augen in Ringen
            c = V(s * .046, 0, .004); P = [[(lambda q: F(q[0], q[1]) + V(0, h, 0))((c[0] + cos(w) * r * u, c[2] + sin(w) * r * u)) for w in np.linspace(0, TAU, 25)] for u in (.02, .55, 1.)]; H.teil(platte(P, .003), t, a, k, 60)
        for i in range(4): w = rad(200 - 28 * i); strich(H, F, (s * (.046 - cos(w) * .054 * -1), .004 + sin(w) * .054), (s * (.046 + cos(w) * .076), .004 + sin(w) * .08), .004, .3, M, 0, "keil")
        H.teil(straehne((s * .05, .06, .1), (s * .11, .07, .2), (s * .19, -.02, .29), .036, .016, (0, 1, 0)), .3, .7, .8); H.teil(straehne((s * .05, .075, .1), (s * .1, .09, .18), (s * .16, .02, .25), .02, .012, (0, 1, 0)), .95, 0, .8)      # Federohren
    H.teil(straehne((0, .115, .016), (0, .18, -.012), (0, .155, -.082), .019, .02), .62, GOLD, .9)      # Schnabel
    H.teil(kugel((0, -.02, .012), (.1, .112, .135), 28, 20), .3, .7, .8, 60)
    L = [(s * a, e, (s * x, y, z), .02, b) for s in (1, -1) for a, e, x, y, z, b in ((70, 30, .14, .02, -.06, 1.2), (92, 15, .15, -.05, -.13, 1.3), (118, 20, .13, -.12, -.15, 1.3), (146, 10, .08, -.16, -.18, 1.3), (90, 55, .15, -.03, .07, 1.2), (125, 50, .13, -.12, .06, 1.2), (160, 55, .05, -.17, .08, 1.2))] + [(180, 10, (0, -.18, -.2), .02, 1.3)]
    maehne(H, L, .45, .7, .032, .012, schritt=.08)

# ---------- Schild: Kroete
def kroete(B, J):
    dk = .15; beine(B, J, 1.24, .4, 7, .3, .12, 1.05)
    for n, s in SEITEN: fuss(B, J, n, s, .12, .6); beinschiene(B, J, n, s, dk, .62)
    W = rumpf(B, J, .3, 1.15); z0, z1 = .94, 1.47; q = lambda t: (np.interp(t, [0, .3, .65, .88, 1], [.21, .245, .25, .22, .16]), np.interp(t, [0, .3, .65, .88, 1], [.2, .235, .205, .165, .12])); m = 5; pts, r = [], []      # runder Bauch
    for i in range(m):
        for a, k in ((0, 1.05), (.22, 1.045), (.24, 1.02), (1, 1.)): t = (i + a) / m; x = q(t); pts.append((0, .012 * sin(pi * t), z0 + (z1 - z0) * t - .0006 * (a == 1))); r.append((x[0] * k, x[1] * k))
    B.teil(rohr(pts, r, 34, eck=.94), lambda p: .62 if ((p[2] - z0) / (z1 - z0) * m + 1e-6) % 1 < .23 else dk, 0, 0, W, winkel=24); seil(B, .97, (.225, .215), .04, .93, W, 30)
    for w in (-.5, 0, .5): p = V(sin(w) * .24, cos(w) * .235, .93); B.teil(straehne(p, p + V(0, .03, -.09), p + V(0, .02, -.2), .034, .034), .93, 0, 0, fest("schossV"))
    for wo, d, br in (("V", -.47, .78), ("V", .47, .78), ("R", 0, .84), ("L", 0, .84), ("H", -.45, .78), ("H", .45, .78)):
        w0 = W0[wo] + d
        def P(u, v, w0=w0, br=br): w = w0 + v * br / 2; o = V(cos(w), sin(w), 0); x = .2 + .13 * u ** .9; return V(cos(w) * x * 1.08, sin(w) * x, .95 - .32 * u), o
        stufen(B, P, 3, dk, .62, 0, SCH(wo, .95), nv=9, nu=3, art=0, kv=lambda v: .2 * (1 - abs(v)))
    for i in range(14):      # Warzen als Nieten auf dem Ruecken
        w = -pi / 2 + (i % 5 - 2) * .42; z = 1.4 - .11 * (i // 5); x = q((z - z0) / (z1 - z0)); B.teil(kugel((cos(w) * x[0] * 1.02, sin(w) * x[1] * 1.02, z), (.034, .034, .034), 12, 8), .62, GOLD, 0, W)
    for n, s in SEITEN: aermel(B, J, n, s, .36, (.055, .094, .09, .084, .074, .058, .044)); armschiene(B, J, n, s, dk, .62, .05); faust(B, J, n, s, .1, .3); sode(B, J, n, s, dk, .62, .24, 3, .12, 0)
def kroetenkopf(B, J):
    H, _ = schaedel(B, J, .1, .5); g = lambda x, m, b: math.exp(-((x - m) / b) ** 2)
    f = gesichtsplatte([.06, .03, -.02, -.07, -.12, -.155], [.1, .118, .136, .14, .118, .07], [.112, .122, .13, .134, .126, .1], 1.42, lambda w, z: .022 * g(z, -.085, .016) * g(w, 0, .9) + .018 * g(z, -.05, .016) - .02 * g(z, -.068, .009) * g(w, 0, .95), 45, 34); H.teil(f, .62, GOLD, .5, 60); F = vorn(f); M = .5
    strich(H, F, (-.105, -.052), (.105, -.052), .012, .04, M, -.012, "spitz", ab=.004, n=23)      # breites Maul
    for s in (1, -1):
        H.teil(kugel((s * .066, .062, .075), (.042, .046, .042), 18, 12), .62, GOLD, .7); H.teil(kugel((s * .072, .088, .083), (.029, .026, .028), 16, 10), .97, GLUT, .9); H.teil(quader((s * .074, .112, .084), (.034, .008, .009)), .04, 0, M)      # Glubschaugen oben auf dem Kopf
        strich(H, F, (s * .012, -.018), (s * .024, -.012), .005, .05, M)
        for x, z in ((.05, .02), (.085, -.02), (.07, -.1)): p = F(s * x, z); H.teil(kugel(p, (.009, .007, .009), 8, 6), .8, 0, M)
        H.teil(straehne((s * .1, .06, -.06), (s * .17, .06, -.05), (s * .2, .0, .0), .024, .014, (0, 0, 1)), .95, 0, .6)
    z = np.linspace(0, 1, 9); H.teil(rohr([(0, -.03 - .02 * u, .02 + .13 * u) for u in z], [(.13 * math.sqrt(max(0, 1 - (u * .97) ** 2.4)) + .004, .13 * math.sqrt(max(0, 1 - (u * .97) ** 2.4)) + .004) for u in z], 40), .15, 0, .1, 26)
    def N(u, v): w = pi + v * (pi - 1.2); o = V(sin(w), cos(w), 0); return V(sin(w) * (.14 + .12 * u), -.02 + cos(w) * (.14 + .11 * u), .03 - .13 * u), o
    stufen(H_(H), N, 3, .15, .62, 1, None, nv=25, nu=3, hub=.01, dick=.01)

def yari(B):
    schaft(B, -.62, 1.16, .018); B.teil(rohr([(0, 0, 1.1), (0, 0, 1.15), (0, 0, 1.2)], [.024, .03, .022], 12), .62, GOLD); B.teil(straehne((0, .02, 1.13), (0, .1, 1.05), (0, .06, .9), .034, .034), .95, .7)
    vs = []; n = 11      # gerade, dreikantige Klinge
    for i in range(n):
        t = i / (n - 1); b = .032 * (1 - t ** 3) + .001; z = 1.19 + .42 * t
        for x, y in ((0, -b), (.011 * (1 - t), 0), (0, b), (-.011 * (1 - t), 0)): vs.append(V(x, y, z))
    B.teil((np.array(vs), [(i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k) for i in range(n - 1) for k in range(4)] + [(3, 2, 1, 0), tuple((n - 1) * 4 + k for k in range(4))]), .97, 1., winkel=20)
    for s in (1, -1): B.teil(straehne((0, s * .02, 1.2), (0, s * .1, 1.2), (0, s * .13, 1.3), .022, .008, (0, 0, 1)), .95, 0, winkel=22)
    B.teil(rohr([(0, 0, -.7), (0, 0, -.64), (0, 0, -.6)], [.006, .026, .022], 10), .62, GOLD)
def yumi(B):
    """Langer Bogen, Griff im Ursprung, Bauch nach -y (im Spiel nach vorn). Die Sehne zeichnet das Spiel"""
    z = np.linspace(-.72, .98, 41); y = lambda q: -(.0 - .3 * abs(q / (.98 if q > 0 else .72)) ** 1.9) + (-.07 if abs(q) > 9 else 0); e = lambda q: abs(q / (.98 if q > 0 else .72))
    B.teil(rohr([(0, y(q) - (.09 * max(0, e(q) - .88) / .12), q) for q in z], [(.011 + .008 * (1 - e(q)), .015 + .01 * (1 - e(q))) for q in z], 8, eck=.8), .14, .35, winkel=26)
    for q in (-.5, -.28, .3, .52, .74): B.teil(rohr([(0, y(q - .02), q - .02), (0, y(q + .02), q + .02)], [(.02, .026)] * 2, 10), .62, GOLD)
    B.teil(rohr([(0, y(q), q) for q in np.linspace(-.07, .09, 9)], [(.019 + .003 * (i % 2), .026 + .003 * (i % 2)) for i in range(9)], 10), .9, 0)
def pfeil(B):
    B.teil(rohr([(0, 0, 0), (0, 0, .84)], [.008, .008], 6), .8, 0); B.teil(straehne((0, 0, .8), (0, 0, .88), (0, 0, .98), .03, .012), .97, 1.)
    for w in (0, TAU / 3, 2 * TAU / 3): d = V(cos(w), sin(w), 0); B.teil(platte([[d * .006 + V(0, 0, .02), d * .036 + V(0, 0, .0)], [d * .006 + V(0, 0, .1), d * .04 + V(0, 0, .08)], [d * .006 + V(0, 0, .2), d * .01 + V(0, 0, .19)]], .004), .95, 0)
def feder(B):      # Wurffeder der Reiherin, Spitze entlang +z
    P = [[V(x * w, .012 * abs(x) - .03 * (z / .7) ** 2, z) for x in (-1, -.5, 0, .5, 1)] for z, w in zip(np.linspace(0, .72, 11), (.012, .05, .075, .088, .092, .088, .078, .062, .044, .024, .003))]
    B.teil(platte(P, .01), lambda v: .1 if v[2] > .5 else .97, 0, winkel=60); B.teil(rohr([(0, 0, -.16), (0, -.012, .3), (0, -.03, .7)], [.012, .01, .003], 6), .62, GOLD)
def torschild(B):
    """Hoher Schild aus Torbohlen, Vorderseite +y, Griff im Ursprung"""
    f = lambda x, z, d=0.: V(x, .05 - .16 * (x / .4) ** 2 + d, z); h = lambda x: .62 - .1 * (abs(x) / .4) ** 2
    for i in range(6):
        x0, x1 = -.4 + .1333 * i + .004, -.4 + .1333 * (i + 1) - .004; B.teil(platte([[f(x, -.62 * (1 - u) * h(x) / .62 + h(x) * u) for x in (x0, (x0 + x1) / 2, x1)] for u in np.linspace(0, 1, 7)], .034), .17 + .04 * (i % 2), .35, winkel=26)
    for z in (-.42, .42):
        B.teil(platte([[f(x, z + d, .026) for x in np.linspace(-.41, .41, 15)] for d in (-.05, 0, .05)], .016), .62, GOLD, winkel=26)
        for x in np.linspace(-.34, .34, 6): B.teil(kugel(f(x, z, .042), (.02, .02, .02), 10, 7), .93, 0)
    for r, t, a, d in ((.2, .95, 0, .03), (.165, .08, 0, .036), (.13, .95, 0, .042), (.07, .62, GOLD, .048), (.035, .05, 0, .054)):      # gemaltes Auge
        B.teil(platte([[(lambda q: f(q[0], q[1], d))((cos(w) * r * u * 1.15, sin(w) * r * u)) for w in np.linspace(0, TAU, 33)] for u in (.02, .5, 1.)], .004), t, a, winkel=50)

# ---------- The Heron
def reiher(B, J):
    dk = .93; beine(B, J, .82, .1, 6, .36, .08, .9)
    for n, s in SEITEN: k, f = J["schien" + n], J["fuss" + n]; fuss(B, J, n, s, .1, .62); beinschiene(B, J, n, s, .1, .62)
    W = rumpf(B, J, .95, .9, 0); kragen(B, W, .1, .024, .44, .62); bandring(B, 1.05, (.144, .118), .13, .1, W); bandring(B, 1.05, (.152, .126), .03, .62, W); seil(B, 1.0, (.152, .126), .018, .62, W)
    for i in range(3):      # Schleife hinten, lang
        s = (-1, 1, 0)[i]; B.teil(straehne((0, -.13, 1.05), (s * .16, -.24, 1.2 - .06 * (i == 2)), (s * .28, -.22, .98 - .2 * (i == 2)), .06, .012, (0, 0, 1)), .1, 0, 0, fest("bauch"))
    for wo, d, br, z1 in (("V", -.4, .66, .5), ("V", .4, .66, .5), ("R", 0, .8, .46), ("L", 0, .8, .46)): bahn(B, .95, wo, d, .15, .27, 1.0, z1, br, .1, .03, saum=.12, welle=.012)
    for r, (m, l, z) in enumerate(((11, .92, .99), (9, .7, 1.02), (8, .46, 1.05))):      # Schweif aus langen Federn, Spitzen dunkel
        for i in range(m):
            x = i / (m - 1) * 2 - 1; p = V(x * .14, -.115 + .05 * abs(x), z); q = p + V(x * .24, -.24 + .1 * abs(x) - .02 * r, -l * (1 - .28 * abs(x)))
            B.teil(straehne(p, (p + q) / 2 + V(0, -.05, .04), q, .046, .008, (1, 0, 0), 9, .5, .55), (lambda v, z_=q[2]: .1 if v[2] < z_ + .13 else .96) if r == 0 else .96, 0, 0, SCH("H", 1.0), kante=.1 + .06 * (i % 3), winkel=20)
    for n, s in SEITEN:
        a, e, h = J["arm" + n], J["unter" + n], J["hand" + n]; aermel(B, J, n, s, .95, (.042, .058, .054, .05, .046, .042, .034), 1., .03, 0); armschiene(B, J, n, s, .1, .62, 0); faust(B, J, n, s, .1, .86); d = AR * V(s, 1, 1); G = GR["arm" + n]; p = a + V(-s * .03, 0, .05)
        for m, l, up, t in ((9, .36, -.1, .96), (8, .27, -.01, .96), (7, .17, .06, .1)): reihe(B, p, G, fest("sode" + n), m, l, up, t, .1, s, 1.55, .04)
        for r in range(2):      # Schwungfedern am Arm: sie macht Fluegel daraus
            K = fest("unter" + n) if r else fest("arm" + n); o0, o1 = (e, h) if r else (a, e)
            for i in range(6): u = (i + .5) / 6; p = o0 + (o1 - o0) * u; l = .3 + .16 * u + .14 * r; q = p + V(-s * .06, -l * .8, -l * .75); B.teil(straehne(p, (p + q) / 2 + V(0, -.05, .05), q, .04, .007, d, 8, .5, .55), lambda v, z_=q[2]: .1 if v[2] < z_ + .08 else .96, 0, G, K, kante=.1 + .08 * (i % 3), winkel=20)
    ring = np.linspace(0, TAU, 25)[:-1]      # Halskrause
    for i, w in enumerate(ring): p = V(cos(w) * .075, sin(w) * .075 + .01, 1.475); q = V(cos(w) * .19, sin(w) * .17 + .01, 1.43 + .02 * (i % 2)); B.teil(straehne(p, (p + q) / 2 + V(0, 0, .035), q, .03, .008, (-sin(w), cos(w), 0), 6, .5, .6), .96, 0, 0, fest("brust"), kante=.1 + .06 * (i % 3), winkel=22)
def reiherkopf(B, J, bruch=False):
    H, F0 = schaedel(B, J, .9 if bruch else .1, 0 if bruch else .5); g = lambda x, m, b: math.exp(-((x - m) / b) ** 2)
    f = gesichtsplatte([.085, .05, .01, -.04, -.08, -.11], [.07, .084, .088, .074, .05, .02], [.1, .112, .116, .114, .106, .094], 1.3, lambda w, z: .03 * g(w, 0, .3) * g(z, -.02, .045), 41, 30)
    if bruch: v, fl = f; f = (v, [q for q in fl if np.mean([v[k][0] for k in q]) > .004 + .012 * sin(60 * np.mean([v[k][2] for k in q]))])
    H.teil(f, .97, 0, .5, 60); F = vorn(gesichtsplatte([.085, .05, .01, -.04, -.08, -.11], [.07, .084, .088, .074, .05, .02], [.1, .112, .116, .114, .106, .094], 1.3, lambda w, z: .03 * g(w, 0, .3) * g(z, -.02, .045), 41, 30)); M = .5
    for s in ((1,) if bruch else (1, -1)):
        strich(H, F, (s * .012, -.006), (s * .098, .046), .012, .04, M, .004); strich(H, F, (s * .03, .004), (s * .064, .02), .0055, .97, .9, .002, ab=.005, art=GLUT)      # Schwarzer Zuegelstrich, schmales Auge
        strich(H, F, (s * .02, .035), (s * .072, .066), .004, .62, M, .004, "keil", art=GOLD); strich(H, F, (s * .05, -.03), (s * .066, -.056), .006, .62, M, 0, art=GOLD)
    if not bruch: H.teil(rohr([(0, .1, -.026), (0, .16, -.03), (0, .24, -.044), (0, .33, -.066), (0, .42, -.094), (0, .445, -.104)], [(.026, .024), (.019, .019), (.014, .015), (.01, .011), (.006, .007), (.001, .001)], 12), lambda v: .1 if v[1] > .33 else .62, GOLD, .9, 60)      # langer Schnabel
    else:      # Gesicht einer Frau unter der halben Maske, Schnabel abgebrochen
        s = -1; F1 = F0; strich(H, F1, (s * .013, -.006), (s * .062, .004), .009, .98, .2, .001, ab=.0014); strich(H, F1, (s * .03, -.006), (s * .046, -.001), .0075, .97, .9, 0, "spitz", ab=.003, art=GLUT); strich(H, F1, (s * .01, -.002), (s * .072, .015), .0046, .03, .2, .005, ab=.0036); strich(H, F1, (s * .014, .03), (s * .07, .046), .005, .05, .2, .004, "keil", ab=.004); strich(H, F1, (-.018, -.07), (.002, -.069), .005, .1, .2, 0, ab=.003)
        for i in range(3): strich(H, F1, (s * (.03 + .012 * i), -.018), (s * (.028 + .013 * i), -.05), .002, .1, .2, 0, "keil", ab=.003)
        H.teil(rohr([(.004, .1, -.026), (.004, .15, -.03), (.004, .19, -.036)], [(.024, .024), (.019, .019), (.012, .02)], 9), .62, GOLD, .9, 40)
    H.teil(kugel((0, -.02, .012), (.088, .105, .128), 28, 20), .1, .7, .8, 60)
    for s, l, h in ((1, .62, .1), (-1, .7, .02), (.3, .56, .2)): H.teil(straehne((s * .03, -.03, .115), (s * .07, -.26, .24 + h), (s * .14, -l, .02 + h), .016, .008, (1, 0, 0), 14, .7, .5), .06, .7, .85)      # drei lange Schmuckfedern
    L = [(s * a, e, (s * x, y, z), .03, b) for s in (1, -1) for a, e, x, y, z, b in ((66, 20, .1, .03, -.2, 1.), (90, 15, .12, -.03, -.34, 1.1), (114, 12, .12, -.09, -.46, 1.2), (138, 10, .09, -.13, -.58, 1.3), (162, 8, .04, -.16, -.68, 1.3))] + [(180, 8, (0, -.17, -.72), .03, 1.3)]
    maehne(H, L if not bruch else [(a, e + 10, tuple(V(*z) * V(1.7, 1.5, .7)), .05, b) for a, e, z, _, b in L], .06, .82, .024, .011)
    if not bruch: H.teil(rohr([(0, -.02, .1), (0, -.03, .15), (0, -.036, .19)], [.05, .044, .012], 14), .06, .7, .8); [H.teil(rohr([(s * -.02, -.03, .15), (s * .16, -.05, .19)], [.005, .006], 6), .62, GOLD) for s in (1, -1)]
def nodachi():
    B = Bau(); kr = lambda t: V(0, .11 * t * t, 0); L = 1.12; n = 21; vs = []; z = np.linspace(0, 1, n)
    for t in z:
        b = .025 * (1 - .2 * t) if t < .93 else .025 * .8 * (1 - (t - .93) / .07 * .95); o = kr(t) + V(0, 0, .035 + L * t)
        for x, y in ((0, -b), (.0045, .1 * b), (.003, b), (-.003, b), (-.0045, .1 * b)): vs.append(o + V(x * 2.2, y + (.014 * max(0, (t - .93) / .07)), 0))
    B.teil((np.array(vs), [(i * 5 + k, i * 5 + (k + 1) % 5, i * 5 + 5 + (k + 1) % 5, i * 5 + 5 + k) for i in range(n - 1) for k in range(5)] + [(4, 3, 2, 1, 0), tuple((n - 1) * 5 + k for k in range(5))]), .97, 1., winkel=20)
    B.teil(rohr([(0, 0, .02), (0, 0, .026), (0, 0, .034)], [.03, .042, .03], 6), .62, GOLD); B.teil(rohr([(0, 0, q) for q in np.linspace(-.34, .02, 23)], [(.0135 + .003 * (i % 2), .018 + .003 * (i % 2)) for i in range(23)], 10), .93, .55, winkel=25); B.teil(rohr([(0, 0, -.37), (0, 0, -.34)], [.016, .022], 10), .62, GOLD)
    for s in (1, -1): B.teil(straehne((0, .01, -.35), (s * .03, .05, -.45), (s * .02, .04, -.62), .024, .006), .1, 0)
    B.schreib("nodachi")

if __name__ == "__main__":
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}
    for name, bau_, kopf, sch, hue in (("speer", mantis, mantiskopf, .195, .1), ("bogen", eule, eulenkopf, .2, .1), ("schild", kroete, kroetenkopf, .235, .12), ("reiher", reiher, reiherkopf, .18, .092)): J = gelenke(sch, hue); B = Bau(KN); bau_(B, J); B.schreib("samurai_" + name, ex(J)); B = Bau(KN); kopf(B, J); B.schreib("kopf_" + name, ex(J))
    B = Bau(KN); reiherkopf(B, gelenke(.18, .092), True); B.schreib("kopf_reiher2", ex(gelenke(.18, .092))); nodachi()
    for name, f in (("yari", yari), ("yumi", yumi), ("pfeil", pfeil), ("feder", feder), ("torschild", torschild)): B = Bau(); f(B); B.schreib(name)
