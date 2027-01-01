# Fuenftes Gebiet: The Unpainted. Blankes Papier, auf dem nur steht, was noch keiner verworfen hat. Figuren: The Shogun und The Painter. Dazu der Malpinsel.
# blender -b --factory-startup -P werkzeug/ungemalt.py -- [shogun maler malpinsel skizze linien zelt pult]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
WAHL = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]; MEINE = WAHL
import arena as A
from arena import *
from weisse import *
from figuren import oni
from krieger import haendler
WAHL = MEINE
# ---------- The Shogun: schwarzer Lack, Goldkanten, Mantel aus Papierbahnen, hinter dem Helm eine aufgehende Sonne
def shogun(B, J):
    oni(Um(B, lambda t, a: (.62, GOLD) if t > .8 else ((.07, a) if t < .2 else (.2, a))), J); K = fest("brust")
    for i in range(13):      # Mantel: innen rot, aussen schwarz, goldener Saum
        w = pi * 1.06 + (pi * .88) * (i / 12); a = V(cos(w) * .25, sin(w) * .2, 1.52); q = V(-sin(w), cos(w), 0); f = lambda u, v: a + V(cos(w), sin(w), 0) * (.04 + .42 * u ** 1.3 + .03 * sin(u * 6 + i)) + q * v * (.065 + .075 * u) - UP * (1.34 + .05 * (i % 2)) * u
        Wg = lambda p: {"brust": float(glatt(1., 1.25, p[2])) + .001, "schossH": 1.001 - float(glatt(1., 1.25, p[2]))}; B.teil(platte([[f(u, v) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 12)], .012), .1 if i % 3 else .93, .3, 0, Wg, kante=.1, winkel=30)
        B.teil(platte([[f(u, v) * V(1.006, 1.012, 1) for v in (-1, 0, 1)] for u in (.9, .97)], .013), .62, GOLD, 0, Wg, winkel=30)
    zottel(B, K, 1.54, (.17, .14), .2, 20, .95, .12, 0, .3)
def shogunkopf(B, J, auf=False):
    H, _ = schaedel(B, J, .9, .1); f = maske(H, .95, lambda w, z: .012 * g(w, 0, .14) * g(z, -.02, .04)); haarkappe(H, .06)
    augen(H, f, .03, GLUT, .0, .02 if auf else .06, .01, .018, .072)
    for s in (1, -1): strich(H, f, (s * .014, .046), (s * .08, .07 if not auf else .052), .017, .05, .5, .006, "keil")
    strich(H, f, (-.03, -.082), (.03, -.082), .008, .05, .5, -.004); strich(H, f, (-.045, -.058), (.045, -.058), .009, .06, .5, .012, "spitz")      # Mund, schmaler Bart
    H.teil(straehne((0, .12, -.11), (0, .15, -.16), (0, .13, -.23), .02, .012), .06, .7, .6)
    if not auf:
        H.teil(kugel((0, -.02, .06), (.145, .165, .125), 30, 16, lambda v: V(v[0], v[1], max(v[2], -.1))), .07, .2, .8, 40)
        for i in range(7): w = (i - 3) * .42; H.teil(rohr([V(sin(w) * .146, cos(w) * -.02 + sin(w) * 0 - .02 + cos(w) * .165, .07), V(sin(w) * .1, -.02 + cos(w) * .11, .155), V(0, -.02, .19)], [.007, .007, .004], 6), .62, GOLD, .3)
        for k in range(4): H.teil(rohr([V(cos(w) * (.16 + .024 * k), -.03 + sin(w) * (.17 + .02 * k), .03 - .042 * k) for w in np.linspace(pi * .93, pi * 2.07, 25)], [(.024, .008)] * 25, 6, seite=(0, 0, 1)), .07 if k % 2 else .5, 0 if k % 2 else GOLD, .5)      # Nackenschutz
        H.teil(rohr([(0, .135, .1), (0, .15, .18)], [.022, .016], 8), .62, GOLD)
        o = V(0, .11, .275); H.teil(rohr([o + V(0, -.008, 0), o + V(0, .008, 0)], [(.125, .125)] * 2, 32, seite=(1, 0, 0)), .62, GOLD, .9)      # Sonne
        for i in range(13): w = -.35 + (pi + .7) * i / 12; d = V(cos(w), 0, sin(w)); H.teil(straehne(o + d * .14, o + d * .2, o + d * (.34 if i % 2 else .26), .024, .01, V(-sin(w), 0, cos(w)), 6), .62, GOLD, .9)
    else:      # ohne Helm: Haarknoten, und die rechte Gesichtshaelfte ist nie fertig geworden
        H.teil(kugel((0, -.06, .16), (.05, .07, .045), 16, 10), .06, .7, .7); H.teil(rohr([(0, -.09, .17), (0, -.14, .2), (0, -.2, .17)], [.03, .024, .01], 10), .06, .7, .7); H.teil(rohr([(0, -.085, .165), (0, -.1, .178)], [.034, .034], 10), .62, GOLD)
        for a, b, d in (((.01, .1), (.03, -.02), .004), ((.03, -.02), (.02, -.12), .004), ((.05, .1), (.055, -.1), .0025), ((.08, .08), (.08, -.06), .0025), ((.02, .02), (.1, .03), .0025), ((.02, -.05), (.095, -.04), .0025)): strich(H, f, a, b, d, .45, .5, .004, "gleich")
        for a, x, y, z in ((150, .08, -.1, -.24), (180, 0, -.13, -.3), (210, -.08, -.1, -.26)): maehne(H, [(a, -2, (x, y, z), .03, 1.1)], .06, .4, .03, .012)
