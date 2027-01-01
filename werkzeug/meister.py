# Baut die Koepfe der sechs Meister und von The Inkstone, dazu den gebeugten Leib und die halbe Katze.
# blender -b --factory-startup -P werkzeug/meister.py [-- messer pinselin stempel zinnober papierne nadel tuschstein alte katze]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import krieger; from krieger import *
g = lambda x, m, b: math.exp(-((x - m) / b) ** 2)
def maske(H, ton, rel=None, lang=0., breit=1., art=0):
    f = gesichtsplatte([.09, .05, 0, -.04, -.08, -.112 - lang * .5, -.128 - lang], [.076 * breit, .09 * breit, .096 * breit, .088 * breit, .066 * breit, .04 * breit, .012], [.1, .112, .117, .115, .11, .102, .09], 1.3, rel or (lambda w, z: .03 * g(w, 0, .16) * g(z, -.035, .03) + .01 * g(abs(w), .5, .22) * g(z, .03, .016)), 41, 30); H.teil(f, ton, art, .5, 60); return vorn(f)
def haarkappe(H, ton, art=.7): H.teil(kugel((0, -.014, .012), (.096, .112, .132), 28, 20), ton, art, .8, 60)
def augen(H, F, ton, glut, hoehe=0., neig=.03, b=.011, innen=.02, aussen=.07):
    for s in (1, -1): strich(H, F, (s * innen, hoehe - neig * .4), (s * aussen, hoehe + neig * .6), b, ton, .5, .003); strich(H, F, (s * (innen + .008), hoehe - neig * .3), (s * (aussen - .01), hoehe + neig * .5), b * .46, .97, .9, .002, ab=.005, art=glut)
def quaderkopf(p, m, **k): return quader(p, m, **k)

def messer(B, J):
    """The Paper Knife: schmal, gerade, eine Klinge als Kamm"""
    H, _ = schaedel(B, J, .8, .3); haarkappe(H, .1); F = maske(H, .93, lambda w, z: .05 * g(w, 0, .07) * g(z, -.02, .09) + .012 * g(abs(w), .55, .2) * g(z, .028, .012), .02, .9)
    augen(H, F, .03, GLUT, .004, .004, .0085, .018, .074)
    for s in (1, -1): strich(H, F, (s * .012, .03), (s * .078, .034), .004, .04, .5, 0, "gleich"); strich(H, F, (s * .05, -.02), (s * .034, -.1), .003, .3, .5, 0, "keil")
    strich(H, F, (-.022, -.082), (.022, -.082), .003, .05, .5, 0, "gleich")
    # Klinge: sitzt auf der Stirn und laeuft nach hinten oben
    for dx, t, a in ((0, .97, 0),):
        P = [[V(x * (1 - u) ** .5, .12 - .03 * u + .02 * (1 - abs(x) / .03) * (1 - u), .05 + .36 * u) for x in (-.03, -.015, 0, .015, .03)] for u in np.linspace(0, .97, 12)]; H.teil(platte(P, .008), t, a, .4, 30)
    H.teil(rohr([(0, .118, .035), (0, .124, .06), (0, .118, .085)], [(.04, .014), (.046, .018), (.036, .012)], 12), .62, GOLD, .5)
    for s in (1, -1): H.teil(straehne((s * .085, .03, .05), (s * .12, -.02, .14), (s * .13, -.1, .26), .03, .007, (0, 1, 0)), .9, 0, .4); H.teil(straehne((s * .084, .03, -.03), (s * .104, .03, -.1), (s * .07, .05, -.19), .022, .008), .12, .5, .8)
    maehne(H, [(180 + a, 30, (sin(rad(a)) * -.05, -.24, -.3 + .03 * abs(a) / 20), .05, 1.1) for a in (-40, -20, 0, 20, 40)], .08, .85, .024, .011)
