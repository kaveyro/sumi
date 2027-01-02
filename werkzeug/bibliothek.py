# Fuenftes Gebiet: The Burning Library. Regale bis ins Dunkel, Glut unter den Dielen. Figuren: Leser, Aschehund, The Archivist. Dazu Fackelstab und Papiermesser.
# blender -b --factory-startup -P werkzeug/bibliothek.py -- [leser hund archivar fackelstab papiermesser regale lesesaal zettelkasten archiv]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
MEINE_ = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]
import theater
from theater import *
WAHL = MEINE_
def buch(G, m, M, b=.3, l=.4, h=.08, ton=.3, offen=False, W=None, grp=0):
    """Ein Buch: Deckel, Seiten, Ruecken. offen = aufgeschlagen, liegt mit dem Ruecken nach unten"""
    q = lambda x, y, z: V(*m) + M @ V(x, y, z); t = lambda *a, **k: G.teil(*a, grp, W, **k) if W is not None else G.teil(*a, **k)
    if not offen:
        t(quader(q(0, 0, h / 2), (b * .95, l * .95, h * .76), M), .95, .2, winkel=30); [t(quader(q(0, 0, z), (b, l, h * .14), M), ton, .35, winkel=30) for z in (h * .07, h * .93)]; t(quader(q(-b / 2, 0, h / 2), (h * .16, l, h), M), ton, .35, winkel=30); return
    for s in (1, -1):
        t(platte([[q(s * u * b, v * l / 2, .012 + h * (math.sin(u * 2.4) * .9)) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 7)], .012), .97, .2, winkel=40); t(platte([[q(s * u * b * 1.05, v * l / 2 * 1.06, -.004 + h * .55 * math.sin(u * 2.2)) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 5)], .01), ton, .35, winkel=40)
        for k in range(5): v = -.34 + .17 * k; t(platte([[q(s * u * b, v * l + d, .02 + h * (math.sin(u * 2.4) * .9)) for d in (-.008, .008)] for u in np.linspace(.18, .82 - .2 * (k % 2), 4)], .003), .12, 0, winkel=30)
# ---------- Leser: Kutte aus Schriftbahnen, statt des Kopfes ein Buchdach, darunter zwei Lichter
def leser(B, J):
    leib(B, J, lambda t, a: (.12 if t < .15 else (.9 if t > .85 else .34), a)); K = fest("brust")
    for i in range(14):      # Schriftbahnen vom Guertel
        w = TAU * i / 14; a = V(cos(w) * .155, sin(w) * .13, 1.05); q = V(-sin(w), cos(w), 0); d = V(cos(w), sin(w), 0); l = .58 + .12 * (i % 3); f = lambda u, v: a + d * (.02 + .16 * u) + q * v * .04 - UP * l * u
        B.teil(platte([[f(u, v) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 7)], .008), .95 if i % 2 else .78, .25, 0, fest("becken"), kante=.3, winkel=30)
        for u in (.2, .36, .52, .68): B.teil(platte([[f(uu, v * .6) + d * .008 for v in (-1, 1)] for uu in (u, u + .05)], .003), .08, 0, 0, fest("becken"), winkel=30)
        B.teil(straehne(f(.92, 0), f(1., .5), f(1.14, 0), .04, .006, q, 5, .8), .05, .9 if i % 2 else 0, 0, fest("becken"))      # angesengter Saum
    for s in (1, -1): [B.teil(rohr([V(s * (.13 + .045 * j), -.15 - .03 * (j % 2), 1.12 + .02 * j), V(s * (.15 + .05 * j), -.19, 1.62 - .05 * j)], [.032, .032], 10), .95 if j % 2 else .72, .3, 0, K, winkel=40) for j in range(3)]; B.teil(rohr([V(s * .11, -.16, 1.34), V(s * .29, -.18, 1.34)], [.012, .012], 6), .62, GOLD, 0, K)      # Rollen auf dem Ruecken
    bandring(B, 1.43, (.16, .135), .07, .95, K)
def leserkopf(B, J):
    H, _ = schaedel(B, J, .07, .1); F = maske(H, .07, lambda w, z: .01 * g(w, 0, .2) * g(z, -.02, .05)); augen(H, F, .03, GLUT, .002, .0, .016, .014, .085)
    for s in (1, -1):      # das Buch liegt als Dach auf dem Kopf
        P = lambda u, v, h=0.: V(s * u * .29, v * .2 + .0, .2 - .12 * u ** 1.25 + .035 * sin(u * 3.1) + h); H.teil(platte([[P(u, v) for v in (-1, -.5, 0, .5, 1)] for u in np.linspace(0, 1, 9)], .014), .24, .6, .4, 40)
        for k in range(4): H.teil(platte([[P(u * (.97 - .02 * k), v * .93, -.016 - .009 * k) for v in (-1, 0, 1)] for u in np.linspace(.02, 1, 7)], .004), .97 - .05 * (k % 2), .15, .4, 40)
        for v in (-.92, .92): H.teil(platte([[P(u, v + d, .009) for d in (-.05, .05)] for u in np.linspace(.05, .97, 7)], .004), .62, GOLD, .4, 40)
        H.teil(platte([[V(s * (.05 + .03 * k), .135 - .02 * k, .07), V(s * (.1 + .03 * k), .12 - .02 * k, .07)] if z == 0 else [V(s * (.055 + .03 * k), .15 - .02 * k, -.16 - .03 * k), V(s * (.1 + .03 * k), .135 - .02 * k, -.16 - .03 * k)] for z in (0, 1) for k in (0,)], .005), .95, .2, .5, 40)      # Lesebaender
    H.teil(rohr([(0, -.21, .225), (0, .21, .225)], [.022, .022], 10), .2, .6, .4); H.teil(straehne((0, .2, .22), (.01, .26, .1), (-.01, .24, -.08), .016, .004), .62, GOLD, .4)
