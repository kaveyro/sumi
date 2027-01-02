# Siebtes Gebiet: The Ink Sea. Niedriger Meeresgrund, darueber Planken, auf denen man trocken steht. Figuren: Harpunier, Taucher, The Ferryman. Dazu Harpune, Anker, Ruder, Geisterboot und die grosse Welle.
# blender -b --factory-startup -P werkzeug/meer.py -- [harpunier taucher faehrmann harpune anker ruder geisterboot woge kai flotte wrack faehre]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
MEIN__ = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]
import hof
from hof import *
from krieger import schaft, tang, pocken, lumpen, korb
WAHL = MEIN__; GRUND = -.22; HOCH = []
# ---------- Kleidung
def strohhut(H, r=.3, h=.15, z=.1, ton=.8, ring_=.62, n=44):
    """Breiter flacher Kegel aus Stroh, von oben gut zu erkennen"""
    H.teil(dreher([(r, z - .03), (r * .98, z - .012), (r * .6, z + h * .42), (r * .25, z + h * .82), (.02, z + h), (.004, z + h + .012), (.004, z + h - .02), (r * .6, z + h * .36), (r * .95, z - .034)], n, lambda w, q: 1 + .016 * (int(w / TAU * n + .5) % 2)), ton, .1, .45, 26)
    for t in (.3, .55, .8, .985): q = r * t; H.teil(rohr([(cos(w) * q, sin(w) * q, z + h * (1 - t) * 1.0 - .008 * t + .006) for w in np.linspace(0, TAU, 49)], [.0075 if t < .98 else .013] * 49, 5), ton * .45 if t < .98 else ring_, 0 if t < .98 else GOLD, .6)
    for i in range(22): w = TAU * (i + .3 * (i % 3)) / 22; l = .03 + .025 * (i % 3); H.teil(straehne((cos(w) * r * .97, sin(w) * r * .97, z - .01), (cos(w) * (r + l * .6), sin(w) * (r + l * .6), z - .03), (cos(w) * (r + l), sin(w) * (r + l), z - .07), .012, .006, (-sin(w), cos(w), 0)), ton * .9, 0, .6)
def taurolle(B, m, r, K, n=5, kipp=.5):
    M = rot(V(0, 1, 0), kipp)
    for j in range(n): R_ = r - .006 * (j % 2); B.teil(rohr([V(*m) + M @ V(cos(w) * R_ * .62, (j - n / 2) * .028, sin(w) * R_) for w in np.linspace(0, TAU, 33)], [.016] * 33, 6), (.86, .7)[j % 2], .6, 0, K, winkel=60)
def korken(B, pts, K, r=.042, ton=.9):
    for i, q in enumerate(pts): B.teil(kugel(q, (r, r, r * 1.2), 12, 9), ton if i % 2 else .3, .1 if i % 2 else .15, 0, K)
def harpunier(B, J):
    dk = .2; beine(B, J, 1.1, dk, 7, .36, .14)
    for n, s in SEITEN: k, f = J["schien" + n], J["fuss" + n]; fuss(B, J, n, s, .86, .3); wickel(B, k, f, .3, 1., .068, .042, .92, GR["bein" + n], fest("schien" + n), 7)
    W = rumpf(B, J, .84, 1.12, 0); kragen(B, W, dk, .034, .5, .62)
    for z0, l, m, r0 in ((1.44, .36, 24, .15), (1.5, .24, 20, .11)):      # kurzer Strohkragen ueber den Schultern
        for i in range(m): w = -pi / 2 + (i / (m - 1) * 2 - 1) * 2.7; ri = V(cos(w), sin(w) * .8, 0); p = V(0, 0, z0) + ri * r0; q = p + ri * (.12 + .34 * l) - UP * l * (1 - .12 * (i % 3)); B.teil(straehne(p, (p + q) / 2 + ri * .07 + UP * .03, q, .03, .012, np.cross(ri, UP), 7, .5, .6), (.76, .92, .62)[i % 3], 0, 0, fest("brust"), kante=.1 + .06 * (i % 3), winkel=24)
    for wo, d, br, z1 in (("V", -.4, .84, .5), ("V", .4, .84, .5), ("R", 0, .9, .46), ("L", 0, .9, .46), ("H", 0, 1.3, .42)): bahn(B, dk + .05, wo, d, .155, .3, 1.02, z1, br, .0, .03, saum=.92, welle=.016)
    bandring(B, 1.04, (.16, .132), .12, .9, W); seil(B, 1.08, (.17, .142), .02, .55, W)
    taurolle(B, (.02, -.06, 1.2), .36, fest("brust"), 5, .62); korken(B, [V(cos(w) * .19, sin(w) * .16, .98) for w in np.linspace(.3, TAU + .3, 12)[:-1]], fest("becken"))
    for n, s in SEITEN:
        aermel(B, J, n, s, .84, (.046, .06, .062, .056, .05, .044, .032), 1., 0, 0); faust(B, J, n, s, .84, .84); e, h = J["unter" + n], J["hand" + n]; wickel(B, e, h, .25, .92, .058, .038, .25, GR["arm" + n], fest("unter" + n), 6)
def harpunierkopf(B, J):
    H, _ = schaedel(B, J, .84, .4); F = maske(H, .84, lambda w, z: .03 * g(w, 0, .16) * g(z, -.035, .03) + .016 * g(abs(w), .45, .2) * g(z, .04, .016)); augen(H, F, .03, GLUT, .004, .03, .016, .018, .078); haarkappe(H, .1); strohhut(H, .34, .16, .075)
    G = Gross(H, 1.12, (0, .004, 0)); G.teil(platte([[F(x, z) + V(0, .012, 0) for x in np.linspace(-.085, .085, 9)] for z in (-.03, -.07, -.115)], .01), .3, ROTLACK, .5)      # Tuch vor dem Mund
    for s in (1, -1): H.teil(rohr([(s * .1, .03, .1), (s * .085, .06, -.04), (s * .02, .085, -.14)], [.008] * 3, 6), .9, 0, .5)
