# Viertes Gebiet: The Shadow Theatre. Schwarzes Holz, weisses Papier, ein Scheinwerfer. Figuren: Gliederpuppe, Faechertaenzerin, The Puppeteer. Dazu Kriegsfaecher und Fuehrungskreuz.
# blender -b --factory-startup -P werkzeug/theater.py -- [puppe taenzerin spieler faecher kreuz saal kulissen schnuerboden buehne]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
WAHL = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]; MEINE = WAHL
import arena as A
from arena import *
from weisse import *
WAHL = MEINE
# ---------- Gliederpuppe: Holz, Kugelgelenke, geteilter Kiefer, Ringe fuer die Faeden
def puppe(B, J):
    leib(B, J, lambda t, a: (.8 if t < .15 else (.28 if t > .85 else .9), .35 if a < .6 else a)); K = fest("brust")
    for n, s in SEITEN:
        for k, grp, r in (("unter", "arm", .052), ("hand", "arm", .04)): B.teil(kugel(J[k + n], (r, r, r), 18, 12), .2, .2, GR[grp + n], fest("unter" + n if k == "unter" else "hand" + n))
        h = J["hand" + n]; B.teil(rohr([h + V(cos(w) * .03, .0, .06 + sin(w) * .03) for w in np.linspace(0, TAU, 17)], [.006] * 17, 6), .62, GOLD, GR["arm" + n], fest("hand" + n))
    for x in (-.11, .11): B.teil(rohr([V(x + cos(w) * .032, -.12, 1.5 + sin(w) * .032) for w in np.linspace(0, TAU, 17)], [.007] * 17, 6), .62, GOLD, 0, K)
    for z in (1.18, 1.3, 1.42): B.teil(rohr([(0, .135, z - .004), (0, .14, z + .004)], [.018, .018], 12), .15, 0, 0, K)      # Zapfen auf der Brust
    for i in range(10):      # kurzer, zerrissener Kittel um die Huefte
        w = TAU * i / 10; a = V(cos(w) * .15, sin(w) * .13, 1.02); q = V(-sin(w), cos(w), 0); B.teil(straehne(a, a + V(cos(w) * .05, sin(w) * .05, -.14), a + V(cos(w) * .08, sin(w) * .08, -.3 - .05 * (i % 3)), .055, .01, q, 7, .85), .12 if i % 2 else .62, .3 if i % 2 else GOLD, 0, fest("becken"), kante=.3)
def puppenkopf(B, J):
    H, _ = schaedel(B, J, .93, .1); F = maske(H, .96, lambda w, z: .014 * g(w, 0, .16) * g(z, -.02, .045)); haarkappe(H, .1); augen(H, F, .04, GLUT, .004, .012, .014, .022, .066)
    for s in (1, -1):
        strich(H, F, (s * .034, -.05), (s * .034, -.125), .0042, .05, .5, 0, "gleich"); strich(H, F, (s * .018, .05), (s * .07, .062), .0075, .05, .5, .01, "keil"); H.teil(kugel(F(s * .058, -.045), (.015, .006, .015), 12, 8), .62, GOLD, .9)
    strich(H, F, (-.034, -.07), (.034, -.07), .005, .05, .5); H.teil(rohr([(0, -.04, .12), (0, -.06, .17), (0, -.09, .2)], [.03, .045, .01], 14), .12, .7, .8); H.teil(rohr([(0, -.045, .135), (0, -.05, .15)], [.042, .042], 14), .62, GOLD, .5)
    for s in (1, -1): H.teil(rohr([V(s * .1, cos(w) * .018, .06 + sin(w) * .018) for w in np.linspace(0, TAU, 15)], [.005] * 15, 6), .62, GOLD, .4)
