# Baut The Gatekeeper, den Boss am Burgtor.   blender -b --factory-startup -P werkzeug/waechter.py
# Entwurf: Er traegt den Querbalken seines Tors auf dem Ruecken, die Schultern sind Torfluegel mit Nieten, in der Brust leuchtet ein Schluesselloch.
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from figuren import *
GOLD = .55      # Muster, das der Shader in der Akzentfarbe zeigt
GLUT = .65      # leuchtet

def leib(B, J):
    dk = .12; beine(B, J, 1.2, .36, 7, .3, .12)
    for n, s in SEITEN: fuss(B, J, n, s, .12, .6); beinschiene(B, J, n, s, dk, .7)
    W = rumpf(B, J, .3, 1.12); n = 6; z0, z1 = .98, 1.48; pts, r = [], []
    prof = lambda t: (np.interp(t, [0, .25, .65, .85, 1], [.19, .192, .25, .245, .18]), np.interp(t, [0, .25, .6, .85, 1], [.155, .16, .2, .185, .135]))
    for i in range(n):
        for a, m in ((0, 1.055), (.24, 1.05), (.26, 1.035), (1, 1.)): t = (i + a) / n; q = prof(t); pts.append((0, 0, z0 + (z1 - z0) * t - .0006 * (a == 1))); r.append((q[0] * m, q[1] * m))
    B.teil(rohr(pts, r, 32, eck=.86), dk, 0, 0, W, winkel=24)
    for i in range(n): t = (i + .1) / n; q = prof(t); B.teil(rohr([(0, 0, z0 + (z1 - z0) * t - .008), (0, 0, z0 + (z1 - z0) * t + .008)], [(q[0] * 1.075, q[1] * 1.075)] * 2, 32, eck=.86), .62, GOLD, 0, W, winkel=24)
    # Torschloss auf der Brust, das Schluesselloch glueht
    B.teil(kugel((0, .205, 1.33), (.095, .035, .095), 28, 14), .66, GOLD, 0, W); B.teil(kugel((0, .226, 1.33), (.07, .024, .07), 24, 12), .1, 0, 0, W, kante=.2)
    B.teil(kugel((0, .25, 1.345), (.02, .008, .02), 14, 8), .95, GLUT, 0, W, kante=.9); B.teil(platte([[V(x * (.007 + .013 * u), .2495, 1.338 - .05 * u) for x in (-1, 0, 1)] for u in (0, .5, 1)], .008), .95, GLUT, 0, W, kante=.9)
    for i in range(10): w = TAU * i / 10; B.teil(kugel((cos(w) * .083, .232, 1.33 + sin(w) * .083), (.009, .009, .009), 8, 6), .9, 0, 0, W)
    seil(B, .99, (.205, .17), .042, .93, W, 30)
    for s in (1, -1):
        B.teil(rohr([(s * .03, .205, .97), (s * .06, .235, .87), (s * .055, .245, .78)], [.017, .018, .014], 8), .93, 0, 0, fest("schossV")); B.teil(straehne((s * .055, .245, .8), (s * .055, .25, .72), (s * .06, .245, .62), .036, .036), .93, 0, 0, fest("schossV"))
    for wo, d, br in (("V", -.47, .78), ("V", .47, .78), ("R", 0, .84), ("L", 0, .84), ("H", -.45, .78), ("H", .45, .78)):
        w0 = W0[wo] + d
        def P(u, v, w0=w0, br=br): w = w0 + v * br / 2; o = V(cos(w), sin(w), 0); q = .19 + .15 * u ** .9; return V(cos(w) * q * 1.08, sin(w) * q * .95, .975 - .38 * u), o
        stufen(B, P, 4, dk, .62, 0, SCH(wo, .975), nv=9, nu=3, art=0, kv=lambda v: .2 * (1 - abs(v)))
    for d in (-.3, .3): bahn(B, .5, "H", d, .19, .36, .97, .26, .62, .08, .05, saum=.95, welle=.014)      # langes Tuch hinten
    for n, s in SEITEN:
        aermel(B, J, n, s, .3, (.06, .1, .098, .09, .08, .062, .046)); armschiene(B, J, n, s, dk, .62, .11); faust(B, J, n, s, .1, .3); fluegel(B, J, n, s)
    balken(B)