# ---------- Aschehund: auf allen Vieren, das Fell sind verkohlte Seiten, in den Rissen glimmt es
def hund(B, J):
    leib(B, J, lambda t, a: (.1 if t < .15 else (.62 if t > .85 else .08), a)); K = fest("brust")
    for z, r, l, n in ((1.52, (.13, .11), .26, 20), (1.44, (.17, .14), .22, 17)): zottel(B, K, z, r, l, n, .1, .13, 0, .5)
    for i in range(22):      # Seiten stehen wie ein Kamm auf dem Ruecken
        u = i / 21; o = V(.07 * sin(i * 2.4), -.13 - .05 * sin(u * pi), 1.56 - .56 * u); d = V(.05 * sin(i * 2.4), -.16 - .1 * sin(u * pi), .06 - .1 * u); q = V(.055, 0, .03 * (i % 2)); W = K if u < .5 else fest("becken"); B.teil(platte([[o - q, o + q], [o + d * .6 - q * 1.2, o + d * .6 + q * 1.1], [o + d * 1.15 - q * .7, o + d * 1.05 + q]], .006), .9 if i % 3 == 0 else .16, .2, 0, W, kante=.5, winkel=30); B.teil(platte([[o + d * 1.0 - q * .8, o + d * .95 + q], [o + d * 1.2 - q * .6, o + d * 1.12 + q * .9]], .008), .97, GLUT, 0, W, winkel=30)
    for i in range(7): u = i / 6; o = V(0, -.14 - .22 * u, 1.0 - .4 * u); B.teil(straehne(o, o + V((-1) ** i * .04, -.09, -.05), o + V((-1) ** i * .04, -.1, -.19), .05, .01, (1, 0, 0), 7, .8), .86 if i % 2 else .1, .3, 0, fest("schossH"), kante=.3)
    for n, s in SEITEN:
        a, b_ = J["arm" + n], J["unter" + n]
        for i in range(4): c = a * (1 - i * .22) + b_ * i * .22; B.teil(straehne(c, c + V(s * .07, -.03, .03), c + V(s * .1, -.07, -.1), .05, .008, (0, 1, 0), 6, .8), .9 if i % 2 else .14, .25, GR["arm" + n], fest("sode" + n) if i < 1 else fest("arm" + n))
def hundkopf(B, J):
    H, _ = schaedel(B, J, .08, .1); f = gesichtsplatte([.09, .05, .01, -.03, -.06, -.085], [.08, .097, .1, .084, .058, .03], [.1, .114, .12, .118, .112, .1], 1.34, lambda w, z: .11 * g(w, 0, .36) * g(z, -.05, .04) + .03 * g(w, 0, .2) * g(z, .0, .04), 41, 30); H.teil(f, .12, .2, .6, 60); F = vorn(f); augen(H, F, .035, GLUT, .01, .05, .017, .018, .076)
    k = gesichtsplatte([-.1, -.125, -.155], [.062, .056, .034], [.104, .11, .098], 1.25, lambda w, z: .1 * g(w, 0, .42) * g(z, -.118, .034), 31, 14); H.teil(k, .1, 0, .6, 60); H.teil(kugel((0, .11, -.092), (.04, .07, .014), 16, 8), .97, GLUT, .8)      # im Maul brennt es
    for s in (1, -1):
        for x, l in ((.012, .022), (.028, .034), (.044, .02)): q = F(s * x, -.072); H.teil(straehne(q + V(0, -.006, .006), q + V(0, .002, -.01), q + V(0, -.004, -l), .008, .007), .98, 0)
        for j, (x, z, l) in enumerate(((.06, .1, .2), (.085, .07, .15), (.1, .02, .12))): o = V(s * x, .01 - .03 * j, z); H.teil(platte([[o + V(-.03, 0, 0), o + V(.03, 0, 0)], [o + V(s * .05 - .035, -.03, l * .6), o + V(s * .05 + .03, -.03, l * .55)], [o + V(s * .09 - .01, -.08, l), o + V(s * .09 + .018, -.08, l * .92)]], .006), .93 if j != 1 else .2, .2, .3, 30)      # Ohren aus gefalteten Seiten
        strich(H, F, (s * .02, .05), (s * .07, .075), .007, .97, .5, .004, "keil", art=GLUT); strich(H, F, (s * .03, -.01), (s * .085, -.035), .0045, .97, .5, .0, "keil", art=GLUT)
    haarkappe(H, .08, .2)