# ---------- Faechertaenzerin: weisse Maske, schwarzes Haar mit Nadeln, Aermel bis zum Boden
def taenzerin(B, J):
    leib(B, J, lambda t, a: (.1 if t < .15 else (.95 if t > .85 else .3), a)); K = fest("brust"); bandring(B, 1.14, (.135, .115), .17, .62, K); bandring(B, 1.2, (.14, .12), .03, .95, K)
    for s in (1, -1): B.teil(straehne((s * .02, -.13, 1.16), (s * .24, -.24, 1.3), (s * .2, -.25, .95), .07, .02, (0, 0, 1), 9, .8), .62, GOLD, 0, K, winkel=30)      # Schleife im Ruecken
    for n, s in SEITEN:
        e, h = J["unter" + n], J["hand" + n]; P = [[e * (1 - u) + h * u + V(0, v * .05, -(.02 + .5 * u * d)) for d in (0, .33, .66, 1)] for v in (1, -1) for u in np.linspace(0, .9, 8)]
        for k in (0, 8): B.teil(platte(P[k:k + 8], .008), .95, .3, GR["arm" + n], fest("unter" + n), winkel=30); B.teil(platte([[q + V(0, (.007 if k == 0 else -.007), 0) for q in r[2:]] for r in P[k + 5:k + 8]], .006), .08, .3, GR["arm" + n], fest("unter" + n), winkel=30)
    for i in range(12):
        w = TAU * i / 12; a = V(cos(w) * .14, sin(w) * .12, 1.06); q = V(-sin(w), cos(w), 0); B.teil(straehne(a, a + V(cos(w) * .1, sin(w) * .1, -.3), a + V(cos(w) * .2, sin(w) * .2, -.66), .07, .01, q, 9, .9), .94 if i % 2 else .14, .3, 0, fest("becken"), kante=.2, winkel=30)
def taenzerinkopf(B, J):
    H, _ = schaedel(B, J, .98, .1); F = maske(H, .99, lambda w, z: .01 * g(w, 0, .14) * g(z, -.02, .03)); haarkappe(H, .08); augen(H, F, .03, GLUT, .0, .05, .009, .022, .072)
    strich(H, F, (-.018, -.08), (.018, -.08), .009, .62, .5, -.004, art=GOLD); [strich(H, F, (s * .03, .062), (s * .062, .066), .009, .1, .5) for s in (1, -1)]
    for p, r in (((0, -.05, .15), (.1, .09, .07)), ((0, -.12, .08), (.11, .07, .09)), ((.09, -.03, .06), (.045, .08, .08)), ((-.09, -.03, .06), (.045, .08, .08))): H.teil(kugel(p, r, 24, 16), .07, .7, .8, 60)
    for i, a in enumerate((-62, -38, 38, 62)): x = sin(rad(a)); z = cos(rad(a)); H.teil(rohr([(x * .05, -.06, .15 + z * .03), (x * .24, -.07, .16 + z * .16)], [.006, .005], 6), .62, GOLD, .3); H.teil(kugel((x * .25, -.07, .165 + z * .165), (.02, .02, .02), 12, 8), .97, 0, .5)
    for s in (1, -1): [H.teil(kugel((s * (.14 + .01 * i), .03, .05 - .05 * i), (.014, .014, .018), 10, 8), .62 if i % 2 else .97, GOLD if i % 2 else 0, .5) for i in range(4)]
# ---------- The Puppeteer: der Schwarzgekleidete, den man uebersehen soll. Hinter ihm ein Ring mit den Masken derer, die er fuehrt
def spieler(B, J):
    leib(B, J, lambda t, a: (.09 if t < .15 else (.2 if t > .85 else .13), a)); K = fest("brust")
    for i in range(11):      # Umhang aus schwarzen Bahnen, weisse Saeume
        w = pi * 1.08 + (pi * .84) * (i / 10); a = V(cos(w) * .2, sin(w) * .15, 1.5); q = V(-sin(w), cos(w), 0); f = lambda u, v: a + V(cos(w), sin(w), 0) * (.05 + .3 * u + .03 * sin(u * 7 + i)) + q * v * (.05 + .05 * u) - UP * (1.2 + .14 * (i % 2)) * u
        Wg = lambda p: {"brust": float(glatt(1., 1.25, p[2])) + .001, "schossH": 1.001 - float(glatt(1., 1.25, p[2]))}; B.teil(platte([[f(u, v) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 11)], .01), .07, .3, 0, Wg, kante=.1, winkel=30); B.teil(platte([[f(u, v) * V(1.004, 1.01, 1) for v in (-1, 0, 1)] for u in (.93, .985)], .011), .95, .3, 0, Wg, winkel=30)
    zottel(B, K, 1.52, (.13, .11), .2, 18, .08, .12, 0, .3)
    for n, s in SEITEN:      # weisse Handschuhe mit Fadenspulen am Handgelenk
        h = J["hand" + n]; B.teil(kugel(h, (.05, .05, .06), 18, 12), .98, .1, GR["arm" + n], fest("hand" + n)); e = J["unter" + n]; d = (h - e) / np.linalg.norm(h - e)
        for u in (.72, .8, .88): c = e + (h - e) * u; B.teil(rohr([c - d * .01, c + d * .01], [.058, .058], 14), .62 if u == .8 else .95, GOLD if u == .8 else .3, GR["arm" + n], fest("unter" + n))
