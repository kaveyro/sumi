# Baut die drei Krieger mit eigenen Waffen, The Heron und die Figuren des zweiten Gebiets.   blender -b --factory-startup -P werkzeug/krieger.py [-- ertrunken moench schatten glocke haendler kodachi kunai wanderstab glockenhammer muenze]
# Entwurf: Speer = Gottesanbeterin (schmal, lange Fuehler), Bogen = Eule (runde Augen, Federkragen), Schild = Kroete (breit, Torfluegel als Schild), Heron = weisse Reiherin mit langem Schnabel und Federmantel.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import figuren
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
def wurfnadel(B):      # entlang +z, Spitze vorn, Oese hinten, rote Schnur
    B.teil(straehne((0, 0, .04), (0, 0, .2), (0, 0, .5), .02, .02, n=9, voll=.7, spitz=.5), .96, .65, winkel=20)
    B.teil(rohr([(.016 * cos(w), 0, .016 * sin(w)) for w in np.linspace(0, TAU, 11)], [.006] * 11, 6), .62, GOLD); B.teil(straehne((0, 0, -.01), (.03, .01, -.1), (-.01, 0, -.24), .018, .006), .5, .9)
def wurfstern(B):      # liegt flach in x/y, vier Zacken, in der Mitte ein Loch mit Goldrand
    for k in range(4): R = rot(V(0, 0, 1), TAU * k / 4); P = [[R @ V(x * b, r, 0) for x in (-1, -.35, .35, 1)] for r, b in ((.03, .03), (.07, .055), (.12, .034), (.17, .016), (.215, .001))]; B.teil(platte(P, .014), lambda p: .96 if (p[0] ** 2 + p[1] ** 2) > .012 else .2, .65, winkel=24)
    B.teil(rohr([(.036 * cos(w), .036 * sin(w), 0) for w in np.linspace(0, TAU, 17)], [.011] * 17, 7), .62, GOLD)
def herz(B):      # faustgross, mit abgerissenen Gefaessen
    B.teil(kugel((.014, 0, .01), (.052, .042, .06), 16, 12), .5, .9, winkel=60); B.teil(kugel((-.02, .004, .022), (.042, .038, .046), 14, 10), .46, .9, winkel=60); B.teil(straehne((0, 0, 0), (-.01, 0, -.05), (-.018, .004, -.085), .05, .04), .5, .9)
    for a, b, r in (((.012, 0, .05), (.03, .004, .11), .013), ((-.02, 0, .05), (-.03, .01, .1), .011), ((.04, 0, .035), (.075, -.006, .07), .009)): B.teil(rohr([a, tuple((np.array(a) + np.array(b)) / 2 + .004), b], [r, r * .9, r], 8), .3, .9)
    B.teil(straehne((-.03, -.036, .03), (.0, -.05, .0), (.006, -.034, -.05), .007, .005), .97, .65)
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

def alte():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}
    for name, bau_, kopf, sch, hue in (("speer", mantis, mantiskopf, .195, .1), ("bogen", eule, eulenkopf, .2, .1), ("schild", kroete, kroetenkopf, .235, .12), ("reiher", reiher, reiherkopf, .18, .092)): J = gelenke(sch, hue); B = Bau(KN); bau_(B, J); B.schreib("samurai_" + name, ex(J)); B = Bau(KN); kopf(B, J); B.schreib("kopf_" + name, ex(J))
    B = Bau(KN); reiherkopf(B, gelenke(.18, .092), True); B.schreib("kopf_reiher2", ex(gelenke(.18, .092))); nodachi()
    for name, f in (("yari", yari), ("yumi", yumi), ("pfeil", pfeil), ("wurfnadel", wurfnadel), ("wurfstern", wurfstern), ("feder", feder), ("torschild", torschild)): B = Bau(); f(B); B.schreib(name)

# ================= Zweites Gebiet: Ertrunkener, Glockenmoench, Schatten, The Drowned Bell, The Ink Seller =================
_r = np.random.default_rng(5)
def tang(B, p, l, G, K, n=3, breit=.02, aus=(0, 1, 0), quer=(1, 0, 0), ton=.62):
    """Nasser Tang haengt von einem Punkt herab, zeigt die Akzentfarbe"""
    p, aus, quer = V(*p), V(*aus), V(*quer)
    for i in range(n): a = p + quer * (i - (n - 1) / 2) * breit * 1.7; z = a + quer * _r.normal(0, .025) + aus * .02 - V(0, 0, l * _r.uniform(.65, 1.1)); B.teil(straehne(a + V(0, 0, .02), (a + z) / 2 + aus * _r.uniform(.02, .05), z, breit, .006, quer, 8, .7, .45), ton, GOLD, G, K, kante=.12 + .07 * (i % 3), winkel=20)
def pocken(B, m, n_, n, G, K, r=.05, g=.017):
    """Seepocken: kleine Krater in einer Gruppe auf der Flaeche mit Aussenrichtung n_"""
    n_ = V(*n_) / np.linalg.norm(n_); a = np.cross(n_, V(.3, .2, 1)); a /= np.linalg.norm(a); b = np.cross(n_, a)
    for i in range(n): w = 2.4 * i; q = V(*m) + (a * cos(w) + b * sin(w)) * r * math.sqrt((i + .3) / n); x = g * _r.uniform(.7, 1.25); B.teil(rohr([q - n_ * .008, q + n_ * x * .9, q + n_ * x * 1.15, q + n_ * x * .7], [x, x * .62, x * .44, x * .3], 8, seite=a), .9, 0, G, K, kante=.5, winkel=30)
def lumpen(B, J, n, s, ton, lang, zack, innen=.2, tropf=5):
    """Weiter, zerrissener Aermel, nass nach unten haengend"""
    a, e, h = J["arm" + n], J["unter" + n], J["hand" + n]; d = AR * V(s, 1, 1); W = kette(["brust", "arm" + n, "unter" + n], [(a - d * .02, d), (e, d)], .045); G = GR["arm" + n]; P, R = fein([a - d * .07, a, a * .5 + e * .5, e, e * .5 + h * .5, e * (1 - lang) + h * lang - V(0, 0, .02)], [(.05, .05), (.088, .09), (.088, .098), (.096, .118), (.106, .15), (.11, .175)], 14)
    B.teil(rohr(P, R, 22, mod=lambda w, v: 1 + .08 * v * sin(5 * w) + .05 * (abs(((7 * v) % 1) * 2 - 1) - .5) - zack * max(0, v - .85) * (1 + sin(7 * w))), ton, 0, G, W, winkel=28)
    for i in range(tropf): u = i / max(1, tropf - 1) * 2 - 1; p = P[-1] + V(0, u * .13, -.06 - .07 * (1 - u * u)) - d * .02; B.teil(straehne(p + V(0, 0, .05), p + d * .02 - V(0, 0, .03), p + d * .03 - V(0, 0, .12 + .05 * (i % 2)), .034, .006, (0, 1, 0), 6, .7, .5), ton * .85, 0, G, fest("unter" + n), kante=.1 + .08 * (i % 2), winkel=22)