# ---------- The Painter: ein alter Mann im Malerkittel, die Haende rot bis zum Handgelenk
def maler(B, J):
    haendler(Um(B, lambda t, a: (.14, a) if t < .1 else ((.5, GOLD) if a == GOLD else (.97 if t > .5 else .84, a))), J, False); K = fest("brust"); bandring(B, 1.05, (.166, .14), .05, .12, K)
    for n, s in SEITEN:      # weite Aermel, rote Haende
        e, h = J["unter" + n], J["hand" + n]; B.teil(kugel(h, (.046, .046, .056), 16, 10), .62, GOLD, GR["arm" + n], fest("hand" + n))
        for v in (1, -1): B.teil(platte([[e * (1 - u) + h * u + V(0, v * .05, -(.02 + .34 * u * d)) for d in (0, .33, .66, 1)] for u in np.linspace(0, .92, 8)], .01), .97, .3, GR["arm" + n], fest("unter" + n), winkel=30)
    for i in range(9):      # Kittel bis zu den Knoecheln, unten voller Flecken
        w = TAU * i / 9; a = V(cos(w) * .17, sin(w) * .14, 1.04); q = V(-sin(w), cos(w), 0); P = [[a + V(cos(w), sin(w), 0) * (.02 + .16 * u) + q * v * (.065 + .06 * u) - UP * (.8 + .05 * (i % 2)) * u for v in (-1, 0, 1)] for u in np.linspace(0, 1, 10)]
        B.teil(platte(P, .01), lambda p, i=i: .1 if p[2] < .36 + .07 * sin(p[0] * 31 + i) else .97, .3, 0, SCH("V" if sin(w) > .5 else ("H" if sin(w) < -.5 else ("R" if cos(w) > 0 else "L")), 1.04), kante=.2, winkel=30)
