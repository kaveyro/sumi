# Lost Things: zehn verlorene Dinge, ihr Tischchen, die ganze Katze in Teilen und der Spatz. Vorn ist +y, im Spiel -z
# blender -b --factory-startup -P werkzeug/funde.py [-- name ...]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import krieger; from krieger import *
ROT_ = .55      # Ton fuer alles, was die Akzentfarbe traegt (art GOLD)
def tisch(B):
    """Niedriges Tischchen mit Tuch, Platte bei .34"""
    B.teil(quader((0, 0, .31), (.78, .58, .05)), .2, .35, winkel=40)
    for x in (-.32, .32):
        for y in (-.22, .22): B.teil(rohr([(x, y, .3), (x * 1.06, y * 1.06, .0)], [.034, .026], 8), .16, .35)
    B.teil(quader((0, 0, .338), (.5, .6, .012)), ROT_, GOLD, winkel=40)
    for s in (1, -1): B.teil(quader((0, s * .3, .26), (.5, .012, .16)), ROT_, GOLD, winkel=40)
def kamm(B):
    """Lackkamm, ein Zahn fehlt"""
    P = [(-.27 + .54 * i / 12, .07 + .07 * sin(pi * i / 12)) for i in range(13)]; B.teil(rohr([V(x, y, .05) for x, y in P], [(.05, .03)] * 13, 10), .1, .2, winkel=50); B.teil(rohr([V(x, .03, .05) for x in np.linspace(-.27, .27, 7)], [.032] * 7, 8, seite=(0, 1, 0)), .1, .2)
    for i in range(12):
        if i != 8: x = -.25 + .5 * i / 11; B.teil(rohr([V(x, .02, .05), V(x, -.2, .045)], [.015, .006], 6), .12, .2)
    for i, (x, y) in enumerate(((-.12, .1), (0, .12), (.12, .1))): [B.teil(kugel((x + cos(w) * .03, y + sin(w) * .03, .082), (.017, .017, .01), 8, 6), ROT_, GOLD) for w in np.linspace(0, TAU, 6)[:-1]]; B.teil(kugel((x, y, .088), (.01, .01, .01), 8, 6), .95, 0)
def tusche(B):
    """Ein halber Tuschestab, die Bruchkante zackig"""
    M = rot(V(0, 0, 1), .35); B.teil(quader(V(0, 0, .07), (.44, .17, .12), M), .07, .2, winkel=30)
    for i in range(6): B.teil(quader(M @ V(.23 + .02 * (i % 2), -.06 + .024 * i, .07 + .02 * (i % 3 - 1)), (.06, .03, .08), M), .1, .3, winkel=30)
    B.teil(quader(M @ V(-.05, 0, .134), (.26, .07, .01), M), ROT_, GOLD, winkel=30)
def schluessel(B):
    """Grosser Torschluessel mit Ring und Band"""
    B.teil(rohr([V(0, -.26, .05), V(0, .2, .05)], [.026, .024], 10), .3, .2); B.teil(rohr([V(cos(w) * .09, .29 + sin(w) * .09, .05) for w in np.linspace(0, TAU, 21)], [.022] * 21, 8), .3, .2)
    for y, l in ((-.24, .13), (-.16, .09), (-.09, .12)): B.teil(quader((l / 2, y, .05), (l, .04, .035)), .3, .2, winkel=40)
    B.teil(rohr([V(0, .37, .06), V(.1, .46, .03), V(.24, .4, .02), V(.33, .48, .02)], [(.022, .008)] * 4, 8), ROT_, GOLD)
def napf(B):
    """Der Napf der Katze, mit Sprung und Pfote"""
    B.teil(rohr([V(0, 0, z) for z in (0, .03, .1, .15, .15, .08, .07)], [.13, .17, .23, .25, .215, .17, .01], 28), .9, .25, winkel=40); B.teil(rohr([V(0, 0, .085), V(0, 0, .095)], [.185, .185], 24), .08, 0)
    for i in range(4): B.teil(kugel((-.06 + .04 * i, -.235, .1 + .012 * (i in (1, 2))), (.014, .012, .014), 8, 6), .1, 0)
    B.teil(kugel((0, -.222, .06), (.034, .016, .024), 10, 8), .1, 0); B.teil(rohr([V(.2, -.14, .14), V(.19, -.13, .09), V(.21, -.09, .06)], [.006] * 3, 5), .1, 0)
