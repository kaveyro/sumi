# Drittes Gebiet: The White Pass. Fast leeres Papier: Schnee, ein paar Dinge, die herausschauen, sonst nichts.
# blender -b --factory-startup -P werkzeug/schnee.py -- [hang eissee kloster gipfel opferstein]
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
WAHL = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []; sys.argv = sys.argv[:1] + ["--"]
import arena as A
from arena import *
SCH = .985      # Ton des Schnees
def haube(B, p, rx, ry=None, h=.12, dreh=0.):
    """Schneekappe: oben rund, unten flach"""
    ry = rx if ry is None else ry; M = rot(UP, dreh); f = lambda v: V(v[0], v[1], max(v[2], -.12)) * (1 + .05 * sin(v[0] * 5 + p[0] * 3) * sin(v[1] * 4 + p[1]))
    vs, fs = kugel((0, 0, 0), (rx, ry, h), 22, 12, f); B.teil((vs @ M.T + V(*p), fs), SCH, .05, kante=.03, winkel=80)
def wehe(B, p, r, h, dreh=0., st=1.7):
    """Schneewehe: laenglicher Ruecken mit steiler Seite"""
    M = rot(UP, dreh); vs, fs = kugel((0, 0, 0), 1., 30, 16, lambda v: V(v[0] * st, v[1] * (1. if v[1] < 0 else .62), max(v[2], -.1)))
    B.teil(((vs * V(r, r, h)) @ M.T + V(p[0], p[1], p[2] - .02), fs), SCH, .05, kante=.02, winkel=80)
def felsen(B, p, r, ton=.45):
    fels(B, p, r, ton); haube(B, p + V(-.04 * r, .02 * r, r * .62), r * .72, r * .66, r * .34, A.Z.uniform(0, 3)); zyl(p, r * .92)
def leuchte(B, p, s=1., schief=0.):
    with ding("stein", p, .32, 1.95 * s):
        laterne(B, p, s, schief); haube(B, p + V(0, 0, 1.6 * s), .4 * s, .4 * s, .2 * s); haube(B, p + V(0, 0, .02), .6 * s, .52 * s, .16)
def halme(L, p, n=5):
    for _ in range(n):
        w = A.Z.uniform(0, TAU); d = V(cos(w), sin(w), 0) * A.Z.uniform(.1, .3); o = V(*p) + V(A.Z.normal(0, .1), A.Z.normal(0, .1), -.02); h = A.Z.uniform(.3, .75); q = np.cross(d / np.linalg.norm(d), UP) * .009
        L.viel([o - q, o + q, o + d * .6 + UP * h * .7, o + d + UP * h], .3, 0, .5, [0, 0, .5, 1], d + UP)
def grundriss(saat, tief=None):
    anfang(saat); B, R, L = A.Bau(), Roh(), Roh(); H = boden(B, False) if tief is None else None; return B, R, L, H, (lambda x, y: V(x, y, H(x, y)))
def gestreut(B, L, auf, n, wo=lambda x, y: True):
    """kleine Wehen und Halme rund um den Platz"""
    for _ in range(n):
        w = A.Z.uniform(0, TAU); r = A.Z.uniform(9.6, 16); q = (cos(w) * r, sin(w) * r)
        if wo(*q) and frei(q, .4): wehe(B, auf(*q), A.Z.uniform(.5, 1.5), A.Z.uniform(.12, .5), A.Z.uniform(-.5, .5))
    for _ in range(n * 2):
        w = A.Z.uniform(0, TAU); r = A.Z.uniform(4.5, 14); q = (cos(w) * r, sin(w) * r)
        if wo(*q) and frei(q, .2): halme(L, auf(*q), A.Z.integers(3, 8))