def fluegel(B, J, n, s):
    """Schulterplatten als Torfluegel: senkrechte Bohlen, zwei Eisenbaender, Nieten"""
    a = J["arm" + n]; ab, aus = V(s * .42, 0, -.907), V(s * .907, 0, .42); G = GR["arm" + n]; K = fest("sode" + n); f = lambda u, v, d=0.: a + V(s * .03, 0, .085) + ab * (.43 * u) + V(0, 1, 0) * v * (.155 + .035 * u) + aus * (.07 + .07 * u ** 1.5 - .04 * v * v + d)
    for i in range(5):
        v0, v1 = -1 + .4 * i + .015, -1 + .4 * (i + 1) - .015; B.teil(platte([[f(u + (.03 if i % 2 else 0) * (u > .9), v) for v in np.linspace(v0, v1, 4)] for u in np.linspace(0, 1, 7)], .022), .16 + .035 * (i % 2), .35, G, K, winkel=26)
    for u in (.17, .72):
        B.teil(platte([[f(u + d, v, .016) for v in np.linspace(-1.04, 1.04, 13)] for d in (-.05, 0, .05)], .014), .62, GOLD, G, K, winkel=26)
        for i in range(5): p = f(u, -.8 + .4 * i, .026); B.teil(kugel(p, (.017, .017, .017), 10, 7), .93, 0, G, K)
    B.teil(rohr([f(.45, .0, .03) + V(0, cos(w) * .045, 0) + ab * sin(w) * .045 for w in np.linspace(0, TAU, 15)], [.009] * 15, 7), .85, 0, G, K)      # Torring

def balken(B):
    """Querbalken eines Torii quer ueber den Ruecken, mit Seil und Papierstreifen"""
    K = fest("brust"); y = -.3; x = np.linspace(-.84, .84, 17); h = lambda q: 1.56 + .11 * abs(q / .84) ** 2.4
    B.teil(rohr([(q, y, h(q)) for q in x], [(.062, .07)] * 17, 4, seite=(0, .707, .707)), .16, .35, 0, K, winkel=30)
    B.teil(rohr([(q * 1.05, y, h(q) + .062) for q in x], [(.085, .022)] * 17, 4, seite=(0, 1, 0), eck=.6), .6, GOLD, 0, K, winkel=30)
    B.teil(rohr([(q, y + .01, 1.31) for q in np.linspace(-.52, .52, 7)], [(.045, .045)] * 7, 4, seite=(0, .707, .707)), .18, .35, 0, K, winkel=30)
    for s in (1, -1):
        B.teil(rohr([(s * .3, y + .02, 1.05), (s * .3, y + .01, 1.58)], [.036, .034], 10), .2, .35, 0, K); B.teil(rohr([(s * .3, y + .03, 1.5), (s * .2, -.12, 1.51), (s * .13, .1, 1.49)], [.022] * 3, 8), .93, 0, 0, K)
        for q, l in ((.44, .3), (.62, .36), (.78, .27)):      # Papier haengt vom Balken
            P = [[V(s * q + s * o + d, y - .02 - .012 * i, h(q) - .07 - l * z) for d in (-.034, .034)] for i, (z, o) in enumerate(((0, 0), (.33, 0), (.331, .034), (.66, .034), (.661, .0), (1, .0)))]; B.teil(platte(P, .005), .97, 0, 0, K, winkel=20)
    B.teil(quader((0, y + .03, 1.45), (.15, .04, .2)), .12, 0, 0, K, fase=.008); B.teil(quader((0, y - .001, 1.45), (.12, .03, .165)), .95, GLUT, 0, K, fase=.006, kante=.9); B.teil(quader((0, y - .012, 1.45), (.09, .03, .13)), .1, 0, 0, K, fase=.004)
    N = 60; vs = []
    for i in range(N):
        t = i / (N - 1); p = V(-.74 + 1.48 * t, y - .07, 1.5 - .09 * sin(pi * t * 3) ** 2)
        for m in range(7): b = TAU * m / 7; q = .03 * (1 + .3 * abs(sin(b + t * 60)) - .15); vs.append(p + V(0, cos(b) * q, sin(b) * q))
    B.teil((np.array(vs), [(i * 7 + m, i * 7 + (m + 1) % 7, i * 7 + 7 + (m + 1) % 7, i * 7 + 7 + m) for i in range(N - 1) for m in range(7)]), .93, 0, 0, K, winkel=35)