def pinselin(B, J):
    """The Brush: das Haar ist die Pinselspitze, nach oben gefasst, unten in Tusche getaucht"""
    H, _ = schaedel(B, J, .86, .2); haarkappe(H, .9); F = maske(H, .96, None, .0, .98); augen(H, F, .03, GLUT, .004, .05, .013, .018, .082)
    for s in (1, -1):
        for i in range(3): strich(H, F, (s * (.066 + .008 * i), .024 + .006 * i), (s * (.094 + .004 * i), .05 + .016 * i), .0035, .04, .5, 0, "keil")      # lange Wimpern
        strich(H, F, (s * .02, .05), (s * .07, .07), .0042, .05, .5, .012, "keil"); strich(H, F, (s * .052, -.03), (s * .088, -.012), .01, .62, .5, 0, "spitz", art=GOLD)
    strich(H, F, (-.02, -.083), (.024, -.078), .007, .05, .5, -.006); strich(H, F, (.05, .075), (-.07, -.12), .007, .62, .5, .02, "keil", ab=.003, art=GOLD)
    H.teil(rohr([(0, -.03, .12), (0, -.05, .17), (0, -.055, .2)], [.07, .062, .066], 18), .62, GOLD, .5)
    for i in range(16):
        w = TAU * i / 16; r = .05 + .012 * (i % 2); a = V(cos(w) * r, -.055 + sin(w) * r, .19); m = V(cos(w) * .12 + .03, -.1 + sin(w) * .1, .32); z = V(.1 + .05 * cos(w), -.34 + .05 * sin(w), .4 - .05 * (i % 3)); H.teil(straehne(a, m, z, .036, .018, (sin(w), -cos(w), 0)), .95, .7, .8 + .03 * (i % 3), 24)
    for i in range(7): w = TAU * i / 7; H.teil(straehne(V(.1 + .045 * cos(w), -.3 + .03 * sin(w), .42), V(.12 + .03 * cos(w), -.42, .4), (.16, -.56, .3 + .02 * (i % 3)), .03, .016, (0, 0, 1)), .06, .6, .3, 24)      # eingetauchte Spitze
    for s in (1, -1): H.teil(straehne((s * .088, .05, .05), (s * .13, .07, -.08), (s * .09 + .03, .06, -.24), .024, .009), .93, .7, .85); H.teil(straehne((s * .03, .11, .1), (s * .085, .15, .06), (s * .12, .09, -.03), .026, .008), .95, .7, .8)
def stempel(B, J):
    """The Seal: ein Block mit Griff auf dem Kopf, kantiges Gesicht, alles im rechten Winkel"""
    H, _ = schaedel(B, J, .8, .3); haarkappe(H, .12); F = maske(H, .9, lambda w, z: .03 * g(w, 0, .15) * g(z, -.03, .03) + .02 * float(glatt(.0, .5, abs(w))) * g(z, -.1, .04), -.01, 1.06); augen(H, F, .03, GLUT, .002, -.006, .01, .022, .07)
    for s in (1, -1): strich(H, F, (s * .014, .036), (s * .082, .04), .0095, .05, .5, 0, "gleich"); strich(H, F, (s * .012, -.07), (s * .06, -.085), .009, .08, .5, -.004, "keil"); H.teil(rohr([(s * .09, .02, -.01), (s * .1, .03, -.1), (s * .09, .04, -.2)], [.006, .006, .004], 6), .62, GOLD, .7); H.teil(kugel((s * .09, .04, -.21), (.014, .014, .014), 10, 8), .62, GOLD, .7)
    strich(H, F, (-.032, -.094), (.032, -.094), .0032, .05, .5, 0, "gleich")
    H.teil(quader((0, -.01, .125), (.25, .25, .035)), .12, 0, .3, gew=None) ; H.teil(quader((0, -.01, .215), (.22, .22, .15)), .88, 0, .35)
    for x, z, b, h in ((0, .27, .15, .012), (0, .16, .15, .012), (-.07, .215, .012, .12), (.07, .215, .012, .12), (0, .215, .1, .011), (0, .235, .011, .07), (-.03, .19, .011, .04), (.03, .19, .011, .04)): H.teil(quader((x, .102, z), (b, .008, h)), .62, GOLD, .9)      # eingeschnittenes Zeichen
    H.teil(quader((0, -.01, .3), (.15, .15, .022)), .16, 0, .5); H.teil(rohr([(0, -.01, .305), (0, -.01, .33), (0, -.01, .36), (0, -.01, .385)], [.034, .026, .046, .02], 14), .62, GOLD, .5)
    for i in range(5): x = (i - 2) * .013; H.teil(straehne((x, .1, -.1), (x * 1.1, .13, -.17), (x * .5, .12, -.27 + abs(x) * 1.5), .013, .009), .1, .6, .82, 24)
