# Sechstes Gebiet: The Court of Masks. Zinnoberrote Saeulen, heller Lackboden, Waende voller Gesichter. Figuren: Hoefling mit drei Masken, leeres Gewand, The Faceless Regent. Dazu Keule, Hofklinge, Zepterklinge, Fuchsfeuer und die Masken zum Aufheben.
# blender -b --factory-startup -P werkzeug/hof.py -- [hoefling regent keule hofklinge zepter fuchsfeuer maske_oni maske_noh maske_fuchs maskengang innenhof ankleide thronsaal]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
MEINE_ = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]
import theater
from theater import *
WAHL = MEINE_; ROTLACK = .15
class Gross:
    """Kopfteile groesser und weiter vorn: Masken sollen von oben lesbar sein"""
    def __init__(s, H, k, o=(0, 0, 0)): s.H, s.k, s.o = H, k, V(*o)
    def teil(s, vf, *a, **q): return s.H.teil((np.asarray(vf[0]) * s.k + s.o, vf[1]), *a, **q)
class Frei:
    """Maske als eigenes Ding: dieselben Angaben wie am Kopf, aber ohne Knochen"""
    def __init__(s, B): s.B = B
    def teil(s, vf, ton=.5, art=0., kante=None, winkel=38, **q): q.pop("schatten", None); return s.B.teil(vf, ton, art, kante=kante, winkel=winkel, **q)
# ---------- Die drei Masken. Vorn ist +y, Mitte zwischen den Augen
def larve(H, art):
    if art == "oni":      # schwer: Hoerner, Brauenwulst, Hauer
        F = maske(H, .6, lambda w, z: .05 * g(w, 0, .2) * g(z, -.03, .035) + .03 * g(abs(w), .45, .25) * g(z, .05, .02) + .02 * g(abs(w), .6, .25) * g(z, -.05, .03), .03, 1.14, GOLD); augen(H, F, .03, GLUT, .004, .05, .018, .016, .084)
        strich(H, F, (-.062, -.082), (.062, -.082), .02, .03, .5, .006, "spitz", n=17); [strich(H, F, (s * .012, .034), (s * .1, .078), .013, .1, .5, .006, "keil") for s in (1, -1)]
        for s in (1, -1):
            for x, l, up in ((.024, .034, 1), (.05, .05, 1), (.036, .03, -1)): q = F(s * x, -.082 - .006 * up); H.teil(straehne(q, q + V(0, .008, up * l * .5), q + V(s * .004, .0, up * l), .013, .011), .97, 0, .6)
            o = V(s * .066, .075, .1); H.teil(rohr([o, o + V(s * .03, .03, .07), o + V(s * .075, .01, .15), o + V(s * .09, -.05, .22)], [.028, .024, .016, .003], 12), .95, .1, .8); H.teil(rohr([o + V(s * .006, .006, .016), o + V(s * .012, .012, .03)], [.032, .03], 12), .12, .5, .7)
        for i in range(9): w = (i - 4) * .3; a = V(sin(w) * .1, cos(w) * .07, .1); H.teil(straehne(a, a + V(sin(w) * .05, -.02, .07), a + V(sin(w) * .1, -.1, .05), .034, .01, (cos(w), -sin(w), 0), 7, .8), .97, .3, .4)
    elif art == "noh":      # glatt und fast freundlich: hohe Brauentupfen, Schlitze, kleiner Mund
        F = maske(H, .985, lambda w, z: .018 * g(w, 0, .13) * g(z, -.03, .04) + .01 * g(abs(w), .5, .25) * g(z, -.05, .03), .012, 1.06)
        for s in (1, -1): strich(H, F, (s * .024, .004), (s * .078, .002), .012, .05, .5, .003); strich(H, F, (s * .036, .003), (s * .068, .002), .0055, .97, .9, .002, ab=.005, art=GLUT); H.teil(kugel(F(s * .046, .07), (.02, .005, .0085), 14, 8), .3, .3, .9); strich(H, F, (s * .085, .05), (s * .088, -.07), .006, .62, .5, .0, "spitz", art=GOLD)
        strich(H, F, (-.024, -.08), (.024, -.08), .014, .62, .5, -.005, art=GOLD); strich(H, F, (-.016, -.0805), (.016, -.0805), .0045, .03, .5, -.003, ab=.005); H.teil(rohr([(0, .1, .085), (0, .085, .13), (0, .04, .16)], [(.1, .012), (.088, .014), (.05, .012)], 18), .07, .7, .8)
    else:      # Fuchs: Schnauze, grosse Ohren, goldene Striche
        F = maske(H, .97, lambda w, z: .1 * g(w, 0, .3) * g(z, -.06, .045) + .02 * g(w, 0, .2) * g(z, .0, .04), .0, 1.08); augen(H, F, .04, GLUT, .012, .055, .015, .02, .082)
        H.teil(kugel(F(0, -.05) + V(0, .004, .004), (.016, .012, .011), 12, 8), .05, 0, .8); strich(H, F, (-.05, -.088), (.05, -.088), .006, .05, .5, .012, "spitz")
        for s in (1, -1):
            o = V(s * .068, .06, .1); Q = lambda u, v: o + V(s * .04 * u + v * .042 * (1 - u) ** .8, -.03 * u, .19 * u); H.teil(platte([[Q(u, v) for v in (-1, -.4, .4, 1)] for u in (0, .3, .6, .85, 1)], .014), .97, .1, .8, 30); H.teil(platte([[Q(.08 + u * .8, v * .55) + V(0, .012, 0) for v in (-1, 0, 1)] for u in (0, .35, .7, 1)], .006), .62, GOLD, .6, 30)
            for (a, b) in (((.045, .07), (.072, .088)), ((.056, -.045), (.1, -.03)), ((.054, -.062), (.094, -.06))): strich(H, F, (s * a[0], a[1]), (s * b[0], b[1]), .0075, .62, .5, .0, "keil", art=GOLD)
        strich(H, F, (0, .055), (0, .092), .011, .62, .5, art=GOLD)
def schnueren(H, k=1.):      # rote Kordel, die hinter dem Kopf verknotet ist
    for s in (1, -1): H.teil(rohr([(s * .1, .05, -.01), (s * .115, -.03, .0), (s * .05, -.115, .01), (0, -.125, .01)], [.009] * 4, 7), .62, GOLD, .5); H.teil(straehne((s * .01, -.12, .01), (s * .07, -.17, -.06), (s * .05, -.15, -.2), .016, .008), .62, GOLD, .5)