def feder(B):
    """Eine weisse Reiherfeder, leicht gebogen"""
    q = lambda t: V(.05 * sin(t * 2.2), -.34 + .72 * t, .05 + .06 * sin(t * pi)); B.teil(rohr([q(t) for t in np.linspace(0, 1, 12)], [.012 - .009 * t for t in np.linspace(0, 1, 12)], 6), .7, 0)
    for i in range(24):
        t = .2 + .78 * i / 23; b = .12 * sin(min(1., (t - .12) * 1.25) * pi) ** .6 + .012
        for s in (1, -1): B.teil(rohr([q(t), q(t) + V(s * b * .6, .03, .012), q(min(1., t)) + V(s * b, .09, .0)], [(.016, .005), (.015, .004), (.004, .002)], 6), .97 - .25 * (i % 7 == 3), .15)
def kreisel(B):
    """Holzkreisel mit Peitschenschnur"""
    M = rot(V(1, 0, 0), .5); q = lambda z: M @ V(0, 0, z) + V(0, 0, .02); B.teil(rohr([q(z) for z in (0, .05, .17, .24, .27, .28)], [.01, .05, .17, .18, .15, .01], 24), .62, .35, winkel=40); B.teil(rohr([q(.175), q(.215)], [.184, .187], 24), ROT_, GOLD); B.teil(rohr([q(.27), q(.4)], [.022, .018], 10), .3, .35)
    B.teil(rohr([V(.16 + .1 * cos(w) * (1 + w * .05), -.16 + .1 * sin(w), .02) for w in np.linspace(0, 11, 40)], [.009] * 40, 5), .85, .3)
def maskeh(B):
    """Die linke Haelfte einer weissen Maske, in der Mitte gerissen"""
    P = [[V(-.24 * sin(pi / 2 * u) * (1 - .35 * abs(v) ** 2.4) + .018 * sin(v * 19) * (1 - u), .3 * v, .05 + .13 * cos(pi / 2 * u) * (1 - .5 * v * v)) for u in np.linspace(0, 1, 9)] for v in np.linspace(-1, 1, 15)]; B.teil(platte(P, .016), .97, .2, winkel=60)
    B.teil(kugel((-.1, .07, .15), (.045, .016, .014), 14, 8), .03, 0); B.teil(rohr([V(-.03, -.13, .165), V(-.09, -.145, .15)], [.01, .005], 6), ROT_, GOLD); B.teil(rohr([V(-.24, .03, .05), V(-.34, .0, .02), V(-.38, -.12, .02)], [.01] * 3, 5), ROT_, GOLD)
def lampe(B):
    """Kleine Puppenlaterne mit Haken"""
    for x in (-.13, .13):
        for y in (-.13, .13): B.teil(rohr([V(x, y, 0), V(x, y, .42)], [.015, .015], 6), .12, .35)
    B.teil(quader((0, 0, .03), (.32, .32, .05)), .14, .35, winkel=40); B.teil(quader((0, 0, .41), (.34, .34, .04)), .14, .35, winkel=40); B.teil(quader((0, 0, .22), (.235, .235, .33)), .97, GLUT, winkel=40)
    for z in (.15, .29): [B.teil(quader((s * .122 * (1 - k), s * .122 * k, z), (.014 + .23 * k, .014 + .23 * (1 - k), .014)), .12, .35) for s in (1, -1) for k in (0, 1)]
    B.teil(rohr([V(0, 0, .42), V(0, 0, .5), V(.05, 0, .55), V(.09, 0, .5)], [.014] * 4, 6), .2, .2)
def buch(B):
    """Aufgeschlagenes Rechnungsbuch, mit Faden gebunden"""
    for s in (1, -1):
        P = [[V(s * x, y, .03 + .05 * sin(min(1., x / .3) * pi * .8)) for x in np.linspace(.0, .32, 8)] for y in np.linspace(-.22, .22, 5)]; B.teil(platte(P, .03), .94, .2, winkel=50); B.teil(quader((s * .165, 0, .012), (.34, .47, .016)), .18, .3, winkel=40)
        for i in range(5): x = .06 + .05 * i; B.teil(quader((s * x, .02, .052 + .05 * sin(min(1., x / .3) * pi * .8)), (.012, .3 - .05 * (i * 7 % 3), .004)), .08 if (i, s) != (3, 1) else ROT_, 0 if (i, s) != (3, 1) else GOLD, winkel=30)
    for y in (-.16, 0, .16): B.teil(rohr([V(-.02, y, .05), V(.02, y, .05)], [.012] * 2, 6, seite=(0, 1, 0)), ROT_, GOLD)