def zinnober(B, J):
    """The Cinnabar: Topfdeckel als Hut, langes schwarzes Haar, die untere Gesichtshaelfte laeuft rot"""
    H, _ = schaedel(B, J, .9, .1); haarkappe(H, .06); F = maske(H, .97, lambda w, z: .026 * g(w, 0, .15) * g(z, -.032, .03) + .006 * g(w, 0, .2) * g(z, -.085, .014), .0, .96); augen(H, F, .03, GLUT, .0, .018, .012, .02, .076)
    for i, (x, z) in enumerate(((-.078, -.045), (-.055, -.02), (-.03, -.06), (-.01, -.035), (.014, -.065), (.036, -.03), (.06, -.055), (.078, -.03))): strich(H, F, (x, z), (x * .62, -.122), .0115, .62, .5, 0, "keil", ab=.0026 + .0003 * i, art=GOLD)
    strich(H, F, (-.026, -.084), (.026, -.084), .006, .05, .5, -.005, ab=.006)
    for s in (1, -1): strich(H, F, (s * .024, .044), (s * .07, .05), .0036, .08, .5, .008, "keil"); strich(H, F, (s * .05, -.008), (s * .052, -.06), .0042, .62, .5, 0, "keil", ab=.004, art=GOLD)
    for i, a in enumerate(range(62, 300, 17)): H.teil(straehne(V(sin(rad(a)) * .085, cos(rad(a)) * .1, .08), V(sin(rad(a)) * .125, cos(rad(a)) * .135, -.06), V(sin(rad(a)) * .115, cos(rad(a)) * .125, -.34 + .03 * (i % 2)), .03, .01, (cos(rad(a)), -sin(rad(a)), 0)), .05, .7, .8 + .03 * (i % 3), 24)
    for i in range(7): x = (i - 3) * .024; H.teil(straehne((x, .085, .105), (x * 1.12, .135, .08), (x * 1.16, .124, .034), .022, .008), .05, .7, .8, 24)      # gerader Pony
    R = rot((1, 0, 0), .16); pr = [(.185, .0), (.19, .016), (.17, .045), (.12, .078), (.06, .098), (.0, .104)]; n = 40
    vs = [R @ V(cos(TAU * k / n) * r, sin(TAU * k / n) * r, z) + V(0, -.02, .1) for r, z in pr for k in range(n)]; H.teil((np.array(vs), [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(len(pr) - 1) for k in range(n)] + [tuple(range(n))[::-1]]), .94, 0, .35, 40)
    for r, z in ((.19, .012), (.125, .08)): H.teil(rohr([R @ V(cos(w) * r, sin(w) * r, z) + V(0, -.02, .1) for w in np.linspace(0, TAU, 41)], [.008] * 41, 6), .62, GOLD, .5)
    H.teil(kugel(R @ V(0, 0, .122) + V(0, -.02, .1), (.026, .026, .024), 14, 10), .62, GOLD, .6)