def eboshi(H, ton=.07, h=.34, quer=True):
    """Hoher schwarzer Lackhut, nach hinten geneigt, seitlich zwei steife Fluegel"""
    H.teil(rohr([(0, -.02, .09), (0, -.035, .17), (0, -.07, h * .8), (0, -.12, h)], [(.104, .116), (.092, .104), (.07, .07), (.045, .03)], 20), ton, .7, .8); H.teil(rohr([(0, -.02, .088), (0, -.022, .112)], [(.11, .122)] * 2, 20), .62, GOLD, .5)
    if quer: [H.teil(platte([[V(s * (.05 + .05 * u), -.1 - .1 * u, .14 + .2 * sin(u * 2.4)) + V(0, 0, v * (.02 + .012 * u)) for v in (-1, 1)] for u in np.linspace(0, 1.7, 8)], .008), ton, .7, .6, 30) for s in (1, -1)]
# ---------- Hoefling: breite steife Schultern, Aermel bis zum Boden, Schleppe
def hoefling(B, J):
    leib(B, J, lambda t, a: (.1 if t < .15 else (.95 if t > .85 else .3), a)); K = fest("brust")
    for n, s in SEITEN:      # Schulterfluegel, von oben ein klares Dreieck
        P = lambda u, v: V(s * (.1 + .34 * u), .11 * v * (1 - .35 * u) - .01, 1.52 + .03 * sin(u * 3) - .1 * u * u + .015 * (1 - v * v)); W = lambda p: {"brust": 1. - float(glatt(.16, .34, abs(p[0]))) + .001, "sode" + n: float(glatt(.16, .34, abs(p[0])))}
        B.teil(platte([[P(u, v) for v in (-1, -.4, .4, 1)] for u in np.linspace(0, 1, 7)], .018), .62, GOLD, 0, W, kante=.3, winkel=30); B.teil(platte([[P(u, v) + UP * .014 for v in (-.9, -.66)] for u in np.linspace(.06, .96, 6)], .004), .96, .3, 0, W, winkel=30); B.teil(platte([[P(u, v) + UP * .014 for v in (.66, .9)] for u in np.linspace(.06, .96, 6)], .004), .96, .3, 0, W, winkel=30)
        e, h = J["unter" + n], J["hand" + n]      # Haengeaermel mit hellem Futter
        Q = [[e * (1 - u) + h * u + V(0, v * .06, -(.02 + .62 * u * d)) for d in (0, .33, .66, 1)] for v in (1, -1) for u in np.linspace(-.2, .92, 9)]
        for k in (0, 9): B.teil(platte(Q[k:k + 9], .009), .62 if k == 0 else .95, GOLD if k == 0 else .3, GR["arm" + n], fest("unter" + n), winkel=30); B.teil(platte([[q + V(0, (.008 if k == 0 else -.008), 0) for q in r[2:]] for r in Q[k + 6:k + 9]], .006), .07, .3, GR["arm" + n], fest("unter" + n), winkel=30)
    for j, (r, z) in enumerate(((.085, 1.5), (.1, 1.475), (.115, 1.45))): B.teil(rohr([V(cos(w) * r, sin(w) * r * .85 + .01, z + .05 * (sin(w) < 0) * -sin(w)) for w in np.linspace(-pi * .86 + pi / 2, pi * .86 + pi / 2, 21)][::-1], [(.012, .03)] * 21, 6, seite=(0, 0, 1)), (.97, .1, .97)[j], .3, 0, K, winkel=40)      # drei Kragen uebereinander
    bandring(B, 1.1, (.15, .125), .11, .08, K); bandring(B, 1.1, (.155, .13), .03, .62, K)
    for i in range(16):      # Rock aus Bahnen, hinten eine Schleppe
        w = TAU * i / 16; hint = max(0., -sin(w)); d = V(cos(w), sin(w), 0); q = V(-sin(w), cos(w), 0); l = .9 + .16 * hint; f = lambda u, v: V(cos(w) * .15, sin(w) * .125, 1.07) + d * (.03 * sin(u * 5 + i) + .26 * u ** 1.4 + .3 * hint * u ** 3) + q * v * (.036 + .075 * u) - UP * l * u; W = fest("schossH" if hint > .3 else "schossV" if sin(w) > .3 else ("schossR" if cos(w) > 0 else "schossL"))
        B.teil(platte([[f(u, v) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 10)], .011), (.96, .22)[i % 2], .3, 0, W, kante=.2, winkel=30); B.teil(platte([[f(u, v) + d * .006 for v in (-1, 0, 1)] for u in (.86, .95)], .008), .62, GOLD, 0, W, winkel=30)
def hofkopf(art):
    def f(B, J):
        H, _ = schaedel(B, J, .1, .1); haarkappe(H, .07); larve(Gross(H, 1.24, (0, .012, .0)), art); schnueren(H); eboshi(H)
        for s in (1, -1): H.teil(straehne((s * .09, -.06, .04), (s * .14, -.1, -.14), (s * .12, -.08, -.4), .05, .014), .07, .7, .6)
    return f
def leerkopf(B, J):
    """Kein Kopf: ein Kragen, darueber schwebt ein Hut, und dazwischen ist es dunkel"""
    H, _ = schaedel(B, J, .02, .9); eboshi(H, .09, .32); H.teil(kugel((0, .01, .0), (.1, .112, .125), 24, 16), .02, 0, .2)
    for s in (1, -1): H.teil(rohr([(s * .09, .04, .07), (s * .1, .08, -.06), (s * .05, .11, -.17), (s * .03, .1, -.3)], [.008] * 4, 6), .62, GOLD, .6); H.teil(straehne((s * .09, -.04, .05), (s * .15, -.08, -.12), (s * .1, -.05, -.36), .05, .012), .09, .7, .5)