def loewe(H, w0=-1.42, w1=1.42):
    """Maske eines Torloewen: breite Schnauze, Wulstbrauen, offenes Maul voller Glut"""
    g = lambda x, m, b: math.exp(-((x - m) / b) ** 2)
    f = lambda w, z: .05 * g(w, 0, .42) * g(z, -.045, .034) + .035 * g(abs(w), .42, .2) * g(z, .032 + .02 * abs(w), .02) + .03 * g(abs(w), .75, .22) * g(z, -.03, .026) + .03 * g(w, 0, .55) * g(z, -.15, .018) - .035 * math.exp(-(w / .62) ** 4) * g(z, -.102, .024)
    z = [.075, .03, -.02, -.07, -.12, -.175]; b = [.1, .108, .112, .11, .096, .066]; t = [.116, .12, .124, .126, .122, .108]; zz = np.linspace(z[0], z[-1], 40)
    P = [[V(sin(w) * np.interp(-q, [-a for a in z], b), cos(w) * np.interp(-q, [-a for a in z], t) + f(w, q), q) for w in np.linspace(w0, w1, 45)] for q in zz]; m = platte(P, .009); H.teil(m, .6, GOLD, .5, 60); F = vorn(m); M = .5
    for s in ((1, -1) if w0 < -1 else (1,)):
        strich(H, F, (s * .018, .0), (s * .088, .024), .017, .03, M); strich(H, F, (s * .028, .004), (s * .078, .0185), .009, .97, .9, .002, ab=.006, art=GLUT)
        H.teil(kugel((s * .02, .176, -.05), (.011, .008, .009), 10, 8), .04, 0, M)
        H.teil(straehne((s * .058, .125, -.135), (s * .072, .172, -.12), (s * .066, .16, -.045), .013, .012), .97, 0); H.teil(straehne((s * .046, .145, -.083), (s * .05, .165, -.105), (s * .047, .155, -.14), .01, .009), .97, 0)      # Hauer
        for i in range(3): x = s * (.012 + .013 * i); H.teil(straehne((x, .14, -.082), (x, .146, -.092), (x, .14, -.103), .006, .005), .97, 0)
        for i, (x, y, z_) in enumerate(((.16, .1, .07), (.18, .07, .01), (.175, .05, -.06), (.15, .06, -.13))): H.teil(straehne((s * .098, .07, .045 - .05 * i), (s * (x * .8), .13, z_ + .01), (s * x, y, z_), .024, .014, (0, 0, 1)), .95, .7, .9 - .03 * (i % 2))      # Backenlocken
        strich(H, F, (s * .05, -.035), (s * .1, -.02), .005, .12, M, .004, "keil")
    strich(H, F, (-.052 if w0 < -1 else .004, -.102), (.052, -.102), .024, .95, .9, 0, "spitz", ab=.004, n=19, art=GLUT)
    return F