def kahl(B, L, p):
    k = len(KREIS); kiefer(B, L, p, True)
    for d, r in ((V(-2.1, .6, 2.7), .5), (V(1.9, -.3, 3.), .48), (V(-.4, .1, 4.3), .36), (V(-1., -.9, 3.3), .4)): haube(B, p + d, r, r * .55, .1, A.Z.uniform(0, 3))
    wehe(B, p + V(.2, -.5, 0), 1.1, .35, .3)

def hang():
    """The Long Drift: der Weg ist weg. Laternen und die Balken eines Tors schauen noch heraus"""
    B, R, L, H, auf = grundriss(211)
    for s in (1, -1): a = auf(s * 3.1, 11.) - UP * 1.2; o = a + V(-s * .2 + .5, .3, 4.3); B.teil(rohr([a, (a + o) / 2, o], [.27, .25, .22], 24), .3, .15); zyl((a[0], a[1]), .4)
    w = np.linspace(-1, 1, 17); kr = lambda t: .4 * abs(t) ** 2.6
    for z, l, br, ho, t in ((3.2, 4., .17, .15, .3), (3.5, 4.3, .26, .1, .1)): B.teil(rohr([V(t_ * l + .5, 11.3, z + kr(t_) + .1 * t_) for t_ in w], [(ho, br)] * 17, 20, seite=(0, 0, 1), eck=.35), t, .2, winkel=30)
    B.teil(rohr([V(t_ * 4.25 + .5, 11.3, 3.64 + kr(t_) + .1 * t_) for t_ in w], [(.1 * (1.1 - t_ ** 4), .3) for t_ in w], 14, seite=(0, 0, 1)), SCH, .05, kante=.03, winkel=60); B.teil(quader(V(.5, 11.2, 2.45), (6.4, .2, .3), rot((0, 1, 0), -.02)), .3, .15, fase=.02)
    for i, x in enumerate((-1.5, -.6, .4, 1.4, 2.3)): L.viel([V(x - .1, 11.06, 2.3), V(x + .1, 11.06, 2.3), V(x + .16, 11.0, 1.8), V(x - .04, 11.0, 1.8)], .97, 0, .5, [0, 0, 1, 1], V(0, -1, .2))
    for x, y, s, k in ((-3.4, 2.8, 1.05, .1), (3.9, 1.1, 1., -.14), (-4.6, -2.7, 1., .2), (2.6, -4.3, .95, -.08), (7.9, 5.1, 1.05, .05), (-7.6, 5.6, 1., -.1)): leuchte(B, auf(x, y) - UP * .18, s, k)
    for x, y, r in ((6.1, -3.2, .75), (-7.9, -.6, .9), (1.1, 5.9, .6), (9.8, -6.2, 1.1), (-10.1, -6.9, 1.), (11.2, 2.4, 1.3), (-11.6, 3.4, 1.4)): felsen(B, auf(x, y), r)
    kahl(B, L, auf(-9.2, 8.3)); kahl(B, L, auf(10.4, 9.)); kahl(B, L, auf(9.2, -1.6))
    for x, y, r, h, d in ((-2.2, -.4, 1.1, .22, .2), (4.6, -1.3, 1.2, .25, -.3), (-.6, 3.7, 1., .2, .1), (-5.4, .9, .9, .25, .4), (.4, -6.5, 1.2, .25, 0)): wehe(B, auf(x, y), r, h, d)
    for u in range(5): o = auf(-6.2 + .9 * u, -7.2 + .25 * sin(u * 2)); pfahl(B, o, A.Z.uniform(.4, .8), .07, False, .3); haube(B, o + UP * .6, .12, .12, .07); zyl(o, .15)
    gestreut(B, L, auf, 26, lambda x, y: not (abs(x) < 3 and y > 8)); fertig(B, R, L, "hang", "hang_laub")

