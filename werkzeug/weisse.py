# Figuren des White Pass: Schneelaeufer, Wolf, Lawinentraeger, The Pale Twin. Dazu Kettensichel, Gewicht, Kralle, Holzhammer und das Kordelkaestchen fuer die Werkstatt.
# blender -b --factory-startup -P werkzeug/weisse.py -- [laeufer wolf traeger zwilling sichel gewicht kralle hammer kordel]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
WAHL = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]
import figuren, krieger
from krieger import *
from meister import maske, haarkappe, augen
g = lambda x, m, b: math.exp(-((x - m) / b) ** 2)
class Um:
    """Baut ueber eine vorhandene Figur und faerbt sie mit f(ton, art) um"""
    def __init__(s, B, f): s.B, s.f = B, f
    def teil(s, vf, ton=.5, art=0., *a, **k):
        if callable(ton): t0 = ton; ton = lambda p: s.f(t0(p), art)[0]; return s.B.teil(vf, ton, art, *a, **k)
        ton, art = s.f(ton, art); return s.B.teil(vf, ton, art, *a, **k)
def leib(B, J, f):      # der Ninja ohne Kopf
    alt_ = figuren.fuchskopf; figuren.fuchskopf = lambda B_, J_: None; ninja(Um(B, f), J); figuren.fuchskopf = alt_
def zottel(B, W, z, r, lang, n, ton, zacken=.03, G=0, rand=.3):
    """Kranz aus spitzen Strohbuescheln oder Fell"""
    for i in range(n):
        w = TAU * i / n + .13 * sin(i * 5); o = V(cos(w), sin(w), 0); a = o * V(r[0], r[1], 0) + V(0, 0, z); l = lang * (.82 + .3 * abs(sin(i * 2.7))); q = V(-sin(w), cos(w), 0)
        B.teil(straehne(a, a + o * zacken - V(0, 0, l * .5), a + o * zacken * 1.5 - V(0, 0, l), .05, .012, q, 7, .8, .5), ton - .12 * (i % 3 == 0), .3, G, W, kante=rand + .1 * (i % 3), winkel=24)

# ---------- Schneelaeufer: Strohmantel, tiefe Strohhaube, Holzbrille mit schmalem Schlitz
def laeufer(B, J):
    leib(B, J, lambda t, a: (.9 if t < .15 else (.34 if t > .85 else .62), a)); K = fest("brust")
    zottel(B, K, 1.47, (.15, .13), .36, 26, .96, .1); zottel(B, K, 1.49, (.12, .1), .22, 20, .9, .085, 0, .5)
    for n, s in SEITEN:
        f = J["fuss" + n]; c = V(f[0] * 1.06, .05, .035)      # Schneereifen
        B.teil(rohr([c + V(cos(w) * .1, sin(w) * .2, 0) for w in np.linspace(0, TAU, 29)], [.014] * 29, 7), .3, .35, GR["bein" + n], fest("fuss" + n), winkel=40)
        for y in (-.09, .0, .09): B.teil(rohr([c + V(-.09, y, 0), c + V(.09, y, 0)], [.008] * 2, 6), .5, .4, GR["bein" + n], fest("fuss" + n))