# ---------- Ertrunkener
def ertrunken(B, J):
    kl = .74; beine(B, J, 1.02, .24, 6, .34, .18, .95)
    for n, s in SEITEN: fuss(B, J, n, s, .84, .3); k, f = J["schien" + n], J["fuss" + n]; wickel(B, k, f, .55, .98, .056, .04, .62, GR["bein" + n], fest("schien" + n), 4); tang(B, k * .4 + f * .6 + V(0, .05, 0), .14, GR["bein" + n], fest("schien" + n), 2, .014)
    W = rumpf(B, J, .84, .88, 0)
    for i in range(4): z = 1.36 - .05 * i; [B.teil(straehne((s * .02, VORN(.02, z) + .004, z), (s * .07, VORN(.07, z) + .006, z + .004), (s * .13, VORN(.13, z) - .012, z - .02), .009, .004, (0, 0, 1)), .5, 0, 0, W, kante=.4) for s in (1, -1)]      # Rippen
    P = []      # Gewand haengt nur noch lose
    for z, w0, w1, d in ((.99, .35, 5.6, .012), (1.1, .5, 5.5, .014), (1.2, .7, 5.35, .016), (1.3, .85, 5.2, .018), (1.38, .95, 5.05, .02), (1.44, 1.0, 5.0, .02), (1.49, 1.05, 4.95, .02)):
        rx, ry = np.interp(z, [.97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48, 1.5], [.142, .132, .15, .184, .19, .165, .1, .085]) * .97, np.interp(z, [.97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48, 1.5], [.114, .108, .12, .134, .13, .11, .08, .075]); P.append([V(cos(w) * (rx + d), sin(w) * (ry + d), z) for w in np.linspace(w0 + pi / 2 - .2, w1 + pi / 2 + .2, 27)])
    B.teil(platte(P, .014), kl, 0, 0, W, winkel=34); [B.teil(platte([[r[j] * V(m, m, 1) for j, m in ((q, 1.05), (q + d, 1.055))] for r in P], .01), .2, 0, 0, W, winkel=34) for q, d in ((0, 1), (26, -1))]
    for i, z in enumerate((.985, 1.02, 1.05)): seil(B, z, (.158 - .003 * i, .13 - .002 * i), .02, .5, W, 26)
    for i, (wo, d, br, z1, t) in enumerate((("V", -.5, .5, .4, .2), ("V", .42, .62, .5, .2), ("R", 0, .8, .36, .2), ("L", 0, .8, .44, .2), ("H", -.4, .8, .24, .2), ("H", .4, .8, .3, .2), ("V", -.42, .66, .62, kl), ("V", .5, .5, .7, kl), ("R", .1, .7, .56, kl), ("L", -.1, .7, .64, kl), ("H", -.38, .76, .44, kl), ("H", .42, .7, .52, kl))): bahn(B, t + .05 * (i % 2), wo, d, .15 + .008 * (i > 5), .27 + .02 * (i % 3), 1.0, z1, br, -.02, .16, welle=.02)
    lumpen(B, J, "R", 1, kl, .42, .5); lumpen(B, J, "L", -1, kl - .06, .8, .35)
    for n, s in SEITEN:
        aermel(B, J, n, s, .84, (.036, .044, .042, .038, .036, .034, .027), 1., 0, 0); faust(B, J, n, s, .84, .84); a = J["arm" + n]
        for r, (m, l, up, t) in enumerate(((8, .3, -.2, .3), (7, .2, -.1, .46))): reihe(B, a + V(-s * .05, 0, .055), GR["arm" + n], fest("sode" + n), m, l, up, t, .1 + .2 * r, s, 1.5, .03)      # Rest eines Strohmantels
    tang(B, (.12, .1, 1.46), .34, 0, fest("brust"), 4, .02); tang(B, (-.06, .15, 1.04), .32, 0, fest("schossV"), 3, .022); tang(B, (.14, -.1, 1.0), .4, 0, fest("schossH"), 4, .022, (0, -1, 0)); tang(B, (-.1, -.13, 1.44), .5, 0, fest("brust"), 4, .022, (0, -1, 0)); tang(B, J["unterL"] + V(-.05, .02, .02), .3, GR["armL"], fest("unterL"), 3, .02, (-1, 0, 0), (0, 1, 0))
    pocken(B, (.12, .115, 1.24), (.5, .8, 0), 6, 0, W, .034, .012); pocken(B, J["armL"] + V(-.07, .0, .06), (-.6, 0, .8), 7, GR["armL"], fest("sodeL"), .04, .014)
def ertrunkenkopf(B, J):
    H, _ = schaedel(B, J, .5, .5); f = gesichtsplatte([.105, .07, .02, -.03, -.08, -.12, -.15], [.06, .092, .1, .097, .08, .054, .02], [.098, .114, .12, .121, .116, .108, .094], 1.34, lambda w, z: .012 * math.exp(-(w / .16) ** 2) * math.exp(-((z + .025) / .04) ** 2) - .008 * math.exp(-((abs(w) - .42) / .2) ** 2) * math.exp(-((z - .006) / .022) ** 2), 41, 32)
    H.teil(f, .97, 0, .5, 60); F = vorn(f); M = .5      # leere, glatte Maske
    for s in (1, -1): strich(H, F, (s * .026, -.002), (s * .066, .002), .0125, .03, M, .002); strich(H, F, (s * .038, -.001), (s * .054, .001), .0065, .97, .9, 0, ab=.005, art=GLUT)
    for a, b, d in (((.05, .092), (.034, .02), .003), ((.034, .02), (.052, -.04), .0026), ((.034, .02), (.014, .006), .002), ((.052, -.04), (.036, -.07), .002)): strich(H, F, a, b, d, .12, M, .003)      # Sprung
    for x, l in ((-.046, .07), (.046, .05)): strich(H, F, (x, -.016), (x * .96, -.016 - l), .004, .4, M, .001, "keil")      # Wasser laeuft aus den Augen
    H.teil(kugel((0, -.02, .012), (.094, .11, .132), 28, 20), .07, .7, .8, 60)
    L = []
    L += [(s * a, e, (s * x, y, z), .02, 1.35) for s in (1, -1) for a, e, x, y, z in ((68, 30, .118, .05, -.34), (88, 25, .13, .0, -.4), (108, 22, .125, -.06, -.5), (130, 18, .1, -.11, -.58), (152, 15, .06, -.14, -.64), (98, 55, .14, -.04, -.3), (140, 55, .1, -.14, -.42))] + [(180, 15, (0, -.15, -.68), .02, 1.4), (180, 60, (.0, -.17, -.5), .03, 1.3)]
    for i, (a, z, b) in enumerate(((-12, -.1, 1.), (-28, -.21, 1.2), (-46, -.29, 1.3), (14, .0, .8), (34, -.17, 1.1), (52, -.28, 1.3), (2, .045, .7), (72, -.3, 1.4), (-72, -.32, 1.4), (100, -.36, 1.5), (-100, -.34, 1.5), (130, -.4, 1.6), (-130, -.42, 1.6), (158, -.44, 1.6), (-158, -.42, 1.6), (180, -.46, 1.6))):      # Straehnen vom Scheitel, vorn ueber die Maske
        d = V(sin(rad(a)), cos(rad(a)), 0); v = abs(a) < 60; H.teil(straehne(d * .03 + V(0, 0, .13), d * V(.155, .185, 0) + V(0, 0, .14 if v else .125), d * V(.125, .15 if v else .17, 0) + V(0, 0, z), .025 * b, .011, np.cross(d, UP), 11, .5, .6), .06, .7, .82 + .03 * (i % 3), 24)
    maehne(H, L, .06, .82, .024, .01)
    for a, e, z in ((-60, 60, (-.12, .09, -.12)), (100, 60, (.15, -.03, -.2)), (170, 50, (.03, -.17, -.3)), (30, 75, (.05, .14, .03))): d = V(sin(rad(a)) * cos(rad(e)), cos(rad(a)) * cos(rad(e)), sin(rad(e))); H.teil(straehne(d * V(.096, .114, .136), d * .16 * V(1, 1, .8) + V(0, 0, .0), z, .02, .006, np.cross(d, V(.1, .2, 1))), .62, GOLD, .95, 24)