def eissee():
    """Mirror Lake: zugefrorener See, ein Boot steckt fest, Risse im Eis"""
    B, R, L, _, _ = grundriss(223, 0); H = lambda x, y: (lambda r: glatt(9.9, 12., r) * .35 + glatt(12, 20, r) * (.9 + .8 * sin(x * .3 + 1) * sin(y * .26 + 2)))(math.hypot(x, y)); auf = lambda x, y: V(x, y, H(x, y)); nu, nr = 128, 46
    vs = []; rr = [9.6 + 24 * (j / nr) ** 1.5 for j in range(nr + 1)]
    for r in rr:
        for i in range(nu): w = TAU * i / nu; q = r + (.5 * sin(w * 5) + .35 * sin(w * 9 + 1) if r < 10.5 else 0); vs.append(V(cos(w) * q, sin(w) * q, H(cos(w) * q, sin(w) * q) + .03))
    k = lambda j, i: j * nu + i % nu; B.teil((np.array(vs), [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for j in range(nr) for i in range(nu)]), SCH, .05, kante=.02, winkel=80, wieder=False)
    m = 96; B.teil((np.array([V(0, 0, 0)] + [V(cos(TAU * i / m) * r, sin(TAU * i / m) * r, 0) for r in (3.5, 7., 10.8) for i in range(m)]), [(0, 1 + i, 1 + (i + 1) % m) for i in range(m)] + [(1 + j * m + i, 1 + (j + 1) * m + i, 1 + (j + 1) * m + (i + 1) % m, 1 + j * m + (i + 1) % m) for j in range(2) for i in range(m)]), .8, .1, kante=.02, winkel=80, wieder=False)
    def riss(p, w, l, b, t=0):      # verzweigter Riss
        P = [V(*p, .012)]; n = int(l / .35)
        for i in range(n): w += A.Z.normal(0, .28); P.append(P[-1] + V(cos(w), sin(w), 0) * .35)
        for i, (a, c) in enumerate(zip(P[:-1], P[1:])):
            if math.hypot(c[0], c[1]) > 9.6: break
            g = b * (1 - i / n) + .006; q = np.cross(UP, c - a); q = q / np.linalg.norm(q) * g; R.viel([a - q, c - q * .9, c + q * .9, a + q], .28 if t == 0 else .5, .05, .02, n=UP)
            if t < 2 and A.Z.random() < .2: riss(c[:2], w + A.Z.choice([-.8, .8]), l * .4, b * .6, t + 1)
    for p, w, l, b in (((-7, -2), .3, 9, .03), ((1, 7), -1.9, 8, .028), ((6, -5), 2.2, 7, .026), ((-3, 5), .9, 4, .02), ((3, 1), -.4, 5, .024), ((-5, -6), 1.1, 6, .022)): riss(p, w, l, b)
    for _ in range(26): w = A.Z.uniform(0, TAU); r = 9 * math.sqrt(A.Z.random()); p = V(cos(w) * r, sin(w) * r, .008); s = A.Z.uniform(.3, 1.3); R.viel([p + V(cos(a) * s * (1.6 + .3 * sin(3 * a + w)), sin(a) * s * (.5 + .1 * sin(5 * a)), 0) for a in np.linspace(0, TAU, 19)[:-1]], SCH, .05, .02, n=UP)      # verwehter Schnee auf dem Eis
    boot(B, R, L, V(-4.6, 2.2, .05), 4.2, .64, .7, .05, .2, .42); haube(B, V(-4.6, 2.2, .42), 1.5, .5, .16, .7); wehe(B, V(-4.9, 1.5, 0), 1., .22, .7)
    for x, y, h in ((4.2, 3.4, 1.3), (5.1, 2.7, .8), (4.9, 4.2, 1.6), (3.2, -4.2, .9), (-3.4, -4.9, 1.1)): pfahl(B, V(x, y, 0), h, .12, h > 1, .4); haube(B, V(x, y, h), .17, .17, .1); zyl((x, y), .25)
    for x, y, r in ((6.9, -2.2, .7), (-7.3, -3.2, .8)): felsen(B, V(x, y, 0), r)
    for i in range(13):      # Schollen am Rand, hochgeschoben
        w = TAU * i / 13 + A.Z.uniform(-.2, .2); r = A.Z.uniform(9.4, 10.3); s = A.Z.uniform(.5, 1.); M = rot((cos(w + 1.57), sin(w + 1.57), 0), -A.Z.uniform(.2, .5)); P = np.array([V(cos(a) * s * A.Z.uniform(.8, 1.1), sin(a) * s * .8, 0) for a in np.linspace(0, TAU, 7)[:-1]])
        if abs(cos(w)) * r < 4 and sin(w) > 0: continue
        vs = np.vstack([P @ M.T, (P - UP * .16) @ M.T]) + V(cos(w) * r, sin(w) * r, .2); n = 6; B.teil((vs, [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(j, n + j, n + (j + 1) % n, (j + 1) % n) for j in range(n)]), .9, .2, winkel=30)
    for x, y, n in ((-9.4, 6.4, 46), (9.6, 6.1, 40), (-10.3, -4.4, 30), (10.1, -5.3, 34)): [halme(L, V(x + A.Z.normal(0, .9), y + A.Z.normal(0, .6), .1), 4) for _ in range(n)]
    leuchte(B, auf(-3.4, 10.6), 1.1, .05); leuchte(B, auf(3.4, 10.6), 1.1, -.07); leuchte(B, auf(10.9, .4), 1., .1); leuchte(B, auf(-11., 1.2), 1., -.06); kahl(B, L, auf(-10.6, 10.2)); kahl(B, L, auf(11.2, 9.4))
    for x, y, r in ((13, -3, 1.6), (-13, -7, 1.5), (0, 15, 2.2)): felsen(B, auf(x, y), r)
    fertig(B, R, L, "eissee", "eissee_laub")