def laeuferkopf(B, J):
    H, _ = schaedel(B, J, .1, .5); F = maske(H, .24, lambda w, z: .012 * g(w, 0, .2) * g(z, -.03, .04)); haarkappe(H, .1)
    P = [[V(sin(w) * (.103 + .004 * abs(z)), cos(w) * .12 + .012, .012 + .03 * z) for w in np.linspace(-1.15, 1.15, 21)] for z in (-1, -.5, .5, 1)]; H.teil(platte(P, .012), .6, .35, .5)      # Brille
    for s in (1, -1): strich(H, vorn(platte(P, .012)), (s * .014, .012), (s * .08, .014), .0065, .97, .9, 0, "gleich", ab=.008, art=GLUT)
    z = np.linspace(0, 1, 18); n = 48; pr = lambda u: (.205 * (1 - u) ** .55 + .012, .2 * (1 - u) ** .55 + .012); pu = lambda u, w, c=1.: V(cos(w) * pr(u)[0] * c, sin(w) * pr(u)[1] * c - .018 - .07 * u * u, -.13 + .46 * u + .03 * u * sin(w))      # Haube wie ein umgestuelpter Strohsack, vorn ein Fenster
    for innen in (0, 1):
        vs = np.array([pu(u, TAU * k / n, 1 + .03 * (k % 2) - .05 * innen) for u in z for k in range(n)]); loch = lambda i, k: abs((TAU * (k + .5) / n - pi / 2 + pi) % TAU - pi) < .78 - .5 * max(0, (i - 6) / 3) and i < 9
        fs = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k)[::-1 if innen else 1] for i in range(17) for k in range(n) if not loch(i, k)] + [tuple(17 * n + k for k in range(n))[::-1 if innen else 1]]; H.teil((vs, fs), .95 if not innen else .2, .3, .3, 20)
    for u in (.58, .76): H.teil(rohr([pu(u, w, 1.03) for w in np.linspace(0, TAU, 41)], [.009] * 41, 6), .62, GOLD, .4)
    for i in range(7): w = TAU * i / 7; o = V(0, -.062, .335); H.teil(straehne(o, o + V(cos(w) * .03, sin(w) * .03, .05), o + V(cos(w) * .07, sin(w) * .07, .06), .012, .006), .9, .3, .5)

# ---------- Wolf: graues Fell, Wolfsmaske mit offenem Fang, Eisenkrallen
def wolf(B, J):
    leib(B, J, lambda t, a: (.3 if t < .15 else (.72 if t > .85 else .2), a)); K = fest("brust")
    zottel(B, K, 1.5, (.13, .11), .24, 24, .78, .11, 0, .2); zottel(B, K, 1.43, (.17, .14), .2, 20, .5, .07, 0, .4); zottel(B, fest("becken"), 1.04, (.15, .125), .3, 20, .62, .05)
    for i in range(9):      # Rute
        u = i / 8; o = V(0, -.13 - .2 * u, 1.0 - .46 * u); B.teil(straehne(o, o + V((-1) ** i * .03, -.09, -.05), o + V((-1) ** i * .03, -.1, -.2), .05, .03, (1, 0, 0), 7, .8), .8 - .25 * (i % 2), .3, 0, fest("schossH"), kante=.3)
    for n, s in SEITEN: a = J["arm" + n]; [B.teil(straehne(a + V(s * .01, y, .05), a + V(s * .09, y * 1.5, .06), a + V(s * .13, y * 2, -.07), .05, .014, (0, 1, 0), 7, .8), .7 - .2 * (i % 2), .3, GR["arm" + n], fest("sode" + n)) for i, y in enumerate((-.07, -.03, .02, .06))]