def papierne(B, J):
    """The Paper: ein gefaltetes Blatt haengt vor dem Gesicht, auf dem Kopf ein halber Kranich"""
    H, _ = schaedel(B, J, .9, .1); haarkappe(H, .84, .3)
    def blatt(x, z): return V(x, .132 - .03 * (abs(x) / .1) ** 1.6 + .014 * (1 - abs(((x + .1) / .066) % 2 - 1)) + .008 * (.1 - z), z)
    H.teil(platte([[blatt(x, z - .018 * (abs(x) / .1)) for x in np.linspace(-.098, .098, 13)] for z in np.linspace(.1, -.17, 10)], .006), .97, 0, .5, 14)
    for s in (1, -1):      # Falten, Augen nur als zwei Knicke
        for a, b, t in (((s * .016, .006), (s * .07, -.006), .007), ((s * .02, -.006), (s * .066, -.014), .003)): P = [blatt(a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u - .012 * sin(pi * u)) + V(0, .0045, 0) for u in np.linspace(0, 1, 8)]; H.teil(rohr(P, [(t * (.3 + sin(pi * i / 7)), .0016) for i in range(8)], 6, seite=(0, 0, 1)), .2 if t > .004 else .62, 0 if t > .004 else GOLD, .5)
    for a, b in (((-.033, .095), (-.033, -.165)), ((.033, .095), (.033, -.165)), ((-.095, .05), (.095, -.08)), ((.095, .05), (-.095, -.08))): H.teil(rohr([blatt(a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u) + V(0, .0035, 0) for u in np.linspace(0, 1, 9)], [.0011] * 9, 4), .6, 0, .9)
    H.teil(quader((0, .118, .108), (.19, .03, .022)), .62, GOLD, .4)
    for s in (1, -1):      # Fluegel aus gefaltetem Papier
        for i, (l, h) in enumerate(((.3, .26), (.25, .14), (.2, .04))): a = V(s * .05, -.02 - .02 * i, .12); H.teil(platte([[a * (1 - u) + V(s * (.05 + l), -.1 - .03 * i, .12 + h) * u + V(0, .01 * (v % 2), 0) + V(-s * .03, 0, -.075) * v * (1 - u * .9) / 2 for v in range(4)] for u in np.linspace(0, .99, 6)], .005), .98 - .05 * i, 0, .35 + .1 * i, 12)
    H.teil(straehne((0, -.02, .13), (.0, .06, .26), (0, .14, .31), .034, .014), .97, 0, .5, 12); H.teil(straehne((0, .125, .312), (0, .16, .3), (0, .18, .262), .012, .008), .62, GOLD, .5)
    for i, a in enumerate((115, 145, 180, 215, 245)): x, y = sin(rad(a)) * .1, cos(rad(a)) * .115; H.teil(platte([[V(x * (1 + .5 * u) + v * .03 * cos(rad(a)), y * (1 + .5 * u) - v * .03 * sin(rad(a)), .06 - .36 * u + .012 * (int(u * 6) % 2)) for v in (-1, 0, 1)] for u in np.linspace(0, 1, 7)], .005), .95 - .06 * (i % 2), 0, .8, 12)