def spielerkopf(B, J, auf=False):
    H, _ = schaedel(B, J, .07 if not auf else .6, .1); n = 30
    pr = [(.135, -.17), (.14, -.06), (.135, .04), (.118, .12), (.07, .17), (.01, .19)]; weg_ = (lambda k: abs(TAU * (k + .5) / n - pi / 2) < .72) if auf else (lambda k: False)
    vs = [V(cos(w) * r * .95, sin(w) * r * 1.06 - .008, z) for r, z in pr for w in np.linspace(0, TAU, n + 1)[:-1]]; fs = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(5) for k in range(n) if not (weg_(k) and i < 3)] + [tuple(5 * n + k for k in range(n))]; H.teil((np.array(vs), fs), .08, .3, .4, 40); H.teil((np.array(vs) * .96, [f[::-1] for f in fs]), .03, .3, .4, 40)
    if not auf:      # Schleier mit einem einzigen Auge
        t = lambda x, z: V(x, .158 - 2.4 * x * x - .012 * sin(z * 20), z); H.teil(platte([[t(x, z - .02 * abs(x) * 8) for x in np.linspace(-.12, .12, 15)] for z in np.linspace(.1, -.26, 14)], .006), .97, .3, .5, 40); F = lambda x, z: t(x, z) + V(0, .006, 0)
        for r, to, ar in ((.05, .05, 0), (.036, .97, GLUT), (.017, .04, 0)): H.teil(rohr([F(0, -.045) + V(0, .001 + (.05 - r) * .08, 0), F(0, -.045) + V(0, .006 + (.05 - r) * .1, 0)], [(r, r * .62)] * 2, 24, seite=(1, 0, 0)), to, ar, .9)
        for i in range(5): x = (i - 2) * .035; H.teil(straehne(F(x, .0) + V(0, 0, .0), F(x * 1.3, .025), F(x * 1.7, .045), .004, .003), .05, 0, .9)
    else:            # darunter: geschnitztes Gesicht, lauter Risse, aus dem Mund kommen die Faeden
        f = maske(H, .9, lambda w, z: .03 * g(w, 0, .2) * g(z, -.015, .05) + .012 * g(abs(w), .5, .2) * g(z, .045, .02)); augen(H, f, .03, GLUT, .004, .04, .017, .018, .08)
        for a, b, d in (((.01, .1), (.05, -.02), .006), ((.05, -.02), (.03, -.13), .005), ((-.07, .06), (-.03, -.04), .005), ((-.09, -.06), (-.03, -.1), .004)): strich(H, f, a, b, d, .05, .5, .008, "keil")
        strich(H, f, (-.055, -.085), (.055, -.085), .016, .03, .5, -.016, "spitz", n=17)
        for i in range(7): x = (i - 3) * .014; H.teil(rohr([f(x, -.09), f(x, -.09) + V(x * 1.5, .09, -.03), f(x, -.09) + V(x * 5, .12, -.2), f(x, -.09) + V(x * 7, .08, -.42)], [.0032] * 4, 5), .62, GOLD, .5)
    c = V(0, -.27, .18); R = .44      # Ring mit Masken
    H.teil(rohr([c + V(cos(w) * R, 0, sin(w) * R) for w in np.linspace(0, TAU, 49)], [.014] * 49, 8), .62, GOLD, .3)
    for i in range(7):
        w = pi / 2 + (i - 3) * .62; o = c + V(cos(w) * R, .02, sin(w) * R); H.teil(rohr([o + V(0, 0, 0), c + V(cos(w) * .16, 0, sin(w) * .16 - .04)], [.004, .004], 5), .9, 0, .2)
        if auf and i % 2: continue
        vs, fs2 = kugel((0, 0, 0), (.078, .034, .1), 22, 14); H.teil((vs + o + V(0, .02, 0), fs2), (.97, .9, .62)[i % 3], (0, .1, GOLD)[i % 3], .6, 60); [H.teil(kugel(o + V(s * .03, .053, .014), (.018, .008, .008 if i % 2 else .014), 10, 6), .03, 0, .6) for s in (1, -1)]; H.teil(kugel(o + V(0, .053, -.045), (.02 + .01 * (i % 2), .008, .006 + .01 * (i % 3)), 10, 6), .03, 0, .6)