# ---------- The Archivist: traegt die ganze Bibliothek auf dem Ruecken. Kopf: ein aufgeschlagenes Buch, das zurueckliest
def archivar(B, J):
    leib(B, J, lambda t, a: (.1 if t < .15 else (.94 if t > .85 else .2), a)); K = fest("brust")
    for i in range(16):      # Mantel aus gebundenen Bahnen, hinten bis zum Boden
        w = pi * .98 + pi * 1.04 * i / 15; r = V(cos(w), sin(w), 0); a = r * V(.19, .15, 0) + UP * 1.5; q = V(-sin(w), cos(w), 0); l = 1.22 + .1 * (i % 2); f = lambda u, v: a + r * (.04 + .3 * u + .03 * sin(u * 6 + i)) + q * v * (.04 + .035 * u) - UP * l * u; Wg = lambda p: {"brust": float(glatt(1., 1.25, p[2])) + .001, "schossH": 1.001 - float(glatt(1., 1.25, p[2]))}
        B.teil(platte([[f(u, v) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 11)], .01), .16 if i % 3 else .95, .3, 0, Wg, kante=.1, winkel=30); B.teil(platte([[f(u, v) + r * .006 for v in (-1, 0, 1)] for u in (.9, .97)], .008), .62, GOLD, 0, Wg, winkel=30)
        if i % 3 == 0: [B.teil(platte([[f(u, v * .55) + r * .009 for v in (-1, 1)] for u in (x, x + .028)], .003), .06, 0, 0, Wg, winkel=30) for x in (.16, .25, .34, .43, .52, .61, .7)]
    for i in range(8): w = pi * .1 + pi * .8 * i / 7; r = V(cos(w), sin(w), 0); a = r * V(.16, .135, 0) + UP * 1.06; q = V(-sin(w), cos(w), 0); B.teil(platte([[a + r * (.02 + .1 * u) + q * v * .045 - UP * .62 * u for v in (-1, 0, 1)] for u in np.linspace(0, 1, 6)], .009), .95 if i % 2 else .2, .3, 0, fest("schossV"), kante=.2, winkel=30)
    R0 = V(0, -.34, 1.28)      # Regal auf dem Ruecken, hoeher als er selbst
    for x in (-.42, 0, .42): B.teil(quader(R0 + V(x, 0, .28), (.05, .26, 1.3)), .14, .35, 0, K, winkel=30)
    for j in range(4):
        z = -.34 + .41 * j; B.teil(quader(R0 + V(0, 0, z), (.92, .3, .045)), .2, .35, 0, K, winkel=30); B.teil(quader(R0 + V(0, -.15, z), (.92, .015, .05)), .62, GOLD, 0, K, winkel=30)
        if j == 3: continue
        x = -.38
        while x < .36:
            b_ = A.Z.uniform(.04, .08); h = A.Z.uniform(.22, .33)
            if abs(x + b_ / 2) > .03: B.teil(quader(R0 + V(x + b_ / 2, -.02, z + .025 + h / 2), (b_ * .9, .22, h), rot(V(0, 1, 0), A.Z.normal(0, .05))), A.Z.choice([.95, .5, .78, .3, .62]), .3, 0, K, winkel=30)
            x += b_ + .008
    for i in range(7): x = -.36 + .12 * i; l = .24 + .2 * ((i * 5) % 3) / 2; B.teil(rohr([R0 + V(x, .02 * (i % 2), .93), R0 + V(x * 1.25, -.05, .93 + l)], [.042, .042], 11), .96 if i % 2 else .8, .3, 0, K, winkel=40); B.teil(rohr([R0 + V(x * 1.23, -.046, .9 + l), R0 + V(x * 1.26, -.052, .95 + l)], [.022, .022], 8), .62, GOLD, 0, K)
    for n, s in SEITEN:
        a = J["arm" + n]
        for k in range(3): m = a + V(s * (.05 + .05 * k), -.01, .07 - .055 * k); buch(B, m, rot(V(0, 1, 0), s * (.35 + .3 * k)) @ rot(UP, pi / 2), .24 - .03 * k, .2, .05, (.5, .3, .62)[k], False, fest("sode" + n), GR["arm" + n])      # Schulterstuecke aus Buechern
        h = J["hand" + n]; B.teil(kugel(h, (.05, .05, .06), 18, 12), .96, .1, GR["arm" + n], fest("hand" + n))
    bandring(B, 1.06, (.175, .145), .1, .1, K); B.teil(rohr([V(-.07, .15, 1.06), V(.07, .15, 1.06)], [.05, .05], 12), .62, GOLD, 0, K); [B.teil(rohr([V(.16 + .02 * i, .04, 1.02), V(.18 + .03 * i, .06, .78 - .05 * i)], [.008, .008], 6), .62, GOLD, 0, fest("becken")) for i in range(3)]; [B.teil(rohr([V(.18 + .03 * i, .06 + cos(w) * .03, .74 - .05 * i + sin(w) * .03) for w in np.linspace(0, TAU, 13)], [.008] * 13, 5), .62, GOLD, 0, fest("becken")) for i in range(3)]      # Schluesselbund