def wolfkopf(B, J):
    H, _ = schaedel(B, J, .1, .5)
    f = gesichtsplatte([.09, .05, .01, -.03, -.06, -.085], [.08, .097, .1, .084, .058, .03], [.1, .114, .12, .118, .112, .1], 1.34, lambda w, z: .1 * g(w, 0, .36) * g(z, -.05, .04) + .03 * g(w, 0, .2) * g(z, .0, .04) + .014 * g(abs(w), .5, .2) * g(z, .04, .018), 41, 32); H.teil(f, .9, 0, .5, 60); F = vorn(f); M = .5
    augen(H, F, .04, GLUT, .012, .05, .0135, .02, .076); H.teil(kugel((0, .222, -.03), (.017, .014, .012), 12, 8), .04, 0, .9)
    k = gesichtsplatte([-.1, -.125, -.155], [.062, .056, .034], [.104, .11, .098], 1.25, lambda w, z: .1 * g(w, 0, .42) * g(z, -.118, .034), 31, 14); H.teil(k, .7, 0, .6, 60); K_ = vorn(k); H.teil(kugel((0, .13, -.098), (.036, .07, .014), 16, 8), .62, GOLD, .9)      # Unterkiefer, der Fang steht offen
    for s in (1, -1):
        for x, l in ((.012, .02), (.024, .036), (.038, .02), (.052, .016)): q = F(s * x, -.072); H.teil(straehne(q + V(0, -.006, .006), q + V(0, .002, -.01), q + V(0, -.004, -l), .008, .007), .98, 0)
        for x, l in ((.014, .016), (.03, .028), (.044, .014)): q = K_(s * x, -.112); H.teil(straehne(q + V(0, -.006, -.004), q + V(0, .0, .008), q + V(0, -.004, l), .007, .006), .98, 0)
        H.teil(straehne((s * .062, .05, .09), (s * .09, .045, .15), (s * .1, .02, .235), .038, .016, (1, 0, 0), 8, .8), .5, 0, .3); H.teil(straehne((s * .064, .064, .095), (s * .088, .06, .15), (s * .097, .034, .21), .02, .01, (1, 0, 0), 8, .8), .12, 0, .9)
        for i in range(3): strich(H, F, (s * (.05 + .008 * i), -.022 - .012 * i), (s * (.094 - .005 * i), .0 - .018 * i), .0042, .1, M, -.003, "keil")
        strich(H, F, (s * .008, .055), (s * .05, .085), .005, .1, M, .006, "keil")
    haarkappe(H, .6, .3); maehne(H, [(a, e, (sin(rad(a)) * (.17 + .02 * (i % 2)), cos(rad(a)) * .16 - .05, -.12 + .003 * e), .03, 1.5) for i, (a, e) in enumerate([(a, 8) for a in range(62, 300, 17)] + [(a, 42) for a in range(70, 300, 24)])], .8, .5, .026, .012, .3)

# ---------- Lawinentraeger: Kloben mit Baerenfell, Eisbart, Dach aus Schnee auf dem Rücken
def traeger(B, J):
    kroete(Um(B, lambda t, a: (.66 if a == GOLD else (.24 if t < .2 else (.95 if t > .55 else .5)), 0 if a == GOLD else a)), J); K = fest("brust")
    zottel(B, K, 1.53, (.2, .17), .42, 26, .97, .13, 0, .2); zottel(B, K, 1.5, (.17, .14), .24, 20, .82, .12, 0, .5); zottel(B, fest("becken"), 1.02, (.24, .23), .4, 24, .9, .07)
    for x, y, z, r in ((-.16, -.2, 1.5, .15), (.15, -.21, 1.52, .16), (0, -.24, 1.6, .15), (-.3, -.06, 1.5, .1), (.3, -.06, 1.5, .1)): B.teil(kugel((x, y, z), (r, r * .8, r * .62), 18, 12), .99, .05, 0, K, winkel=80)      # Schnee auf den Schultern
    for i in range(9): x = (i - 4) * .05; B.teil(straehne((x, -.33, 1.42), (x, -.35, 1.3), (x * 1.05, -.34, 1.2 - .07 * (i % 3)), .016, .014), .9, 0, 0, K, kante=.7)