# ---------- Waffen
def faecher(B):
    """Eisenfaecher, offen: Griff entlang +z, die Flaeche steht in y/z, Schneide zeigt nach -y und +z"""
    n = 11; R0, R1 = .13, .66; w0, w1 = rad(-58), rad(58); P = lambda w, r: V(0, -sin(w) * r, cos(w) * r)
    for i in range(n): w = w0 + (w1 - w0) * i / (n - 1); e = i in (0, n - 1); B.teil(rohr([P(w, .0), P(w, R1 - .01)], [(.011 if e else .007, .02 if e else .011)] * 2, 6, seite=(1, 0, 0)), .12 if e else .3, 0 if e else .35, winkel=25)
    for x, k in ((0, 0),):
        zick = lambda i: .009 * (1 if i % 2 else -1); m = 2 * n - 1; B.teil(platte([[P(w0 + (w1 - w0) * i / (m - 1), r) + V(zick(i), 0, 0) for i in range(m)] for r in (R0 + .1, .36, .5, .6)], .006), .96, .2, winkel=18); B.teil(platte([[P(w0 + (w1 - w0) * i / (m - 1), r) + V(zick(i), 0, 0) for i in range(m)] for r in (.6, .67)], .009), .9, 1., winkel=18); B.teil(platte([[P(w0 + (w1 - w0) * i / (m - 1), r) + V(zick(i), 0, 0) for i in range(m)] for r in (.44, .5)], .011), .62, GOLD, winkel=18)
    B.teil(rohr([(-.022, 0, 0), (.022, 0, 0)], [.026] * 2, 12), .62, GOLD); B.teil(rohr([(0, 0, -.15), (0, 0, .03)], [(.015, .024)] * 2, 8), .15, .55); B.teil(straehne((0, .01, -.15), (.01, .06, -.24), (0, .04, -.4), .016, .008), .62, GOLD)
def kreuz(B):
    """Fuehrungskreuz so lang wie ein Speer: zwei Querhoelzer, daran Faeden, unten eine Klinge"""
    schaft(B, -.9, 1.25, .026)
    for z, l in ((.62, .36), (.98, .5)): B.teil(rohr([(0, -l, z), (0, 0, z + .03), (0, l, z)], [(.02, .026)] * 3, 8), .2, .35, winkel=30); [B.teil(rohr([(0, y - .02, z + .004), (0, y + .02, z + .004)], [.036] * 2, 10), .62, GOLD) for y in (-l + .03, l - .03)]
    for i in range(7): y = (i - 3) * .15; z = .98; B.teil(rohr([(0, y, z), (.02 * sin(i * 2), y * .92, z - .28), (.03 * cos(i), y * .85 + .05, z - .6 - .06 * (i % 2))], [.0045] * 3, 5), .97, 0)
    B.teil(straehne((0, 0, 1.2), (0, -.03, 1.42), (0, 0, 1.75), .05, .012, (0, 1, 0), 12, .8, .5), .97, 1.); B.teil(rohr([(0, 0, 1.2), (0, 0, 1.26)], [.045, .04], 10), .62, GOLD); B.teil(rohr([(0, 0, z) for z in np.linspace(-.3, .3, 31)], [(.03 + .004 * (i % 2),) * 2 for i in range(31)], 9), .95, .55, winkel=25)

# ---------- Raeume: Dielen, dahinter nichts
def dielen(B, R, tiefe=0.):
    """Runder Holzboden aus Dielen, dahinter faellt alles ins Schwarze"""
    m = 96; rr = (0, 4., 8., 11.6, 11.7, 14., 34.); zz = (0, 0, 0, 0, -.4, -2.2, -7.); vs = [V(0, 0, 0)] + [V(cos(TAU * i / m) * r, sin(TAU * i / m) * r, z) for r, z in zip(rr[1:], zz[1:]) for i in range(m)]
    k = lambda j, i: 1 + (j - 1) * m + i % m; fl = lambda j: [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for i in range(m)]
    B.teil((np.array(vs), [(0, k(1, i), k(1, i + 1)) for i in range(m)] + fl(1) + fl(2)), .06, .05, kante=.02, winkel=80, wieder=False); B.teil((np.array(vs), fl(3)), .5, .35, winkel=30, wieder=False); B.teil((np.array(vs), fl(4) + fl(5)), .03, .05, kante=.02, winkel=80, wieder=False)
    z = A.Z; y = -11.4
    while y < 11.4:
        b = .62; L = math.sqrt(max(0, 11.55 ** 2 - max(abs(y), abs(y + b)) ** 2)); x = -L
        while x < L - .05:
            l = min(z.uniform(2.2, 4.6), L - x); l = L - x if L - x - l < .8 else l; h = .03 + .006 * z.random(); q = .014; R.viel([V(x + q, y + q, h), V(x + l - q, y + q, h), V(x + l - q, y + b - q, h), V(x + q, y + b - q, h)], .085 + .018 * z.normal(), .1, .02, n=UP)
            x += l
        y += b