# ---------- Moench mit Korbhut
def moench(B, J):
    dk = .16; beine(B, J, 1.0, .24, 6, .4, .1)
    for n, s in SEITEN: k, f = J["schien" + n], J["fuss" + n]; fuss(B, J, n, s, .9, .5); wickel(B, k, f, .34, 1.0, .066, .042, .95, GR["bein" + n], fest("schien" + n), 7)
    W = rumpf(B, J, .3, 1.04); kragen(B, W, .95, .026, .5, None); kragen(B, W, dk, .045, .46, .62)
    for wo, d, br, z1 in (("V", -.42, .84, .36), ("V", .42, .84, .36), ("R", 0, .9, .34), ("L", 0, .9, .34), ("H", -.42, .84, .3), ("H", .42, .84, .3)): bahn(B, dk + .04, wo, d, .155, .29, 1.02, z1, br, .0, .02, saum=.62, welle=.016)
    bandring(B, 1.03, (.156, .128), .1, .9, W); bandring(B, 1.03, (.163, .135), .022, dk, W)
    P = []      # Ueberwurf schraeg ueber die linke Schulter, in Feldern gesteppt
    for u in np.linspace(0, 1, 13): z = 1.5 - .6 * u; w0, w1 = 1.3 + 1.0 * u ** .7 - 1.2 * u, 4.5 + .5 * u; rx, ry = np.interp(z, [.88, .97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48, 1.5], [.215, .19, .165, .168, .198, .204, .19, .15, .11]), np.interp(z, [.88, .97, 1.06, 1.16, 1.27, 1.36, 1.43, 1.48, 1.5], [.19, .17, .148, .145, .152, .15, .134, .105, .085]); P.append([V(cos(w) * rx, sin(w) * ry, z) for w in np.linspace(w0, w1, 27)])
    B.teil(platte(P, .016), .62, GOLD, 0, W, winkel=30)
    for i in (0, 4, 8, 12): B.teil(platte([[q * V(1.02, 1.025, 1) + V(0, 0, d) for q in P[i]] for d in (-.012, .012)], .008), .95, 0, 0, W, winkel=30)
    for j in (0, 6, 13, 20, 26): B.teil(platte([[P[i][j] * V(1.022, 1.027, 1) + (P[i][min(j + 1, 26)] - P[i][max(j - 1, 0)]) * d for d in (-.18, .18)] for i in range(13)], .008), .95, 0, 0, W, winkel=30)
    for n, s in SEITEN:
        lumpen(B, J, n, s, dk + .03, .86, 0., tropf=0); a, e, h = J["arm" + n], J["unter" + n], J["hand" + n]; aermel(B, J, n, s, .95, (.04, .05, .05, .048, .046, .04, .032), 1., .04, 0); faust(B, J, n, s, .95, .3); d = AR * V(s, 1, 1); q = e * .14 + h * .86 - V(0, 0, .02); B.teil(rohr([q - d * .022, q + d * .006], [(.113, .18)] * 2, 22, mod=lambda w, v: 1 + .08 * sin(5 * w)), .62, GOLD, GR["arm" + n], fest("unter" + n), winkel=28)
    for i in range(30):      # grosse Gebetskette, haengt bis zum Guertel
        w = TAU * i / 30; x, u = cos(w) * .15, (1 - sin(w)) / 2; z = 1.47 - .36 * u ** 1.2; y = (VORN(min(abs(x), .16), z) + .045) if sin(w) < .55 else -.02 + .07 * (.99 - sin(w)) / .45; B.teil(kugel((x * (.72 + .3 * sin(pi * u)), y, z), (.024,) * 3 if i % 6 else (.034,) * 3, 10, 7), .16 if i % 6 else .95, 0, 0, W, winkel=60, kante=.3 + .3 * (i % 2))
    bronze(Lage(B, None, None, (-.12, .19, .74), kippen(.3)), .085, None, 18, .62, GOLD, gruppe=0, gew=fest("schossV")); B.teil(rohr([(-.12, .19, .88), (-.11, .16, 1.0)], [.008, .008], 6), .95, 0, 0, fest("schossV"))      # Glocke am Guertel
    B.teil(rohr([(.2, .1, 1.12), (.17, .13, .95), (.15, .15, .72)], [.022, .021, .024], 12), .7, .3, 0, fest("becken")); [B.teil(rohr([V(.2, .1, 1.12) * (1 - t) + V(.15, .15, .72) * t + V(-.004, -.003, 0), V(.2, .1, 1.12) * (1 - t - .03) + V(.15, .15, .72) * (t + .03)], [.026] * 2, 12), .16, 0, 0, fest("becken")) for t in (.1, .5, .86)]      # Bambusfloete
def korb(H, oben=.2, unten=-.235, r0=.128, r1=.162, ton=.8):
    """Tengai: hoher Korbhut aus Flechtwerk, Kopf unsichtbar"""
    n = 26; zz = np.linspace(0, 1, 9); r = lambda t: r1 + (r0 - r1) * max(0., t) ** 1.5 + .008 * sin(pi * t); z = lambda t: unten + (oben - unten) * t
    H.teil(dreher([(r(t), z(t)) for t in zz] + [(r0 * .9, oben + .022), (r0 * .6, oben + .04), (.004, oben + .05), (.004, oben + .03), (r0 * .8, oben)] + [(r(t) - .012, z(t)) for t in zz[::-1]], 52, lambda w, z_: 1 + .018 * (int(w / TAU * 52) % 2)), ton, 0, .35, 26)
    for t in np.linspace(.0, .98, 11): q = r(t) + .003; H.teil(rohr([(cos(w) * q, sin(w) * q, z(t)) for w in np.linspace(0, TAU, 41)], [(.0055, .0042)] * 41, 5, seite=(0, 0, 1)), ton * .62 if t not in (0.,) else .16, 0, .6)
    for b in range(10):      # Geflecht: versetzte Staebe zwischen den Reifen
        if b in (4, 5): continue
        for i in range(16): w = TAU * (i + .5 * (b % 2)) / 16; H.teil(rohr([(cos(w) * (r(t) + .001), sin(w) * (r(t) + .001), z(t)) for t in (.098 * b + .012, .098 * b + .086)], [(.0065, .003)] * 2, 4, seite=(-sin(w), cos(w), 0)), ton * (.72 if i % 2 else .5), 0, .6)
    for q, t in ((r0 * .92, .024), (r0 * .62, .042), (r0 * .3, .05)): H.teil(rohr([(cos(w) * q, sin(w) * q, oben + t) for w in np.linspace(0, TAU, 33)], [.006] * 33, 5), ton * .5, 0, .6)
    return r, z
def moenchskopf(B, J):
    H, _ = schaedel(B, J, .08, .5); r, z = korb(H); g = lambda w, zz, d: V(sin(w) * (r((zz + .235) / .435) + d), cos(w) * (r((zz + .235) / .435) + d), zz)
    H.teil(platte([[g(w, q, .006) for w in np.linspace(-.62, .62, 15)] for q in np.linspace(-.055, .03, 4)], .006), .04, 0, .5, 50)      # Sichtgitter
    for w in np.linspace(-.56, .56, 9): H.teil(rohr([g(w, -.056, .012), g(w, .031, .012)], [.005] * 2, 6), .9, 0, .7)
    for s in (1, -1): H.teil(platte([[g(s * (.27 + .13 * x), -.014 + .01 * s * 0 + .012 * y * (1 - x * x) + .006 * x, .0105) for x in np.linspace(-1, 1, 9)] for y in (-1, 0, 1)], .003), .97, GLUT, .9, 60)
    for q in (-.075, .05): H.teil(platte([[g(w, q + d, .008) for w in np.linspace(0, TAU, 45)] for d in (-.013, .013)], .006), .62, GOLD, .9, 50)
    for w in (-1.5, 1.5): H.teil(rohr([g(w, -.075, .012), g(w, -.2, .02), g(w * .8, -.3, .02)], [.009, .009, .007], 7), .95, 0, .5); H.teil(straehne(g(w * .8, -.28, .02), g(w * .8, -.33, .025), g(w * .78, -.4, .02), .022, .022), .95, .7, .5)
    H.teil(rohr([(0, 0, .245), (0, 0, .275), (0, 0, .285)], [.03, .026, .008], 12), .62, GOLD, .9); bronze(Lage(H, None, None, (.0, .1, .275 - .07), kippen(0)), .0001, None, 6) if 0 else None
    q = V(.108, .1, .155); H.teil(rohr([q + V(-.012, -.012, .05), q + V(.012, .012, .03)], [.004, .004], 5), .16, 0); H.teil(dreher([(.03, -.035), (.032, -.028), (.026, .0), (.018, .02), (.004, .026), (.004, -.03)], 14) if 0 else (dreher([(.03, -.035), (.032, -.028), (.026, .0), (.018, .02), (.004, .026), (.004, -.03)], 14)[0] + q + V(.022, .022, -.002), dreher([(.03, -.035), (.032, -.028), (.026, .0), (.018, .02), (.004, .026), (.004, -.03)], 14)[1]), .62, GOLD, .9)      # Gloeckchen am Hut