def malerkopf(B, J, auf=False):
    H, _ = schaedel(B, J, .94, .1); f = maske(H, .95, lambda w, z: .03 * g(w, 0, .13) * g(z, -.03, .035) + .01 * g(abs(w), .5, .2) * g(z, -.02, .03)); H.teil(kugel((0, -.02, .03), (.1, .116, .128), 28, 18), .93, 0, .7, 60)
    for s in (1, -1):
        if auf: strich(H, f, (s * .022, .0), (s * .072, .004), .017, .05, .5, .004); strich(H, f, (s * .034, .001), (s * .056, .002), .01, .97, .9, .001, ab=.005, art=GLUT); strich(H, f, (s * .046, -.012), (s * .05, -.1), .009, .62, .5, .003, "keil", art=GOLD)      # rote Traenen
        else: strich(H, f, (s * .02, .004), (s * .074, .0), .006, .05, .5, -.009)      # Augen geschlossen
        for i in range(4): x = .02 + .018 * i; H.teil(straehne(f(s * x, .035 + .006 * i), f(s * x, .03) + V(s * .02, .03, .012), f(s * x, .01) + V(s * (.03 + .01 * i), .03, -.03 - .008 * i), .01, .007), .97, .7, .7)      # buschige Brauen
        for k in range(3): strich(H, f, (s * (.06 + .008 * k), .012 - .012 * k), (s * (.085 + .004 * k), .02 - .022 * k), .002, .4, .5)
        for i in range(5): H.teil(straehne((s * .03, .12, -.06), (s * (.06 + .012 * i), .14, -.1), (s * (.075 + .01 * i), .1, -.26 - .03 * (i % 2)), .012, .008), .97, .7, .7)
    for i in range(11): x = (i - 5) * .014; H.teil(straehne((x, .1, -.09), (x * 1.4, .17, -.22), (x * .8 + .012 * sin(i), .15, -.58 + abs(x) * 2.6), .018, .011), .97 if i % 4 else .8, .7, .8, 24)
    H.teil(rohr([(-.085, .0, -.13 + .58 * v) for v in (0, .02)], [.001, .001], 5), .9, 0)
    for a, x, y, z in ((110, .12, -.07, -.2), (140, .09, -.12, -.26), (180, 0, -.15, -.3), (220, -.09, -.12, -.26), (250, -.12, -.07, -.2)): maehne(H, [(a, -2, (x, y, z), .024, 1.1)], .97, .9, .026, .011)
    H.teil(rohr([(.1, .12, .02), (.115, .0, .035), (.13, -.14, .05)], [.008] * 3, 7), .3, .35); H.teil(rohr([(.1, .12, .02), (.098, .15, .017), (.095, .2, .01)], [.012, .016, .002], 8), .05, .7)      # Pinsel hinter dem Ohr
def malpinsel(B):
    """Mannshoher Pinsel: Bambusschaft, Zwinge, nasses Haar"""
    for z0, z1 in ((-.95, -.5), (-.5, 0.), (0., .5), (.5, .92)): B.teil(rohr([(0, 0, z0 + .01), (0, 0, (z0 + z1) / 2), (0, 0, z1 - .01)], [.027, .024, .027], 12), .85, .35); B.teil(rohr([(0, 0, z1 - .016), (0, 0, z1 + .006)], [.032, .032], 12), .45, .35)
    B.teil(rohr([(0, 0, .88), (0, 0, 1.06)], [.05, .062], 14), .62, GOLD); B.teil(rohr([(0, 0, z) for z in (1.04, 1.14, 1.26, 1.36)], [.062, .1, .1, .07], 16, mod=lambda w, v: 1 + .05 * sin(9 * w)), .95, .7, winkel=40); B.teil(rohr([(0, 0, 1.3), (0, .005, 1.42), (0, .02, 1.56), (0, .05, 1.7)], [.092, .078, .036, .003], 16, mod=lambda w, v: 1 + .06 * sin(8 * w)), .05, .7, winkel=40)
    B.teil(straehne((0, .0, -.95), (0, .05, -1.04), (0, .02, -1.2), .016, .008), .62, GOLD); B.teil(rohr([(0, 0, -.98), (0, 0, -.94)], [.02, .034], 10), .62, GOLD)
# ---------- Raeume: ein Blatt mit gerissenem Rand, alles andere steht darauf
def papier(B, saat):
    """Rundes Blatt, dessen Rand sich aufrollt. Muster 1, der Shader malt darauf"""
    m, rr = 120, (0, 2.5, 5., 7.5, 9.5, 11.2, 12.4, 13.2, 14.6, 34.); h = lambda w, r: (0 if r < 11. else (.5 * ((r - 11.) / 2.2) ** 2 * (.6 + .5 * sin(3 * w + saat) + .3 * sin(7 * w)) if r < 13.5 else -6.)); z_ = lambda w: .35 * sin(23 * w) + .25 * sin(51 * w + 1)
    vs = [V(0, 0, 0)] + [V(cos(w) * (r + (z_(w) if 12. < r < 14. else 0)), sin(w) * (r + (z_(w) if 12. < r < 14. else 0)), h(w, r)) for r in rr[1:] for w in [TAU * i / m for i in range(m)]]; k = lambda j, i: 1 + (j - 1) * m + i % m
    fl = lambda a, b: [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for j in range(a, b) for i in range(m)]
    B.teil((np.array(vs), [(0, k(1, i), k(1, i + 1)) for i in range(m)] + fl(1, 7)), .96, .05, kante=.02, winkel=80, wieder=False); B.teil((np.array(vs), fl(8, 9)), .97, 0, kante=.01, winkel=80, wieder=False)