def start(saat):
    anfang(saat); B, R, L = A.Bau(), Roh(), Roh(); dielen(B, R)
    for i in range(22):      # Papierstreifen haengen aus dem Dunkel
        x = -9.5 + .9 * i + A.Z.normal(0, .15); z = A.Z.uniform(3., 5.); l = A.Z.uniform(.6, 1.6); b = .05; y = 9.9 + .3 * (i % 2); L.viel([V(x - b, y, z), V(x + b, y, z), V(x + b, y - .05, z - l), V(x - b, y - .05, z - l)], .97, 0, .5, [0, 0, 1, 1], V(0, -1, .2))
    return B, R, L
@A.als("papier", 2, .5, 1.5)
def schirmlampe(B, L, p, h=1.5):
    """Papierlampe auf einem Dreibein"""
    for i in range(3): w = TAU * i / 3 + .4; B.teil(rohr([p + V(cos(w) * .34, sin(w) * .34, 0), p + V(cos(w) * .1, sin(w) * .1, h - .5)], [.024, .02], 7), .55, .35)
    lampion(B, p + UP * (h - .25), 1.5); zyl(p, .3)
def wand(B, R, p, dreh, b=1.9, h=2.3, bild=None):
    """Hohe Papierwand auf Fuessen, dahinter brennt Licht. bild = Schatten darauf"""
    M = rot(UP, dreh); q = lambda x, y, z: V(*p) + M @ V(x, y, z)
    with ding("papier", V(*p), .55, h):
        for s in (1, -1): B.teil(quader(q(s * b / 2, 0, h / 2), (.1, .1, h), M), .5, .35, fase=.01); B.teil(quader(q(s * b / 2, 0, .05), (.12, .7, .1), M), .5, .35, fase=.01)
        for z in (.16, h - .06): B.teil(quader(q(0, 0, z), (b, .08, .1), M), .5, .35, fase=.01)
        B.teil(quader(q(0, 0, h / 2 + .05), (b - .1, .02, h - .3), M), .98, .95)
        for i in range(1, 4): B.teil(quader(q(-b / 2 + b * i / 4, 0, h / 2 + .05), (.025, .05, h - .3), M), .3, .35)
        for i in range(1, 5): B.teil(quader(q(0, 0, .2 + (h - .3) * i / 5), (b - .1, .05, .025), M), .3, .35)
        if bild:
            for f in bild: B.teil(f(lambda x, z, y=-.02: q(x, y, z)), .02, 0, kante=.02)
        for t in (-.6, 0, .6): zyl(q(t * b * .7, 0, 0), .32)
    licht(q(0, .5, 0), 1.3, .55)
def flach(P):      # flache Silhouette aus Punkten im Blatt
    return lambda q: (np.array([q(x, z, y) for y in (-.03, -.012) for x, z in P]), [tuple(range(len(P)))[::-1], tuple(range(len(P), 2 * len(P)))] + [(i, (i + 1) % len(P), len(P) + (i + 1) % len(P), len(P) + i) for i in range(len(P))])
MANN = [flach([(-.3, .25), (-.12, .25), (-.02, .9), (.1, .25), (.3, .25), (.2, 1.0), (.24, 1.45), (.12, 1.55), (-.1, 1.55), (-.26, 1.4), (-.2, .95)]), flach([(cos(w) * .15, 1.72 + sin(w) * .16) for w in np.linspace(0, TAU, 15)[:-1]]), flach([(-.42, 1.86), (.42, 1.82), (.05, 2.02)]), flach([(.18, 1.42), (.74, 2.02), (.77, 1.98), (.24, 1.34)])]
REIHERIN = [flach([(-.2, .25), (.2, .25), (.1, .9), (.16, 1.45), (-.14, 1.45), (-.1, .9)]), flach([(-.02, 1.4), (.06, 1.4), (.1, 1.75), (.0, 1.8)]), flach([(cos(w) * .1 + .04, 1.83 + sin(w) * .09) for w in np.linspace(0, TAU, 13)[:-1]]), flach([(.1, 1.86), (.5, 1.76), (.1, 1.79)]), flach([(-.1, 1.4), (-.8, 1.95), (-.72, 1.4), (-.5, 1.1), (-.3, .95)]), flach([(.14, 1.4), (.84, 1.7), (.7, 1.2), (.4, .95)])]
HAND = [flach([(-.14, .25), (.16, .25), (.24, .9), (.2, 1.3), (-.24, 1.3), (-.26, .9)])] + [flach([(x - .055, 1.2), (x + .055, 1.2), (x * 1.5 + .05, 1.25 + l), (x * 1.5 - .05, 1.25 + l)]) for x, l in ((-.18, .5), (-.06, .68), (.07, .64), (.18, .44))] + [flach([(.2, .8), (.24, .96), (.58, 1.3), (.62, 1.2)])]
def vorhang(B, L, x0, x1, y, h=5.2, n=14, offen=0.):
    """Schwerer Vorhang aus Falten, oben ein Balken"""
    for i in range(n):
        x = x0 + (x1 - x0) * (i + .5) / n; d = abs(x1 - x0) / n; w = (i % 2 - .5) * .3; P = [[V(x + v * d * .62, y + w * (1 - abs(v)) * 1. + .1 * sin(z * 1.2 + i), z) for v in (-1, -.4, .4, 1)] for z in np.linspace(.02, h, 7)]; B.teil(platte(P, .03), .62 if i % 4 == 0 else (.08 if i % 2 else .14), GOLD if i % 4 == 0 else .3, winkel=50)
    zyl((x0, y), .2)