# ---------- Schatten: der Held in Schwarz
class Nacht:
    """Baut ueber eine vorhandene Figur und tauscht Weiss gegen Schwarz und Akzentfarbe"""
    def __init__(s, B, leib): s.B, s.leib = B, leib
    def teil(s, vf, ton=.5, art=0., *a, **k):
        if s.leib: ton, art = (.62, GOLD) if ton >= .85 and art == 0 else ((.1, art) if ton >= .85 else (ton * .8 if ton < .4 else ton * .5, art))
        elif art == .65: ton, art = .97, GLUT
        elif ton >= .9: ton = .1
        elif art == .7: ton = .95
        elif ton <= .125: ton, art = (.9, 0) if art == 0 else (ton, art)
        return s.B.teil(vf, ton, art, *a, **k)
def schatten(B, J):
    alt_ = figuren.fuchskopf; figuren.fuchskopf = lambda B_, J_: None; ninja(Nacht(B, True), J); figuren.fuchskopf = alt_; K = fest("brust")
    for s in (1, -1):      # zwei gerade Klingen gekreuzt auf dem Ruecken
        a, b = V(s * .25, -.2, 1.62), V(-s * .24, -.2, .92); d = (b - a) / np.linalg.norm(b - a); o = V(0, -.022 * (s > 0), 0); B.teil(rohr([a + d * .2 + o, b + o], [(.021, .029)] * 2, 4, seite=(0, 1, 0)), .16, 0, 0, K, winkel=30); B.teil(rohr([a + o, a + d * .17 + o], [(.015, .019)] * 2, 8), .62, GOLD, 0, K); B.teil(quader(a + d * .185 + o, (.07, .02, .07), rot((0, 1, 0), s * .6)), .9, 0, 0, K, fase=.004); [B.teil(rohr([a + d * t + o, a + d * (t + .03) + o], [(.025, .033)] * 2, 8), .62, GOLD, 0, K) for t in (.34, .6)]
    for i, (x, l) in enumerate(((-.15, .72), (-.075, .92), (0, .8), (.075, .96), (.15, .7))):      # zerfetzter Umhang
        P = [[V(x * (1 + .5 * u) + v * (.052 + .012 * u) * (1 - .55 * u ** 3), -.135 - .02 * (1 - abs(x) / .15) - .17 * u - .02 * sin(u * 7 + i), 1.46 - l * u) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 9)]; B.teil(platte(P, .01), .1 + .05 * (i % 2), .3, 0, lambda p: {"brust": float(glatt(1.05, 1.25, p[2])) + .001, "schossH": 1.001 - float(glatt(1.05, 1.25, p[2]))}, kante=.1 + .1 * (i % 2), winkel=30); B.teil(platte([[q * V(1, 1.02, 1) for q in P[k]] for k in (-2, -1)], .012), .62, GOLD, 0, fest("schossH"), kante=.7)
    a = J["armR"]; ab, aus = V(.55, 0, -.835), V(.835, 0, .55)
    def Pn(u, v): return a + V(.018, 0, .05) + ab * (.2 * u) + V(0, 1, 0) * v * (.085 + .035 * u) + aus * (.045 + .03 * u * u - .045 * v * v), aus
    stufen(B, Pn, 3, .12, .5, GR["armR"], fest("sodeR"), nv=9, kv=lambda v: .22 * (1 - abs(v)))
    for n, s in SEITEN: p = J["arm" + n]; [B.teil(straehne(p + V(s * .02, y, .06), p + V(s * .1, y * 1.3, .1), p + V(s * (.2 - .03 * i), y * 1.8, .2 - .06 * i), .03, .012, (0, 1, 0)), .14, 0, GR["arm" + n], fest("sode" + n)) for i, y in enumerate((0, .06, -.06))]
def schattenkopf(B, J):
    fuchskopf(Nacht(B, False), J); H = Kopf(B)
    for s in (1, -1): H.teil(straehne((s * .07, .03, .11), (s * .12, .03, .2), (s * .15, -.03, .31), .042, .016, (0, 1, 0)), .1, 0, .3); H.teil(straehne((s * .072, .045, .115), (s * .118, .046, .19), (s * .142, -.01, .29), .013, .01, (0, 1, 0)), .62, GOLD, .9)      # Ohren stossen durch den Hut
    maehne(H, [(180 + a, 0, (sin(rad(a)) * -.16, -.26, -.46 + .04 * abs(a) / 20), .05, 1.2) for a in (-50, -25, 0, 25, 50)], .95, .9, .024, .011)