def traegerkopf(B, J):
    H, _ = schaedel(B, J, .1, .5); rel = lambda w, z: .036 * g(abs(w), .42, .3) * g(z, .036, .018) + .05 * g(w, 0, .24) * g(z, -.03, .03) + .02 * g(w, 0, .6) * g(z, -.12, .03)
    f = gesichtsplatte([.085, .04, -.01, -.06, -.12, -.165], [.1, .118, .126, .124, .106, .07], [.11, .12, .126, .128, .122, .104], 1.4, rel, 43, 36); H.teil(f, .58, 0, .5, 60); F = vorn(f); augen(H, F, .03, GLUT, -.002, .04, .0145, .02, .084)
    strich(H, F, (-.06, -.088), (.06, -.088), .012, .04, .5, -.006, "spitz", ab=.003, n=19)
    for i in range(11):      # Eisbart
        x = (i - 5) * .021; H.teil(straehne((x, .145 - abs(x) * .35, -.11 - .2 * abs(x)), (x * 1.2, .24 - abs(x) * .5, -.19), (x * 1.15, .25 - abs(x) * .5, -.37 + abs(x) * 1.3 - .04 * (i % 2)), .021, .012), .97, 0, .8)
    for s in (1, -1): H.teil(straehne((s * .012, .15, -.055), (s * .07, .16, -.06), (s * .15, .1, -.14), .02, .012, (0, 0, 1)), .96, 0, .7); H.teil(straehne((s * .02, .14, .045), (s * .08, .14, .07), (s * .14, .08, .05), .016, .012, (0, 0, 1)), .97, 0, .7)
    n = 40; pr = [(1, -.01), (.97, .015), (.7, .07), (.4, .13), (.14, .18), (.02, .2)]; vs = [V(cos(w) * .27 * a * (1 + .03 * sin(7 * w)), sin(w) * .25 * a * (1 - .28 * math.exp(-((w - pi / 2) / .6) ** 2)) - .02, .07 + z) for a, z in pr for w in np.linspace(0, TAU, n + 1)[:-1]]; fs = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(5) for k in range(n)] + [tuple(range(n))[::-1], tuple(5 * n + k for k in range(n))]; H.teil((np.array(vs), fs), .3, .8, .3, 26)
    H.teil(kugel((.01, -.03, .2), (.19, .18, .1), 26, 14, lambda v: V(v[0], v[1], max(v[2], -.05 + .02 * sin(v[0] * 30) - v[0] ** 2 * 1.6 - v[1] ** 2 * 1.6))), .99, .05, .03, 80)      # Schneehaube auf dem Hut

# ---------- The Pale Twin: dieselbe Figur, aber nie mit Tusche gefuellt. Die Maske ist leer, nur ein roter Strich
def zwilling(B, J):
    leib(B, J, lambda t, a: (.97 if t < .15 else (.5 if t > .85 else .8), 0 if a < .6 else a)); K = fest("brust")
    for i, (x, l) in enumerate(((-.17, .9), (-.1, 1.12), (-.03, .98), (.04, 1.16), (.11, .94), (.17, 1.06))):      # Bahnen aus unbemaltem Papier statt Umhang
        P = [[V(x * (1 + .8 * u) + v * (.05 + .012 * u), -.135 - .02 - .24 * u - .03 * sin(u * 6 + i * 1.7), 1.47 - l * u) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 10)]; W = lambda p: {"brust": float(glatt(1.05, 1.25, p[2])) + .001, "schossH": 1.001 - float(glatt(1.05, 1.25, p[2]))}
        B.teil(platte(P, .008), .98, .2, 0, W, kante=.1 + .1 * (i % 2), winkel=30); B.teil(platte([[q + V(0, .006, 0) for q in P[k]] for k in (-2, -1)], .009), .62, GOLD, 0, W)
    for n, s in SEITEN:      # lange Papieraermel
        e, h = J["unter" + n], J["hand" + n]; P = [[e * (1 - u) + h * u + V(0, v * .045, -(.02 + .34 * u * d)) for d in (0, .5, 1)] for v in (1, -1) for u in np.linspace(0, .86, 7)]
        for k in (0, 7): B.teil(platte(P[k:k + 7], .008), .97, .2, GR["arm" + n], fest("unter" + n), winkel=30)
def zwillingskopf(B, J):
    fuchskopf(Um(B, lambda t, a: (.97, GLUT) if a == .65 else ((.93, 0) if t < .09 else (.86 if t < .2 else t, a))), J); H = Kopf(B); F = maske(Kopf(type("x", (), {"teil": lambda *a, **k: 0})()), .9, lambda w, z: .062 * g(w, 0, .36) * g(z, -.06, .034) + .024 * g(w, 0, .2) * g(z, -.01, .05) + .004)
    strich(H, F, (.05, .07), (-.02, -.1), .014, .62, .9, .008, "keil", ab=.012, art=GOLD, n=17)
    maehne(H, [(180 + a, 0, (sin(rad(a)) * -.17, -.24, -.62 + .05 * abs(a) / 20), .05, 1.2) for a in (-54, -36, -18, 0, 18, 36, 54)], .97, .5, .022, .01, .2)