def schneedach(B, a, b, z, br, h):
    dach(B, a, b, z, br, h); d = b - a; Lg = np.linalg.norm(d); d = d / Lg; q = np.cross(UP, d)
    for s in (1, -1):
        f = lambda x, t: a + d * x + q * s * br * t + UP * (z + .16 + h * (1 - t ** .72) + .22 * (abs(x / Lg - .5) * 2) ** 4 * t + .03 * sin(x * 3 + t * 4)); B.teil(platte([[f(x, t) for x in np.linspace(-.42, Lg + .42, 21)] for t in np.linspace(.0, .93, 9)], .16), SCH, .05, kante=.03, winkel=70)
def mauer_(B, R, a, b):
    mauer(B, R, a, b); d = b - a; Lg = np.linalg.norm(d); n = max(5, int(Lg / .5)); B.teil(rohr([a + d * i / (n - 1) + UP * (WAND + .03 * sin(i * 2.3)) for i in range(n)], [(.13 + .03 * sin(i * 1.7), .55) for i in range(n)], 12, seite=(0, 0, 1)), SCH, .05, kante=.03, winkel=80)
def kloster():
    """The Mute Monastery: Hof eines verlassenen Klosters. Nur die Feuer brennen noch"""
    B, R, L, H, auf = grundriss(229); n = 11.
    mauer_(B, R, V(-13, n, 0), V(-3.1, n, 0)); mauer_(B, R, V(3.1, n, 0), V(13, n, 0)); mauer_(B, R, V(-12.2, -5, 0), V(-12.2, 10.5, 0)); mauer_(B, R, V(12.2, -5, 0), V(12.2, 10.5, 0))
    for x in (-2.7, 2.7):
        for y in (n - .7, n + .9): B.teil(rohr([V(x, y, -.1), V(x, y, 3.3)], [.24, .22], 22), .3, .35)
        zyl((x, n - .7), .4); haube(B, V(x, n - .8, 0), .5, .45, .2)
    for y in (n - .7, n + .9): B.teil(quader(V(0, y, 3.1), (6.6, .3, .42)), .28, .35, fase=.03)
    schneedach(B, V(-3.7, n + .1, 0), V(3.7, n + .1, 0), 3.4, 2.3, 1.35)
    for i in range(12): B.teil(quader(V(-2.35 + i * .427, n + .55, 1.45), (.41, .1, 2.9)), A.Z.uniform(.22, .34), .35, fase=.01)
    for x in np.arange(-2.3, 2.4, .5): zyl((x, n + .5), .35)
    for i in range(7):      # Reihe stiller Figuren mit Schneehauben
        for s in (1, -1): p = V(s * 8.9, -3.6 + i * 1.7, 0); jizo(B, p, 1.15); haube(B, p + UP * .84, .17, .17, .1); haube(B, p + V(0, -.1, 0), .36, .3, .12)
    for x, y in ((-4.4, 1.6), (4.4, 1.6), (-4.4, -3.9), (4.4, -3.9)): feuerkorb(B, L, V(x, y, 0))
    for x, y, s, k in ((-2.1, 5.9, 1.1, .04), (2.1, 5.9, 1.1, -.05), (0., -1.2, 1.15, .02)): leuchte(B, V(x, y, -.08), s, k)
    for x in (-10.6, -6.2, 6.2, 10.6): banner(B, L, V(x, 9.7, 0), 0., .97, 3.6)
    g = V(7.1, 6.8, 0)
    with ding("holz", g, 1.1, 2.9):      # Glockenstuhl, die Glocke fehlt
        for x in (-.9, .9): pfosten(B, g + V(x, 0, -.1), g + V(x * .82, 0, 2.7), .11, .28)
        balken_(B, g + V(-1.2, 0, 2.7), g + V(1.2, 0, 2.7), .2); haube(B, g + V(0, 0, 2.82), 1.25, .2, .13); seil_(B, [g + V(0, 0, 2.6), g + V(.03, 0, 1.9), g + V(0, 0, 1.5)], .03, .8); [zyl(g + V(x, 0, 0), .28) for x in (-.9, .9)]
    for x, y, r, h, d in ((-9.9, 8.8, 1.6, .7, .2), (9.9, 8.9, 1.5, .6, -.3), (-6.4, -6.6, 1.3, .3, .1), (6.1, -6.9, 1.2, .3, -.2), (-1.6, -5.6, 1.1, .18, .3), (-7., 4., 1., .25, .5)): wehe(B, auf(x, y), r, h, d)
    gestreut(B, L, auf, 12, lambda x, y: y < -6); fertig(B, R, L, "kloster", "kloster_laub")