# ---------- The Drowned Bell
def glockenleib(B, J):
    dk = .13; beine(B, J, 1.3, .3, 7, .3, .13, 1.06)
    for n, s in SEITEN: fuss(B, J, n, s, .13, .6); beinschiene(B, J, n, s, .6, dk); k, f = J["schien" + n], J["fuss" + n]; [B.teil(rohr([k * (1 - u) + f * u + V(0, .006, -.012), k * (1 - u) + f * u + V(0, .006, .012)], [(.09 - .025 * u, .1 - .025 * u)] * 2, 16), .84, .6, GR["bein" + n], fest("schien" + n)) for u in (.3, .4, .6, .7)]
    W = rumpf(B, J, .3, 1.2); prof = lambda t: (np.interp(t, [0, .25, .65, .85, 1], [.225, .245, .285, .262, .19]), np.interp(t, [0, .25, .6, .85, 1], [.2, .225, .225, .195, .14])); z0, z1 = .95, 1.48
    B.teil(rohr([(0, 0, z0 + (z1 - z0) * t) for t in np.linspace(0, 1, 12)], [prof(t) for t in np.linspace(0, 1, 12)], 34, eck=.92), .74, 0, 0, W, winkel=40)      # nackter, aufgedunsener Leib
    for s in (1, -1):      # Bronzeplatten auf Brust und Ruecken
        for vo in (1, -1):
            f = lambda u, v, d=0.: (lambda t, w: V(cos(w) * (prof(t)[0] + .016 + d), vo * sin(w) * (prof(t)[1] + .016 + d), z0 + (z1 - z0) * t))(.96 - .44 * u, pi / 2 - s * (.1 + (1.0 - .25 * u) * (v + 1) / 2)); B.teil(platte([[f(u, v) for v in np.linspace(-1, 1, 9)] for u in np.linspace(0, 1, 7)], .018), .5, GOLD, 0, W, winkel=26, kante=.3 + .2 * (s > 0)); B.teil(platte([[f(u, v, .008) for v in np.linspace(-1, 1, 9)] for u in (.86, 1.)], .016), .8, GOLD, 0, W, winkel=26, kante=.8)
            for v in np.linspace(-.75, .75, 4): B.teil(kugel(f(.12, v, .012), (.016,) * 3, 8, 6), .9, GOLD, 0, W)
    for i, (z, k) in enumerate(((.955, 1.0), (1.0, 1.02), (1.045, 1.03))): t = (z - z0) / (z1 - z0); q = prof(max(t, 0)); seil(B, z, (q[0] * k + .012, q[1] * k + .012), .033, .86 - .06 * (i % 2), W, 24)
    for s in (1, -1):      # Seile schraeg ueber die Brust
        P = []
        for u in np.linspace(0, TAU, 49): t = .52 + .43 * sin(u) * 1.; q = prof(np.clip(t, .06, .97)); P.append(V(s * cos(u) * 0 + s * sin(u) * .13 + cos(u) * 0, 0, 0))
        P = [(lambda t, w: V(cos(w) * (prof(t)[0] + .038), sin(w) * (prof(t)[1] + .038), z0 + (z1 - z0) * t))(np.clip(.55 + .42 * sin(w + (0 if s > 0 else pi) - 0.) * 1. * cos(0) if 0 else .55 + s * .42 * cos(w), .04, .99), w) for w in np.linspace(0, TAU, 57)]; B.teil(rohr(P, [.028] * 57, 7, mod=lambda a, v: 1 + .24 * abs(sin(a * 1.5 + v * 90))), .84, 0, 0, W, winkel=60, kante=.4 + .1 * s)
    B.teil(kugel((0, .285, 1.24), (.06, .035, .06), 16, 10), .84, .6, 0, W, winkel=60)
    for wo, d, br in (("V", -.46, .8), ("V", .46, .8), ("R", 0, .86), ("L", 0, .86), ("H", -.46, .8), ("H", .46, .8)):      # Rock aus Glockenplatten
        w0 = W0[wo] + d
        def P(u, v, w0=w0, br=br): w = w0 + v * br / 2; o = V(cos(w), sin(w), 0); x = .225 + .14 * u ** 1.6; return V(cos(w) * x * 1.06, sin(w) * x, .95 - .42 * u), o
        B.teil(platte([[P(u, v)[0] for v in np.linspace(-1, 1, 11)] for u in np.linspace(0, 1, 8)], .022), .26, .2, 0, SCH(wo, .95), winkel=28); [B.teil(platte([[P(u + e, v)[0] + P(u, v)[1] * .012 for v in np.linspace(-1.01, 1.01, 11)] for e in (-.03, .03)], .014), .85, GOLD, 0, SCH(wo, .95), winkel=28, kante=.8) for u in (.36, .96)]
        for v in (-.66, 0, .66): B.teil(kugel(P(.18, v)[0] + P(.18, v)[1] * .012, (.022,) * 3, 10, 7), .9, GOLD, 0, SCH(wo, .95), kante=.8)
    for n, s in SEITEN:
        a = J["arm" + n]; aermel(B, J, n, s, .74, (.07, .118, .112, .1, .09, .076, .056), 1., .02, 0); armschiene(B, J, n, s, .5, .9, 0); faust(B, J, n, s, .13, .74); e, h = J["unter" + n], J["hand" + n]; wickel(B, a, e, .55, .95, .108, .096, .86, GR["arm" + n], fest("arm" + n), 4)
        G = Lage(B, None, None, a + V(s * .045, 0, -.235), rot((0, 1, 0), s * .5)); zack = (lambda w, z: None if s > 0 and abs((w - .2 + pi) % TAU - pi) < .7 * (1 - z / .24) + .1 * sin(z * 60) and z < .24 else 1.); bronze(G, .29, zack, 36, .3, .2, zier=(.62, GOLD), gruppe=GR["arm" + n], gew=fest("sode" + n))      # Schulterglocken, die rechte ist zerbrochen
        pocken(B, G(V(s * .12, .08, .33)), G.M @ V(s * .7, .5, .5), 9, GR["arm" + n], fest("sode" + n), .055, .02); pocken(B, G(V(-s * .02, -.165, .22)), G.M @ V(0, -1, .1), 8, GR["arm" + n], fest("sode" + n), .055, .02); tang(B, G(V(s * .1, .13, .12)), .32, GR["arm" + n], fest("sode" + n), 4, .024)
    pocken(B, (.16, .2, 1.1), (.5, .8, -.1), 10, 0, W, .06, .02); pocken(B, (-.12, -.21, 1.34), (-.3, -1, .2), 14, 0, W, .085, .024); tang(B, (-.16, .22, .98), .36, 0, fest("schossV"), 4, .026); tang(B, (.05, -.24, 1.02), .5, 0, fest("schossH"), 5, .028, (0, -1, 0)); tang(B, (.1, -.2, 1.45), .4, 0, fest("brust"), 5, .026, (0, -1, 0))
def fratze(H, w0=-1.42, w1=1.42, ton=.93, art=0):
    """Oni-Maske der Glocke: schwere Brauen, breites Maul voller Zaehne"""
    g = lambda x, m, b: math.exp(-((x - m) / b) ** 2); rel = lambda w, z: .034 * g(abs(w), .4, .26) * g(z, .034 + .05 * (abs(w) - .3), .016) + .05 * g(w, 0, .22) * g(z, -.03, .026) + .024 * g(abs(w), .66, .22) * g(z, -.034, .026) + .026 * g(w, 0, .5) * g(z, -.148, .02) - .024 * math.exp(-(w / .6) ** 4) * g(z, -.095, .02)
    f = gesichtsplatte([.085, .04, -.01, -.06, -.12, -.175], [.09, .106, .114, .114, .1, .064], [.108, .116, .122, .126, .122, .104], 1.42, rel, 45, 40, .009); v, fl = f; fl = [q for q in fl if w0 - 1e-3 <= np.mean([math.atan2(v[k][0], v[k][1]) for k in q]) - .07 * sin(75 * np.mean([v[k][2] for k in q])) <= w1 + 1e-3] if w0 > -1.4 else fl
    H.teil((v, fl), ton, art, .5, 60); F = vorn(f); M = .5
    for s in ((1, -1) if w0 < -1 else (1,)):
        strich(H, F, (s * .014, -.012), (s * .086, .022), .0165, .03, M, .002); strich(H, F, (s * .026, -.007), (s * .074, .015), .0085, .97, .9, .002, ab=.006, art=GLUT)
        strich(H, F, (s * .01, .02), (s * .1, .066), .008, .1, M, .006, "keil", ab=.004); [strich(H, F, (s * (.06 + .012 * i), -.034 - .014 * i), (s * (.1 - .003 * i), -.018 - .02 * i), .004, .1, M, 0, "keil") for i in range(3)]
        H.teil(straehne((s * .056, .118, -.128), (s * .078, .172, -.11), (s * .066, .16, -.02), .015, .014), .97, 0); H.teil(straehne((s * .03, .135, -.075), (s * .034, .16, -.1), (s * .03, .15, -.13), .009, .008), .97, 0)
        for i in range(4): x = s * (.008 + .0125 * i); H.teil(straehne((x, .132, -.076), (x, .142, -.086), (x, .134, -.098), .0062, .005), .97, 0); H.teil(straehne((x + s * .005, .128, -.118), (x + s * .005, .138, -.108), (x + s * .005, .132, -.097), .0062, .005), .97, 0)
    strich(H, F, (-.056 if w0 < -1 else .002, -.097), (.056, -.097), .021, .03, M, 0, "spitz", ab=.003, n=19); return F
def tangbart(H, seiten=(1, -1)):
    for i in range(9):
        x = (i - 4) * .02
        if len(seiten) < 2 and x * seiten[0] < -.01: continue
        H.teil(straehne((x, .11 - abs(x) * .3, -.16), (x * 1.5, .15 - abs(x) * .3, -.24), (x * 1.7 + .01 * sin(i * 2), .12, -.4 + abs(x) * 1.5 - .03 * (i % 2)), .019, .008), .62 - .2 * (i % 2), GOLD, .85 + .04 * (i % 3), 24)