# ---------- Waffen
def sichel(B):
    """Kama: Griff entlang +z, Klinge quer nach -y und zur Hand gebogen, Ring am Ende fuer die Kette"""
    B.teil(rohr([(0, 0, q) for q in np.linspace(-.3, .32, 31)], [(.0155 + .0028 * (i % 2), .019 + .0028 * (i % 2)) for i in range(31)], 10), .2, .55, winkel=25); n = 15; vs = []
    for i in range(n):
        u = i / (n - 1); w = 1.5 - 1.32 * u; m = V(0, .03 - .43 * sin(pi / 2 * u) ** .95, .31 - .17 * u ** 2.1); br = .036 * (1 - u ** 2.4) + .001; t = V(0, -cos(1.15 * u - .1), -sin(1.15 * u - .1)); q = np.cross(V(1, 0, 0), t)
        for x, y in ((0, -1), (.0085 * (1 - u) + .001, .25), (.0055, 1), (-.0055, 1), (-.0085 * (1 - u) - .001, .25)): vs.append(m + V(x, 0, 0) - q * y * br)
    B.teil((np.array(vs), [(i * 5 + k, i * 5 + (k + 1) % 5, i * 5 + 5 + (k + 1) % 5, i * 5 + 5 + k) for i in range(n - 1) for k in range(5)] + [(4, 3, 2, 1, 0), tuple(5 * (n - 1) + k for k in range(5))]), .97, 1., winkel=20)
    for z, r in ((.27, .026), (.335, .026), (-.29, .022)): B.teil(rohr([(0, 0, z - .012), (0, 0, z + .012)], [(r, r * 1.15)] * 2, 14), .15, 0)
    B.teil(rohr([(0, cos(w) * .024, -.325 + sin(w) * .024) for w in np.linspace(0, TAU, 21)], [.0065] * 21, 7), .8, 0); B.teil(straehne((0, .01, -.29), (.01, .05, -.36), (0, .03, -.5), .014, .006), .85, .7)
def gewicht(B):
    """Kettengewicht, laeuft auf -z zu (Flugrichtung -y im Bau); dazu die Glieder einzeln als kettenglied"""
    B.teil(rohr([(0, .05, 0), (0, .03, 0), (0, -.02, 0), (0, -.1, 0), (0, -.15, 0)], [.018, .04, .056, .045, .006], 8), .3, .2, winkel=30, kante=.8); B.teil(rohr([(0, .07 + cos(w) * .024, sin(w) * .024) for w in np.linspace(0, TAU, 17)], [.008] * 17, 6), .8, 0)
    for z in (-.035, .012): B.teil(rohr([(0, z - .006, 0), (0, z + .006, 0)], [.057, .057], 12), .9, GOLD)
def glied(B): B.teil(rohr([(cos(w) * .026, sin(w) * .05, 0) for w in np.linspace(0, TAU, 19)], [.009] * 19, 6), .55, .9, winkel=60)
def kralle(B):
    """Tekkagi: Ring um die Faust, vier Eisenklingen nach vorn"""
    B.teil(rohr([(cos(w) * .03, sin(w) * .055, .02) for w in np.linspace(0, TAU, 23)], [(.012, .02)] * 23, 8, seite=(0, 0, 1)), .25, .2); B.teil(rohr([(0, 0, -.1), (0, 0, .05)], [.016] * 2, 9), .2, .55)
    for i in range(4): y = (i - 1.5) * .03; B.teil(straehne((.02, y, .03), (.06, y * 1.3, .2), (.0, y * 1.7 - .03, .42 - .03 * abs(i - 1.5)), .015, .006, (0, 1, 0), 10, .9, .5), .97, 1.)