def skizze(B):
    """Zerknittertes Blatt mit einem Gesicht in wenigen Strichen"""
    h = lambda x, y: .03 + .018 * sin(x * 17 + 1) * sin(y * 13) + .05 * max(0., abs(x) * 2.9 - .72) ; B.teil(platte([[V(x, y, h(x, y)) for x in np.linspace(-.27, .27, 11)] for y in np.linspace(-.33, .33, 13)], .008), .97, .2, winkel=50)
    z = lambda P, r=.009, t=.05, a=0: B.teil(rohr([V(x, y, h(x, y) + .012) for x, y in P], [(r, .004)] * len(P), 6), t, a)
    z([(.13 * cos(w), .03 + .17 * sin(w)) for w in np.linspace(.5, TAU - .9, 24)], .01); z([(-.07, .07), (-.045, .078), (-.02, .07)], .012); z([(.03, .07), (.055, .08), (.08, .07)], .012); z([(0, .05), (.014, .0), (-.004, -.01)], .007); z([(-.04, -.06), (0, -.068), (.05, -.055)], .008); z([(-.13, .12), (-.05, .23), (.06, .21), (.13, .1)], .018)
    z([(-.15, -.23), (-.05, -.235), (.03, -.225)], .006); z([(-.12, -.27), (.0, -.275), (.1, -.265)], .006); z([(.15, -.26), (.2, -.22), (.17, -.27)], .014, ROT_, GOLD)
# ---- Die ganze Katze. Massstab 1: Schulterhoehe etwa .33
def kz_leib(B):
    f = lambda v: v * V(1 - .12 * v[1], 1, 1); B.teil(kugel((0, .0, 0), (.115, .29, .125), 24, 18, f), .07, .6, winkel=60); B.teil(kugel((0, .2, .015), (.1, .12, .115), 18, 12), .07, .6, winkel=60); B.teil(kugel((0, .27, -.03), (.062, .05, .07), 14, 10), .93, .3, winkel=60)
def kz_kopf(B):
    """Gelenk im Nacken"""
    o = V(0, .1, .07); B.teil(kugel(o, (.115, .105, .1), 22, 14), .07, .6, winkel=60); B.teil(rohr([(0, -.03, -.03), o], [.07, .07], 12), .07, .6)
    for s in (1, -1):
        B.teil(straehne(o + V(s * .065, -.01, .06), o + V(s * .08, -.01, .12), o + V(s * .088, -.02, .185), .045, .022, (1, 0, 0)), .07, .5); B.teil(straehne(o + V(s * .066, .005, .065), o + V(s * .079, .005, .11), o + V(s * .086, -.003, .155), .022, .01, (1, 0, 0)), .7, 0)
        B.teil(kugel(o + V(s * .045, .088, .015), (.022, .012, .016), 10, 8), .97, GLUT); B.teil(kugel(o + V(s * .045, .099, .015), (.005, .005, .014), 8, 6), .03, 0)
        for i in range(3): B.teil(rohr([o + V(s * .03, .1, -.025), o + V(s * .14, .1, -.02 + .022 * (i - 1)), o + V(s * .2, .08, -.035 + .035 * (i - 1))], [.0035, .003, .001], 4), .9, 0)
    B.teil(kugel(o + V(0, .095, -.025), (.036, .024, .024), 12, 8), .93, 0); B.teil(kugel(o + V(0, .118, -.015), (.011, .008, .008), 8, 6), .3, 0)
    B.teil(rohr([V(cos(w) * .085, .03 + .03 * sin(w), .0 + sin(w) * .07) for w in np.linspace(0, TAU, 25)], [.013] * 25, 6), .55, GOLD); B.teil(kugel((0, .085, -.055), (.022, .022, .022), 10, 8), .55, GOLD)
def kz_bein(B):
    """Gelenk oben, .24 lang, Pfote weiss"""
    B.teil(rohr([(0, 0, .03), (0, -.01, -.08), (0, .006, -.17), (0, .0, -.215)], [.055, .045, .03, .03], 10), .07, .5); B.teil(kugel((0, .018, -.222), (.034, .045, .024), 10, 8), .93, 0)