def nadel(B, J):
    """The Binding Needle: zwei Garnrollen im Haar, ein grosses Auge, der Mund ist zugenaeht und lacht trotzdem"""
    H, _ = schaedel(B, J, .88, .15); haarkappe(H, .2, .6); F = maske(H, .95, lambda w, z: .016 * g(w, 0, .15) * g(z, -.04, .02), -.02, 1.02)
    ring = lambda m, r, d, t, a, k=.5, ab=.004: H.teil(rohr([F(m[0] + cos(w) * r, m[1] + sin(w) * r) + V(0, ab, 0) for w in np.linspace(0, TAU, 33)], [d] * 33, 6), t, a, k)
    strich(H, F, (.006, .006), (.082, .006), .034, .04, .5, 0, "spitz"); ring((.043, .006), .034, .006, .62, GOLD); H.teil(kugel(F(.043, .006) + V(0, .002, 0), (.016, .006, .02), 14, 10), .97, GLUT, .9)
    strich(H, F, (-.078, .014), (-.02, .014), .006, .04, .5, .018, n=13)      # das andere zwinkert
    strich(H, F, (-.05, -.062), (.056, -.056), .0036, .05, .5, -.022, "gleich", n=15)
    for i in range(6): x = -.042 + .018 * i; z = -.062 - .022 * 4 * ((x + .05) / .106) * (1 - (x + .05) / .106); strich(H, F, (x - .004, z + .012), (x + .005, z - .012), .0028, .62, .5, 0, "gleich", ab=.005, art=GOLD)
    for s in (1, -1):
        o = V(s * .105, -.03, .1); d = V(s * .75, -.1, .65); d /= np.linalg.norm(d); H.teil(rohr([o + d * u for u in (-.03, -.02, -.02, .075, .075, .085)], [.066, .066, .05, .05, .066, .066], 20), .85, 0, .4)
        for i in range(6): p = o + d * (-.008 + .015 * i); H.teil(rohr([p - d * .007, p, p + d * .007], [.054, .0585, .054], 20), .62, GOLD, .6 + .05 * (i % 2))
        for k, (a, b) in enumerate(((.5, .9), (-.4, 1.1))): q = V(s * .3 * b, .25 * a, .5 * a + .2); q /= np.linalg.norm(q); H.teil(rohr([o + d * .03 - q * .17, o + d * .03 + q * .16, o + d * .03 + q * .2], [.0035, .0055, .002], 7), .97, 0, .5); H.teil(rohr([o + d * .03 - q * .18 + V(0, cos(w) * .008, sin(w) * .014) for w in np.linspace(0, TAU, 15)], [.0028] * 15, 5), .97, 0, .5)
    for i in range(7): x = (i - 3) * .026; H.teil(straehne((x * .7, .08, .115), (x * 1.1, .135, .09), (x * 1.15 + .012, .125, .045 + .012 * (i % 2)), .024, .009), .2, .6, .8, 24)
    H.teil(rohr([V(.1, .03, .05), V(.13, .07, -.06), V(.07, .11, -.17), V(-.03, .12, -.2), V(-.1, .06, -.14)], [.003] * 5, 5), .62, GOLD, .5)
def tuschstein(B, J):
    """The Inkstone: ein Gesicht aus dunklem Stein, auf der Stirn die Mulde, aus der die Tusche laeuft"""
    H, _ = schaedel(B, J, .5, .3); haarkappe(H, .9); F = maske(H, .22, lambda w, z: .034 * g(w, 0, .17) * g(z, -.034, .032) + .014 * g(abs(w), .5, .2) * g(z, .026, .014) + .012 * g(abs(w), .55, .16) * g(z, -.04, .03) - .006 * g(abs(w), .34, .05) * g(z, -.075, .03), .0, 1.03)
    for s in (1, -1):
        strich(H, F, (s * .018, .0), (s * .076, .001), .0095, .03, .5, -.008); strich(H, F, (s * .026, -.001), (s * .068, .0), .0036, .97, .9, -.007, ab=.005, art=GLUT)
        for i in range(3): strich(H, F, (s * (.07 + .004 * i), -.012 - .012 * i), (s * (.09 - .002 * i), -.002 - .022 * i), .0022, .8, .5, 0, "keil")
        strich(H, F, (s * .024, -.05), (s * .05, -.094), .0026, .8, .5, .006, "keil"); strich(H, F, (s * .016, .034), (s * .078, .03), .006, .88, .5, .012, "keil")
    strich(H, F, (-.026, -.088), (.026, -.088), .0036, .04, .5, -.004)
    o = V(0, .108, .078); R = rot((1, 0, 0), -.9)      # Mulde
    H.teil(rohr([o + R @ V(cos(w) * .046, sin(w) * .032, 0) for w in np.linspace(0, TAU, 33)], [.009] * 33, 8), .34, 0, .4); H.teil(kugel(o, (.042, .012, .03), 20, 10), .03, .5, .9, 60)
    for x, z0, l, b in ((-.018, .05, .07, .006), (.006, .05, .12, .0075), (.024, .05, .045, .005)): strich(H, F, (x, z0), (x * 1.2, z0 - l), b, .03, .5, 0, "keil", ab=.006); p = F(x * 1.2, z0 - l); H.teil(kugel(p + V(0, .006, 0), (b * .9, .005, b * 1.3), 9, 7), .03, .5, .6)
    H.teil(kugel((0, -.1, .11), (.062, .056, .054), 18, 12), .9, .7, .8); H.teil(rohr([(-.15, -.1, .12), (.15, -.1, .15)], [(.012, .018)] * 2, 4), .1, 0, .5); H.teil(rohr([(.09, -.1, .144), (.152, -.1, .15)], [(.0135, .0195)] * 2, 4), .62, GOLD, .5)
    maehne(H, [(a, 20, (sin(rad(a)) * .115, cos(rad(a)) * .13, -.08 - .02 * (i % 2)), .015, 1.) for i, a in enumerate((72, 100, 130, 160, 200, 230, 260, 288))], .92, .9, .024, .011)
    n = 20      # Tuch ueber den Schultern
    H.teil(platte([[V(sin(w) * (.1 + .09 * u), cos(w) * (.1 + .07 * u) - .01, -.14 - .06 * u + .008 * sin(w * 9)) for w in np.linspace(.4, TAU - .4, 33)] for u in np.linspace(0, 1, 4)], .012), .62, GOLD, .4, 30, gew=fest("brust"))