def kopf1(B, J):
    H, _ = schaedel(B, J, .08, .5); loewe(H)
    for i in range(7): x = (i - 3) * .021; H.teil(straehne((x, .115, -.165), (x * 1.4, .14, -.22), (x * 1.6, .11, -.3 + abs(x) * 1.4), .018, .011), .95, .7, .85 + .03 * (i % 2))      # Bart
    z = np.linspace(0, 1, 11); r = [math.sqrt(max(0, 1 - (u * .97) ** 2.4)) for u in z]; H.teil(rohr([(0, -.01 - .016 * u, .04 + .16 * u) for u in z], [(.13 * q + .004, .15 * q + .004) for q in r], 48, mod=lambda w, v: 1 + .06 * max(0, cos(6 * w)) ** 10 * (1 - v)), .13, 0, .1, 24)
    for u0, u1, t, d in ((0, 1, .1, .01), (.84, 1.06, .62, .015)):      # Schirm mit goldener Kante
        P = [[V(sin(w) * (.132 + .062 * u), -.01 + cos(w) * (.152 + .06 * u) + .02 * u * math.exp(-(w / .25) ** 2), .062 - .012 * u - .04 * u * abs(w)) for w in np.linspace(-1.05, 1.05, 17)] for u in np.linspace(u0, u1, 4)]; H.teil(platte(P, d), t, GOLD if t > .5 else 0, .15 if t < .5 else .9, 30)
    def N(u, v): w = pi + v * (pi - 1.1); o = V(sin(w), cos(w), 0); return V(sin(w) * (.138 + .15 * u ** 1.25), -.014 + cos(w) * (.154 + .13 * u ** 1.25), .038 - .17 * u + .05 * u * u + .035 * u * abs(v) ** 6), o
    stufen(H_(H), N, 5, .13, .62, 1, None, nv=27, nu=3, hub=.01, dick=.009)
    # Helmzier als kleines Tordach, dazu zwei breite Hoerner nach aussen
    H.teil(platte([[V(q, .15 - .02 * abs(q) / .2, .2 + .07 * (abs(q) / .2) ** 2 + d) for q in np.linspace(-.2, .2, 13)] for d in (-.018, .018)], .05), .62, GOLD, .9, 24)
    for s in (1, -1): H.teil(quader((s * .062, .152, .15), (.024, .03, .1)), .62, GOLD, .9); H.teil(straehne((s * .11, .0, .12), (s * .3, .03, .14), (s * .33, .02, .4), .05, .026, (0, 1, 0), 12, .7, .7), .95, 0, .85, 24)
    H.teil(kugel((0, .168, .118), (.03, .012, .03), 14, 10), .95, GLUT, .9)
    L = [(s * a, e, (s * x, y, z_), .04, b) for s in (1, -1) for a, e, x, y, z_, b in ((118, -8, .19, -.16, -.3, 1.4), (140, -10, .14, -.22, -.42, 1.5), (160, -10, .07, -.25, -.5, 1.5))] + [(180, -10, (0, -.26, -.54), .04, 1.5)]
    maehne(H, L, .95, .9, .034, .016, schritt=0)

def kopf2(B, J):
    """Letzte Phase: Helm fort, die halbe Maske zerbrochen, darunter ein alter Mann, das Haar steht"""
    H, F = schaedel(B, J, .62); loewe(H, .06); M = .2; s = -1
    strich(H, F, (s * .014, -.005), (s * .066, .008), .013, .05, M, .002, ab=.0014); strich(H, F, (s * .026, -.001), (s * .052, .005), .0085, .97, .9, 0, "spitz", ab=.004, art=GLUT)
    strich(H, F, (s * .012, .018), (s * .078, .044), .012, .93, M, .004, "keil", ab=.005); strich(H, F, (s * .02, -.02), (s * .064, -.012), .002, .1, M, -.003); strich(H, F, (s * .058, -.026), (s * .03, -.07), .0028, .12, M, .004)
    strich(H, F, (s * .05, .075), (s * .034, -.075), .004, .2, M, .004); strich(H, F, (-.034, -.074), (.0, -.07), .005, .04, M, -.002)
    for i in range(6): z_ = .07 - .045 * i; H.teil(straehne((.008, .118 + .03 * (i in (2, 3)), z_), (-.006 - .01 * (i % 2), .125 + .03 * (i in (2, 3)), z_ - .015), (.004, .118 + .03 * (i in (2, 3)), z_ - .04), .012, .008), .6, GOLD, .5)      # Bruchkante
    for i in range(6): x = -.05 + .016 * i; H.teil(straehne((x, .095, -.12), (x * 1.5, .13, -.19), (x * 1.6, .1, -.33 + abs(x)), .018, .011), .95, .7, .85 + .03 * (i % 2))
    H.teil(kugel((0, -.022, .014), (.094, .11, .132), 28, 20), .93, .7, .9, 60)
    L = [(q * a, e, (q * x, y, z_), .035, b) for q in (1, -1) for a, e, x, y, z_, b in ((40, 60, .1, .12, .2, 1.1), (62, 42, .2, .06, .1, 1.2), (84, 26, .25, .0, -.06, 1.3), (106, 30, .27, -.1, -.14, 1.4), (128, 22, .2, -.2, -.26, 1.5), (152, 18, .1, -.24, -.38, 1.5), (66, 66, .2, .04, .27, 1.1), (100, 62, .25, -.1, .2, 1.25), (134, 56, .2, -.23, .12, 1.3), (164, 62, .08, -.28, .22, 1.3))] + [(180, 20, (0, -.27, -.42), .03, 1.6), (180, 85, (0, -.14, .36), .03, 1.1), (0, 82, (.03, .08, .3), .03, 1.)]
    maehne(H, L, .95, .9, .032, .015, schritt=0)