def taucher(B, J):
    beine(B, J, .84, .9, 6, .3, .1, .9)
    for n, s in SEITEN: k, f = J["schien" + n], J["fuss" + n]; fuss(B, J, n, s, .86, .86); wickel(B, k, f, .1, .5, .07, .056, .92, GR["bein" + n], fest("schien" + n), 4)
    W = rumpf(B, J, .96, .96, .1); kragen(B, W, .3, .024, .5, None)
    for wo, d, br, z1 in (("V", -.4, .8, .62), ("V", .4, .8, .62), ("R", 0, .9, .6), ("L", 0, .9, .6), ("H", 0, 1.3, .58)): bahn(B, .94, wo, d, .15, .27, 1.02, z1, br, .05, .04, saum=.25, welle=.014)
    seil(B, 1.03, (.158, .13), .026, .82, W); B.teil(rohr([(-.17, .02, 1.0), (-.24, .05, .86), (-.25, .1, .68)], [.014] * 3, 7), .8, .6, 0, fest("becken"))
    N = dreher([(.1, .0), (.13, .05), (.115, .16), (.06, .2)], 18); B.teil((N[0] @ rot(V(1, 0, 0), .3).T + V(-.25, .1, .5), N[1]), .55, .6, 0, fest("schossL"), winkel=40)      # Netzbeutel mit Muscheln
    for i in range(5): w = TAU * i / 5; B.teil(kugel((-.25 + cos(w) * .06, .1 + sin(w) * .06, .69), (.045, .045, .03), 10, 7), .97, .1, 0, fest("schossL"))
    for n, s in SEITEN: aermel(B, J, n, s, .96, (.042, .058, .066, .07, .05, .04, .03), .42, .05, .1); aermel(B, J, n, s, .84, (.038, .046, .044, .04, .037, .034, .027), 1., 0, 0); faust(B, J, n, s, .84, .84)
    tang(B, (.12, .1, 1.44), .3, 0, fest("brust"), 3, .02); tang(B, (-.1, -.13, 1.44), .44, 0, fest("brust"), 4, .022, (0, -1, 0))
def taucherkopf(B, J):
    """Weisses Kopftuch, grosse runde Glaeser wie Laternenaugen, nasses Haar"""
    H, _ = schaedel(B, J, .84, .4); F = maske(H, .84); H.teil(kugel((0, -.012, .03), (.104, .12, .126), 28, 20), .97, .1, .6, 60)
    for x in np.linspace(-.09, .09, 7): H.teil(kugel((x, .1 - abs(x) * .35, .085), (.016, .012, .012), 8, 6), .3, ROTLACK, .6)
    H.teil(rohr([V(cos(w) * .107, sin(w) * .122 + .0, .03) for w in np.linspace(0, TAU, 33)], [(.02, .012)] * 33, 6, seite=(0, 0, 1)), .12, .3, .6)
    for s in (1, -1):
        m = V(s * .05, .118, .008); H.teil(rohr([m + V(0, -.014, 0), m + V(0, .022, 0)], [.05, .046], 20), .12, .5, .7, winkel=30); H.teil(rohr([m + V(0, .018, 0), m + V(0, .03, 0)], [.037, .034], 20), .97, GLUT, .9, winkel=30)
    H.teil(kugel((0, .124, -.07), (.03, .016, .02), 10, 7), .15, 0, .5)
    for a, l, b in ((180, .62, .05), (158, .52, .045), (-158, .54, .045), (130, .4, .04), (-130, .42, .04)): d = V(sin(rad(a)), cos(rad(a)), 0); H.teil(straehne(d * .09 + UP * .0, d * .2 - UP * l * .45, d * .17 - UP * l, b, .016, np.cross(d, UP)), .06, .7, .6)
# ---------- The Ferryman: ein Mantel wie eine Brandung, an Schnueren die Muenzen aller, die er uebergesetzt hat. Unter dem Hut sitzt kein Kopf, sondern eine Laterne
def muenzschnur(B, a, l, n, K, aus=(0, 1, 0)):
    a = V(*a); o = V(*aus); P = [a + o * .05 * sin(pi * t) - UP * l * t for t in np.linspace(0, 1, n + 1)]; B.teil(rohr(P, [.007] * (n + 1), 5), .3, ROTLACK, 0, K)
    for i, q in enumerate(P[1:]): M = rot(UP, .5 * sin(i * 2.1)); B.teil(rohr([q + M @ (o * -.008), q + M @ (o * .008)], [.042, .042], 16), .62, GOLD, 0, K, winkel=30); B.teil(quader(q + M @ (o * .01), (.018, .018, .018), M), .05, 0, 0, K)
