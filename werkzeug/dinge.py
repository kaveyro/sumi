# Einzelstuecke fuer Begegnungen und Raumziele: Lampe, Tuschemotte, Spiegel, Glockenseil, Kiste, Bildrolle, Schirm.
# blender -b --factory-startup -P werkzeug/dinge.py -- [lampe motte spiegel seil kiste rolle schirm]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
WAHL = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]
import arena as A
from arena import *
from figuren import straehne
def lampe(B):
    """Standlaterne aus Papier: drei Beine, Rahmen, warmes Licht"""
    for i in range(3): w = TAU * i / 3 + .5; B.teil(rohr([(cos(w) * .36, sin(w) * .36, 0), (cos(w) * .16, sin(w) * .16, .72)], [.03, .024], 8), .2, .35)
    B.teil(rohr([(0, 0, .7), (0, 0, .76)], [.24, .24], 6), .16, .3, winkel=25)
    k = lambda t: math.sqrt(max(0., 1 - (t * 2 - 1) ** 2 * .7)); t = np.linspace(0, 1, 17); B.teil(rohr([(0, 0, .78 + .78 * x) for x in t], [.3 * k(x) * (1 + .03 * (i % 2)) for i, x in enumerate(t)], 20), .74, .95, winkel=50)
    B.teil(rohr([(0, 0, 1.55), (0, 0, 1.61)], [.19, .17], 8), .14, .3, winkel=25); B.teil(rohr([V(cos(w) * .12, 0, 1.62 + sin(w) * .12) for w in np.linspace(0, pi, 11)], [.014] * 11, 7), .2, .2)
def motte(B):
    """Nachtfalter aus nasser Tusche, Flug nach +y, Fluegel liegen flach"""
    B.teil(rohr([(0, .2, .02), (0, .12, .03), (0, -.02, .03), (0, -.24, 0)], [.02, .06, .055, .012], 10), .04, .3, kante=.8)
    for s in (1, -1):
        for y0, y1, l, t in ((.1, .26, .42, .1), (-.02, -.2, .32, .2)):
            P = [[V(s * (.03 + l * u), (y0 + (y1 - y0) * u) + v * (.09 + .1 * sin(pi * min(1, u * 1.1))) * (1 - .25 * u), .05 + .1 * u) for v in (-1, -.3, .4, 1)] for u in np.linspace(0, 1, 7)]; B.teil(platte(P, .008), t, .1, 0, kante=.6, winkel=40)
        B.teil(kugel((s * .28, .2, .15), (.045, .04, .008), 10, 6), .96, .95, kante=.3); B.teil(straehne((s * .015, .2, .05), (s * .05, .3, .1), (s * .12, .36, .12), .007, .004), .05, .3)
def spiegel(B):
    """Bronzespiegel auf einem Lackgestell, Blick nach -y"""
    B.teil(quader((0, 0, .06), (.9, .5, .12)), .14, .2, fase=.03)
    for s in (1, -1): B.teil(rohr([(s * .34, .06, .1), (s * .42, .05, .6), (s * .5, .02, 1.05)], [.035, .03, .022], 8), .16, .3)
    c = V(0, 0, 1.02); M = rot((1, 0, 0), .16); B.teil(rohr([c + M @ V(0, y, 0) for y in (.05, .03, -.03, -.05)], [.5, .54, .54, .5], 40), .6, .2, winkel=25); B.teil(rohr([c + M @ V(0, y, 0) for y in (-.045, -.056)], [.45, .45], 40), .98, .95, winkel=25)
    for i in range(8): w = TAU * i / 8; B.teil(kugel(c + M @ V(cos(w) * .5, -.05, sin(w) * .5), .026, 10, 8), .2, .2)
def seil(B):
    """Kleiner Glockenstuhl mit dickem Strick"""
    for s in (1, -1): B.teil(rohr([(s * .8, 0, -.05), (s * .62, 0, 2.35)], [.085, .07], 10), .24, .35)
    B.teil(quader((0, 0, 2.38), (1.9, .18, .16)), .2, .35, fase=.02); B.teil(quader((0, 0, 1.7), (1.35, .08, .1)), .28, .35, fase=.01)
    B.teil(rohr([(0, 0, z) for z in (2.28, 2.24, 2.1, 1.86, 1.8)], [.05, .17, .22, .26, .3], 24), .42, .2, winkel=30)
    for z in (1.9, 2.05): B.teil(rohr([(0, 0, z - .012), (0, 0, z + .012)], [.262, .262] if z < 2 else [.237, .237], 24), .8, .2)
    seil_(B, [(0, 0, 1.85), (.02, -.04, 1.3), (-.02, -.06, .8), (.02, -.05, .42)], .042, .85); B.teil(kugel((.02, -.05, .36), (.08, .08, .09), 12, 10), .9, .6)
    for i in range(7): w = TAU * i / 7; B.teil(straehne((.02, -.05, .32), (.02 + cos(w) * .05, -.05 + sin(w) * .05, .22), (.02 + cos(w) * .08, -.05 + sin(w) * .08, .08), .02, .01), .8, .6)