def archivarkopf(B, J, brennt=False):
    H, _ = schaedel(B, J, .06, .1); pap = .97 if not brennt else .2
    for s in (1, -1):      # zwei Seitenbloecke, wie Fluegel nach vorn geklappt
        P = lambda u, z, h=0.: V(s * (.012 + .3 * u), .15 - .17 * u ** 1.4 + .03 * sin(u * 3.1) + h, .05 + z * (.25 + .02 * u)); H.teil(platte([[P(u, z, -.03) for z in (-1, 0, 1)] for u in np.linspace(0, 1.05, 9)], .02), .2, .35, .4, 40)
        for k in range(5): H.teil(platte([[P(u * (1 - .03 * k), z * (.95 - .01 * k), -.014 + .007 * k) for z in (-1, 0, 1)] for u in np.linspace(0, 1, 9)], .004), pap if k % 2 == 0 or brennt else .82, .15, .4, 40)
        for k in range(8): z = .78 - .22 * k; [H.teil(platte([[P(u, z + d, .021) for d in (-.035, .035)] for u in np.linspace(.2, (.88, .7, .84, .52)[k % 4], 5)], .003), .05 if not brennt else .97, 0 if not brennt else GLUT, .6, 30)] if abs(z) > .3 else None
        for z in (-1.02, 1.02): H.teil(platte([[P(u, z + d, -.018) for d in (-.045, .045)] for u in np.linspace(0, 1.05, 7)], .01), .62, GOLD, .4, 40)
        for k in range(6): H.teil(straehne(P(.96, .9 - .36 * k), P(1.06, .84 - .36 * k), P(1.2 + .07 * (k % 2), .95 - .36 * k), .03, .004, (0, 0, 1), 6, .8), pap if not brennt else .97, .15 if not brennt else GLUT, .4)      # lose Seiten
        M_ = V(s * .1, 0, 0); c = P(.33, 0, .024)      # auf jeder Seite ein halbes Auge
        H.teil(platte([[P(u, z * .24 * math.sqrt(max(0., 1 - (u / .62) ** 2)), .023) for z in (-1, 0, 1)] for u in np.linspace(0, .62, 11)], .003), .05 if not brennt else .97, 0 if not brennt else GLUT, .8, 30); H.teil(platte([[P(u, z * .19 * math.sqrt(max(0., 1 - (u / .5) ** 2)), .028) for z in (-1, 0, 1)] for u in np.linspace(0, .5, 11)], .003), .97 if not brennt else .05, 0, .8, 30); H.teil(platte([[P(u, z * .16 * math.sqrt(max(0., 1 - (u / .17) ** 2)), .034) for z in (-1, 0, 1)] for u in np.linspace(0, .17, 9)], .003), .97, GLUT, .9, 30)
    H.teil(rohr([(0, .11, -.24), (0, .11, .34)], [.03, .03], 10), .16, .5, .4); H.teil(straehne((0, .13, -.2), (.02, .17, -.36), (-.01, .13, -.62), .022, .004), .62, GOLD, .4)
    for i in range(5): w = pi + pi * (i + .5) / 5; H.teil(straehne((cos(w) * .09, sin(w) * .08, .1), (cos(w) * .2, sin(w) * .16, .16), (cos(w) * .24, sin(w) * .2, -.1), .05, .01, None or (-sin(w), cos(w), 0), 7, .8), .09, .3, .4)
# ---------- Waffen
def fackelstab(B):
    """Stab mit einer brennenden Rolle obenauf"""
    schaft(B, -.8, .98, .021); B.teil(rohr([(0, 0, z) for z in (.92, .96, 1.34, 1.38)], [.05, .066, .066, .05], 14), .93, .25, winkel=40)
    for z in (.97, 1.15, 1.33): B.teil(rohr([(0, 0, z - .014), (0, 0, z + .014)], [.074, .074], 14), .62, GOLD)
    for i in range(7): w = TAU * i / 7; B.teil(straehne((cos(w) * .04, sin(w) * .04, 1.36), (cos(w + .5) * .07, sin(w + .5) * .07, 1.5), (cos(w + 1.1) * .02, sin(w + 1.1) * .02, 1.66 + .07 * (i % 3)), .035, .016), .97, GLUT)
    B.teil(rohr([(0, 0, z) for z in np.linspace(-.3, .25, 25)], [(.025 + .003 * (i % 2),) * 2 for i in range(25)], 9), .9, .5, winkel=25)