def faehrmann(B, J):
    dk = .1; beine(B, J, 1.3, dk, 8, .3, .16); K = fest("brust")
    for n, s in SEITEN: k, f = J["schien" + n], J["fuss" + n]; fuss(B, J, n, s, .6, .3); wickel(B, k, f, .2, 1., .08, .05, .5, GR["bein" + n], fest("schien" + n), 8)
    W = rumpf(B, J, .12, 1.14, .3); kragen(B, W, .95, .04, .5, .62); kragen(B, W, .3, .024, .4)
    for j, (z0, l, m, r0, t) in enumerate(((1.3, .92, 30, .2, .1), (1.4, .66, 28, .2, .24), (1.49, .4, 24, .13, .5))):      # drei Lagen, jede endet in Schaum
        for i in range(m):
            w = -pi / 2 + (i / (m - 1) * 2 - 1) * (2.75 - .1 * j); ri = V(cos(w), sin(w) * .82, 0); qu = np.cross(ri, UP); hint = max(0., -sin(w)); L_ = l * (1 - .08 * (i % 3)) * (1 + .12 * hint); f = lambda u, v: V(0, 0, z0) + ri * (r0 + (.1 + .36 * l) * u ** .8 + .2 * hint * u * u) - UP * L_ * u + qu * v * (.03 + .03 * u)
            B.teil(platte([[f(u, v) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 9)], .012), t + .04 * (i % 2), .3, 0, K, kante=.15 * j, winkel=30)
            e = f(1, 0); B.teil(straehne(f(.9, 0), e + ri * .07 - UP * .02, e + ri * .07 + UP * .07 + qu * .03, .05, .02, qu, 8), .97, .1, 0, K)      # Schaumkralle
            if i % 2 == 0: B.teil(kugel(e + ri * .1 + UP * .05 + qu * .05, (.018,) * 3, 8, 6), .97, .1, 0, K)
    for wo, d, br, z1, t in (("V", -.42, .84, .26, .14), ("V", .42, .84, .26, .14), ("R", 0, .9, .24, .14), ("L", 0, .9, .24, .14), ("H", -.4, .9, .16, .14), ("H", .4, .9, .16, .14), ("V", 0, .5, .4, .95)): bahn(B, t, wo, d, .17, .36, 1.04, z1, br, .03, .05, saum=.62, welle=.02)
    bandring(B, 1.05, (.175, .145), .14, .95, W); seil(B, 1.05, (.19, .16), .028, .6, W)
    for x, l, n_ in ((-.13, .5, 7), (-.06, .66, 9), (.07, .58, 8), (.14, .46, 6)): muenzschnur(B, (x, .17, 1.02), l, n_, fest("schossV"))
    for s in (1, -1): muenzschnur(B, (s * .1, .17, 1.44), .34, 5, K)
    for n, s in SEITEN:
        aermel(B, J, n, s, .12, (.06, .1, .11, .12, .13, .12, .1), .9, .08, .3); aermel(B, J, n, s, .7, (.04, .05, .05, .046, .044, .04, .032), 1., 0, 0); faust(B, J, n, s, .7, .3); h = J["hand" + n]; e = J["unter" + n]; d = (h - e) / np.linalg.norm(h - e); q = e * .1 + h * .9; B.teil(rohr([q - d * .03, q + d * .01], [(.115, .12)] * 2, 22), .97, .1, GR["arm" + n], fest("unter" + n), winkel=30)
    pocken(B, (.2, .0, 1.5), (.7, 0, .7), 8, 0, K, .05, .018); pocken(B, (-.22, -.05, 1.48), (-.7, 0, .7), 8, 0, K, .05, .018); tang(B, (.16, -.14, 1.4), .6, 0, K, 4, .026, (0, -1, 0)); tang(B, (-.18, .1, 1.42), .5, 0, K, 4, .026)
def laternenkopf(hut):
    """Statt eines Kopfes haengt da eine Papierlaterne. Mit Hut sieht man nur ihren Schein"""
    def f(B, J):
        H, _ = schaedel(B, J, .05, .8); r = lambda z: .135 * math.sqrt(max(.05, 1 - (z / .19) ** 2)) + .012
        zz = np.linspace(-.16, .16, 25); H.teil(rohr([(0, .01, z) for z in zz], [(r(z) + .005 * (i % 2), r(z) + .005 * (i % 2)) for i, z in enumerate(zz)], 30), .97, GLUT if not hut else .95, .5, 50)
        for z in (-.165, .165): H.teil(rohr([(0, .01, z - .02), (0, .01, z + .02)], [.075, .075], 22), .08, .7, .8, winkel=30)
        F = lambda x, z: V(x, .012 + math.sqrt(max(.0005, (r(z) + .008) ** 2 - x * x)), z)      # darauf gemalt ein Gesicht, nicht gut getroffen
        for s in (1, -1): strich(H, F, (s * .03, .03), (s * .085, .05), .016, .03, .8, .006, n=13); strich(H, F, (s * .025, .075), (s * .09, .098), .01, .03, .8, .004, "keil")
        strich(H, F, (0, .02), (.008, -.03), .007, .03, .8, 0., "keil"); strich(H, F, (-.05, -.075), (.055, -.066), .012, .3 if not hut else .03, .8, -.01, n=15)
        if hut: strohhut(H, .46, .2, .13, .34, .62, 56); [H.teil(kugel((cos(w) * .44, sin(w) * .44, .07), (.022, .022, .03), 10, 7), .62, GOLD, .7) for w in np.linspace(0, TAU, 13)[:-1]]
        else:
            for a, b in (((.06, .13), (.1, .02)), ((-.1, -.02), (-.06, -.13)), ((.1, .02), (.06, -.05))): strich(H, F, a, b, .011, .05, .9, .006, "keil", ab=.004)      # eingerissenes Papier
            H.teil(rohr([(0, .01, .18), (0, .0, .27), (0, .05, .33), (0, .1, .3)], [.01, .01, .01, .008], 7), .62, GOLD, .8)
            for i in range(9): w = TAU * i / 9; H.teil(straehne((cos(w) * .05, .01 + sin(w) * .05, .17), (cos(w) * .16, .01 + sin(w) * .16, .24 + .03 * (i % 2)), (cos(w) * .2, .01 + sin(w) * .2, .1), .02, .007, (-sin(w), cos(w), 0)), .06, .7, .7)
    return f
# ---------- Waffen und Dinge
def harpune(B):
    schaft(B, -.62, 1.1, .02); B.teil(rohr([(0, 0, 1.06), (0, 0, 1.2)], [.032, .024], 12), .62, GOLD)
    B.teil(platte([[V(0, y * b, z) for y in (-1, 0, 1)] for z, b in ((1.16, .02), (1.24, .055), (1.36, .035), (1.56, .002))], .022), .97, 1., winkel=20)
    for s in (1, -1): B.teil(straehne((0, s * .045, 1.27), (0, s * .1, 1.2), (0, s * .12, 1.08), .022, .014), .97, 1.)
    for i in range(6): B.teil(rohr([V(cos(w) * .03, sin(w) * .03, .5 + .035 * i + .005 * w) for w in np.linspace(0, TAU, 17)], [.01] * 17, 5), .9, .6)
    B.teil(rohr([(0, -.02, -.6), (0, -.12, -.72), (.03, -.1, -.95), (.0, -.02, -1.1)], [.014, .013, .012, .01], 7), .85, .6)