def glockenkopf1(B, J):
    H, _ = schaedel(B, J, .1, .5); fratze(H); tangbart(H)
    G = Lage(H, None, None, (0, -.012, .035), rot((1, 0, 0), .16)); s = .255      # Glocke als Helm, vorn hochgezogen, Rand tief im Nacken
    bronze(G, s, None, 44, .3, .2, zier=(.62, GOLD))
    for q in (1, -1):
        w = np.linspace(0, 1, 14); H.teil(rohr([(q * (.13 + .2 * sin(u * 1.75)), .06 - .03 * u, .13 + .02 * u + .34 * u ** 1.5 * (1 if q > 0 else .42)) for u in w], [(.046 * (1 - u) ** (.6 if q > 0 else .22) + .002, .042 * (1 - u) ** (.6 if q > 0 else .22) + .002) for u in w], 10, mod=lambda a, v: 1 + .08 * sin(v * 40)), .93 if 1 else .9, 0, .9, 26); H.teil(rohr([(q * .115, .055, .125), (q * .16, .055, .14)], [.058, .052], 14), .85, GOLD, .7)      # Hoerner, das linke abgebrochen
    pocken(NurKopf(H), (.09, .1, .3), (.6, .7, .4), 9, 0, None, .045, .017); pocken(NurKopf(H), (-.13, -.06, .2), (-.9, -.3, .3), 10, 0, None, .05, .018)
    maehne(H, [(s_ * a, -12, (s_ * x, y, z), .04, 1.6) for s_ in (1, -1) for a, x, y, z in ((92, .2, -.04, -.34), (112, .19, -.13, -.44), (134, .14, -.2, -.52), (158, .07, -.24, -.58))] + [(180, -12, (0, -.25, -.6), .04, 1.6)], .08, .82, .03, .013)
    for a, x, y, z in ((104, .2, -.1, -.36), (-120, -.18, -.17, -.46), (170, .04, -.25, -.5)): d = V(sin(rad(a)), cos(rad(a)), -.2); H.teil(straehne(d * .13, d * .2, (x, y, z), .026, .008, np.cross(d, UP)), .62, GOLD, .95, 24)
class NurKopf:
    """pocken() und tang() am Kopf: Gruppe und Gewichte stehen dort fest"""
    def __init__(s, H): s.H = H
    def teil(s, vf, ton, art, G, K, kante=None, winkel=30): s.H.teil(vf, ton, art, kante, winkel)
def glockenkopf2(B, J):
    """Zweite Haelfte des Kampfs: Glocke und halbe Maske gesprungen, darunter das Gesicht eines Ertrunkenen, Glut in den Rissen"""
    H, F = schaedel(B, J, .82); fratze(H, .05); s = -1; M = .2; tangbart(H, (1,))
    strich(H, F, (s * .012, -.008), (s * .068, .006), .018, .05, M, .002, ab=.0014); strich(H, F, (s * .026, -.004), (s * .054, .003), .0105, .97, .9, 0, ab=.004, art=GLUT); strich(H, F, (s * .012, .02), (s * .078, .036), .007, .1, M, .006, "keil", ab=.004)
    for a, b, d in (((-.02, -.03), (-.06, -.05), .002), ((-.034, -.05), (-.04, -.09), .0026), ((-.06, .06), (-.05, .02), .0024), ((-.076, .0), (-.07, -.05), .0028)): strich(H, F, a, b, d, .3, M, .002)
    strich(H, F, (-.036, -.074), (.0, -.07), .009, .04, M, -.004, ab=.003)
    for i in range(7): z_ = .085 - .042 * i; y = .122 + .03 * (i in (2, 3)); H.teil(straehne((.012, y, z_), (-.004 - .012 * (i % 2), y + .006, z_ - .016), (.008, y, z_ - .04), .013, .008), .95, GLUT if i % 2 else GOLD, .9)
    G = Lage(H, None, None, (0, -.012, .035), rot((1, 0, 0), .16)); bronze(G, .255, lambda w, z: None if abs((w - 2.45 + pi) % TAU - pi) < 1.3 - 1.1 * z / .5 + .13 * sin(z * 48) else 1., 44, .3, .2, zier=(.62, GOLD))      # die halbe Glocke fehlt
    o = lambda w, h: G(V(cos(w) * .19 * (1 - .12 * max(0, h - .3) / .1), sin(w) * .19 * (1 - .12 * max(0, h - .3) / .1), h))
    for R_ in ((1.42, .02, 1.05, .1, .8, .06), (1.05, .1, 1.1, .2, .75, .27), (1.6, .2, 1.3, .27, 1.05, .33), (1.1, .2, 1.3, .27, 1.3, .27)): H.teil(rohr([o(R_[i], R_[i + 1]) for i in (0, 2, 4)], [(.007, .005), (.006, .005), (.001, .001)], 5), .97, GLUT, .9)
    w = np.linspace(0, 1, 14); H.teil(rohr([(.13 + .2 * sin(u * 1.75), .06 - .03 * u, .13 + .02 * u + .34 * u ** 1.5) for u in w], [(.046 * (1 - u) ** .6 + .002, .042 * (1 - u) ** .6 + .002) for u in w], 10, mod=lambda a, v: 1 + .08 * sin(v * 40)), .93, 0, .9, 26)
    H.teil(kugel((0, -.02, .014), (.094, .11, .132), 28, 20), .08, .7, .8, 60)
    maehne(H, [(-a, e, (-x, y, z), .045, 1.4) for a, e, x, y, z in ((20, 66, .06, .16, -.02), (38, 58, .13, .13, -.12), (56, 50, .2, .1, .06), (74, 40, .26, .03, -.1), (92, 45, .28, -.04, .12), (110, 30, .28, -.12, -.14), (132, 45, .22, -.22, .1), (150, 25, .16, -.26, -.3), (60, 72, .16, .06, .26), (110, 72, .18, -.1, .28))] + [(a, -10, (x, y, z), .04, 1.6) for a, x, y, z in ((95, .2, -.05, -.34), (120, .18, -.16, -.46), (145, .11, -.23, -.54), (172, .03, -.26, -.6))], .08, .82, .029, .013)
    pocken(NurKopf(H), (-.07, .085, -.03), (-.7, .7, 0), 7, 0, None, .03, .011)