def katze(B):
    """Halbe Katze: vorn fertig gemalt, ab der Huefte nur noch auslaufende Pinselstriche. Liegt, schaut nach +y"""
    f = lambda v: v * V(1, 1, 1 if v[2] > 0 else .7); B.teil(kugel((0, .05, .17), (.15, .24, .16), 24, 16, f), .07, .6, winkel=60); B.teil(kugel((0, .3, .32), (.115, .105, .1), 22, 14), .07, .6, winkel=60)
    for s in (1, -1):
        B.teil(straehne((s * .065, .29, .38), (s * .08, .29, .44), (s * .088, .28, .5), .045, .022, (1, 0, 0)), .07, .5); B.teil(straehne((s * .066, .305, .385), (s * .079, .305, .43), (s * .086, .297, .475), .022, .01, (1, 0, 0)), .7, 0)
        B.teil(rohr([(s * .08, .2, .1), (s * .085, .36, .04), (s * .08, .44, .035)], [.05, .042, .034], 10), .07, .5); B.teil(kugel((s * .08, .445, .035), (.036, .03, .028), 10, 8), .93, 0)
        B.teil(kugel((s * .045, .388, .335), (.02, .012, .014), 10, 8), .97, GLUT); B.teil(kugel((s * .045, .399, .335), (.005, .005, .013), 8, 6), .03, 0)
        for i in range(3): B.teil(rohr([(s * .03, .4, .295), (s * .14, .4, .3 + .022 * (i - 1)), (s * .2, .38, .285 + .035 * (i - 1))], [.0028, .0026, .001], 4), .9, 0)
    B.teil(kugel((0, .395, .295), (.036, .024, .024), 12, 8), .93, 0); B.teil(kugel((0, .418, .305), (.011, .008, .008), 8, 6), .3, 0)
    B.teil(rohr([V(cos(w) * .1, .24 + .02 * sin(w), .25 + sin(w) * .085) for w in np.linspace(0, TAU, 25)], [.012] * 25, 6), .62, GOLD); B.teil(kugel((0, .34, .2), (.02, .02, .02), 10, 8), .62, GOLD)
    for i in range(26):      # die Striche laufen aus, dahinter ist Papier
        w = pi * (i + .5) / 26; r = V(cos(w) * .14, 0, sin(w) * .155 + .09); l = .2 + .17 * abs(sin(i * 2.7)); a = r + V(0, -.05, 0); B.teil(straehne(a, a + V(cos(w) * .012, -l * .5, .0), a * V(.86, 1, .8) + V(0, -l, 0), .026, .006, (-sin(w), 0, cos(w))), .07 + .05 * (i % 2), .3)
def alte(B, J): krieger.haendler(B, J, False)

if __name__ == "__main__":
    W = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["alte", "tuschstein", "messer", "pinselin", "stempel", "zinnober", "papierne", "nadel", "katze"]
    J = gelenke(.19, .1); ex = {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}
    for n in W:
        if n == "katze": B = Bau(); katze(B); B.schreib("katze"); continue
        B = Bau(KN); globals()[n](B, J); B.schreib("samurai_alte" if n == "alte" else "kopf_" + n, ex)