def papiermesser(B):
    """Ein Brieflöffner fuer Riesen: breite helle Klinge, Messinghuelse, Griff aus einer Schriftrolle"""
    n = 15; P = lambda u, v, d: V(d, v * (.062 * (1 - .8 * max(0, u - .72) / .28) + .006), .16 + 1.3 * u); B.teil(platte([[P(u, v, .012 * (1 - abs(v))) for v in (-1, -.5, 0, .5, 1)] for u in np.linspace(0, 1, n)], .014), .97, 1., winkel=20); B.teil(platte([[P(u, -v, -.012 * (1 - abs(v))) for v in (-1, -.5, 0, .5, 1)] for u in np.linspace(0, 1, n)], .014), .9, 1., winkel=20)
    for i in range(5): z = .3 + .17 * i; B.teil(quader((0, 0, z), (.034, .05, .018)), .08, 0)
    B.teil(rohr([(0, 0, z) for z in (.06, .09, .15, .19)], [(.03, .05), (.05, .1), (.04, .085), (.025, .066)], 14), .62, GOLD); B.teil(rohr([(0, 0, -.42), (0, 0, .08)], [.034, .034], 12), .9, .3); [B.teil(rohr([(0, 0, z - .012), (0, 0, z + .012)], [.04, .04], 12), .12, .5) for z in np.linspace(-.38, .02, 7)]; B.teil(rohr([(0, 0, -.5), (0, 0, -.42)], [.02, .045], 10), .62, GOLD)
def brandseite(B):
    """Eine brennende Seite, fliegt mit der Spitze (+z) voran"""
    B.teil(platte([[V(x, .03 * sin(z * 9 + x * 6), z) for x in (-.13, -.05, .05, .13)] for z in np.linspace(.0, .42, 7)], .008), .97, .1, winkel=40); [B.teil(platte([[V(x, .03 * sin(z * 9 + x * 6) + .008, z + d) for x in (-.09, 0, .08)] for d in (-.008, .008)], .003), .1, 0) for z in (.14, .2, .26, .32)]
    for i in range(6): x = -.12 + .048 * i; B.teil(straehne((x, .0, .02), (x + .02, .02, -.1), (x * .6, .0, -.26 - .09 * (i % 3)), .04, .01), .97, GLUT)
# ---------- Raeume
def grund_(B, R):
    """Runder Dielenboden, am Rand verkohlt und ausgefranst, darunter Glut"""
    m = 120; z = A.Z; ra = [11.6 + .5 * sin(i * .9) + z.normal(0, .25) for i in range(m)]; rr = lambda j, i: (0, 4., 8., ra[i], ra[i] + .1, 15., 34.)[j]; zz = (0, 0, 0, 0, -.5, -2.6, -7.5); vs = [V(0, 0, 0)] + [V(cos(TAU * i / m) * rr(j, i), sin(TAU * i / m) * rr(j, i), zz[j]) for j in range(1, 7) for i in range(m)]
    k = lambda j, i: 1 + (j - 1) * m + i % m; fl = lambda j: [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for i in range(m)]
    B.teil((np.array(vs), [(0, k(1, i), k(1, i + 1)) for i in range(m)] + fl(1) + fl(2)), .14, .05, kante=.02, winkel=80, wieder=False); B.teil((np.array(vs), fl(3)), .05, .1, winkel=30, wieder=False); B.teil((np.array(vs), fl(4)), .03, .05, kante=.02, winkel=80, wieder=False); B.teil((np.array(vs), fl(5)), .03, .05, kante=.02, winkel=80, wieder=False)
    y = -11.4
    while y < 11.4:
        b = .56; L = math.sqrt(max(0, 11.5 ** 2 - max(abs(y), abs(y + b)) ** 2)); x = -L
        while x < L - .05:
            l = min(z.uniform(1.8, 4.2), L - x); l = L - x if L - x - l < .8 else l; h = .03 + .006 * z.random(); q = .013; t = .6 + .05 * z.normal(); R.viel([V(x + q, y + q, h), V(x + l - q, y + q, h), V(x + l - q, y + b - q, h), V(x + q, y + b - q, h)], t, .1, .02, n=UP); x += l
        y += b