def gipfel():
    """The Blank Summit: hier hat niemand mehr gemalt"""
    anfang(233); B, R, L = A.Bau(), Roh(), Roh(); H = lambda x, y: (lambda r: -.9 * glatt(10.8, 15, r) - 7. * glatt(13, 30, r) + .05 * sin(x * .9) * sin(y * .8) * glatt(4, 8, r))(math.hypot(x, y)); auf = lambda x, y: V(x, y, H(x, y)); nu, nr = 160, 60; vs = [V(0, 0, 0)]
    for j in range(1, nr + 1):
        r = 34 * (j / nr) ** 1.35
        for i in range(nu): w = TAU * i / nu; vs.append(auf(cos(w) * r, sin(w) * r))
    k = lambda j, i: 1 + (j - 1) * nu + i % nu; B.teil((np.array(vs), [(0, k(1, i), k(1, i + 1)) for i in range(nu)] + [(k(j, i), k(j + 1, i), k(j + 1, i + 1), k(j, i + 1)) for j in range(1, nr) for i in range(nu)]), 1., .05, kante=.02, winkel=80, wieder=False)
    for x, y, r in ((-9.8, 4.6, 1.), (10.2, -3.2, .8), (8.7, 7.3, 1.3), (-10.4, -5.1, .7)): felsen(B, auf(x, y), r)
    kahl(B, L, auf(-7.9, 8.2)); leuchte(B, auf(7.4, -7.2), 1., .2)
    for w in (.3, 1.2, 2.4, 3.6, 4.4, 5.5): q = (cos(w) * 10.4, sin(w) * 10.4); wehe(B, auf(*q), 1.2, .25, w + 1.5); halme(L, auf(*q), 6)
    fertig(B, R, L, "gipfel", "gipfel_laub")