def hammer(B):
    """Kakeya: Holzschlegel so gross wie ein Fass, Eis an der Unterseite. Schlagrichtung -y"""
    schaft(B, -.8, 1.3, .03); m = V(0, 0, 1.12); R = [(.24, -.44), (.27, -.4), (.255, -.2), (.25, 0), (.255, .2), (.27, .4), (.24, .44)]; B.teil(rohr([m + V(0, y, 0) for r, y in R], [(r, r) for r, y in R], 24, mod=lambda w, v: 1 + .02 * sin(9 * w)), .34, .35, winkel=26)
    for y in (-.36, .36, -.12, .12): B.teil(rohr([m + V(0, y - .025, 0), m + V(0, y + .025, 0)], [.278 if abs(y) > .2 else .266] * 2, 24), .12, .2)
    for s in (1, -1): B.teil(rohr([m + V(0, s * .435, 0), m + V(0, s * .45, 0)], [.2, .19], 20), .7, .35)
    B.teil(kugel(m + V(0, 0, .2), (.25, .4, .15), 22, 12, lambda v: V(v[0], v[1], max(v[2], -.06))), .99, .05, kante=.05, winkel=80)
    for i in range(11): y = (i - 5) * .075; x = .05 * sin(i * 3); B.teil(straehne(m + V(x, y, -.23), m + V(x, y, -.31), m + V(x, y, -.37 - .09 * (i % 3)), .022, .02), .95, 0, kante=.8)
    B.teil(rohr([(0, 0, z) for z in np.linspace(-.24, .52, 41)], [(.034 + .005 * (i % 2),) * 2 for i in range(41)], 10), .82, .55, winkel=25)
def kordel(B):
    """The Cord Box: flaches Lackkaestchen auf niedrigem Tisch, offen, darin Anhaenger an Schnueren. Blick nach -y"""
    for x in (-.52, .52):
        for y in (-.24, .24): B.teil(quader((x, y, .2), (.07, .07, .4)), .2, .35, fase=.01)
    B.teil(quader((0, 0, .42), (1.24, .66, .06)), .28, .35, fase=.015)
    B.teil(quader((0, .0, .49), (.84, .44, .08)), .1, .2, fase=.012); B.teil(quader((0, 0, .532), (.76, .36, .01)), .86, .2); B.teil(quader((0, .25, .72), (.84, .05, .42), rot((1, 0, 0), .28)), .1, .2, fase=.012); B.teil(quader((0, .222, .715), (.74, .012, .33), rot((1, 0, 0), .28)), .62, GOLD)
    for i in range(6):
        x = (i - 2.5) * .125; z = .58; f = [lambda p: kugel(p, (.03, .03, .03), 14, 10), lambda p: quader(p, (.05, .03, .045)), lambda p: kugel(p, (.022, .026, .038), 14, 10)][i % 3]; B.teil(f(V(x, -.02, z - .01)), (.95, .3, .62)[i % 3], GOLD if i % 3 == 2 else .2, winkel=50)
        B.teil(rohr([(x, -.02, z + .02), (x + .01, .05, z + .05), (x, .12, z + .02), (x - .01, .15, .55)], [.006] * 4, 6), .62, GOLD if i % 2 else 0)
    for s in (1, -1): B.teil(straehne((s * .3, -.3, .46), (s * .34, -.36, .36), (s * .32, -.35, .12), .022, .01), .62, GOLD)
def alles_():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; F = {}
    for name, b, k, sch, hue in (("laeufer", laeufer, laeuferkopf, .19, .1), ("wolf", wolf, wolfkopf, .2, .1), ("traeger", traeger, traegerkopf, .27, .135), ("zwilling", zwilling, zwillingskopf, .19, .1)):
        def f(name=name, b=b, k=k, J=gelenke(sch, hue)): B = Bau(KN); b(B, J); B.schreib("samurai_" + name, ex(J)); B = Bau(KN); k(B, J); B.schreib("kopf_" + name, ex(J))
        F[name] = f
    for name, w in (("sichel", sichel), ("gewicht", gewicht), ("glied", glied), ("kralle", kralle), ("hammer", hammer), ("kordel", kordel)):
        def f(name=name, w=w): B = Bau(); w(B); B.schreib(name)
        F[name] = f
    return F
if __name__ == "__main__":
    N_ = alles_(); [N_[w]() for w in (WAHL or N_)]