def anfang_(saat):
    anfang(saat); B, R, L = A.Bau(), Roh(), Roh(); grund_(B, R)
    for i in range(150):      # Seiten ueberall
        w = A.Z.uniform(0, TAU); r = 11.2 * math.sqrt(A.Z.random()); 
        if r < 2.2: continue
        m = V(cos(w) * r, sin(w) * r, .042 + .0004 * i); M = rot(UP, A.Z.uniform(0, TAU)); b, l = .13, .18; f = A.Z.uniform(.0, .05); R.viel([m + M @ V(-b, -l, 0), m + M @ V(b, -l, f), m + M @ V(b, l, 0), m + M @ V(-b, l, f * .5)], A.Z.choice([.97, .92, .2]), .1, .5, n=UP); [R.viel([m + M @ V(-b * .7, l * q, f + .003), m + M @ V(b * .6, l * q, f + .003), m + M @ V(b * .6, l * q + .012, f + .003), m + M @ V(-b * .7, l * q + .012, f + .003)], .3, .0, .5, n=UP) for q in (-.6, -.3, 0, .3, .6)]
    for i in range(30):      # angesengte Seiten in der heissen Luft
        w = A.Z.uniform(0, pi); r = A.Z.uniform(8.5, 11.5); z = A.Z.uniform(2.4, 5.2); m = V(cos(w) * r, sin(w) * r, z); M = rot(V(*A.Z.normal(0, 1, 3)) / 1.7, A.Z.uniform(0, 3)); L.viel([m + M @ V(-.12, -.16, 0), m + M @ V(.12, -.16, 0), m + M @ V(.12, .16, 0), m + M @ V(-.12, .16, 0)], .97 if i % 3 else .2, 0, .5, [.4, .4, 1, 1])
    return B, R, L
def fernregal(B, R, p, dreh, w, h):
    """Regal im Hintergrund: Bretter, Buecherruecken als glatte Felder"""
    M = rot(UP, dreh); q = lambda x, y, z: V(*p) + M @ V(x, y, z); n = int(h / .75); B.teil(quader(q(0, .2, h / 2), (w, .06, h), M), .08, .3, winkel=30)
    for x in (-w / 2, 0, w / 2): B.teil(quader(q(x, 0, h / 2), (.08, .44, h), M), .2, .35, winkel=30)
    for i in range(n + 1):
        z = h * i / n; B.teil(quader(q(0, 0, z), (w + .1, .48, .06), M), .26, .35, winkel=30); x = -w / 2 + .1
        while i < n and x < w / 2 - .16:
            b = A.Z.uniform(.09, .3); l = h / n * A.Z.uniform(.55, .86); t = A.Z.choice([.9, .7, .34, .16, .5]); a = [q(x, -.18, z + .03), q(x + b, -.18, z + .03), q(x + b, -.18, z + .03 + l), q(x, -.18, z + .03 + l)]; R.viel(a, t, .3, .4, n=M @ V(0, -1, 0)); R.viel([a[3], a[2], a[2] + M @ V(0, .3, 0), a[3] + M @ V(0, .3, 0)], .95, .1, .4, n=UP); x += b + .015
def wandregal(B, R, L, w, r, h=3.6, b=2.5):
    """Hohes Regal am Rand, leicht nach innen geneigt"""
    regal(B, R, L, V(cos(w) * r, sin(w) * r, .03), b, h, w - pi / 2, max(4, int(h / .62)))
def glutkorb(B, L, p, r=.42):
    """Eiserner Korb mit brennenden Buechern"""
    with ding("holz", V(*p), r, .9):
        for i in range(8): w = TAU * i / 8; B.teil(rohr([V(*p) + V(cos(w) * r * .6, sin(w) * r * .6, 0), V(*p) + V(cos(w) * r, sin(w) * r, .62)], [.022, .018], 6), .1, .5)
        for z, k in ((.1, .66), (.36, .85), (.62, 1.)): B.teil(rohr([V(*p) + V(cos(w) * r * k, sin(w) * r * k, z) for w in np.linspace(0, TAU, 25)], [.02] * 25, 6), .12, .5)
        for i in range(5): buch(B, V(*p) + V(.12 * cos(i * 2.2), .12 * sin(i * 2.2), .2 + .07 * i), rot(UP, i * 1.3) @ rot(V(1, 0, 0), .3 * (i % 2)), .24, .32, .07, (.1, .3, .08, .5, .12)[i])
        B.teil(kugel(V(*p) + UP * .52, (r * .7, r * .7, .18), 18, 10), .97, GLUT); licht(p, .9, 1.1); zyl(p, r)
@A.als("papier", 1, .42, .8)
def stapel(B, p, n=6, s=1.): [buch(B, p + V(A.Z.normal(0, .03), A.Z.normal(0, .03), .09 * s * i), rot(UP, A.Z.uniform(-.5, .5)), .34 * s, .46 * s, .088 * s, A.Z.choice([.2, .5, .78, .32, .9])) for i in range(n)]; zyl(p, .34 * s)
def kippregal(B, R, L, p, dreh, b=2.6, h=2.9, nick=.5):
    """Ein Regal, das gegen ein anderes gefallen ist"""
    G = Lage(B, R, L, p, kippen(dreh, nick)); w = b
    with ding("holz", V(*p), w * .42, h):
        for x in np.linspace(-w / 2, w / 2, 3): G.teil(quader(V(x, 0, h / 2), (.07, .5, h)), .2, .35)
        for i in range(5):
            z = .12 + (h - .16) * i / 4; G.teil(quader(V(0, 0, z), (w + .1, .54, .05)), .26, .35)
            if i < 4: [G.teil(quader(V(-w / 2 + .16 + .2 * j, .02, z + .05 + .17), (.06 + .05 * A.Z.random(), .32, .34 + .08 * A.Z.random()), rot(V(0, 1, 0), A.Z.normal(0, .22))), A.Z.choice([.9, .5, .25, .7]), .3) for j in range(int(w / .2) - 1) if A.Z.random() < .6]
        d = V(cos(dreh), sin(dreh), 0); [zyl(V(*p) + d * t, .42) for t in (-w * .32, 0, w * .32)]