def start(saat):
    anfang(saat)
    B, R, L = A.Bau(), Roh(), Roh(); papier(B, saat)
    for i in range(26):      # halb aufgestellte Papierfetzen, die im Zug zittern
        w = A.Z.uniform(0, TAU); r = A.Z.uniform(8.2, 11.); p = V(cos(w) * r, sin(w) * r, .01); q = V(-sin(w + i), cos(w + i), 0) * A.Z.uniform(.08, .2); h = A.Z.uniform(.15, .45); k = V(cos(w + i), sin(w + i), 0) * h * .5; L.viel([p - q, p + q, p + q * .7 + k + UP * h, p - q * .8 + k + UP * h * .8], .97, 0, .5, [0, 0, 1, 1], V(0, -1, .3))
    return B, R, L
def knuelle(B, p, r):
    """Zerknuelltes Blatt"""
    s = A.Z.uniform(0, 9); B.teil(kugel(V(*p) + UP * r * .75, (r, r, r * .85), 14, 9, lambda v: v * (1 + .16 * sin(v[0] * 23 / r * .2 + s) * sin(v[1] * 19 / r * .2 + s) + .1 * sin(v[2] * 31 / r * .2))), .97, 0, winkel=12)
def winkel_(B, p, dreh, l=2.6):
    """Zeichendreieck, steht wie ein Zaun"""
    M = rot(UP, dreh); q = lambda x, z: V(*p) + M @ V(x, 0, z)
    with ding("holz", V(*p), l * .4, l * .6): [B.teil(quader((q(*a) + q(*b)) / 2, (math.dist(a, b), .09, .16), M @ rot((0, 1, 0), -math.atan2(b[1] - a[1], b[0] - a[0]))), .62, .35, fase=.01) for a, b in (((-l / 2, .1), (l / 2, .1)), ((-l / 2, .1), (-l / 2, l * .62)), ((-l / 2, l * .62), (l / 2, .1)))]; [zyl(q(x, 0), .28) for x in (-l * .4, 0, l * .4)]
def skizze():
    """The First Sheet: alles, was er einmal versucht hat, auf einem Blatt"""
    B, R, L = start(401); torii(B, pi / 2)
    for x, y, s in ((-5.4, 2.4, 1.1), (5.6, -2.2, 1.)): laterne(B, (x, y, 0), s)
    for x, y in ((-6.9, -3.6), (7.5, 3.6)): kiefer(B, R, (x, y, 0))
    for i in range(7): x = 6.4 + .5 * (i % 3); y = -6.6 + .55 * i; bambus(B, R, (x, y, 0), 4.5 + .4 * (i % 3), .1, i * 1.1)
    grabstein(B, (-3.2, -5.9, 0), 1.1); grabstein(B, (-4.4, -5.5, 0), .9, 1); fass(B, (3.2, 5.9, 0)); kiste(B, R, (2.3, 6.3, 0), .7, .4); stellwand(B, R, (-6.8, 5.6, 0), .6, 3)
    for x, y in ((-8.6, .6), (8.8, .2), (.6, -8.4)): andon(B, V(x, y, 0))
    for i in range(16): w = i * 2.4; r = 8.4 + .28 * (i % 9); knuelle(B, (cos(w) * r, sin(w) * r, 0), .16 + .05 * (i % 4))
    fertig(B, R, L, "skizze", "skizze_laub")