def anker(B):
    """Ein Bootsanker an einer Stange, vier Arme, dicke Kette"""
    schaft(B, -.7, .9, .028); B.teil(rohr([(0, 0, .82), (0, 0, 1.0), (0, 0, 1.28)], [.05, .05, .066], 12), .14, .5, winkel=25)
    for i in range(4):
        w = TAU * i / 4 + pi / 4; d = V(cos(w), sin(w), 0); P = [V(0, 0, 1.26), d * .16 + UP * 1.3, d * .32 + UP * 1.18, d * .38 + UP * .98]; B.teil(rohr(P, [.06, .05, .04, .02], 10), .14, .5, winkel=30); q = np.cross(d, UP); e = P[-1]; B.teil(platte([[e - UP * .02 + q * v * .02 for v in (-1, 1)], [e + UP * .1 + q * v * .075 - d * .02 for v in (-1, 1)], [e + UP * .18 + q * v * .01 for v in (-1, 1)]], .025), .5, .5, winkel=20)
    for i in range(7): z = .1 + .1 * i; M = rot(UP, i * pi / 2); B.teil(rohr([V(0, 0, z) + M @ V(cos(w) * .05, .034, sin(w) * .065) for w in np.linspace(0, TAU, 13)], [.014] * 13, 6), .6, .5)
    tang(B, V(.1, .1, 1.2), .4, 0, None, 4, .024); pocken(B, V(0, -.06, 1.1), (0, -1, .2), 8, 0, None, .06, .02)
def ruder(B):
    """Das Ruder des Faehrmanns: laenger als er, das Blatt beschlagen und ausgefranst"""
    schaft(B, -.95, 1.05, .03); n = 15
    for s in (1, -1): B.teil(platte([[V(s * (.03 * (1 - u) + .012), y * (.05 + .13 * min(1, u * 2.6) * (1 - .12 * u)) + .01 * sin(u * 9), 1. + .92 * u) for y in (-1, -.35, .35, 1)] for u in np.linspace(0, 1, n)], .02), .34 if s > 0 else .28, .35, winkel=25)
    B.teil(rohr([V(0, sin(w) * .165, 1.42 + .5 * max(0, cos(w)) + .0) if abs(w) < pi / 2 else V(0, sin(w) * .165, 1.42) for w in np.linspace(-pi / 2, pi / 2, 17)], [(.05, .022)] * 17, 8), .62, GOLD); [B.teil(quader((0, 0, z), (.085, .34, .04)), .62, GOLD, fase=.008) for z in (1.3, 1.5)]
    for i in range(8): B.teil(rohr([V(cos(w) * .042, sin(w) * .042, .9 + .03 * i) for w in np.linspace(0, TAU, 15)], [.012] * 15, 5), (.9, .7)[i % 2], .6)
    B.teil(rohr([(0, 0, -1.0), (0, 0, -.93)], [.05, .04], 12), .62, GOLD); B.teil(rohr([(0, 0, z) for z in np.linspace(-.4, .45, 41)], [(.035 + .004 * (i % 2),) * 2 for i in range(41)], 9), .2, .5, winkel=25); tang(B, V(.03, .1, 1.3), .5, 0, None, 4, .024); tang(B, V(-.03, -.1, 1.15), .4, 0, None, 3, .024)
def geisterboot(B):
    R, L = Roh(), Roh(); boot(B, R, L, V(0, 0, .12), 4.6, .74, 0, 0, 0, .12, False, False); R.in_bau(B); q = V(2.66, 0, 1.2)
    B.teil(rohr([(2.4, 0, .9), (2.5, 0, 1.5), (2.75, 0, 1.62)], [.03, .026, .018], 8), .1, .35); B.teil(rohr([V(2.75, 0, z) for z in np.linspace(1.16, 1.56, 15)], [(.13 * math.sqrt(max(.08, 1 - ((z - 1.36) / .21) ** 2)) + .01 + .006 * (i % 2),) * 2 for i, z in enumerate(np.linspace(1.16, 1.56, 15))], 20), .97, GLUT)
    for z in (1.15, 1.57): B.teil(rohr([(2.75, 0, z - .015), (2.75, 0, z + .015)], [.07, .07], 16), .08, .7)
    for s in (1, -1):      # Bugwelle
        for i in range(9): u = i / 8; p = V(2.3 - 2.9 * u, s * (.3 + .55 * u ** .6), .0); B.teil(straehne(p, p + V(-.25, s * (.2 + .1 * u), .42 - .2 * u), p + V(-.5, s * (.42 + .12 * u), .1), .16, .05, (1, 0, 0), 8), .97 if i % 2 == 0 else .8, .1)