def regale():
    """The Stacks: Gaenge zwischen Regalen, eines ist schon gefallen"""
    B, R, L = anfang_(331)
    for i in range(13): wandregal(B, R, L, -.15 + (pi + .3) * i / 12, 10.9 + .3 * (i % 2), 3.4 + .8 * (i % 3) / 2, 2.5)
    for x, y, d in ((-4.9, 2.4, .25), (4.6, 3., -.3), (-4.2, -3.6, -.15)): regal(B, R, L, V(x, y, .03), 2.3, 2.1, d, 4)
    kippregal(B, R, L, V(5.1, -2.5, .03), .5, 2.6, 2.6, .42)
    for p in ((-7.6, -1.), (7.7, 1.4), (.4, 6.9), (-1.2, -7.4)): glutkorb(B, L, V(*p, .03))
    for p, n in (((1.9, 4.6), 5), ((-7., 5.2), 7), ((7.3, -5.4), 6), ((-2., -5.4), 4), ((3.3, -6.3), 7)): stapel(B, V(*p, .03), n)
    fertig(B, R, L, "regale", "regale_laub")
def tisch_(B, p, dreh, l=2.3):
    M = rot(UP, dreh); q = lambda x, y, z: V(*p) + M @ V(x, y, z)
    with ding("holz", V(*p), l * .45, .8):
        B.teil(quader(q(0, 0, .62), (l, .95, .09), M), .34, .35, fase=.015); [B.teil(quader(q(x * l * .42, y * .36, .3), (.1, .1, .6), M), .2, .35) for x in (1, -1) for y in (1, -1)]; buch(B, q(-.3, .0, .67), M @ rot(UP, .1), .26, .42, .07, .3, True); buch(B, q(l * .34, .1, .67), M @ rot(UP, -.3), .24, .34, .08, .5); B.teil(rohr([q(l * .1, .3, .66), q(l * .1, .3, .72), q(l * .1, .3, .9)], [.07, .02, .02], 10), .62, GOLD); B.teil(rohr([q(l * .1, .3, .9), q(l * .1, .3, 1.06)], [.045, .04], 10), .96, .9); B.teil(straehne(q(l * .1, .3, 1.05), q(l * .1 + .01, .3, 1.13), q(l * .1, .3, 1.22), .022, .016), .97, GLUT); licht(q(l * .1, .3, 0), 1.1, .7)
        for t in (-.34, 0, .34): zyl(q(t * l, 0, 0), .5)
def lesesaal():
    """The Reading Room: Lesetische, Kerzen, in der Mitte steht kein Tisch mehr"""
    B, R, L = anfang_(337)
    for i in range(11): wandregal(B, R, L, .05 + (pi - .1) * i / 10, 11.2, 4.2, 2.8)
    for x, y, d in ((-5., 3.2, .12), (5., 3., -.1), (-5.3, -2.6, -.14), (5.2, -2.8, .1), (0., 6.4, 0.)): tisch_(B, V(x, y, .03), d)
    for x, y in ((-5.2, 1.9), (4.8, 1.7), (-5.1, -3.9), (5.4, -4.1), (-3.3, 3.1), (3.3, -2.9), (.8, 5.1)): kissen(B, V(x, y, .04), x)
    for p in ((-8.2, .2), (8.3, .0), (-3.2, -7.3), (3.1, -7.4)): glutkorb(B, L, V(*p, .03), .36)
    for p, n in (((-7.9, 4.8), 8), ((7.8, 5.), 5), ((-7.6, -5.), 6), ((.2, -6.2), 4)): stapel(B, V(*p, .03), n)
    fertig(B, R, L, "lesesaal", "lesesaal_laub")
def schrank(B, R, p, dreh, w=1.9, h=2.2, n=6):
    """Zettelschrank mit vielen Schubladen, ein paar stehen offen"""
    M = rot(UP, dreh); q = lambda x, y, z: V(*p) + M @ V(x, y, z); c = max(2, int(w / .38))
    with ding("holz", V(*p), w * .42, h):
        B.teil(quader(q(0, 0, h / 2), (w, .6, h), M), .22, .35, fase=.02); B.teil(quader(q(0, 0, h + .04), (w + .12, .7, .09), M), .34, .35, fase=.01)
        for i in range(c):
            for j in range(n):
                x = -w / 2 + w * (i + .5) / c; z = .12 + (h - .2) * (j + .5) / n; o = .3 * (A.Z.random() < .16); B.teil(quader(q(x, -.31 - o / 2, z), (w / c - .05, .05 + o, (h - .2) / n - .05), M), .46 if (i + j) % 2 else .4, .35); B.teil(kugel(q(x, -.35 - o, z - .02), (.025, .025, .025), 8, 6), .62, GOLD); B.teil(quader(q(x, -.34 - o, z + .06), (.12, .012, .05), M), .96, .1)
                if o: [B.teil(quader(q(x - .1 + .05 * k, -.4 - .03 * k, z + .09), (.006, .16, .14), M), .96, .1) for k in range(4)]
        for t in (-.34, 0, .34): zyl(q(t * w, 0, 0), .42)