def kiste(B):
    """Offene Lackkiste, innen leuchtet Papier"""
    B.teil(quader((0, 0, .22), (1.0, .6, .44)), .12, .2, fase=.03); B.teil(quader((0, 0, .435), (.86, .46, .02)), .97, .95)
    M = rot((1, 0, 0), .95); B.teil(quader(V(0, .36, .66), (1.02, .08, .6), M), .14, .2, fase=.025)
    for x in (-.34, .34): B.teil(quader((x, 0, .22), (.07, .64, .47)), .62, .2, fase=.01)
    B.teil(quader((0, -.31, .32), (.16, .03, .18)), .7, .2, fase=.01)
    for i in range(4): B.teil(rohr([(-.3 + .2 * i, -.12 + .06 * i, .5), (-.1 + .18 * i, .06, .54 + .03 * i)], [.05, .05], 12), .93 - .1 * (i % 2), .2)
def rolle(B):
    """Ausgerolltes Bild auf einem Staender, Blick nach -y"""
    for s in (1, -1): B.teil(rohr([(s * .3, .3, 0), (0, 0, 1.75)], [.025, .02], 7), .2, .35)
    B.teil(rohr([(0, -.3, 0), (0, 0, 1.75)], [.025, .02], 7), .2, .35); f = lambda z: -.1 - .1 * (1.6 - z)
    B.teil(platte([[V(x, f(z), z) for x in (-.36, 0, .36)] for z in np.linspace(.42, 1.6, 8)], .012), .97, .2); B.teil(platte([[V(x, f(z) - .012, z) for x in (-.27, 0, .27)] for z in np.linspace(.62, 1.42, 6)], .006), .82, .95)
    for z in (.42, 1.6): B.teil(rohr([(-.44, f(z), z), (.44, f(z), z)], [.035, .035], 10), .14, .2); [B.teil(kugel((s * .46, f(z), z), .045, 10, 8), .7, .2) for s in (1, -1)]
def schirm(B):
    """Aufgespannter Papierschirm, am Boden stehend, leicht gekippt"""
    M = rot((1, .3, 0), .42); o = V(0, 0, .1); T = lambda p: o + M @ V(*p); B.teil(rohr([T((0, 0, 0)), T((0, 0, 1.75))], [.022, .018], 8), .3, .35); n = 24
    B.teil((np.array([T((0, 0, 1.72))] + [T((cos(TAU * i / n) * r, sin(TAU * i / n) * r, 1.72 - .26 * (r / 1.05) ** 1.5 - .02 * (i % 2))) for r in (.35, .7, 1.05) for i in range(n)] + [T((0, 0, 1.66))] + [T((cos(TAU * i / n) * 1.04, sin(TAU * i / n) * 1.04, 1.44)) for i in range(n)]), [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)] + [(1 + j * n + i, 1 + (j + 1) * n + i, 1 + (j + 1) * n + (i + 1) % n, 1 + j * n + (i + 1) % n) for j in range(2) for i in range(n)] + [(3 * n + 1, 3 * n + 2 + (i + 1) % n, 3 * n + 2 + i) for i in range(n)]), lambda p: .2 if .62 < np.linalg.norm((np.array(p) - T((0, 0, 1.6)))) < .84 else .92, .2, winkel=18)
    B.teil(kugel(T((0, 0, 1.76)), .05, 10, 8), .14, .2)
def grab(B): """Gefegtes Grab mit frischem Papier"""; grabstein.__wrapped__(B, V(0, 0, 0), 1.35, 0)
STUECKE = {f.__name__: f for f in (grab, lampe, motte, spiegel, seil, kiste, rolle, schirm)}
if __name__ == "__main__":
    for w in WAHL or STUECKE: A.anfang(5); B = A.Bau(); STUECKE[w](B); B.schreib(w)