def woge(B):
    """Die grosse Welle: ein Kamm, der sich nach +y ueberschlaegt, mit Schaumfingern. 24 breit, Fuss bei y = 0"""
    A.Z = np.random.default_rng(5); X = np.linspace(-12, 12, 73); H_ = lambda x: 1.5 + .22 * sin(x * .9) + .12 * sin(x * 2.3 + 1); Y_ = lambda x: .35 * sin(x * .5) + .12 * sin(x * 1.7)
    prof = [(-1.9, 0.), (-1.3, .18), (-.8, .5), (-.45, .86), (-.1, 1.), (.28, .98), (.5, .84), (.4, .78), (.14, .8), (-.1, .62), (-.16, .3), (.1, .02)]
    B.teil(platte([[V(x, Y_(x) + y, z * H_(x)) for x in X] for y, z in prof], .03), .5, .55, winkel=60)
    for j, (y0, z0, y1, z1) in enumerate(((-1.5, .1, -.5, .8), (-.14, .25, -.08, .62))):      # helle Streifen im Wasser
        for i in range(44): x = -11.8 + 23.6 * i / 43 + .1 * A.Z.normal(); h = H_(x); B.teil(straehne((x, Y_(x) + y0, z0 * h + .03), (x + .05, Y_(x) + (y0 + y1) / 2 + (.06 if j else -.04), (z0 + z1) / 2 * h + .06), (x + .1, Y_(x) + y1 + (.05 if j else 0), z1 * h + .04), .05, .016, (1, 0, 0), 8), .97, .1)
    for i in range(96):      # Finger aus Schaum
        x = -11.9 + 23.8 * i / 95 + .06 * A.Z.normal(); h = H_(x); k = A.Z.uniform(.7, 1.3); p = V(x, Y_(x) + .3, .95 * h); B.teil(straehne(p, p + V(.05 * A.Z.normal(), .34 * k, .12), p + V(.1 * A.Z.normal(), .44 * k, -.3 * k), .085 * k, .05, (1, 0, 0), 9), .97, .1)
        if i % 2 == 0: B.teil(kugel(p + V(0, .46 * k, -.38 * k), (.05 * k,) * 3, 8, 6), .97, .1); 
        if i % 3 == 0: B.teil(kugel(p + V(.1, .1 + .5 * A.Z.random(), .2 + .35 * A.Z.random()), (.04,) * 3, 8, 6), .97, .1)
    for i in range(60): x = -11.9 + 23.8 * i / 59; B.teil(kugel((x, Y_(x) + .12 + .1 * sin(i * 2.2), .06), (.24, .16, .11), 10, 7), .97, .1)
# ---------- Raeume. HOCH: [x, z, halbe Laenge, halbe Breite, Drehung, rund], im Spiel Meer.hoehe()
def nach(p, h):      # Abstand zur Planke h, negativ darauf
    x, y = p[0] - h[0], p[1] + h[1]; c, s = cos(h[4]), sin(h[4]); u, v = x * c + y * s, -x * s + y * c
    return math.hypot(u, v) - h[2] if h[5] else math.hypot(max(0, abs(u) - h[2]), max(0, abs(v) - h[3])) + min(0, max(abs(u) - h[2], abs(v) - h[3]))
def meeresgrund(saat):
    anfang(saat); HOCH.clear(); B, R, L = A.Bau(), Roh(), Roh()
    h = lambda x, y: GRUND - 1.5 * float(glatt(11.2, 16., math.hypot(x, y))) + .014 * sin(x * 2.3 + sin(y * 1.7)) * sin(y * 2.1) - .05 * float(glatt(.55, 1.1, A.flecken(x * .8, y * .8, saat)))
    A.grund(B, h, .84)
    for i in range(210):      # Muscheln, Kiesel, Tang auf dem Grund
        x, y = A.ring(1., 12.); z = h(x, y)
        if i % 3 == 0: B.teil(kugel((x, y, z + .02), (.07, .05, .035), 9, 6), .97, .1, kante=.3)
        else: A.kiesel(B, V(x, y, z + .01), A.Z.uniform(.05, .13), A.Z.uniform(.4, .8))
    for i in range(26): x, y = A.ring(3., 12.); tang(B, V(x, y, GRUND + .1), .3, 0, None, 3, .03, (cos(i), sin(i), -.2))
    for i in range(9): w = A.Z.uniform(0, TAU); r = A.Z.uniform(11., 14.); A.schilf(L, V(cos(w) * r, sin(w) * r, GRUND - .3), 16, .8 if sin(w) > 0 else .5, .7)
    return B, R, L
def planken(B, R, x, y, a, b, dreh=0., ton=(.6, .92), quer=True, pf=True):
    """Trockene Plattform, Oberkante auf 0"""
    M = rot(UP, dreh); q = lambda u, v, z=0.: V(x, y, z) + M @ V(u, v, 0); HOCH.append([x, -y, a, b, dreh, 0]); u = -a if quer else -b; E = a if quer else b; F_ = b if quer else a
    while u < E:
        w = min(A.Z.uniform(.26, .36), E - u); l = F_ * 2 + A.Z.uniform(-.06, .12); m = q(u + w / 2, 0, -.032 + A.Z.normal(0, .004)) if quer else q(0, u + w / 2, -.032 + A.Z.normal(0, .004)); A.brett(R, m, (l, w - .022, .07), A.Z.uniform(*ton), M @ rot(UP, (pi / 2 if quer else 0) + A.Z.normal(0, .006)), .1, .013); u += w
        if w < .1: break
    for s in (1, -1): B.teil(quader(q(0, s * (b - .2), -.16), (a * 2, .16, .18), M), .2, .35); B.teil(quader(q(s * (a - .2), 0, -.16), (.16, b * 2, .18), M), .2, .35)
    if pf: [A.pfosten(B, q(s * (a - .1), t * (b - .1), -1.2), q(s * (a - .1), t * (b - .1), .1), .1, .24) for s in (1, -1) for t in (1, -1)]
def rundsteg(B, R, x, y, r):
    HOCH.append([x, -y, r, r, 0., 1]); k = -r
    while k < r - .05:
        w = min(.31, r - k); l = 2 * math.sqrt(max(.04, r * r - max(abs(k), abs(k + w)) ** 2 * .96)); A.brett(R, V(x + k + w / 2, y, -.032 + A.Z.normal(0, .003)), (l, w - .022, .07), A.Z.uniform(.6, .92), rot(UP, pi / 2), .1, .013); k += w
    B.teil(rohr([V(x + cos(w) * r * .98, y + sin(w) * r * .98, -.05) for w in np.linspace(0, TAU, 41)], [(.07, .09)] * 41, 8, seite=(0, 0, 1)), .3, ROTLACK)
    for i in range(6): w = TAU * i / 6; A.pfosten(B, V(x + cos(w) * r * .9, y + sin(w) * r * .9, -1.3), V(x + cos(w) * r * .9, y + sin(w) * r * .9, -.1), .12, .24)