def kz_schwanz(B): B.teil(rohr([(0, .01, 0), (0, -.07, 0), (0, -.15, 0)], [.03, .031, .028], 10), .07, .5)
def kz_spitze(B): B.teil(rohr([(0, .01, 0), (0, -.07, 0), (0, -.13, 0), (0, -.16, 0)], [.029, .032, .022, .004], 10), .93, .3)
# ---- Spatz
def vg_leib(B):
    B.teil(kugel((0, 0, .1), (.06, .1, .06), 14, 10), .5, .35, winkel=60); B.teil(kugel((0, .0, .085), (.052, .09, .05), 14, 10), .93, .2, winkel=60); B.teil(kugel((0, .085, .15), (.045, .048, .043), 12, 10), .35, .35, winkel=60); B.teil(rohr([(0, .12, .148), (0, .165, .14)], [.014, .002], 6), .1, 0)
    for s in (1, -1): B.teil(kugel((s * .034, .105, .158), (.008, .008, .009), 6, 5), .02, 0); B.teil(kugel((s * .032, .09, .135), (.018, .02, .014), 8, 6), .93, 0); B.teil(rohr([(s * .02, .0, .05), (s * .022, .01, .0)], [.006, .005], 5), .15, 0)
    B.teil(platte([[V(x * (1 + y * -2.), y, .1 - y * .05) for x in (-.022, 0, .022)] for y in (-.07, -.2)], .008), .25, .3)
def vg_fluegel(B):
    """Rechter Fluegel, Gelenk an der Schulter, reicht nach +x"""
    B.teil(platte([[V(x, y0 + (y1 - y0) * k, .0) for k in (0, .5, 1)] for x, y0, y1 in ((0, .05, -.06), (.08, .055, -.085), (.15, .02, -.08), (.21, -.05, -.075))], .008), .3, .35)
# ---- The Copybook: schraeges Schreibpult, darauf ein Bogen mit fuenf geuebten Strichen, Tuschschale, Pinsel, Papierstapel
def heftpult(B):
    K = rot(V(1, 0, 0), .3); q = lambda x, y, z=0.: V(0, 0, .74) + K @ V(x, y, z); B.teil(quader(q(0, 0, -.03), (1.5, .92, .07), K), .22, .35, winkel=40)
    for x in (-.64, .64): B.teil(quader((x, .3, .42), (.1, .12, .84)), .17, .35, winkel=40); B.teil(quader((x, -.34, .3), (.1, .12, .6)), .17, .35, winkel=40); B.teil(quader((x, 0, .06), (.12, .95, .1)), .2, .35, winkel=40)
    B.teil(quader(q(0, -.44, .03), (1.5, .04, .06), K), .15, .35, winkel=40); B.teil(quader(q(-.06, .02, .012), (1.16, .76, .012), K), .97, .2, winkel=40)
    for i, P in enumerate((((-.14, .2), (.12, .22)), ((.0, .26), (-.01, -.2)), ((.1, .22), (-.02, .0), (-.14, -.2)), ((-.1, .2), (.02, .02), (.15, -.2)), ((-.12, -.1), (.04, -.14), (.1, .02)))):
        x0 = -.5 + .22 * i; n = 14; R_ = [np.array(P[0]) + (np.array(P[-1]) - np.array(P[0])) * t if len(P) == 2 else (1 - t) ** 2 * np.array(P[0]) + 2 * t * (1 - t) * np.array(P[1]) + t * t * np.array(P[2]) for t in np.linspace(0, 1, n)]
        B.teil(rohr([q(x0 + .62 * p[0], .04 + p[1], .024) for p in R_], [((.03 - .018 * t) * (1 + .25 * sin(9 * t)), .004) for t in np.linspace(0, 1, n)], 8, seite=tuple(K @ V(0, 0, 1))), ROT_ if i == 4 else .04, GOLD if i == 4 else 0)
    B.teil(rohr([q(.62, .2, z) for z in (.0, .05, .06, .03)], [.07, .09, .075, .01], 16), .85, .25); B.teil(rohr([q(.62, .2, .035), q(.62, .2, .042)], [.07, .07], 14), .03, 0)
    B.teil(rohr([q(.56, -.3, .03), q(.68, .02, .05)], [.014, .012], 8), .5, .35); B.teil(rohr([q(.56, -.3, .03), q(.53, -.385, .026)], [.022, .002], 8), .05, .2)
    for i in range(6): B.teil(quader((-.98 + .012 * (i % 3), .1, .02 + .035 * i), (.46, .6, .03), rot(V(0, 0, 1), .1 * sin(i * 2.))), .93 - .05 * (i % 2), .2, winkel=40)