def kissen(B, p, dreh=0.):
    M = rot(UP, dreh); B.teil(kugel(p + UP * .07, (.34, .34, .1), 20, 10, lambda v: V(np.sign(v[0]) * abs(v[0]) ** .7 * .68, np.sign(v[1]) * abs(v[1]) ** .7 * .68, v[2])), .85, .3, winkel=70); B.teil(kugel(p + UP * .165, (.03, .03, .02), 10, 6), .62, GOLD)
def zuschauer(B, p, s=1., dreh=0.):
    """Ausgeschnittener Zuschauer aus Pappe, an einem Stab"""
    M = rot(UP, dreh); q = lambda x, z, y=0.: V(*p) + M @ V(x * s, y * s, z * s)
    with ding("papier", V(*p), .3 * s, 1.1 * s):
        B.teil(flach([(-.34, .0), (.34, .0), (.3, .5), (.14, .68), (-.14, .68), (-.3, .5)])(q), .93, .25, winkel=30); B.teil(flach([(cos(w) * .17, .86 + sin(w) * .19) for w in np.linspace(0, TAU, 17)[:-1]])(q), .96, .25, winkel=30)
        for x in (-.06, .06): B.teil(kugel(q(x, .88, -.035), (.024 * s, .012 * s, .034 * s), 10, 6), .03, 0)
        zyl(p, .26 * s)
def saal():
    """The Empty House: leere Plaetze, und ein paar Zuschauer aus Pappe"""
    B, R, L = start(307)
    for i, r in enumerate((9.4, 10.9)):
        n = 17 + 4 * i
        for k in range(n):
            w = pi + pi * (k + .5) / n; p = V(cos(w) * r, sin(w) * r, .04)
            if A.Z.random() < .5: zuschauer(B, p, A.Z.uniform(1., 1.25), w + pi / 2)
            else: kissen(B, p, w)
    for x, y in ((-5.6, .6), (5.4, -1.2), (-3.6, -4.6), (3.9, 4.3), (-4.4, 5.2)): kissen(B, V(x, y, .04)); kissen(B, V(x + .9, y + .3, .04)); kissen(B, V(x + .3, y - .8, .04))
    for x, y in ((-5., 1.5), (5.2, .4), (3.2, -4.7)): zuschauer(B, V(x, y, .04), 1.3, A.Z.uniform(-.3, .3))
    for x, y in ((-7.3, 4.9), (7.3, 4.9), (-7.6, -3.4), (7.6, -3.4)): schirmlampe(B, L, V(x, y, .04), 1.7)
    vorhang(B, L, -10.5, -2.6, 10.9); vorhang(B, L, 10.5, 2.6, 10.9); B.teil(quader((0, 10.9, 5.4), (23, .5, .6)), .1, .35, fase=.04); schnur(B, V(-8.5, 9.2, 4.2), V(8.5, 9.2, 4.2), 9, .5, False)
    for s in (1, -1):      # Logen
        for i in range(3): p = V(s * (11.6 + .2 * i), -2 + 4.2 * i, 0); B.teil(quader(p + UP * 1.9, (1.6, 3.6, .2)), .3, .35, fase=.02); B.teil(quader(p + V(-s * .8, 0, 2.3), (.08, 3.6, .7)), .9, .25, fase=.02); [pfosten(B, p + V(-s * .7, y, -2), p + V(-s * .7, y, 3.6), .09, .45) for y in (-1.7, 1.7)]; lampion(B, p + V(-s * .8, 0, 2.9), 1.1)
    fertig(B, R, L, "saal", "saal_laub")
