# Was die sechs Endmeister hinterlassen. Griff im Ursprung, Klinge nach oben, Schneide nach -y: dieselbe Lage wie bei allen Waffen des Ninja.
# blender -b --factory-startup -P werkzeug/meisterwaffen.py -- [mw_glocke mw_weiss mw_spieler mw_archivar mw_regent mw_faehrmann]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
MEINS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]
import meer, hof, krieger, theater
from meer import *
def klein(f, k, hebe=0.):
    def g(B):
        f(B); B.L["pos"] = [p * k + np.array((0, hebe, 0)) for p in B.L["pos"]]
    return g
mw_glocke = klein(krieger.glockenhammer, .8)
mw_faehrmann = klein(meer.ruder, .7, .08)
def mw_weiss(B):
    """Die blasse Klinge: weiss bis in den Griff, rote Kordel, ein Riss aus Tusche laeuft durch den Stahl"""
    hof.blatt_(B, .05, .62, .034, .06); B.teil(rohr([(0, .0 + .06 * u * u, .08 + .5 * u) for u in np.linspace(0, 1, 15)], [(.0105, .004 + .003 * (i % 3)) for i in range(15)], 6), .05, 0)
    B.teil(rohr([(0, 0, .03), (0, 0, .052)], [(.03, .046)] * 2, 6, eck=.7), .04, 0); B.teil(rohr([(0, 0, z) for z in np.linspace(-.24, .03, 21)], [(.0155 + .003 * (i % 2), .02 + .003 * (i % 2)) for i in range(21)], 9), .97, .5, winkel=25)
    for s in (1, -1): B.teil(straehne((0, .01, -.24), (s * .03, .06, -.32), (s * .05, .05, -.5), .014, .006), .62, GOLD)
    B.teil(kugel((0, 0, -.25), (.022, .026, .02), 12, 8), .62, GOLD)
def mw_spieler(B):
    """Kleines Fuehrungskreuz mit Sichel: zwei Querhoelzer, Faeden mit Haken"""
    B.teil(rohr([(0, 0, z) for z in np.linspace(-.3, .42, 27)], [(.017 + .003 * (i % 2), .02 + .003 * (i % 2)) for i in range(27)], 9), .2, .55, winkel=25)
    for z, l in ((.2, .13), (.36, .2)):
        B.teil(rohr([(0, -l, z), (0, 0, z + .015), (0, l, z)], [(.011, .016)] * 3, 8), .24, .35, winkel=30)
        for s in (1, -1): B.teil(rohr([(0, s * l - .01, z), (0, s * l + .01, z)], [.022] * 2, 10), .62, GOLD); B.teil(rohr([(0, s * l, z), (.02 * s, s * l * .9, z - .14), (.01, s * l * .95, z - .25)], [.003] * 3, 5), .97, 0)
    n = 15; B.teil(platte([[V(0, .02 - .46 * sin(pi / 2 * u) ** .95 + y * .004, .44 - .2 * u ** 2.1 + y * .04 * (1 - u ** 2.4)) for y in (-1, 0, 1)] for u in np.linspace(0, 1, n)], .014), .97, 1., winkel=20)
    for z in (.405, -.3): B.teil(rohr([(0, 0, z - .014), (0, 0, z + .014)], [.03, .03], 12), .62, GOLD)
def mw_archivar(B):
    """Aufgefaechertes Buch: elf Seiten mit verkohltem Rand, am Ruecken ein Band"""
    n = 11; w0, w1 = rad(-62), rad(62); P = lambda w, r, x: V(x, -sin(w) * r, cos(w) * r)
    for i in range(n):
        w = w0 + (w1 - w0) * i / (n - 1); L = .6 + .05 * sin(i * 2.7); b = .15; x = .009 * (i % 3 - 1); rd = lambda q, r: 1 - .06 * abs(sin(q * 23 + i)) if r > .9 else 1
        for r0, r1, ton, art in ((.16, .84, .97 if i % 2 else .88, .2), (.84, .95, .3, .4), (.95, 1.04, .05, 0)):
            B.teil(platte([[P(w + b * v * (.5 + .5 * r), L * r * rd(v, r), x + .004 * sin(v * 5 + i)) for v in np.linspace(-1, 1, 7)] for r in (r0, (r0 + r1) / 2, r1)], .005), ton, art, winkel=18)
        B.teil(rohr([P(w - .02 + .02 * k, L * (.9 + .015 * sin(k * 9 + i)), x + .006) for k in np.linspace(-5, 5, 9)], [.005] * 9, 5), .97, GLUT)
        for z in (.36, .46, .56, .66): B.teil(rohr([P(w - b * .55, L * z, x + .0055), P(w + b * (.1 + .3 * ((i * 3 + int(z * 50)) % 3)), L * z, x + .0055)], [.0035] * 2, 4), .1, 0)
    B.teil(rohr([(-.024, 0, 0), (.024, 0, 0)], [.03] * 2, 12), .62, GOLD); B.teil(rohr([(0, 0, -.16), (0, 0, .05)], [(.018, .03)] * 2, 8), .07, .55); B.teil(straehne((0, .01, -.16), (.02, .07, -.26), (0, .05, -.44), .02, .006), .62, GOLD)
def mw_regent(B):
    """Hofklinge mit zwei Gesichtern am Stichblatt"""
    hof.blatt_(B, .1, 1.0, .046, .07); B.teil(platte([[V(s * .0115, .07 * u * u - .008, .1 + .9 * u) for s in (-1, 1)] for u in np.linspace(.03, .78, 9)], .009), .62, GOLD)
    for i in range(5): w = pi * i / 4; B.teil(kugel((0, cos(w) * .07, .07 + sin(w) * .03), (.02, .03, .022), 12, 8), .62, GOLD)
    for s in (1, -1):
        B.teil(kugel((s * .02, 0, .085), (.02, .034, .046), 16, 11), .97, .1)
        for y in (-.013, .013): B.teil(kugel((s * .038, y, .095), (.005, .0075, .0035), 8, 6), .04, 0)
        B.teil(kugel((s * .038, 0, .068), (.005, .007, .004), 8, 6), .62, GOLD)
    B.teil(rohr([(0, 0, z) for z in np.linspace(-.29, .05, 19)], [(.016 + .003 * (i % 2), .021 + .003 * (i % 2)) for i in range(19)], 9), .95, .5, winkel=25); B.teil(rohr([(0, 0, -.33), (0, 0, -.28)], [.027, .023], 10), .62, GOLD); B.teil(straehne((0, .01, -.32), (.01, .07, -.42), (0, .05, -.56), .02, .008), .62, GOLD)
if __name__ == "__main__":
    for n in MEINS or ("mw_glocke", "mw_weiss", "mw_spieler", "mw_archivar", "mw_regent", "mw_faehrmann"): anfang(5); B = Bau(); globals()[n](B); B.schreib(n)