# ---- Spirit: was um den Ninja schwebt
def ge_falter(B):
    """Rechter Fluegel, Gelenk am Leib"""
    for P, t in ((((0, .01), (.05, .075), (.12, .1), (.125, .04), (.06, -.005)), 0), (((0, -.005), (.06, -.005), (.095, -.05), (.05, -.095), (.01, -.05)), 0)): B.teil(([V(x, y, 0.) for x, y in P] + [V(x, y, .004) for x, y in P], [tuple(range(5)), tuple(range(9, 4, -1))] + [(i, 5 + i, 5 + (i + 1) % 5, (i + 1) % 5) for i in range(5)]), .5, .9, winkel=20)
    B.teil(kugel((.085, .058, .004), (.014, .014, .003), 8, 6), .97, 0); B.teil(rohr([(0, .05, 0), (0, -.06, 0)], [.008, .005], 6), .05, 0)
def ge_zettel(B):
    B.teil(platte([[V(x, 0, z) for x in (-.05, 0, .05)] for z in np.linspace(.13, -.13, 5)], .006), .96, .2)
    for z, b in ((.08, .03), (.05, .035), (.0, .008), (-.05, .03), (-.08, .02)):
        for s in (1, -1): B.teil(quader((0, s * .006, z), (b * 2, .003, .014 if b > .01 else .07)), ROT_ if z == .05 else .06, GOLD if z == .05 else 0, winkel=30)
def ge_kranich(B):
    """Gefalteter Kranich ohne Fluegel: Rumpf, langer Hals mit Schnabel, spitzer Schwanz"""
    B.teil(platte([[V(x, y, z) for x in (-.03, 0, .03)] for y, z in ((.07, .0), (.0, -.03), (-.07, .0))], .006), .97, .2); B.teil(platte([[V(x * .6, y, z) for x in (-.03, 0, .03)] for y, z in ((.05, .0), (.11, .07), (.13, .11))], .006), .95, .2)
    B.teil(rohr([(0, .13, .11), (0, .175, .085)], [.011, .002], 5), .55, GOLD); B.teil(platte([[V(x * (1 - k), -.05 - .13 * k, .0 + .09 * k) for x in (-.03, 0, .03)] for k in (0, .5, .98)], .006), .93, .2)
def ge_schwinge(B):
    """Rechter Fluegel, Gelenk am Rumpf, reicht nach +x"""
    B.teil(platte([[V(x, y0 + (y1 - y0) * k, .012 * (k == .5)) for k in (0, .5, 1)] for x, y0, y1 in ((0, .05, -.05), (.08, .035, -.045), (.19, -.03, -.05))], .005), .97, .2); B.teil(quader((.07, -.005, .006), (.03, .03, .003)), ROT_, GOLD, winkel=30)
def ge_licht(B):
    B.teil(rohr([V(.012 * sin(z * 30), 0, z) for z in np.linspace(-.05, .13, 12)], [.052 * math.sqrt(max(0., 1 - ((z + .0) / .055) ** 2)) + .003 if z < .0 else .055 * (1 - z / .13) ** 1.4 + .001 for z in np.linspace(-.05, .13, 12)], 14), .97, GLUT, winkel=60)