def kulissen():
    """Behind the Screens: Papierwaende, und hinter jeder steht schon jemand"""
    B, R, L = start(311)
    for x, y, d, b in ((-4.9, 2.9, .5, MANN), (4.7, 3.1, -.55, REIHERIN), (5.4, -2.7, .35, HAND), (-5.3, -2.5, -.4, MANN), (0., 6.6, 0., HAND)): wand(B, R, (x, y, .04), d, 2., 2.5, b)
    for i in range(9): w = .25 + (pi - .5) * i / 8; wand(B, R, (cos(w) * 11.2, sin(w) * 11.2, .04), w - pi / 2, 2.7, 3.4, (MANN, REIHERIN, HAND)[i % 3])
    for x, y in ((-2.2, -6.4), (7.9, .9), (-8.2, .2)): schirmlampe(B, L, V(x, y, .04), 1.6)
    for x, y, d in ((2.4, -6.2, .3), (8.2, -4.9, -.5), (-7.8, 6.2, .2)): kiste(B, R, V(x, y, .04), .8, d); topf(B, V(x + .9, y + .2, .04), .22)
    for s in (1, -1): vorhang(B, L, s * 12.5, s * 9.5, -4. - s, 4.6, 6)
    fertig(B, R, L, "kulissen", "kulissen_laub")
@A.als("holz", 1, .34, 1.)
def sandsack(B, p, r=.3): B.teil(kugel(p + UP * r * .95, (r, r, r * 1.15), 20, 14, lambda v: V(v[0], v[1], max(v[2], -.9 * r))), .8, .3, winkel=60); B.teil(rohr([p + UP * r * 1.95, p + UP * r * 2.15, p + UP * r * 2.5], [.07, .05, .1], 10), .7, .3); B.teil(rohr([p + UP * r * 2.08, p + UP * r * 2.2], [.065, .065], 10), .62, GOLD); zyl(p, r)
def puppenrest(B, p, dreh, hoch=0.):
    """Abgelegte Puppe, sitzt oder haengt"""
    M = rot(UP, dreh); q = lambda x, y, z: V(*p) + M @ V(x, y, z + hoch); B.teil(rohr([q(0, 0, .12), q(0, .02, .35), q(0, .05, .62)], [(.13, .1), (.15, .11), (.11, .08)], 14), .85, .35); B.teil(kugel(q(0, -.02, .8), (.12, .12, .14), 18, 12), .95, .2); B.teil(rohr([q(0, .04, .92), q(0, .08, .99)], [.05, .02], 10), .08, .35)
    for s in (1, -1): B.teil(rohr([q(s * .08, -.05, .1), q(s * .2, -.45, .16 if not hoch else -.1), q(s * .22, -.85 if not hoch else -.5, .05 if not hoch else -.5)], [.055, .05, .03], 9), .8, .35); B.teil(rohr([q(s * .14, .03, .55), q(s * .3, -.08, .3), q(s * .26, -.3, .06)], [.04, .035, .025], 9), .8, .35); [B.teil(kugel(q(s * .05, -.135, .82), (.016, .008, .02), 8, 6), .03, 0)]
def schnuerboden():
    """The Fly Loft: Seile, Sandsaecke, Puppen, die noch niemand gerufen hat"""
    B, R, L = start(313)
    for x, y in ((-4.4, 2.4), (4.6, 1.6), (-3.9, -4.), (4., -4.3)):
        with ding("holz", V(x, y, 0), .36, 3.2): pfosten(B, V(x, y, 0), V(x, y, 3.3), .17, .5); [B.teil(rohr([(x, y, z), (x, y, z + .12)], [.2, .2], 14), .9, .55) for z in (.9, 1.05)]; seil_(B, [V(x + .22, y, 1.2), V(x + .5, y + .1, .6), V(x + .3, y + .3, .05)], .03, .9); zyl((x, y), .3)
    for x, y in ((-6.9, -.6), (-6.3, -.2), (6.8, -1.4), (1.1, 5.4), (7.1, 4.4), (-1.6, -6.9), (-7.2, 5.3)): sandsack(B, V(x, y, .04), A.Z.uniform(.28, .38))
    for x, y, d in ((-8.4, 2.6, .9), (8.6, 1.9, -.9), (-2.6, 7.6, .2), (2.9, 7.9, -.3)):
        with ding("holz", V(x, y, 0), .4, 1.): puppenrest(B, V(x, y, .04), d); zyl((x, y), .35)
    for i in range(10): w = .15 + (pi - .3) * i / 9; x, y = cos(w) * 11.4, sin(w) * 11.; z = A.Z.uniform(1.6, 3.6); puppenrest(B, V(x, y, 0), w - pi / 2, z); [seil_(B, [V(x + s * .1, y, z + .9), V(x + s * .15, y, 7.5)], .014, .95, 5) for s in (1, -1)]
    for s in (1, -1):
        for i in range(4): seil_(B, [V(s * (9.6 + .5 * i), -5.5 + 3.1 * i, 0), V(s * (9.8 + .5 * i), -5.4 + 3.1 * i, 7.5)], .05, .85, 7); kiste(B, R, V(s * (9.3 + .4 * i), -6.2 + 3.1 * i, .04), .7, i * .4)
    for x, y in ((-8.1, -4.7), (8.1, -5.2), (0, 9.4)): schirmlampe(B, L, V(x, y, .04), 1.8)
    for z, y in ((6.4, 9.), (6.9, 11.5)): balken_(B, (-13, y, z), (13, y, z), .34, .4)
    fertig(B, R, L, "schnuerboden", "schnuerboden_laub")