def blatt(B, z0, L, breit=.052):
    """Breite Schwertlanze: Klinge laeuft nach oben aus, Schneide nach -y"""
    vs = []; n = 17
    for i in range(n):
        t = i / (n - 1); b = breit * (.72 + .55 * t if t < .72 else (1.116 * (1 - ((t - .72) / .28) ** 1.7) + .02)); o = V(0, .16 * t ** 2.2, z0 + L * t)
        for x, y in ((0, -b), (.006, .15 * b), (.004, b), (-.004, b), (-.006, .15 * b)): vs.append(o + V(x * 2.2, y, 0))
    B.teil((np.array(vs), [(i * 5 + k, i * 5 + (k + 1) % 5, i * 5 + 5 + (k + 1) % 5, i * 5 + 5 + k) for i in range(n - 1) for k in range(5)] + [(4, 3, 2, 1, 0), tuple((n - 1) * 5 + k for k in range(5))]), .97, 1., winkel=20)
    B.teil(platte([[V(x, .3 * breit + .16 * t ** 2.2 - .01 * abs(d), z0 + L * t) for x in (-.016, .016)] for t, d in ((.08, 1), (.35, 0), (.62, 1))], .012), .95, GLUT, kante=.9)
def schaft(B, a, b, r=.021):
    n = max(6, int((b - a) * 14)); B.teil(rohr([(0, 0, z) for z in np.linspace(a, b, n)], [(r, r * 1.15)] * n, 10), .16, .35, winkel=25)
    for z in np.arange(a + .08, b - .04, .24): B.teil(rohr([(0, 0, z - .022), (0, 0, z + .022)], [(r * 1.22, r * 1.4)] * 2, 10), .62, GOLD)
def zwinge(B, z):
    B.teil(rohr([(0, 0, z - .07), (0, 0, z - .03), (0, 0, z + .02), (0, 0, z + .05)], [.03, .036, .048, .03], 14), .62, GOLD, winkel=30); B.teil(rohr([(0, .05 + .045 * cos(w), z - .02 + .045 * sin(w)) for w in np.linspace(0, TAU, 15)], [.007] * 15, 7), .85, 0)
    B.teil(straehne((0, .09, z - .05), (0, .12, z - .16), (0, .1, z - .3), .036, .036), .95, .7)
def splitter(B, z, s):
    for i in range(6): w = TAU * i / 6; B.teil(straehne((cos(w) * .012, sin(w) * .012, z - s * .02), (cos(w) * .013, sin(w) * .013, z + s * .03), (cos(w) * .008, sin(w) * .008, z + s * (.05 + .04 * (i % 3))), .011, .009), .9, 0)

if __name__ == "__main__":
    ex = lambda J: {"knochen": KN, "gelenke": {k: [v[0], v[2], -v[1]] for k, v in J.items()}}; J = gelenke(.245, .115)
    for name, bau in (("samurai_waechter", leib), ("kopf_waechter", kopf1), ("kopf_waechter2", kopf2)): B = Bau(KN); bau(B, J); B.schreib(name, ex(J))
    B = Bau(); schaft(B, -.62, 1.02); zwinge(B, 1.04); blatt(B, 1.08, .78); B.teil(rohr([(0, 0, -.7), (0, 0, -.64), (0, 0, -.6)], [.008, .03, .028], 10), .62, GOLD); B.schreib("naginata")
    B = Bau(); schaft(B, -.3, .14); splitter(B, -.3, -1); zwinge(B, .16); blatt(B, .2, .78); B.schreib("naginata_kurz")
    B = Bau(); schaft(B, -.42, .42); splitter(B, .42, 1); B.schreib("naginata_rest")