def ge_blatt(B): B.teil(platte([[V(x * (.35 + .65 * sin(pi * min(1, v + .15))), .07 * v - .03, .012 * x * x * 900 * .01) for x in (-.032, 0, .032)] for v in np.linspace(0, 1, 5)], .004), .5, .9)
def sperre(B):
    """Ein Stueck Absperrung, 2.6 m: zwei Pfosten, durchhaengendes Strohseil, gefaltete Papierstreifen, ein Siegel"""
    for s in (1, -1): B.teil(rohr([(s * 1.3, 0, 0), (s * 1.3, 0, 1.06)], [.06, .05], 10), .2, .35); B.teil(rohr([(s * 1.3, 0, 1.04), (s * 1.3, 0, 1.12)], [.075, .05], 10), .1, .35); B.teil(quader((s * 1.3, 0, .05), (.3, .3, .1)), .3, .35, winkel=40)
    h = lambda x: .78 + .18 * (x / 1.3) ** 2; X = np.linspace(-1.3, 1.3, 40)
    for k in (0, pi): B.teil(rohr([(x, .026 * cos(x * 16 + k), h(x) + .026 * sin(x * 16 + k)) for x in X], [.034] * 40, 7), .74, .3, winkel=50)
    for i, x in enumerate((-.92, -.46, .46, .92)):
        for j in range(3): o = V(x + (.045 if j % 2 else -.02), .05 + .012 * j, h(x) - .09 - .13 * j); B.teil(quader(o, (.13, .008, .15), rot(V(0, 1, 0), .16 if j % 2 else -.16)), .97, .2, winkel=30)
    B.teil(quader((0, .05, .6), (.24, .012, .34)), .96, .2, winkel=30); B.teil(quader((0, .06, .6), (.15, .012, .15)), ROT_, GOLD, winkel=30); B.teil(quader((0, -.05, .6), (.24, .012, .34)), .96, .2, winkel=30); B.teil(quader((0, -.06, .6), (.15, .012, .15)), ROT_, GOLD, winkel=30)
def er_schirm(B):
    """Wandschirm, sechs Felder im Zickzack, je .78 breit, Papier mit schmalem Rahmen und roten Ecken"""
    for i in range(6):
        w = .3 * (1 if i % 2 == 0 else -1); R = rot(V(0, 0, 1), w); o = V((i - 2.5) * .74, 0, 0); q = lambda x, y, z: o + R @ V(x, y, 0) + V(0, 0, z)
        B.teil(quader(q(0, 0, .98), (.72, .03, 1.6), R), .97, .2, winkel=30); B.teil(quader(q(0, .004, .98), (.68, .036, .04), R), .9, .2, winkel=30)
        for x in (-.375, .375): B.teil(quader(q(x, 0, .95), (.04, .06, 1.86), R), .1, .35, winkel=40)
        for z in (.15, 1.8): B.teil(quader(q(0, 0, z), (.76, .06, .05), R), .1, .35, winkel=40)
        for x in (-.345, .345):
            for z in (.2, 1.75): B.teil(quader(q(x, -.02, z), (.08, .04, .08), R), ROT_, GOLD, winkel=40)
        for k in range(4): B.teil(quader(q(-.24 + .16 * k, -.016, .34 + .03 * sin(k * 2. + i)), (.12, .012, .018 + .01 * (k % 2)), R @ rot(V(0, 1, 0), .1 * sin(k + i))), .62, .2, winkel=30)
def blutdorn(B):
    """Ein Dorn aus geronnenem Blut, 1 m hoch, mit zwei kleineren am Fuss und einer leuchtenden Kante"""
    for a, m, b, w in (((0, 0, -.12), (.05, 0, .45), (-.03, .02, 1.), .15), ((.1, .04, -.12), (.17, .05, .2), (.2, .08, .56), .095), ((-.09, -.05, -.12), (-.14, -.06, .16), (-.2, -.07, .42), .085)):
        B.teil(straehne(a, m, b, w, w * .7), .5, .9, winkel=20); a, m, b = (np.array(q, float) for q in (a, m, b)); o = V(0, w * .62, 0); B.teil(straehne(a + o, m + o * .8, b + V(0, .004, 0), w * .2, w * .2), .97, GLUT, winkel=20)
ALLE = {"blutdorn": blutdorn, "er_schirm": er_schirm, "sperre": sperre, "ge_falter": ge_falter, "ge_zettel": ge_zettel, "ge_kranich": ge_kranich, "ge_schwinge": ge_schwinge, "ge_licht": ge_licht, "ge_blatt": ge_blatt, "heftpult": heftpult, "fd_tisch": tisch, "fd_kamm": kamm, "fd_tusche": tusche, "fd_schluessel": schluessel, "fd_napf": napf, "fd_feder": feder, "fd_kreisel": kreisel, "fd_maske": maskeh, "fd_lampe": lampe, "fd_buch": buch, "fd_skizze": skizze, "kz_leib": kz_leib, "kz_kopf": kz_kopf, "kz_bein": kz_bein, "kz_schwanz": kz_schwanz, "kz_spitze": kz_spitze, "vg_leib": vg_leib, "vg_fluegel": vg_fluegel}
if __name__ == "__main__":
    for n in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ALLE): B = Bau(); ALLE[n](B); B.schreib(n)