def opferstein():
    """The Black Shrine: schwarzer Stein mit Maul, daran Zettel und heruntergebrannte Kerzen. Blick nach -y"""
    anfang(239); B, R, L = A.Bau(), Roh(), Roh(); G = Lage(B, R, L, (0, 0, 0))
    for z, a, b, h in ((.1, 1.7, 1.2, .2), (.28, 1.35, .95, .18)): B.teil(quader(V(0, 0, z), (a, b, h)), .3, .2, fase=.03)
    B.teil(rohr([(0, .05, z) for z in (.36, .5, .9, 1.35, 1.7, 1.95)], [(.46, .3), (.52, .34), (.5, .32), (.44, .28), (.3, .2), (.06, .05)], 22, mod=lambda w, v: 1 + .06 * sin(5 * w + 7 * v) + .04 * sin(11 * w), eck=.75), .14, .2, winkel=22)
    B.teil(kugel((0, -.26, 1.02), (.25, .1, .17), 20, 12), .02, 0, kante=.9)      # Maul mit Zaehnen
    for i in range(7):
        x = (i - 3) * .066
        for s in (1, -1): B.teil(rohr([(x, -.33, 1.02 + s * (.155 - abs(x) * .28)), (x, -.35, 1.02 + s * .045)], [.022, .004], 6), .95, 0, kante=.5)
    for s in (1, -1): B.teil(kugel((s * .17, -.25, 1.38), (.055, .03, .025), 12, 8), .95, .95, kante=.8)
    B.teil(rohr([V(cos(w) * .53, .05 + sin(w) * .36, .72 + .05 * sin(w * 3)) for w in np.linspace(0, TAU, 33)], [.05] * 33, 9, mod=lambda a, v: 1 + .2 * abs(sin(a * 1.5 + v * 90))), .8, .6, winkel=60)
    for i in range(7): w = -pi / 2 + (i - 3) * .42; q = V(cos(w) * .58, .05 + sin(w) * .41, .68); t = V(-sin(w), cos(w), 0) * .05; R.viel([q - t, q + t, q + t - UP * .26, q - t - UP * .26], .96 if i % 2 else .2, 0, .5, None, V(cos(w), sin(w), 0))
    for x, y, h in ((-.62, -.42, .2), (-.45, -.48, .12), (.5, -.45, .24), (.66, -.38, .1), (.32, -.5, .08)): B.teil(rohr([(x, y, .2), (x, y, .2 + h)], [.04, .035], 10), .93, 0); B.teil(rohr([(x, y, .2 + h), (x, y, .24 + h), (x, y, .3 + h)], [.008, .02, .002], 8), .98, .95); licht(V(x, y, 0), .3 + h, .35)
    B.teil(rohr([(0, -.46, .37), (0, -.46, .43), (0, -.46, .44)], [.13, .2, .18], 18), .12, .2); B.teil(rohr([(0, -.46, .42), (0, -.46, .425)], [.17, .17], 18), .5, .15)
    KREIS[:0] = [[0, .05, .8]]; R.in_bau(B); B.schreib("schrein_schwarz", {"kreise": [[x, -y, r] for x, y, r in KREIS], "lichter": [[x, z, -y, s] for x, y, z, s in LICHT]})

RAEUME = {"hang": hang, "eissee": eissee, "kloster": kloster, "gipfel": gipfel, "opferstein": opferstein}
WAND = 2.58
for w in WAHL or RAEUME: RAEUME[w]()