def buehne():
    """The Last Stage: eine leere Buehne, ein Scheinwerfer, zwei Haende darueber"""
    B, R, L = start(317)
    for i in range(11):      # Rampenlichter
        w = pi * 1.08 + pi * .84 * i / 10; p = V(cos(w) * 10.3, sin(w) * 10.3, .03); M = rot(UP, w - pi / 2); B.teil(quader(p + UP * .14, (.7, .24, .28), M), .5, .35, fase=.03); B.teil(kugel(p + UP * .3, (.17, .17, .17), 16, 10), .96, .95); licht(p, .4, .55)
    vorhang(B, L, -12., -4.2, 10.6, 6.5, 16); vorhang(B, L, 12., 4.2, 10.6, 6.5, 16); B.teil(quader((0, 10.5, 6.6), (25, .6, .9)), .08, .35, fase=.05)
    for i in range(9): x = -8 + 2 * i; B.teil(platte([[V(x + v * 1.05, 10.1, 6.5 - u * (.5 + .5 * (1 - v * v))) for v in np.linspace(-1, 1, 7)] for u in (0, .5, 1)], .04), .62 if i % 2 else .1, GOLD if i % 2 else .3)
    for s in (1, -1):      # die Haende
        o = V(s * 3., 10.2, 3.5); n = 9; B.teil(kugel(o, (.9, .3, .75), 26, 16), .97, .1, winkel=70); B.teil(rohr([o + V(s * .5, 0, .4), o + V(s * 1., .1, 1.4), o + V(s * 1.2, .2, 3.)], [(.5, .3), (.55, .3), (.7, .35)], 18), .06, .3); B.teil(rohr([o + V(s * .62, 0, .62), o + V(s * .72, 0, .82)], [(.6, .34)] * 2, 18), .62, GOLD)
        for i in range(5):
            x = -s * .75 + s * .36 * i; l = (.9, 1.25, 1.35, 1.2, .7)[i]; a = o + V(x, -.06, -.3); k = a + V(-s * .05 * (2 - i), -.25, -.5 * l); e = k + V(0, .12, -.55 * l); B.teil(rohr([a, k, e], [.19, .17, .1], 12), .97, .1, winkel=70); seil_(B, [e, e + V(-s * .2 * (2 - i), -1.2, -.4 - .3 * i), V(e[0] * .9, 7.6, .06)], .016, .97, 9)
    for x, y in ((-8.7, 4.4), (8.7, 4.4)): schirmlampe(B, L, V(x, y, .04), 2.)
    fertig(B, R, L, "buehne", "buehne_laub")
def alles_():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; F = {}
    def figur(name, b, koepfe, sch, hue):
        def f():
            J = gelenke(sch, hue); B = Bau(KN); b(B, J); B.schreib("samurai_" + name, ex(J))
            for n, k in koepfe.items(): B = Bau(KN); k(B, J); B.schreib("kopf_" + n, ex(J))
        F[name] = f
    figur("puppe", puppe, {"puppe": puppenkopf}, .19, .1); figur("taenzerin", taenzerin, {"taenzerin": taenzerinkopf}, .175, .1); figur("spieler", spieler, {"spieler": spielerkopf, "spieler2": lambda B, J: spielerkopf(B, J, True)}, .2, .1)
    for w in (faecher, kreuz):
        def f(w=w): B = Bau(); w(B); B.schreib(w.__name__)
        F[w.__name__] = f
    return F | {f.__name__: f for f in (saal, kulissen, schnuerboden, buehne)}
if __name__ == "__main__":
    N_ = alles_(); [N_[w]() for w in (WAHL or N_)]