def zettelkasten():
    """The Index: Schraenke mit tausend Laden, aus der Decke regnet es Karten"""
    B, R, L = anfang_(347)
    for i in range(12): w = .0 + pi * i / 11; schrank(B, R, V(cos(w) * 10.9, sin(w) * 10.9, .03), w - pi / 2, 2.4, 3.2 + .5 * (i % 2), 8)
    for x, y, d in ((-4.6, 3.4, .5), (4.9, 2.6, -.5), (-5., -2.9, .1), (4.4, -3.7, -.2)): schrank(B, R, V(x, y, .03), d)
    for i in range(46): w = A.Z.uniform(0, pi); r = A.Z.uniform(7.5, 11.); z = A.Z.uniform(2.6, 5.5); m = V(cos(w) * r, sin(w) * r, z); M = rot(V(*A.Z.normal(0, 1, 3)) / 1.7, A.Z.uniform(0, 3)); L.viel([m + M @ V(-.1, -.07, 0), m + M @ V(.1, -.07, 0), m + M @ V(.1, .07, 0), m + M @ V(-.1, .07, 0)], .97, 0, .5, [.4, .4, 1, 1])      # Karten haengen in der heissen Luft
    for p in ((-7.9, .9), (7.9, -.6), (-.6, 7.3), (1.6, -7.2)): glutkorb(B, L, V(*p, .03))
    for p, n in (((-7.2, -5.2), 6), ((7.4, 4.9), 7), ((-2., 5.4), 4)): stapel(B, V(*p, .03), n)
    with ding("holz", V(-8.2, 4.6, 0), .5, 3.4): [B.teil(rohr([V(-8.5 + .6 * s, 4.3, 0), V(-8.3 + .4 * s, 6.1, 3.6)], [.045, .04], 8), .5, .35) for s in (0, 1)]; [B.teil(rohr([V(-8.5 + .02 * i, 4.3 + .16 * i, .32 * i), V(-7.9 - .01 * i, 4.3 + .16 * i, .32 * i)], [.03] * 2, 7), .6, .35) for i in range(1, 11)]; zyl((-8.2, 4.5), .4)
    fertig(B, R, L, "zettelkasten", "zettelkasten_laub")
def archiv():
    """The Last Shelf: ein Turm aus Regalen ringsum, oben ist kein Ende"""
    B, R, L = anfang_(349)
    for k, (r, h) in enumerate(((11.3, 4.4), (13.2, 7.5), (15.2, 10.5))):
        n = 13 + 2 * k; z0 = -1.2 * k
        for i in range(n): w = -.12 + (pi + .24) * (i + .5 * (k % 2)) / (n - 1); fernregal(B, R, V(cos(w) * r, sin(w) * r, .03 + z0), w - pi / 2, 2.7, h)
    for p in ((-8.2, 3.2), (8.2, 3.2), (-8.4, -3.4), (8.4, -3.4), (0, 8.2)): glutkorb(B, L, V(*p, .03), .46)
    for p, n in (((-5.9, 6.), 9), ((5.9, 6.1), 8), ((-6.4, -6.), 6), ((6.3, -6.1), 7)): stapel(B, V(*p, .03), n, 1.1)
    for w in np.linspace(.2, pi - .2, 9): lampion(B, V(cos(w) * 9.6, sin(w) * 9.6, 3.9 + .4 * sin(w * 5)), 1.1)
    fertig(B, R, L, "archiv", "archiv_laub")
def haufen_leser(): pass
def alles2():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; F = {}
    def figur(name, b, koepfe, sch, hue):
        def f():
            anfang(71); J = gelenke(sch, hue); B = Bau(KN); b(B, J); B.schreib("samurai_" + name, ex(J))
            for n, k in koepfe.items(): B = Bau(KN); k(B, J); B.schreib("kopf_" + n, ex(J))
        F[name] = f
    figur("leser", leser, {"leser": leserkopf}, .18, .1); figur("hund", hund, {"hund": hundkopf}, .2, .11); figur("archivar", archivar, {"archivar": archivarkopf, "archivar2": lambda B, J: archivarkopf(B, J, True)}, .215, .105)
    for w in (fackelstab, papiermesser, brandseite):
        def f(w=w): anfang(5); B = Bau(); w(B); B.schreib(w.__name__)
        F[w.__name__] = f
    return F | {f.__name__: f for f in (regale, lesesaal, zettelkasten, archiv)}
if __name__ == "__main__":
    N_ = alles2(); [N_[w]() for w in (WAHL or N_)]