def linien():
    """Ruled Lines: Haeuser, von denen nur die Fluchtlinien stimmen"""
    B, R, L = start(409)
    haus(B, R, L, (-7.6, 7.6, 0), 4., 3.2, .7, licht_=True); haus(B, R, L, (8., 7., -.2), 3.8, 3., -.75, .04, -.05)
    for x, y, d, l in ((-5.2, -2.6, .5, 2.8), (5.5, 1.4, -.7, 2.4), (.8, 6.4, .1, 3.)): winkel_(B, V(x, y, 0), d, l)
    for i, (x, y, w) in enumerate(((-3.6, 3.6, .4), (4.4, -4.6, 1.9), (-7.9, .4, 1.4))): d = V(cos(w), sin(w), 0) * 1.1; p = V(x, y, .26); rolle(B, p - d, p + d, .26); [zyl(p + d * t, .32) for t in (-.8, 0, .8)]
    for s in (1, -1):      # Fluchtpunkt: Schnuere laufen hinten zusammen
        for i in range(5): seil_(B, [V(s * (4. + 1.6 * i), 9.6 - .5 * i, .1 + 1.1 * i), V(0, 21., 3.4)], .022, .3, 6)
    for x, y in ((-2.4, -6.6), (7.6, -2.4), (-8.4, -5.)): laternenpfahl(B, V(x, y, 0))
    for x, y in ((2.6, -7.), (-6.2, -6.4)): topf(B, V(x, y, 0), .3); topf(B, V(x + .7, y + .2, 0), .2)
    for i in range(12): w = i * 2.1 + .4; r = 8.7 + .3 * (i % 8); knuelle(B, (cos(w) * r, sin(w) * r, 0), .15 + .05 * (i % 3))
    fertig(B, R, L, "linien", "linien_laub")
def zelt():
    """The War Tent: Feldlager auf leerem Blatt. Er wartet hier schon lange"""
    B, R, L = start(419)
    for i in range(12):      # Zeltbahnen im Halbkreis, darauf die halbe Sonne
        w = .1 + (pi - .2) * (i + .5) / 12; c = V(cos(w) * 10.9, sin(w) * 10.9, 0); q = V(-sin(w), cos(w), 0); P = [[c + q * v * 1.42 + V(cos(w), sin(w), 0) * (.14 * sin(v * 5 + u * 3)) + UP * (.1 + 2.7 * u) for v in np.linspace(-1, 1, 9)] for u in (0, .3, .6, .8, 1)]
        B.teil(platte(P, .03), .95 if i % 2 else .1, .3, winkel=40); B.teil(platte([[x * V(.995, .995, 1) for x in r] for r in (P[2], P[3])], .04), .62, GOLD, winkel=40); pfosten(B, c + q * 1.42, c + q * 1.42 + UP * 3.1, .07, .2)
    for x, y in ((-4.9, 3.2), (4.9, 3.2), (-6.6, -3.4), (6.6, -3.4)): feuerkorb(B, L, V(x, y, 0))
    for s in (1, -1):
        for i in range(3): banner(B, L, (s * (7.2 + .7 * i), 6.2 - 1.9 * i, 0), 0., .93 if i % 2 else .2, 3.6)
    for z, m in ((.12, (3.2, 1.9)), (.32, (2.5, 1.4))): B.teil(quader((0, 8.6, z), (m[0], m[1], .22)), .1, .35, fase=.02); B.teil(quader((0, 8.6, z + .1), (m[0] + .04, m[1] + .04, .03)), .62, GOLD)
    B.teil(quader((0, 8.7, .62), (.8, .6, .3)), .2, .35, fase=.03); B.teil(quader((0, 9., 1.15), (.86, .1, .9)), .1, .35, fase=.03); B.teil(rohr([(0, 9.06, 2.4), (0, 9.1, 2.4)], [(1., 1.)] * 2, 40, seite=(1, 0, 0)), .62, GOLD)
    for i in range(15): w = -.3 + (pi + .6) * i / 14; d = V(cos(w), 0, sin(w)); B.teil(straehne(V(0, 9.1, 2.4) + d * 1.06, V(0, 9.1, 2.4) + d * 1.4, V(0, 9.1, 2.4) + d * (2.1 if i % 2 else 1.7), .13, .04, V(-sin(w), 0, cos(w)), 6), .62, GOLD)
    for x, y, d in ((-8.3, 1., .4), (8.4, .8, -.5)): kiste(B, R, V(x, y, 0), .8, d); kiste(B, R, V(x + .2, y + .9, 0), .6, d + .5)
    zyl((0, 8.7), 1.5); pfeile(B, R, lambda x, y: V(x, y, 0), 14); fertig(B, R, L, "zelt", "zelt_laub")