# ---------- The Ink Seller
def haendler(B, J, kiste=True):
    dk = .2; beine(B, J, .96, .3, 6, .42, .12)
    for n, s in SEITEN: k, f = J["schien" + n], J["fuss" + n]; fuss(B, J, n, s, .9, .5); wickel(B, k, f, .4, 1.0, .06, .042, .9, GR["bein" + n], fest("schien" + n), 6)
    W = rumpf(B, J, .56, 1.0); kragen(B, W, .93, .024, .42, None); kragen(B, W, dk, .04, .5, .62); bandring(B, 1.02, (.156, .13), .12, .62, W); B.teil(rohr([(0, 0, 1.015), (0, 0, 1.03)], [(.168, .142)] * 2, 26), .16, 0, 0, W)
    for wo, d, br, z1 in (("R", 0, .95, .5), ("L", 0, .95, .5), ("H", -.42, .86, .44), ("H", .42, .86, .44), ("V", -.5, .7, .5), ("V", .5, .7, .5)): bahn(B, .5, wo, d, .155, .27, 1.0, z1, br, .0, .02, saum=dk, welle=.014)
    bahn(B, .9, "V", 0, .168, .27, 1.0, .5, .9, .0, .01, saum=.62)      # Schuerze mit Tuscheflecken
    for x, z, r in ((-.06, .74, .03), (.05, .66, .042), (.0, .84, .02), (.08, .78, .016), (-.09, .62, .02)): t = (1. - z) / .5; q = .168 + .102 * t ** .85; B.teil(kugel((x, math.sqrt(max(0, 1 - (x / (q * 1.08)) ** 2)) * q * .94 + .006, z), (r, .006, r * 1.2), 12, 7), .07, 0, 0, SCH("V", 1.), winkel=60)
    B.teil(kugel((0, -.1, 1.38), (.17, .12, .15), 20, 12), .56, .3, 0, fest("brust"))      # krummer Ruecken
    for n, s in SEITEN: lumpen(B, J, n, s, .54, .66, .0, tropf=0); aermel(B, J, n, s, .93, (.04, .05, .046, .042, .04, .036, .03), 1., .04, 0); faust(B, J, n, s, .9, .84); a = J["arm" + n]; B.teil(platte([[V(s * (.112 + d), y, z) for d in (-.02, 0, .02)] for y, z in ((.13, 1.2), (.155, 1.32), (.125, 1.45), (.03, 1.515), (-.08, 1.5), (-.17, 1.44))], .016), .16, 0, 0, fest("brust"), winkel=30)
    if not kiste: return
    # Rueckenkiste mit Schubladen, Rollen, Pinseln, Toepfen und Laterne
    K = fest("brust"); C = Lage(B, None, None, (0, -.36, 1.2), rot((1, 0, 0), .1)); k = dict(gruppe=0, gew=K); C.teil(quader((0, 0, .06), (.46, .3, .74)), .3, .35, fase=.01, **k)
    for x in (-1, 1):
        for y in (-1, 1): C.teil(quader((x * .225, y * .145, .06), (.035, .035, .8)), .16, 0, fase=.005, **k)
    for r, z in enumerate((-.22, -.04, .14)):
        for x in ((-.105, .105) if r != 1 else (0,)): b = .19 if r != 1 else .4; C.teil(quader((x, -.152, z), (b, .02, .155)), .62 - .12 * (r % 2), 0, fase=.006, **k); C.teil(kugel((x, -.17, z), (.016, .014, .016), 8, 6), .62, GOLD, **k)
    for x in (-1, 1): C.teil(quader((x * .235, 0, .1), (.012, .2, .3)), .55, 0, **k); [C.teil(rohr([(x * .25, -.06 + .06 * i, .28), (x * .27, -.06 + .06 * i, .0), (x * .26, -.06 + .06 * i, -.06)], [.006, .012, .004], 6), .7, .3, **k) for i in range(3)]
    C.teil(quader((0, 0, .45), (.56, .4, .035)), .16, 0, fase=.01, **k)
    for s in (.3, -1): C.teil(platte([[V(q, s * .01 + s * .24 * u, .62 - .13 * u ** 1.2 + .03 * abs(q / .34) ** 3) for q in np.linspace(-.34, .34, 9)] for u in np.linspace(0, 1, 5)], .02), .24, .3, winkel=30, **k)      # Daechlein
    C.teil(rohr([(-.36, 0, .645), (0, 0, .625), (.36, 0, .645)], [.024, .02, .024], 8), .62, GOLD, **k)
    for i, (x, y, l, r) in enumerate(((-.17, .02, .5, .034), (-.1, .05, .62, .03), (-.03, .0, .44, .036), (.05, .04, .56, .03), (.12, .0, .48, .034))): a = V(x, y + .1, .42); b = a + V(x * .5, .02, l * .62); C.teil(rohr([a, b], [r, r], 10), .95, 0, kante=.2 + .15 * i, **k); C.teil(rohr([b, b + (b - a) * .08], [r * .5] * 2, 8), .16, 0, **k); C.teil(rohr([(a + b) / 2, a * .45 + b * .55], [r * 1.06] * 2, 10), .62, GOLD, **k)
    a = V(.3, -.02, .55); C.teil(rohr([(.2, 0, .5), (.3, -.02, .56), (.42, -.02, .52)], [.012] * 3, 6), .16, 0, **k); C.teil(rohr([(.42, -.02, .5), (.42, -.02, .46)], [.005] * 2, 5), .1, 0, **k); t = np.linspace(0, 1, 9); C.teil(rohr([(.42, -.02, .46 - .2 * u) for u in t], [.075 * math.sqrt(max(.05, 1 - (2 * u - 1) ** 2 * .85)) for u in t], 14), .97, GLUT, kante=.9, **k); [C.teil(rohr([(.42, -.02, z), (.42, -.02, z - .018)], [.036] * 2, 10), .1, 0, **k) for z in (.468, .275)]      # Laterne am Arm
    for i, (x, l) in enumerate(((-.42, .16), (-.36, .24), (-.3, .18))): C.teil(rohr([(x, .04, .46), (x, .04, .46 - l)], [.004] * 2, 5), .1, 0, **k); q = V(x, .04, .44 - l); C.teil(rohr([q, q - V(0, 0, .02), q - V(0, 0, .06), q - V(0, 0, .085)], [.02, .034, .036, .02], 10), (.12, .62, .4)[i], GOLD if i == 1 else 0, **k)
    C.teil(rohr([(-.46, .04, .465), (-.2, .04, .48)], [.012] * 2, 6), .16, 0, **k)
    B.teil(rohr([(-.2, .06, .98), (-.21, .09, .9)], [.036, .042], 12), .12, 0, 0, fest("becken")); B.teil(rohr([(-.2, .06, .98), (-.205, .02, 1.1), (-.2, -.01, 1.2)], [.012, .012, .006], 7), .62, GOLD, 0, fest("becken"))      # Schreibzeug am Guertel
def haendlerkopf(B, J):
    """Dachsmaske: weiss mit zwei schwarzen Streifen, runde Ohren, darunter ein langer Altersbart"""
    H, _ = schaedel(B, J, .84, .3); g = lambda x, m, b: math.exp(-((x - m) / b) ** 2)
    f = gesichtsplatte([.1, .06, .01, -.03, -.065, -.095], [.082, .1, .106, .094, .07, .034], [.1, .114, .118, .115, .108, .096], 1.34, lambda w, z: .066 * g(w, 0, .3) * g(z, -.052, .032) + .02 * g(w, 0, .22) * g(z, .0, .06) + .012 * g(abs(w), .62, .25) * g(z, -.02, .03), 45, 32); H.teil(f, .95, 0, .5, 60); F = vorn(f); M = .5
    for s in (1, -1):
        strich(H, F, (s * .018, -.052), (s * .066, .088), .02, .06, M, -.004, "gleich", n=17); strich(H, F, (s * .032, -.003), (s * .06, .009), .0075, .97, .9, .003, ab=.005, art=GLUT); strich(H, F, (s * .03, .0055), (s * .062, .016), .0022, .95, M, .003, ab=.006)
        H.teil(kugel((s * .086, .02, .1), (.034, .02, .034), 14, 9), .1, 0, .3); H.teil(kugel((s * .087, .034, .1), (.02, .012, .02), 12, 8), .9, 0, .6)
        for i in range(3): H.teil(straehne((s * .03, .16, -.056), (s * .07, .165, -.05 - .012 * i), (s * (.12 - .01 * i), .12, -.04 - .026 * i), .0035, .003, (0, 0, 1)), .3, 0, .7)      # Schnurrhaare
        H.teil(straehne((s * .096, .03, -.02), (s * .13, .03, -.04), (s * .125, .0, -.13), .026, .012), .93, .7, .85)
    H.teil(kugel((0, .19, -.046), (.017, .012, .013), 12, 8), .05, 0, .6)
    for i in range(7): x = (i - 3) * .016; H.teil(straehne((x, .1, -.09), (x * 1.3, .15, -.18), (x * .7 + .01 * sin(i), .13, -.36 + abs(x) * 2.4), .016, .011), .95, .7, .82 + .04 * (i % 3), 24)      # Bart
    n = 26; H.teil(kugel((0, -.02, .02), (.1, .114, .13), 28, 20), .62, GOLD, .35, 60)      # Kopftuch
    H.teil(rohr([(cos(w) * .108, -.012 + sin(w) * .122, .066 + .018 * sin(w)) for w in np.linspace(0, TAU, 33)], [(.012, .02)] * 33, 6, seite=(1, 0, 0)), .16, 0, .5); H.teil(kugel((.0, -.125, .085), (.034, .03, .03), 12, 8), .16, 0, .5)
    for s, l in ((1, .16), (-1, .22)): H.teil(straehne((0, -.13, .08), (s * .06, -.2, .06), (s * .08, -.2, .06 - l), .026, .007), .16, 0, .5)
    for a, x, y, z in ((110, .12, -.09, -.16), (140, .09, -.14, -.2), (180, 0, -.16, -.22), (220, -.09, -.14, -.2), (250, -.12, -.09, -.16)): maehne(H, [(a, -8, (x, y, z), .02, 1.1)], .93, .9, .024, .011)
    H.teil(rohr([(.07, -.13, .13), (-.05, -.09, .2)], [.006, .005], 6), .62, .3, .7) if 0 else None