def flutnetz(name):
    """Die Wasserflaeche, die steigt und faellt: eigene Datei, Hoehe 0. Schaum liegt um alles, was heraussteht"""
    B = A.Bau(); nu, ringe, r0 = 176, 78, 34.; K = np.array([k for k in A.KREIS if math.hypot(k[0], k[1]) < 20] + [[99, 99, .1]]); P = [(0., 0.)] + [(cos(TAU * i / nu) * r, sin(TAU * i / nu) * r) for r in (r0 * (j / ringe) ** 1.4 for j in range(1, ringe + 1)) for i in range(nu)]
    def ab(x, y): return float(np.clip(min([float(np.min(np.hypot(K[:, 0] - x, K[:, 1] - y) - K[:, 2]))] + [nach((x, y), h) for h in HOCH]), 0, 1))
    col = [(float(np.clip(.62 - .5 * glatt(10.5, 15., math.hypot(x, y)) + .14 * A.flecken(x * .7, y * .7, 3.), 0, 1)), A.WASSER, .05, ab(x, y)) for x, y in P]; k = lambda j, i: 1 + (j - 1) * nu + i % nu; D = [(0, k(1, i), k(1, i + 1)) for i in range(nu)]
    for j in range(1, ringe):
        for i in range(nu): D += [(k(j, i), k(j + 1, i), k(j + 1, i + 1)), (k(j, i), k(j + 1, i + 1), k(j, i + 1))]
    M = len(P); B.L["pos"].append(np.array([(x, 0., -y) for x, y in P])); B.L["nrm"].append(np.tile([0., 1., 0.], (M, 1))); B.L["col"].append(np.array(col)); B.L["bone"].append(np.zeros((M, 4), int)); B.L["gew"].append(np.zeros((M, 4))); B.L["teil"].append(np.full(M, len(B.teile))); B.teile.append(0); B.gruppen.append(0); B.idx.append(np.array(D)[:, ::-1] + B.n); B.n += M
    B.schreib(name + "_flut", {"hoch": [list(map(float, h)) for h in HOCH]})
def schluss(B, R, L, name): flutnetz(name); fertig(B, R, L, name, name + "_laub")
def seetor(B, x, y, s=1., dreh=0.):
    """Rotes Tor, das im Wasser steht"""
    M = rot(UP, dreh); q = lambda a, b, z: V(x, y, 0) + M @ V(a * s, b * s, z * s)
    for k in (1, -1): B.teil(rohr([q(k * 2.7, 0, -1.4), q(k * 2.55, 0, 2.), q(k * 2.4, 0, 4.9)], [.34 * s, .3 * s, .26 * s], 24), .3, ROTLACK); B.teil(rohr([q(k * 2.7, 0, -.5), q(k * 2.68, 0, .1)], [.4 * s, .38 * s], 24), .1, .2, winkel=25); [B.teil(rohr([q(k * 2.6, t * 1.1, -1.4), q(k * 2.57, t * .95, 1.9)], [.16 * s, .14 * s], 14), .3, ROTLACK) for t in (1, -1)]; B.teil(quader(q(k * 2.58, 0, 1.3), (.2 * s, 2.5 * s, .22 * s), M), .3, ROTLACK)
    w = np.linspace(-1, 1, 17)
    for z, l, br, ho, ton, art in ((5., 3.7, .17, .15, .3, ROTLACK), (5.28, 4., .24, .12, .3, ROTLACK), (5.46, 4.2, .31, .08, .1, .2)): B.teil(rohr([q(t * l, 0, z + .42 * abs(t) ** 2.6) for t in w], [(ho * s, br * s)] * 17, 20, seite=(0, 0, 1), eck=.35), ton, art, winkel=30)
    B.teil(quader(q(0, 0, 4.1), (6.3 * s, .2 * s, .32 * s), M), .3, ROTLACK, fase=.02); B.teil(quader(q(0, 0, 4.6), (.46 * s, .16 * s, .7 * s), M), .12, .2, fase=.02)
def boje(B, L, x, y, h=1.1): A.pfahl(B, V(x, y, -.3), h, .14, True, 1.3); q = V(x, y - .02, h - .05); B.teil(rohr([q + UP * z for z in np.linspace(0, .36, 13)], [(.14 * math.sqrt(max(.1, 1 - ((z - .18) / .19) ** 2)) + .006 * (i % 2),) * 2 for i, z in enumerate(np.linspace(0, .36, 13))], 20), .97, .95); licht((x, y), h + .1, .8); zyl((x, y), .2)
def kai():
    """The Long Jetty: ein Steg laeuft ins Meer hinaus, rechts und links liegt der Grund offen"""
    B, R, L = meeresgrund(511); planken(B, R, 0, 1.2, 1.9, 13.6, 0, quer=False); planken(B, R, -7.1, 3.1, 2.1, 1.7, .12); planken(B, R, 7.2, 2.4, 2., 1.8, -.1); planken(B, R, 6.1, -5.6, 1.8, 1.3, .35)
    for y in (12.4, 14.4):
        for s in (1, -1): A.pfahl(B, V(s * 2., y, 0), 1.1, .15); zyl((s * 2., y), .24)
    boot(B, R, L, V(-5.6, 9.1, GRUND + .12), 4.4, .66, .5, .0, .22, .44); boot(B, R, L, V(5.4, 9.6, GRUND + .1), 4.2, .64, 2.5, 0, -.2, .36, dach_=True); boot(B, R, L, V(-8.6, -5.4, GRUND + .1), 3.9, .62, 1.9, 0, .24, .5); boot(B, R, L, V(11.6, -1.4, GRUND + .1), 4.2, .64, 1.3, 0, .2, .42)
    A.haus(B, R, L, V(-13.6, 8.6, -.1), 5.6, 3.3, .7, 0, .03, "ltp"); A.haus(B, R, L, V(13.4, 9.6, -.1), 5.6, 3.3, -.65, .02, -.03, "tlg"); seetor(B, 0, 22, 1.25)
    A.kiste(B, R, V(-7.9, 3.7, 0), .7, .25); A.kiste(B, R, V(-7.2, 4.1, 0), .58, -.2); A.fass(B, V(8.3, 3.2, 0), .34, .86); A.fass(B, V(7.6, 3.6, 0), .32, .8); A.fass(B, V(6.6, -5.9, 0), .33, .84)
    for a, b in (((-10.3, -.6), (-9.2, 1.9)), ((9.6, 5.1), (8.2, 7.)),): a, b = V(*a, GRUND), V(*b, GRUND); [(A.pfosten(B, q - UP * .3, q + UP * 2.3, .06, .3), zyl(q, .15)) for q in (a, b)]; G = Lage(B, R, L, (0, 0, 0)); A.netz(G, a + UP * 2.1, b + UP * 2.1, 1.4, .16, a[0]); B.teil(rohr([a + UP * 2.1, b + UP * 2.1], [.035, .035], 8), .45, .3); [zyl(a + (b - a) * t, .3) for t in (.25, .5, .75)]
    for x, y in ((-2.05, 7.6), (2.05, 7.6), (-9.3, 4.8), (9.3, 1.)): A.laternenpfahl(B, V(x, y, -.05), 2.3, 0 if x < 0 else pi)
    for p, r in ((V(-4.9, -2.2, GRUND), .8), (V(4.3, -1.6, GRUND), .55), (V(-10.2, -2.6, GRUND), .9), (V(9.6, -6.4, GRUND), .9), (V(-3.4, -8.6, GRUND), .6)): fels_(B, p, r)
    schluss(B, R, L, "kai")