def pult():
    """The Desk: das Blatt liegt auf seinem Tisch. Tuschstein, Wasserschale, Pinsel, alles riesig"""
    B, R, L = start(431)
    a = V(-15., 10.2, 1.1); b = V(6.5, 13.4, 1.3); d = (b - a) / np.linalg.norm(b - a); B.teil(rohr([a, (a + b) / 2, b], [.62, .56, .62], 22), .82, .35, winkel=40); [B.teil(rohr([a + (b - a) * t - d * .08, a + (b - a) * t + d * .08], [.69] * 2, 22), .5, .35) for t in (.2, .45, .7)]
    B.teil(rohr([b - d * .2, b + d * 1.2], [.72, .86], 24), .62, GOLD); B.teil(rohr([b + d * t for t in (1.1, 2., 3.2, 4.2)], [.84, 1.3, 1.2, .8], 26, mod=lambda w, v: 1 + .05 * sin(11 * w)), .95, .7, winkel=40); B.teil(rohr([b + d * t + UP * -.16 * (t - 3.6) for t in (3.6, 4.6, 5.8, 7.)], [1.06, .8, .4, .03], 24, mod=lambda w, v: 1 + .06 * sin(9 * w)), .05, .7, winkel=40)
    o = V(-11.4, 2.4, .5); B.teil(quader(o, (4.2, 6.2, 1.7)), .12, .2, fase=.16); B.teil(quader(o + UP * .87, (3.5, 5.3, .06)), .2, .2, fase=.02); B.teil(kugel(o + V(0, -.6, .9), (1.3, 1.7, .05), 30, 8), .03, 0); B.teil(quader(o + V(.5, 1.7, 1.3), (.9, 2.2, .7), rot(UP, .3)), .08, .1, fase=.06)      # Tuschstein mit Reibestueck
    c = V(11.9, 1.6, -.2); B.teil(rohr([c + UP * z for z in (0, .3, 1., 1.7, 1.78)], [1.3, 2., 2.7, 2.95, 2.8], 40), .95, .2, winkel=30); B.teil(rohr([c + UP * 1.2, c + UP * 1.24], [2.66, 2.66], 40), .55, .05); B.teil(rohr([c + UP * z for z in (1.3, 1.42)], [2.86, 2.9], 40), .1, 0)      # Wasserschale
    for i, (x, y) in enumerate(((-7.2, -6.), (7.4, -5.6), (-8.4, -1.8), (8.6, 5.9))): knuelle(B, (x, y, 0), (.9, .7, .55, .6)[i]); zyl((x, y), (.8, .62, .5, .55)[i])
    for i in range(9): w = i * 2.4 + 1; r = 9.2 + .2 * (i % 6); knuelle(B, (cos(w) * r, sin(w) * r, 0), .2 + .07 * (i % 3))
    p = V(5.6, 9.4, .5); B.teil(quader(p, (2.2, 1.1, 1.), rot(UP, -.3)), .62, .2, fase=.06); B.teil(quader(p + UP * .53, (1.9, .8, .06), rot(UP, -.3)), .62, GOLD); zyl(p, 1.)      # Siegelstein
    k = V(-4.8, 9.3, 0); B.teil(rohr([k, k + UP * .2], [.9, .8], 24), .62, GOLD); B.teil(rohr([k + UP * .2, k + UP * 2.1], [.36, .33], 18), .95, 0); B.teil(rohr([k + UP * 2.1, k + UP * 2.3], [.02, .015], 6), .05, 0); B.teil(rohr([k + UP * z for z in (2.25, 2.4, 2.62, 2.95)], [.05, .13, .09, .005], 12), .97, .95); licht(k, 2.5, 1.9); zyl(k, .8)      # Kerze
    fertig(B, R, L, "pult", "pult_laub")
def alles_():
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; F = {}
    def figur(name, b, koepfe, sch, hue):
        def f():
            J = gelenke(sch, hue); B = Bau(KN); b(B, J); B.schreib("samurai_" + name, ex(J))
            for n, k in koepfe.items(): B = Bau(KN); k(B, J); B.schreib("kopf_" + n, ex(J))
        F[name] = f
    figur("shogun", shogun, {"shogun": shogunkopf, "shogun2": lambda B, J: shogunkopf(B, J, True)}, .225, .11); figur("maler", maler, {"maler": malerkopf, "maler2": lambda B, J: malerkopf(B, J, True)}, .19, .1)
    def pi_(): B = Bau(); malpinsel(B); B.schreib("malpinsel")
    F["malpinsel"] = pi_; return F | {f.__name__: f for f in (skizze, linien, zelt, pult)}
if __name__ == "__main__":
    N_ = alles_(); [N_[w]() for w in (WAHL or N_)]