# ---------- The Faceless Regent: zwoelf Gewaender uebereinander, die Krone mit den Perlschnueren, und darunter ein geliehenes Gesicht
def regent(B, J):
    leib(B, J, lambda t, a: (.1 if t < .15 else (.95 if t > .85 else .22), a)); K = fest("brust")
    for j in range(5):      # Kragenfaecher hinter dem Kopf
        r = .2 + .075 * j; B.teil(platte([[V(cos(w) * r * f, -.1 - .035 * j - .05 * (f - .8), 1.5 + sin(w) * r * f * 1.12) for f in (.62, 1.)] for w in np.linspace(-.2, pi + .2, 19)], .012), (.97, .62, .12, .62, .97)[j], (.3, GOLD, .3, GOLD, .3)[j], 0, K, kante=.1 * j, winkel=40)
    for i in range(11): w = -.1 + (pi + .2) * i / 10; a = V(cos(w) * .47, -.26, 1.5 + sin(w) * .55); B.teil(kugel(a, (.028, .02, .028), 12, 8), .97, GLUT, 0, K)
    for n, s in SEITEN:
        for j in range(3):
            P = lambda u, v: V(s * (.1 + (.48 - .07 * j) * u), .15 * v * (1 - .3 * u) - .02, 1.56 - .035 * j + .05 * sin(u * 3) - .12 * u * u); W = lambda p: {"brust": 1. - float(glatt(.16, .36, abs(p[0]))) + .001, "sode" + n: float(glatt(.16, .36, abs(p[0])))}
            B.teil(platte([[P(u, v) for v in (-1, -.4, .4, 1)] for u in np.linspace(0, 1, 8)], .016), (.14, .97, .62)[j], (.3, .3, GOLD)[j], 0, W, kante=.2 * j, winkel=30)
        B.teil(rohr([P(1, v) + UP * .05 for v in (-1.1, 0, 1.1)], [.03, .036, .03], 10), .62, GOLD, 0, fest("sode" + n))
        e, h = J["unter" + n], J["hand" + n]
        for j in range(3):
            Q = [[e * (1 - u) + h * u + V(0, v * (.085 - .018 * j), -(.02 + (.86 - .1 * j) * u * d)) for d in (0, .33, .66, 1)] for v in (1, -1) for u in np.linspace(-.3, .94 + .02 * j, 9)]
            for k in (0, 9): B.teil(platte(Q[k:k + 9], .008), (.14, .97, .62)[j], (.3, .3, GOLD)[j], GR["arm" + n], fest("unter" + n), kante=.2 * j, winkel=30)
        B.teil(kugel(h, (.046, .046, .056), 16, 12), .97, .1, GR["arm" + n], fest("hand" + n))
    for i in range(24):      # Mantel bis weit hinter ihn
        w = TAU * i / 24; hint = max(0., -sin(w)); d = V(cos(w), sin(w), 0); q = V(-sin(w), cos(w), 0); l = 1.02 + .06 * hint; f = lambda u, v: V(cos(w) * .16, sin(w) * .135, 1.1) + d * (.03 * sin(u * 5 + i) + .32 * u ** 1.3 + .75 * hint * u ** 3) + q * v * (.03 + .09 * u) - UP * l * u; W = fest("schossH" if hint > .3 else "schossV" if sin(w) > .3 else ("schossR" if cos(w) > 0 else "schossL"))
        B.teil(platte([[f(u, v) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 12)], .011), (.14, .97, .62)[i % 3], (.3, .3, GOLD)[i % 3], 0, W, kante=.2, winkel=30); B.teil(platte([[f(u, v) + d * .007 for v in (-1, 0, 1)] for u in (.88, .95)], .008), (.62, .62, .97)[i % 3], (GOLD, GOLD, .3)[i % 3], 0, W, winkel=30)
    bandring(B, 1.12, (.165, .14), .14, .1, K); bandring(B, 1.12, (.17, .145), .05, .62, K); B.teil(kugel((0, .15, 1.12), (.06, .03, .06), 18, 12), .97, GLUT, 0, K); [B.teil(straehne((s * .04, .15, 1.06), (s * .07, .22, .8), (s * .05, .2, .42), .04, .01), .62, GOLD, 0, fest("schossV")) for s in (1, -1)]
def krone(H, ganz=True):
    """Flaches Brett, vorn und hinten Perlschnuere"""
    H.teil(rohr([(0, -.01, .1), (0, -.015, .2)], [(.1, .112), (.085, .095)], 20), .08, .7, .8); H.teil(rohr([(0, -.01, .1), (0, -.01, .13)], [(.108, .12)] * 2, 20), .62, GOLD, .5); H.teil(quader((0, .0, .235), (.25, .5, .022), rot(V(1, 0, 0), -.08)), .1, .7, .7, winkel=30); H.teil(quader((0, .0, .249), (.19, .44, .012), rot(V(1, 0, 0), -.08)), .62, GOLD, .7, winkel=30)
    for v in (1, -1):
        for i in range(7):
            x = (i - 3) * .036; z0 = .225 - .02 * v; 
            for k in range(6 if ganz or (i * 3 + v) % 4 else 2): H.teil(kugel((x, v * .245, z0 - .034 * k), (.0105, .0105, .0125), 8, 6), .97 if k % 2 == 0 else .62, .1 if k % 2 == 0 else GOLD, .7)
    for s in (1, -1): H.teil(rohr([(s * .13, 0, .15), (-s * .13, 0, .15)], [.007, .007], 6), .62, GOLD, .5); H.teil(kugel((s * .14, 0, .15), (.02, .02, .02), 10, 8), .97, GLUT, .6); H.teil(straehne((s * .14, .01, .14), (s * .16, .03, -.06), (s * .13, .05, -.34), .02, .007), .62, GOLD, .5)
def regentenkopf(art):
    def f(B, J):
        H, _ = schaedel(B, J, .1, .1); haarkappe(H, .06)
        if art: larve(Gross(H, 1.2, (0, .014, -.01)), art); schnueren(H); krone(H)
        else:      # nichts: glatte Haut, wo ein Gesicht hingehoert, und ein Riss, aus dem es leuchtet
            H.teil(kugel((0, .012, -.005), (.1, .118, .138), 30, 22), .97, .05, .6, 70); F = lambda x, z: V(x, .012 + .118 * math.sqrt(max(.02, 1 - (x / .1) ** 2 - ((z + .005) / .138) ** 2)) + .001, z)
            for a, b, d in (((.012, .11), (-.012, .04), .008), ((-.012, .04), (.016, -.02), .01), ((.016, -.02), (-.006, -.11), .008), ((.016, -.02), (.07, -.05), .006), ((-.012, .04), (-.066, .07), .006), ((-.0, -.07), (-.05, -.09), .005)): strich(H, F, a, b, d * 1.5, .04, .5, .004, "keil"); strich(H, F, a, b, d * .8, .97, .9, .004, "keil", ab=.005, art=GLUT)
            krone(H, False)
        for s in (1, -1): H.teil(straehne((s * .09, -.06, .04), (s * .16, -.14, -.2), (s * .12, -.12, -.72), .06, .016), .06, .7, .6)
        H.teil(straehne((0, -.1, .05), (0, -.24, -.3), (0, -.26, -.95), .09, .02), .06, .7, .6)
    return f