def fels_(B, p, r, im=True):
    def f(): A.fels(B, p, r, .3, .9); A.fels(B, p + V(r * .7, -r * .3, 0), r * .5, .42, .8); pocken(B, p + V(-r * .4, -r * .5, r * .5), (-.4, -.6, .7), 9, 0, None, r * .5, .05)
    if im:
        with ding("stein", V(*p), r, r): f(); zyl(p, r * .95)
    else: f()
def flotte():
    """The Tied Fleet: Lastkaehne, aneinandergebunden, dazwischen trockenes Meer"""
    B, R, L = meeresgrund(523); K = ((-5.3, 4.1, .3), (4.9, 4.6, -.32), (-4.6, -4.7, -.22), (5.2, -4., .36))
    for i, (x, y, d) in enumerate(K):
        planken(B, R, x, y, 2.9, 1.35, d, (.5, .8), pf=False); M = rot(UP, d); q = lambda u, v, z=0.: V(x, y, z) + M @ V(u, v, 0)
        for s in (1, -1): B.teil(platte([[q(u * 3.5, s * (1.45 - .5 * max(0, abs(u) - .7) / .3), z) for z in (-.34, -.1, .06 + .3 * max(0, abs(u) - .8) / .2)] for u in np.linspace(-1, 1, 21)], .07), (.3, .2, .34, .24)[i], ROTLACK if i % 2 == 0 else .35, winkel=40)
        for s in (1, -1): B.teil(rohr([q(s * 3.4, 0, -.3), q(s * 3.62, 0, .5), q(s * 3.66, 0, .8)], [.09, .08, .06], 10), .2, .35)
    for x, y, d in ((-.2, 4.5, .02), (-5., -.3, 1.52), (.3, -4.4, .05)): planken(B, R, x, y, 2.1 if d < 1 else 3., .5, d, pf=False)
    for i, (x, y) in enumerate(((-6.6, 4.6), (6.3, 5.)), 1):      # Masten mit gerafftem Segel
        h = 6.2; A.pfosten(B, V(x, y, -.1), V(x, y, h), .15, .24); zyl((x, y), .26); [B.teil(rohr([V(x - 1.7, y, z), V(x + 1.7, y, z)], [.06, .06], 10), .3, .35) for z in (h - .6, h - 2.)]; B.teil(platte([[V(x + 1.6 * u, y - .1 - .35 * sin(pi * v) * (1 - u * u * .4), h - .62 - 1.35 * v) for u in np.linspace(-1, 1, 15)] for v in np.linspace(0, 1, 7)], .02), .96, .1, winkel=50); B.teil(kugel((x, y - .44, h - 1.3), (.42, .02, .42), 20, 12), .3, ROTLACK)
    for a, b in (((-2.6, 3.4, .1), (2.2, 3.9, .1)), ((-1.9, -4.2, .1), (2.4, -4.6, .1)), ((5.9, 3.3, .1), (6.1, -2.8, .1))): A.seil_(B, [a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, -.12), b], .05, .8)
    A.kiste(B, R, V(-4.2, 4.7, 0), .7, .5); A.kiste(B, R, V(4.1, 5.3, 0), .66, .2); A.fass(B, V(-5.9, -4.9, 0), .34, .86); A.fass(B, V(-5.2, -5.4, 0), .32, .8); A.fass(B, V(6.6, -4., 0), .34, .86); A.kiste(B, R, V(6.1, -3.1, 0), .6, .7)
    for x, y in ((-8.9, .4), (9.2, .2), (0, 8.8), (-1.2, -9.1)): boje(B, L, x, y)
    boot(B, R, L, V(9.6, 7.4, GRUND + .1), 4.2, .64, -.9, 0, .2, .42); boot(B, R, L, V(-10.4, -5.9, GRUND + .1), 4., .62, 2.2, 0, -.2, .5); boot(B, R, L, V(-11., 8.2, GRUND - .1), 4.4, .66, .6, 0, .05, .36, dach_=True)
    for x, y, s, d in ((-13, 15, 1.1, .3), (1, 18.5, 1.4, -.1), (14.5, 14.5, 1.1, -.4)):      # ferne Kaehne
        planken(B, R, x, y, 3.2 * s, 1.3 * s, d, (.4, .6), pf=False); HOCH.pop(); A.pfosten(B, V(x, y, -.1), V(x, y, 6.5), .16, .2); B.teil(platte([[V(x + 1.9 * u, y - .1 - .5 * sin(pi * v), 6.1 - 3.6 * v) for u in np.linspace(-1, 1, 13)] for v in np.linspace(0, 1, 7)], .02), .9, .1, winkel=50)
    schluss(B, R, L, "flotte")