# ---------- Waffen und Dinge
def kunai(B):
    vs = []; n = 13
    for i in range(n):
        t = i / (n - 1); b = .036 * (min(1, t / .22) if t < .22 else ((1 - t) / .78) ** .8) + .002; z = .055 + .25 * t
        for x, y in ((0, -b), (.012 * (1 - t) + .001, 0), (0, b), (-.012 * (1 - t) - .001, 0)): vs.append(V(x, y, z))
    B.teil((np.array(vs), [(i * 4 + k, i * 4 + (k + 1) % 4, i * 4 + 4 + (k + 1) % 4, i * 4 + 4 + k) for i in range(n - 1) for k in range(4)] + [(3, 2, 1, 0), tuple((n - 1) * 4 + k for k in range(4))]), .97, 1., winkel=20)
    B.teil(rohr([(0, 0, z) for z in np.linspace(-.08, .062, 15)], [(.0125 + .003 * (i % 2),) * 2 for i in range(15)], 9), .16, .55, winkel=25); B.teil(rohr([(0, cos(w) * .026, -.108 + sin(w) * .026) for w in np.linspace(0, TAU, 21)], [.0075] * 21, 7), .85, 0)
    for s in (1, -1): B.teil(straehne((0, .0, -.13), (s * .012, .03, -.2), (s * .02, .02, -.3), .016, .005), .62, GOLD)
def wanderstab(B):
    """Ringstab der Moenche: Holzschaft, Zwinge, zwei Bogen mit losen Ringen, kleine Glocke"""
    schaft(B, -.72, 1.0, .02); B.teil(rohr([(0, 0, z) for z in (.96, .99, 1.05, 1.08)], [.03, .038, .032, .022], 14), .62, GOLD); B.teil(rohr([(0, 0, -.8), (0, 0, -.76), (0, 0, -.7)], [.005, .024, .025], 10), .85, 0)
    for s in (1, -1): B.teil(rohr([(0, s * y, z) for y, z in ((.012, 1.06), (.07, 1.1), (.108, 1.19), (.09, 1.29), (.03, 1.36), (.0, 1.42))], [.013, .013, .012, .012, .011, .008], 9), .62, GOLD)
    B.teil(rohr([(0, 0, 1.06), (0, 0, 1.36), (0, 0, 1.5)], [.014, .012, .003], 9), .62, GOLD); B.teil(kugel((0, 0, 1.4), (.026,) * 3, 12, 8), .9, 0)
    for s in (1, -1):
        for i in range(3): m = V(0, s * (.106 - .004 * i), 1.15 + .035 * i); r = .042; B.teil(rohr([m + V(cos(w) * r, s * (.5 + .5 * sin(w)) * r * .8, -r * .8 + sin(w) * r * .8) for w in np.linspace(0, TAU, 19)], [.006] * 19, 6), .95, 0)
    bronze(Lage(B, None, None, (0, 0, 1.125)), .06, None, 18, .62, GOLD); B.teil(straehne((0, .03, 1.02), (0, .09, .92), (0, .06, .76), .03, .03), .95, .7); B.teil(rohr([(0, .0, .72), (0, 0, .9)], [.026, .026], 10), .9, .55)
def glockenhammer(B):
    """Schlegel mit Bronzeglocke, Oeffnung in Schlagrichtung (-y). Griff im Ursprung, Glocke um z = 1.12"""
    schaft(B, -.8, 1.4, .03); m = V(0, 0, 1.12); s = .56; G = Lage(B, None, None, m + V(0, -.42, 0), rot((1, 0, 0), -pi / 2)); bronze(G, s, lambda w, z: None if abs((w - 1.9 + pi) % TAU - pi) < .5 * (1 - z / .4) + .07 * sin(z * 40) and z < .4 else 1., 44, .3, .2, zier=(.62, GOLD))
    for d in (-.34, .34): B.teil(rohr([(0, 0, 1.12 + d - .035), (0, 0, 1.12 + d + .035)], [(.052, .06)] * 2, 14), .85, GOLD)
    for i in range(5): B.teil(rohr([m + V(cos(w) * (.372 - .005 * abs(i - 2)), -.03 + .045 * (i - 2) + .012 * sin(w * 2 + i), sin(w) * (.372 - .005 * abs(i - 2))) for w in np.linspace(0, TAU, 41)], [.02] * 41, 6), .86 - .08 * (i % 2), .6)      # Seilwicklung
    pocken(B, m + V(.24, -.2, .24), (.7, -.1, .7), 11, 0, None, .08, .026); pocken(B, m + V(-.3, .06, .17), (-.85, .1, .5), 9, 0, None, .07, .024); tang(B, m + V(.2, .12, -.27), .4, 0, None, 4, .026); tang(B, m + V(-.12, -.25, -.32), .34, 0, None, 3, .024)
    B.teil(rohr([(0, 0, 1.38), (0, 0, 1.44), (0, 0, 1.5)], [.04, .05, .02], 12), .85, GOLD); B.teil(rohr([(0, 0, -.9), (0, 0, -.86), (0, 0, -.78)], [.012, .05, .04], 12), .85, GOLD); B.teil(rohr([(0, 0, z) for z in np.linspace(-.24, .52, 41)], [(.034 + .005 * (i % 2),) * 2 for i in range(41)], 10), .82, .55, winkel=25)
    B.teil(rohr([V(0, -.42, 1.12) + V(0, u, 0) for u in (.3, .0, -.05)], [.02, .02, .05], 10), .3, .35); B.teil(kugel(m + V(0, -.45, 0), (.07, .07, .07), 14, 9), .85, 0)      # Kloeppel
def muenze(B):
    """Mon: Radius .16, liegt flach (Achse nach oben), quadratisches Loch"""
    n = 40; q = lambda w: .042 / max(abs(cos(w)), abs(sin(w)))
    for a, b, h, t in ((lambda w: q(w), lambda w: .16, .012, .55), (lambda w: q(w), lambda w: q(w) + .014, .019, .85), (lambda w: .14, lambda w: .162, .019, .85)):
        vs = [V(cos(w) * r, sin(w) * r, z) for w in np.linspace(pi / 4, pi / 4 + TAU, n + 1)[:-1] for r, z in ((a(w), -h), (b(w), -h), (b(w), h), (a(w), h))]; B.teil((np.array(vs), [(i * 4 + k, (i + 1) % n * 4 + k, (i + 1) % n * 4 + (k + 1) % 4, i * 4 + (k + 1) % 4) for i in range(n) for k in range(4)]), t, GOLD, kante=t, winkel=30)
    for s in (1, -1):
        for x, y, b, l in ((0, .094, .05, .01), (0, .114, .036, .01), (0, .1, .01, .05), (.094, 0, .01, .05), (.108, .012, .034, .009), (.1, -.014, .042, .009)): 
            for k in (1, -1): B.teil(quader((x * k, y * k, s * .0135), (b, l, .006)), .9, GOLD, kante=.9)
def neue():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; F = {}
    for name, bau_, koepfe, sch, hue in (("ertrunken", ertrunken, {"": ertrunkenkopf}, .185, .095), ("moench", moench, {"": moenchskopf}, .2, .1), ("schatten", schatten, {"": schattenkopf}, .19, .1), ("glocke", glockenleib, {"": glockenkopf1, "2": glockenkopf2}, .275, .135), ("haendler", haendler, {"": haendlerkopf}, .19, .1)):
        def f(name=name, bau_=bau_, koepfe=koepfe, J=gelenke(sch, hue)):
            B = Bau(KN); bau_(B, J); B.schreib("samurai_" + name, ex(J))
            for z, k in koepfe.items(): B = Bau(KN); k(B, J); B.schreib("kopf_" + name + z, ex(J))
        F[name] = f
    for name, w in (("kunai", kunai), ("wanderstab", wanderstab), ("glockenhammer", glockenhammer), ("muenze", muenze)):
        def f(name=name, w=w): B = Bau(); w(B); B.schreib(name)
        F[name] = f
    F["kodachi"] = lambda: schwert("kodachi", .46, .24); return F

if __name__ == "__main__" and "wurf" in sys.argv:
    for name, f in (("wurfnadel", wurfnadel), ("wurfstern", wurfstern), ("herz", herz)): B = Bau(); f(B); B.schreib(name)
elif __name__ == "__main__":
    N_ = neue(); WAHL = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if WAHL: [N_[w]() for w in WAHL]
    else: alte(); [f() for f in N_.values()]