# ---------- Waffen
def keule(B):
    """Eisenkeule mit Nieten"""
    k = 8; B.teil(rohr([(0, 0, z) for z in (.12, .2, .7, 1.12, 1.2)], [.03, .046, .078, .1, .07], k), .13, .5, winkel=20)
    for j in range(6):
        for i in range(k // 2): w = TAU * (i + .5 * (j % 2)) / (k // 2); z = .36 + .14 * j; r = .05 + .05 * (z - .2); B.teil(rohr([V(cos(w) * r, sin(w) * r, z), V(cos(w) * (r + .045), sin(w) * (r + .045), z)], [.02, .003], 7), .62, GOLD)
    B.teil(rohr([(0, 0, z) for z in np.linspace(-.3, .14, 23)], [(.027 + .003 * (i % 2),) * 2 for i in range(23)], 9), .9, .5, winkel=25); B.teil(rohr([(0, 0, -.35), (0, 0, -.29)], [.045, .036], 10), .62, GOLD); B.teil(rohr([(0, 0, 1.19), (0, 0, 1.24)], [.05, .02], 8), .62, GOLD)
def blatt_(B, a, b, br, biegt, spitz=.16):      # einschneidige Klinge in y/z, Schneide nach -y
    n = 19; P = lambda u, v, d: V(d * (1 - v), biegt * u * u - br * v * (1. if u < 1 - spitz else max(0., (1 - u) / spitz) ** .6), a + (b - a) * u)
    for s in (1, -1): B.teil(platte([[P(u, v, s * .009) for v in (0, .35, .7, 1)] for u in np.linspace(0, 1, n)], .006), .97 if s > 0 else .9, 1., winkel=20)
def hofklinge(B):
    """Schlanke Zierklinge mit langem Griff und Wolkenstichblatt"""
    blatt_(B, .1, 1.02, .05, .07); B.teil(rohr([(0, 0, .07), (0, 0, .1)], [(.045, .07), (.045, .07)], 14), .62, GOLD); [B.teil(kugel((0, y, .085), (.018, .034, .022), 12, 8), .62, GOLD) for y in (-.07, .07)]
    B.teil(rohr([(0, 0, z) for z in np.linspace(-.3, .07, 19)], [(.018 + .003 * (i % 2), .024 + .003 * (i % 2)) for i in range(19)], 9), .95, .5, winkel=25); B.teil(rohr([(0, 0, -.35), (0, 0, -.3)], [.03, .026], 10), .62, GOLD); B.teil(straehne((0, .01, -.34), (.01, .08, -.44), (0, .05, -.62), .022, .01), .62, GOLD)
def zepter(B):
    """Die Klinge des Regenten: so lang wie er, am Stichblatt ein kleines weisses Gesicht"""
    blatt_(B, .22, 1.72, .078, .17, .12); B.teil(platte([[V(s * .012, .17 * u * u - .012, .22 + 1.5 * u) for s in (-1, 1)] for u in np.linspace(.03, .8, 9)], .012), .62, GOLD)
    for i in range(5): w = pi * i / 4; B.teil(kugel((0, cos(w) * .12, .16 + sin(w) * .05), (.03, .05, .035), 14, 10), .62, GOLD)
    B.teil(kugel((.03, 0, .17), (.03, .05, .066), 18, 12), .97, .1); B.teil(kugel((-.03, 0, .17), (.03, .05, .066), 18, 12), .97, .1)
    for s in (1, -1): [B.teil(kugel((s * .057, y, .185), (.008, .012, .005), 8, 6), .03, 0) for y in (-.02, .02)]; B.teil(kugel((s * .058, 0, .145), (.006, .008, .006), 8, 6), .62, GOLD)
    B.teil(rohr([(0, 0, z) for z in np.linspace(-.5, .14, 31)], [(.022 + .003 * (i % 2), .03 + .003 * (i % 2)) for i in range(31)], 9), .1, .5, winkel=25); B.teil(rohr([(0, 0, -.56), (0, 0, -.5)], [.04, .034], 12), .62, GOLD); [B.teil(straehne((0, .01, -.55), (s * .03, .1, -.68), (s * .02, .06, -.95), .024, .01), .62, GOLD) for s in (1, -1)]
def fuchsfeuer(B):
    """Kleine kalte Flamme mit Schweif, fliegt mit der Spitze (+z) voran"""
    B.teil(kugel((0, 0, .1), (.085, .085, .12), 16, 12), .97, GLUT); B.teil(kugel((0, 0, .13), (.045, .045, .06), 12, 8), .99, .0)
    for i in range(6): w = TAU * i / 6; B.teil(straehne((cos(w) * .05, sin(w) * .05, .08), (cos(w + .6) * .09, sin(w + .6) * .09, -.1), (cos(w + 1.3) * .03, sin(w + 1.3) * .03, -.3 - .1 * (i % 2)), .05, .03), .97, GLUT)
# ---------- Raeume
def grund_(B, R, art):
    """Runder Boden, aussen eine rot lackierte Kante und zwei Stufen. art: schach, kies, matten"""
    m = 120; rr = (0, 4., 8., 11.5, 11.55, 11.95, 12., 13.4, 13.45, 34.); zz = (0, 0, 0, 0, .12, .12, -.25, -.25, -.7, -.9); vs = [V(0, 0, 0)] + [V(cos(TAU * i / m) * r, sin(TAU * i / m) * r, z) for r, z in zip(rr[1:], zz[1:]) for i in range(m)]
    k = lambda j, i: 1 + (j - 1) * m + i % m; fl = lambda j: [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for i in range(m)]; t = .9 if art == "kies" else .5
    B.teil((np.array(vs), [(0, k(1, i), k(1, i + 1)) for i in range(m)] + fl(1) + fl(2)), t, .05, kante=.02, winkel=80, wieder=False); B.teil((np.array(vs), fl(3) + fl(4) + fl(5)), .3, ROTLACK, winkel=30, wieder=False); B.teil((np.array(vs), fl(6)), .74, .2, winkel=30, wieder=False); B.teil((np.array(vs), fl(7)), .6, .2, winkel=30, wieder=False); B.teil((np.array(vs), fl(8)), .86, .05, kante=.02, winkel=80, wieder=False)
    if art == "schach":
        s = 1.16; n = int(11.5 / s) + 1
        for i in range(-n, n):
            for j in range(-n, n):
                q = [V(x, y, 0) for x, y in ((i * s, j * s), ((i + 1) * s, j * s), ((i + 1) * s, (j + 1) * s), (i * s, (j + 1) * s))]
                if max(np.linalg.norm(a) for a in q) > 11.45: continue
                g_ = .014; h = .03 + .003 * A.Z.random(); c = sum(q) / 4; R.viel([c + (a - c) * (1 - g_ / s * 2) + UP * h for a in q], (.94 if (i + j) % 2 else .66) + .012 * A.Z.normal(), .1, .02, n=UP)
def anfang_(saat, art="schach"): anfang(saat); B, R, L = A.Bau(), Roh(), Roh(); grund_(B, R, art); return B, R, L
def wandmaske(B, o, M, s=1., art=0, schief=0.):
    """Maske an einer Wand, drei Gesichter, grob genug fuer hundert Stueck"""
    q = lambda v: V(*o) + M @ rot(V(0, 1, 0), schief) @ (V(*v) * s); G = lambda vf, *a, **k: B.teil((np.array([q(v) for v in vf[0]]), vf[1]), *a, **k); G(kugel((0, 0, 0), (.2, .09, .27 if art else .25), 16, 12, lambda v: V(v[0] * (1 - .25 * (v[2] < 0) * abs(v[2]) / .27), v[1], v[2])), (.97, .5, .96)[art], (.1, ROTLACK, .1)[art], winkel=70)
    for x in (-1, 1):
        G(kugel((x * .078, -.083, .03), (.045, .02, (.011, .022, .016)[art]), 10, 6), .03, 0)
        if art == 1: G(rohr([(x * .11, -.02, .2), (x * .17, -.06, .32), (x * .2, -.02, .44)], [.036, .028, .004], 8), .95, .1)
        if art == 2: G(platte([[(x * .05, -.02, .2), (x * .17, -.02, .17)], [(x * .11, -.03, .34), (x * .16, -.03, .33)], [(x * .15, -.02, .45), (x * .155, -.02, .45)]], .02), .96, .1, winkel=30)
        if art == 0: G(kugel((x * .075, -.075, .14), (.03, .01, .013), 8, 6), .2, 0)
    if art == 2: G(kugel((0, -.1, -.06), (.06, .08, .05), 12, 8), .96, .1); G(kugel((0, -.175, -.045), (.018, .012, .012), 8, 6), .04, 0)
    G(kugel((0, -.082, -.13), ((.032, .085, .05)[art], .018, (.018, .03, .008)[art]), 10, 6), .03 if art else .3, 0 if art else ROTLACK)
def rotsaeule(B, p, h=4.4, r=.26, im=True):
    """Rot lackierte Saeule mit schwarzem Fuss und Goldring. im = steht im Spielfeld und laesst sich faellen"""
    def f():
        B.teil(rohr([V(*p) + UP * z for z in (0, .05, .2, .26)], [r * 1.7, r * 1.75, r * 1.5, r * 1.2], 22), .12, .2, winkel=25); B.teil(rohr([V(*p) + UP * z for z in np.linspace(.2, h, 6)], [r * 1.02, r, r, r, r, r * .96], 22), .3, ROTLACK); [B.teil(rohr([V(*p) + UP * (z - .05), V(*p) + UP * (z + .05)], [r * 1.09] * 2, 22), .88, .2) for z in (.5, h * .55)]; zyl(p, r * 1.35)
    if im:
        with ding("holz", V(*p), r * 1.4, h): f()
    else: f()
def goldwand(B, R, p, dreh, n=4, b=1.05, h=1.9):
    """Goldener Wandschirm, darauf Wolken und Kraniche in Weiss"""
    M = rot(UP, dreh); q = lambda x, y, z: V(*p) + M @ V(x, y, z)
    with ding("papier", V(*p), n * b * .42, h):
        for i in range(n):
            s = (-1) ** i; c = -n * b / 2 + b * (i + .5); W = M @ rot(UP, s * .32); o = q(c * .94, 0, 0); k = lambda x, y, z: o + W @ V(x, y, z); B.teil(quader(k(0, 0, h / 2), (b, .05, h), W), .12, .7, winkel=30)
            for y in (-.032, .032): B.teil(quader(k(0, y, h / 2), (b - .1, .012, h - .12), W), .93, .2, winkel=30)
            for z, br in ((.35, .8), (.62, .55), (1.3, .7), (1.55, .45)): [B.teil(kugel(k((j - 1) * br * .28 + .1 * s, -.042, z + .03 * (j % 2)), (br * .26, .012, .09), 12, 8), .74, .15 if z > 1 else .2, winkel=70) for j in range(3)]
        for x in np.linspace(-n * b * .4, n * b * .4, n): zyl(q(x, 0, 0), .34)
def staender(B, p, dreh, art):
    """Maske auf einem Staender, in Augenhoehe"""
    M = rot(UP, dreh)
    with ding("holz", V(*p), .34, 1.35): B.teil(quader(V(*p) + UP * .05, (.5, .5, .1), M), .12, .7, fase=.015); B.teil(rohr([V(*p) + UP * .08, V(*p) + UP * .5, V(*p) + UP * 1.02], [.05, .03, .035], 10), .3, ROTLACK); wandmaske(B, V(*p) + UP * 1.2, M, 1.05, art); zyl(p, .32)
def deckenlampe(B, p, s=1.): lampion(B, p, s)
def podest(B, p, r, h): B.teil(rohr([V(*p), V(*p) + UP * h * .9, V(*p) + UP * h], [r, r, r * .97], 28), .12, .7, winkel=25); B.teil(rohr([V(*p) + UP * h * .45, V(*p) + UP * h * .6], [r * 1.02] * 2, 28), .88, .2)
def vorhang_(B, L, x0, x1, y, h=5.4, n=10, ton=(.24, .16, .9)):      # violetter Vorhang, gerafft
    for i in range(n):
        x = x0 + (x1 - x0) * (i + .5) / n; d = abs(x1 - x0) / n; P = [[V(x + v * d * .62 + .9 * (x1 - x0) / 9 * -max(0, 1 - abs(z - 1.6) / 1.6) * (i / n), y + (i % 2 - .5) * .3 * (1 - abs(v)), z) for v in (-1, -.4, .4, 1)] for z in np.linspace(.02, h, 9)]; B.teil(platte(P, .03), ton[i % 3], .3, winkel=50)
    B.teil(rohr([V(x0, y - .2, 1.6), V((x0 + x1) / 2, y - .34, 1.5), V(x0 + (x1 - x0) * .85, y - .2, 1.6)], [.07] * 3, 8), .88, .2)
def dachkante(B, y, z, br=26):      # Balkenwerk ueber der Rueckwand
    balken_(B, (-br / 2, y, z), (br / 2, y, z), .42, .3); B.teil(quader((0, y - .2, z), (br, .06, .16)), .9, .2)
    for i in range(int(br / 1.3)): B.teil(quader((-br / 2 + .6 + 1.3 * i, y - .15, z - .36), (.3, .5, .28)), .3, ROTLACK, fase=.02)
def baender(L, n=26, r=10.2, z0=3.4, z1=5.6):      # seidene Baender haengen aus dem Gebaelk und wehen
    for i in range(n):
        w = .1 + (pi - .2) * i / (n - 1); z = A.Z.uniform(z0, z1); l = A.Z.uniform(.8, 1.9); b = .045; o = V(cos(w) * r, sin(w) * r, z); q = V(-sin(w), cos(w), 0); m = o - UP * l * .5 - V(0, .05, 0); e = o - UP * l
        L.viel([o - q * b, o + q * b, m + q * b, m - q * b], .3 if i % 2 else .96, ROTLACK if i % 2 else .1, .5, [0, 0, .5, .5], V(0, -1, .2)); L.viel([m - q * b, m + q * b, e + q * b * .6, e - q * b * .6], .3 if i % 2 else .96, ROTLACK if i % 2 else .1, .5, [.5, .5, 1, 1], V(0, -1, .2))
def maskengang():
    """The Hall of Faces: schwarze Waende, und jedes Gesicht daran schaut in die Mitte"""
    B, R, L = anfang_(401); z = A.Z
    for i in range(13):
        w = -.1 + (pi + .2) * i / 12; p = V(cos(w) * 11.9, sin(w) * 11.9, 0); M = rot(UP, w - pi / 2); B.teil(quader(p + UP * 2.6, (3.3, .3, 5.4), M), .11, .35, fase=.02); B.teil(quader(p + M @ V(0, -.17, .5), (3.3, .06, .14), M), .88, .2)
        for r in range(4):
            for k in range(3): o = p + M @ V((k - 1) * .98 + .24 * (r % 2) + z.normal(0, .04), -.2, 1.15 + .98 * r + z.normal(0, .05)); wandmaske(B, o, M, z.uniform(1.05, 1.5), int(z.integers(0, 3)), z.normal(0, .1))
    for i in range(7): w = .0 + pi * i / 6; rotsaeule(B, V(cos(w) * 10.6, sin(w) * 10.6, 0), 5.6, .3, False)
    for x, y in ((-5., 3.1), (5., 3.1), (-5., -3.), (5., -3.)): rotsaeule(B, V(x, y, .03))
    for x, y, a in ((-7.8, .2, 1), (7.8, .1, 2), (-2.4, 6.9, 0), (2.5, 6.8, 1), (-7.2, -5.1, 2), (7.3, -5., 0), (0., -7.3, 0)): staender(B, V(x, y, .03), math.atan2(y, x) - pi / 2, a)
    for x, y in ((-7.3, 4.6), (7.3, 4.6), (-3.4, -6.9), (3.4, -6.9)): andon(B, V(x, y, .03), 1.25)
    for w in np.linspace(.3, pi - .3, 7): deckenlampe(B, V(cos(w) * 9.5, sin(w) * 9.5, 4.3 + .3 * sin(w * 5)), 1.1)
    baender(L); fertig(B, R, L, "maskengang", "maskengang_laub")
def rechen(R, mitten):      # geharkter Kies: Bahnen quer, Ringe um die Inseln
    for i in range(54):
        y = -11.2 + .42 * i; L_ = math.sqrt(max(0, 11.35 ** 2 - y * y)); n = int(L_ / .28); pts = []
        for j in range(-n, n + 1):
            x = j * .28; pts.append(V(x, y + .03 * sin(x * .5), .022) if all(math.hypot(x - a, y - b) > r + 1.1 for a, b, r in mitten) else None)
        for a, b in zip(pts, pts[1:]):
            if a is not None and b is not None: R.viel([a - V(0, .03, 0), b - V(0, .03, 0), b + V(0, .03, 0), a + V(0, .03, 0)], .72, .1, .02, n=UP)
    for a, b, r in mitten:
        for k in range(3):
            q = r + .25 + .3 * k; m = int(q * 16)
            for i in range(m): w, v = TAU * i / m, TAU * (i + 1) / m; R.viel([V(a + cos(w) * q, b + sin(w) * q, .024), V(a + cos(w) * (q + .06), b + sin(w) * (q + .06), .024), V(a + cos(v) * (q + .06), b + sin(v) * (q + .06), .024), V(a + cos(v) * q, b + sin(v) * q, .024)], .7, .1, .02, n=UP)
@A.als("papier", 1, .4, 2.5)
def zeremonienschirm(B, p, ton=.3, art=ROTLACK, h=2.5, r=1.05):
    """Hoher Schirm, der niemanden mehr beschattet"""
    B.teil(rohr([p, p + UP * .18], [.3, .24], 14), .12, .7, winkel=25); B.teil(rohr([p + UP * .1, p + UP * (h + .1)], [.032, .026], 8), .12, .7); n = 16
    for i in range(n): a, b = TAU * i / n, TAU * (i + 1) / n; f = lambda w, u: p + V(cos(w) * r * u, sin(w) * r * u, h - .3 * u * u); B.teil(platte([[f(a, u), f(b, u)] for u in np.linspace(.03, 1, 6)], .02), ton if i % 2 else .95, art if i % 2 else .2, winkel=30); B.teil(quader(f(a, 1) - UP * .11, (.02, .02, .2)), .9, .2)
    B.teil(kugel(p + UP * (h + .08), (.06, .06, .09), 12, 8), .9, .2); zyl(p, .3)
def innenhof():
    """The Inner Court: weisser Kies, rote Galerien, und alle sind schon hineingegangen"""
    B, R, L = anfang_(409, "kies"); I = ((-5.6, 3.4, .8), (5.9, -2.9, .9), (6.1, 4.8, .6)); rechen(R, I)
    for x, y, r in I: A.fels(B, V(x, y, 0), r * .72, .6, 1.); A.fels(B, V(x + r * .7, y - r * .5, 0), r * .36, .7, .9); zyl((x, y), r * .85); [A.gras(R, V(x + cos(w) * r * .8, y + sin(w) * r * .8, 0), 5, .3, .3) for w in np.linspace(0, TAU, 9)]
    for i in range(-3, 4):      # Halle hinten mit Treppe und rotem Gelaender
        rotsaeule(B, V(i * 3.2, 11.2, .1), 4.6, .28, False); 
        if i < 3: B.teil(quader((i * 3.2 + 1.6, 11.7, 2.5), (2.9, .12, 3.9)), .95, .9 if abs(i + .5) > 1 else .3); [B.teil(quader((i * 3.2 + 1.6 + .58 * k, 11.62, 2.5), (.06, .1, 3.9)), .12, .7) for k in (-2, -1, 0, 1, 2)]; [B.teil(quader((i * 3.2 + 1.6, 11.62, z), (2.9, .1, .06)), .12, .7) for z in (.9, 1.7, 2.5, 3.3, 4.1)]
    A.dach(B, V(-11, 12., 0), V(11, 12., 0), 4.7, 3.2, 1.9); dachkante(B, 11., 4.5, 22)
    for s in (1, -1):
        for i in range(4): w = (.1 + .16 * i); p = V(s * cos(w) * 11.3, sin(w) * 11.3 - 3., 0); rotsaeule(B, p, 3.4, .2, False)
        B.teil(platte([[V(s * (11.3 + .9 * u), -3 + 11. * v, 3.4 + .9 * (1 - u)) for u in (-.6, 0, .6, 1.2)] for v in np.linspace(-.1, 1.05, 7)], .09), .26, 0, winkel=40)
    for x, y, t in ((-2.9, 6.9, 0), (2.9, 7., 1), (-8.3, -1.8, 1), (8.4, .9, 0)): zeremonienschirm(B, V(x, y, .0), .3 if t else .2, ROTLACK if t else .3)
    for x, y in ((-3.9, -3.9), (3.3, 2.9)): laterne(B, V(x, y, 0), .82)
    for x, y in ((-7.4, -4.9), (7.2, -5.9), (-8.3, 4.9)): A.feuerkorb(B, L, V(x, y, 0))
    for x, y, a in ((-1.2, -7.4, 0), (1.3, -7.4, 1)): staender(B, V(x, y, 0), 0 if y > 0 else pi, a)
    for i in range(130):      # Bluetenblaetter auf dem Kies
        w, r = A.Z.uniform(0, TAU), 11 * math.sqrt(A.Z.random()); A.blatt(L, V(cos(w) * r, sin(w) * r, .05), A.Z.uniform(0, TAU), .09, .9)
    fertig(B, R, L, "innenhof", "innenhof_laub")
def gewandstaender(B, p, dreh, ton=.3, art=ROTLACK, s=1., futter=.95):
    """Ein Gewand an seiner Stange, die Aermel ausgebreitet, als stuende jemand darin"""
    M = rot(UP, dreh); q = lambda x, y, z: V(*p) + M @ V(x * s, y * s, z * s)
    with ding("papier", V(*p), .62 * s, 1.9 * s):
        for x in (-.85, .85): B.teil(rohr([q(x, 0, 0), q(x, 0, 1.86)], [.035, .03], 8), .12, .7); B.teil(quader(q(x, 0, .04), (.1, .6, .08), M), .12, .7)
        B.teil(rohr([q(-1.02, 0, 1.78), q(1.02, 0, 1.78)], [.032, .032], 8), .12, .7); [B.teil(kugel(q(x, 0, 1.78), (.05, .05, .05), 10, 8), .9, .2) for x in (-1.04, 1.04)]
        f = lambda u, v, y=0.: q(u * (.42 + .2 * max(0, v - .3)), y - .06 - .05 * sin(u * 9) * v, 1.76 - 1.62 * v); B.teil(platte([[f(u, v) for u in np.linspace(-1, 1, 11)] for v in np.linspace(0, 1, 9)], .014), ton, art, winkel=40)
        for x in (1, -1): B.teil(platte([[q(x * (.38 + .5 * u), -.07, 1.75 - .95 * v * (1 - .08 * u)) for v in (0, .5, 1)] for u in (0, .5, 1)], .014), ton, art, winkel=40); B.teil(platte([[q(x * (.4 + .47 * u), -.082, 1.75 - .95 * v * (1 - .08 * u)) for v in (.86, .97)] for u in (0, .5, 1)], .008), futter, .2, winkel=40); B.teil(platte([[f(x * u, v, -.014) for u in (.02, .17)] for v in np.linspace(0, .98, 7)], .008), futter, .2, winkel=40)
        [B.teil(kugel(q(x, -.085, z), (.1 * s, .012, .1 * s), 14, 8), futter, .2) for x, z in ((-.3, 1.), (.28, .72), (-.24, .42), (.62, 1.3), (-.64, 1.32))]; B.teil(quader(q(0, -.09, 1.1), (.86 * s, .03, .15 * s), M), .88, .2)
        [zyl(q(x, 0, 0), .34 * s) for x in (-.55, 0, .55)]
def ankleide():
    """The Dressing Room: Gewaender auf Stangen. Nicht jedes haengt noch"""
    B, R, L = anfang_(419, "schach")
    T = ((.3, ROTLACK), (.16, .3), (.72, .2), (.95, .2), (.26, .3))
    for i in range(10): w = .02 + (pi - .04) * i / 9; t = T[i % 5]; gewandstaender(B, V(cos(w) * 10.5, sin(w) * 10.5, .03), w - pi / 2, t[0], t[1], 1.35, .95 if t[0] < .9 else .3)
    for i in range(12): w = -.05 + (pi + .1) * i / 11; p = V(cos(w) * 12.4, sin(w) * 12.4, 0); M = rot(UP, w - pi / 2); B.teil(quader(p + UP * 2.3, (3.5, .16, 4.8), M), .93, .9 if i % 3 == 1 else .25); [B.teil(quader(p + M @ V(x, -.1, 2.3), (.09, .1, 4.8), M), .14, .7) for x in (-1.7, -.57, .57, 1.7)]; [B.teil(quader(p + M @ V(0, -.1, z), (3.5, .1, .09), M), .14, .7) for z in (.1, 1.6, 3.1, 4.6)]
    for x, y, d, t in ((-4.9, 3., .5, 0), (4.8, 3.3, -.45, 1), (-5.2, -2.7, -.3, 3), (5., -3.1, .35, 4)): gewandstaender(B, V(x, y, .03), d, T[t][0], T[t][1], 1.05, .95 if T[t][0] < .9 else .3)
    for x, y, d in ((-.4, 6.9, .1), (-8.3, -.2, 1.45), (8.2, .2, -1.4)):      # Kleidertruhen und Spiegel
        with ding("holz", V(x, y, 0), .66, .7): M = rot(UP, d); B.teil(quader(V(x, y, .38), (1.3, .72, .66), M), .12, .7, fase=.03); B.teil(quader(V(x, y, .74), (1.38, .8, .08), M), .3, ROTLACK, fase=.02); [B.teil(quader(V(x, y, .4) + M @ V(k, -.37, 0), (.1, .03, .6), M), .9, .2) for k in (-.5, 0, .5)]; zyl((x, y), .6)
    for x, y in ((-2.6, -6.9), (2.8, -6.8)):
        with ding("ton", V(x, y, 0), .4, 1.5): B.teil(quader(V(x, y, .2), (.8, .5, .4)), .12, .7, fase=.02); B.teil(rohr([V(x, y - .04, .95), V(x, y + .04, .95)], [.46, .46], 30), .9, .2, winkel=30); B.teil(rohr([V(x, y + .035, .95), V(x, y + .055, .95)], [.4, .4], 30), .97, .95, winkel=30); zyl((x, y), .42)
    for x, y, a in ((-7.2, 4.9, 2), (7.2, 4.9, 0), (-7.1, -5.2, 1), (7.3, -5.1, 2)): staender(B, V(x, y, .03), math.atan2(y, x) - pi / 2, a)
    for x, y in ((-2.6, 7.4), (2.3, 7.3), (-8.4, 2.5), (8.5, -2.3)): andon(B, V(x, y, .03), 1.2)
    for w in np.linspace(.35, pi - .35, 6): deckenlampe(B, V(cos(w) * 9.2, sin(w) * 9.2, 4.2), 1.)
    baender(L); fertig(B, R, L, "ankleide", "ankleide_laub")
def thronsaal():
    """The Empty Throne: Stufen, Gold, ein Dach fuer niemanden. Zwei Gesichter, so gross wie Tore, schauen zu"""
    B, R, L = anfang_(421)
    for k in range(3): B.teil(quader((0, 12.1 + .5 * k, .25 + .42 * k), (9.6 - 1.4 * k, 3., .5 + .04 * k)), .3 if k % 2 == 0 else .12, ROTLACK if k % 2 == 0 else .7, fase=.03); B.teil(quader((0, 10.62 + .5 * k, .42 + .42 * k), (9.6 - 1.4 * k, .06, .1)), .92, .2)
    o = V(0, 12.9, 1.35); B.teil(quader(o + UP * .35, (2., 1.2, .3)), .12, .7, fase=.03); B.teil(quader(o + V(0, .55, 1.5), (2.3, .2, 2.5)), .9, .2, fase=.03); B.teil(quader(o + V(0, .42, 1.5), (1.7, .08, 1.9)), .3, ROTLACK); [B.teil(quader(o + V(s * .95, -.1, .75), (.18, 1.1, .5)), .9, .2, fase=.03) for s in (1, -1)]; B.teil(kugel(o + V(0, -.05, .56), (.7, .45, .12), 18, 10), .26, .3); wandmaske(B, o + V(0, .3, 1.75), np.eye(3), 2., 0)
    for s in (1, -1): rotsaeule(B, V(s * 2.2, 11.9, 1.2), 4.2, .2, False)
    B.teil(rohr([o + V(0, -.3, 3.9), o + V(0, -.3, 4.5), o + V(0, -.3, 5.3)], [2.9, 1.7, .25], 8), .12, .7, winkel=20); B.teil(rohr([o + V(0, -.3, 3.8), o + V(0, -.3, 3.95)], [3., 3.], 8), .9, .2, winkel=20); [B.teil(platte([[o + V(-2.2 + .55 * i + v * .27, -2.4, 3.8 - u * (.55 - .2 * v * v)) for v in (-1, 0, 1)] for u in (0, .5, 1)], .03), .3 if i % 2 else .95, ROTLACK if i % 2 else .2) for i in range(9)]
    for s in (1, -1):
        M = rot(UP, -s * .42); wandmaske(B, V(s * 7.6, 11.8, 3.3), M, 7.4, 1 if s > 0 else 0); B.teil(quader(V(s * 8., 12.9, 2.9), (7., .3, 6.6), M), .11, .35)
        vorhang_(B, L, s * 5.1, s * 3., 11.2, 6.4, 8); vorhang_(B, L, s * 13., s * 10.4, 9.2, 6.4, 8)
        for i in range(4): w = .12 + .3 * i; rotsaeule(B, V(s * cos(w) * 11., sin(w) * 11. - .6, 0), 6., .32, False)
        for x, y in ((6.6, 3.4), (6.9, -3.)): podest(B, V(s * x, y, .03), .42, .5); B.teil(rohr([V(s * x, y, .5), V(s * x, y, .7), V(s * x, y, .95)], [.12, .3, .36], 16), .9, .2, winkel=30); B.teil(kugel(V(s * x, y, .98), (.28, .28, .12), 16, 10), .97, .95); licht(V(s * x, y, 0), 1.2, 1.); zyl((s * x, y), .5)
        goldwand(B, R, V(s * 8.7, .3, .03), -s * 1.35, 3)
        for x, y, a in ((4.2, 7.5, 2), (4.6, -6.8, 0)): staender(B, V(s * x, y, .03), math.atan2(y, s * x) - pi / 2, a if s > 0 else (a + 1) % 3)
    dachkante(B, 10.9, 6.3, 25)
    for w in np.linspace(.3, pi - .3, 7): deckenlampe(B, V(cos(w) * 9.4, sin(w) * 9.2, 4.9 + .3 * sin(w * 5)), 1.2)
    baender(L); fertig(B, R, L, "thronsaal", "thronsaal_laub")
def alles3():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; F = {}
    def figur(name, b, koepfe, sch, hue):
        def f():
            anfang(73); J = gelenke(sch, hue); B = Bau(KN); b(B, J); B.schreib("samurai_" + name, ex(J))
            for n, k in koepfe.items(): B = Bau(KN); k(B, J); B.schreib("kopf_" + n, ex(J))
        F[name] = f
    figur("hoefling", hoefling, {"hof_oni": hofkopf("oni"), "hof_noh": hofkopf("noh"), "hof_fuchs": hofkopf("fuchs"), "hof_leer": leerkopf}, .18, .1); figur("regent", regent, {"regent": regentenkopf("noh"), "regent2": regentenkopf("oni"), "regent3": regentenkopf("fuchs"), "regent4": regentenkopf("")}, .2, .105)
    for w in (keule, hofklinge, zepter, fuchsfeuer):
        def f(w=w): anfang(5); B = Bau(); w(B); B.schreib(w.__name__)
        F[w.__name__] = f
    for a in ("oni", "noh", "fuchs"):
        def f(a=a): anfang(5); B = Bau(); larve(Frei(B), a); schnueren(Frei(B)); B.schreib("maske_" + a)
        F["maske_" + a] = f
    def st_sockel(): anfang(77); B, R, L = Bau(), Roh(), Roh(); sockel_(Lage(B, R, L, (0, 0, 0))); R.in_bau(B); B.schreib("st_sockel")
    F["st_sockel"] = st_sockel
    def st_bilder():
        """Auflage fuer den Bildertisch: 26 leere Felder, Atelier.bildplatz legt die Bilder darauf"""
        anfang(78); B, R, L = Bau(), Roh(), Roh(); G = Lage(B, R, L, (0, 0, 0)); G.teil(quader(V(0, 0, .67), (9.62, 1.66, .07)), .2, .35, fase=.015)
        for i in range(26): x, y = -4.32 + .72 * (i % 13), .38 - .76 * (i // 13); R.viel([V(x - .345, y - .205, .708), V(x + .345, y - .205, .708), V(x + .345, y + .205, .708), V(x - .345, y + .205, .708)], .9, .3, .4, None, UP)
        R.in_bau(B); B.schreib("st_bilder")
    F["st_bilder"] = st_bilder
    return F | {f.__name__: f for f in (maskengang, innenhof, ankleide, thronsaal)}
if __name__ == "__main__":
    N_ = alles3(); [N_[w]() for w in (WAHL or N_)]