def wrack():
    """The Wreck: ein Schiff liegt auf der Seite, die Rippen stehen offen"""
    B, R, L = meeresgrund(541); d = .32; M = rot(UP, d); q = lambda u, v, z=0.: V(.2, 3.6, 0) + M @ V(u, v, 0) + UP * z
    planken(B, R, .2, 3.6, 4.7, 1.9, d, (.4, .74)); B.teil(rohr([q(-7.4, 2.2, -.2), q(0, 2.5, -.1), q(7.2, 2.2, .1), q(8.6, 2., 1.4)], [.24, .26, .24, .14], 14), .16, .35)
    for i in range(11):
        u = -6.4 + 1.3 * i; h = 3.4 * (1 - (u / 9.) ** 2) * (1 if i not in (3, 7) else .5); B.teil(rohr([q(u, 2.4, -.1), q(u + .05, 3.3, h * .4), q(u + .1, 3.1, h * .8), q(u + .1, 2.3, h)], [.15, .13, .11, .07], 10), .2, .35, winkel=30)
        if i % 3 != 1: [A.brett(B if False else R, q(u + .7, 3.35 - .14 * k, .3 + .42 * k), (1.5, .05, .34), A.Z.uniform(.3, .55), M @ rot(UP, A.Z.normal(0, .03)), .1, .01) for k in range(3)]
    for u in (-5.2, -2.6, 0, 2.6, 5.2): zyl(q(u, 2.9), .62)
    A.pfosten(B, q(-1.2, 1.2, -.3), q(-3.6, 2.6, 6.), .2, .24); B.teil(platte([[q(-1.9 - .8 * v + 1.5 * u, 1.3 + .8 * v - .2 * sin(u * 3), 4.9 - 2.6 * v * (1 - .3 * abs(u)) + .4 * u) for u in np.linspace(-1, 1, 13)] for v in np.linspace(0, 1, 7)], .02), .94, .1, winkel=50); zyl(q(-1.2, 1.2), .3)
    for p, r in ((V(-7.6, -3.4, GRUND), 1.25), (V(7.4, -4.4, GRUND), 1.1), (V(-9.4, 1.4, GRUND), 1.), (V(9.6, .6, GRUND), 1.15), (V(1.8, -8.9, GRUND), .8)): fels_(B, p, r)
    planken(B, R, -4.6, -4.4, 1.7, 1.2, -.4, (.4, .7)); planken(B, R, 4.4, -3.6, 1.6, 1.3, .5, (.4, .7)); A.fass(B, V(-5.4, -4.5, 0), .34, .86); A.kiste(B, R, V(4.9, -3.1, 0), .62, .3); A.fass(B, q(3.4, .9), .34, .86); A.kiste(B, R, q(-3.6, -.9), .7, .2)
    for x, y in ((-3.1, -8.2), (6.8, -7.8), (-10.1, -2.), (10.4, 4.8), (-9.2, 6.4)): boje(B, L, x, y, .95)
    for x, y, r in ((-14, 10, 2.6), (14, 12, 3.), (-16, -2, 2.2), (17, 3, 2.4), (3, 19, 3.2)): fels_(B, V(x, y, -.6), r, False)
    boot(B, R, L, V(8.6, 7.8, GRUND + .1), 4., .62, 2.1, 0, .9, .4, kreis=True); schluss(B, R, L, "wrack")
def faehre():
    """The Crossing: drei runde Anleger vor dem roten Tor, sonst nur Meer"""
    B, R, L = meeresgrund(557); [rundsteg(B, R, x, y, 1.75) for x, y in ((-6.1, 1.4), (6.1, 1.4), (0, -6.3))]; seetor(B, 0, 13.5, 1.35)
    for s in (1, -1):
        seetor(B, s * 11.5, 19, 1., -s * .25); planken(B, R, s * 3.9, 12.6, .7, 2.6, 0, quer=False); HOCH.pop()
        for y in (10.9, 13.2): A.laterne(B, V(s * 3.9, y, -.02), 1.)
        for x, y in ((9.8, 5.), (9.6, -4.2), (4.2, -9.4), (6.6, 8.)): boje(B, L, s * x, y)
    for x, y, r in ((-13, 7, 1.8), (13.4, 5.6, 2.), (-13.8, -4, 1.5), (14, -5, 1.6)): fels_(B, V(x, y, -.5), r, False)
    for i in range(18): w, r = A.Z.uniform(.1, pi - .1), A.Z.uniform(13, 24); x, y = cos(w) * r, sin(w) * r; B.teil(quader((x, y, -.12), (.34, .34, .05), rot(UP, r)), .3, .35); B.teil(rohr([V(x, y, -.1), V(x, y, .14)], [.1, .11], 12), .97, .95)      # Lichter, die aufs Meer hinausschwimmen
    schluss(B, R, L, "faehre")
def alles4():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; F = {}
    def figur(name, b, koepfe, sch, hue):
        def f():
            anfang(91); J = gelenke(sch, hue); B = Bau(KN); b(B, J); B.schreib("samurai_" + name, ex(J))
            for n, k in koepfe.items(): B = Bau(KN); k(B, J); B.schreib("kopf_" + n, ex(J))
        F[name] = f
    figur("harpunier", harpunier, {"harpunier": harpunierkopf}, .215, .11); figur("taucher", taucher, {"taucher": taucherkopf}, .175, .095); figur("faehrmann", faehrmann, {"faehrmann": laternenkopf(True), "faehrmann2": laternenkopf(False)}, .24, .12)
    for w in (harpune, anker, ruder, geisterboot, woge):
        def f(w=w): anfang(5); B = Bau(); w(B); B.schreib(w.__name__)
        F[w.__name__] = f
    return F | {f.__name__: f for f in (kai, flotte, wrack, faehre)}
if __name__ == "__main__":
    N_ = alles4(); [N_[w]() for w in (WAHL or N_)]
