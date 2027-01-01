# Das Pferd des Gatekeepers: schwarzer Leib mit Eisenplatten und Maske, Beine als eigene Teile (oben am Gelenk aufgehaengt). Schaut nach +y
# blender -b --factory-startup -P werkzeug/ross.py
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from krieger import *
T = .075      # Fellton
def leib(B):
    B.teil(rohr([(0, -.98, 1.5), (0, -.86, 1.56), (0, -.55, 1.56), (0, -.1, 1.48), (0, .35, 1.5), (0, .68, 1.52), (0, .88, 1.5)], [(.1, .14), (.27, .31), (.33, .37), (.32, .35), (.33, .4), (.28, .38), (.12, .2)], 22), T, .6, winkel=60)
    B.teil(rohr([(0, .62, 1.6), (0, .86, 1.86), (0, 1.04, 2.14), (0, 1.14, 2.36), (0, 1.2, 2.46)], [(.2, .32), (.165, .26), (.13, .2), (.11, .15), (.07, .08)], 18), T, .6, winkel=60)      # Hals
    B.teil(rohr([(0, 1.06, 2.44), (0, 1.2, 2.42), (0, 1.38, 2.26), (0, 1.54, 2.08), (0, 1.62, 1.98)], [(.07, .1), (.115, .16), (.095, .13), (.07, .09), (.05, .055)], 16), T, .6, winkel=60)      # Kopf
    for s in (1, -1):
        B.teil(straehne((s * .06, 1.1, 2.5), (s * .085, 1.1, 2.62), (s * .07, 1.14, 2.72), .06, .03, (1, 0, 0)), T, .5)
        B.teil(kugel((s * .102, 1.27, 2.4), (.018, .034, .026), 10, 8), .97, GLUT)
        B.teil(kugel((s * .3, -.62, 1.42), (.13, .27, .34), 16, 12), T, .6, winkel=60); B.teil(kugel((s * .27, .56, 1.38), (.11, .2, .3), 16, 12), T, .6, winkel=60)      # Keule und Schulter
    # Maske: Stirnplatte mit Horn
    P = [[V(x * (1 - .35 * u), 1.17 + .44 * u + .012, 2.53 - .5 * u + .03 * (1 - (x / .1) ** 2)) for x in np.linspace(-.1, .1, 7)] for u in np.linspace(0, .86, 9)]; B.teil(platte(P, .022), .92, 0, 0, None, 40)
    B.teil(rohr([(0, 1.2, 2.55), (0, 1.3, 2.74), (0, 1.3, 2.96)], [.036, .024, .003], 8), .62, GOLD); B.teil(rohr([(0, 1.3, 2.47), (0, 1.33, 2.44)], [.04, .05], 12), .62, GOLD)
    # Maehne und Schweif: Tuschestraehnen
    for i in range(18):
        u = i / 17; a = V(0, 1.12 - .5 * u, 2.5 - .82 * u); s = 1 if i % 2 else -1; B.teil(straehne(a + V(s * .03, 0, .05), a + V(s * (.16 + .04 * sin(i * 2.1)), -.16, .12), a + V(s * (.2 + .05 * sin(i * 1.3)), -.3 - .06 * (i % 3), -.28), .075, .02, (0, 1, 0)), .05 if i % 4 else .93, .6)
    for i in range(13):
        w = TAU * i / 13; r = .045; a = V(cos(w) * r, -.97, 1.62 + sin(w) * r); B.teil(straehne(a, a + V(cos(w) * .1, -.34, .06 + sin(w) * .06), a + V(cos(w) * .2, -.66 - .1 * (i % 3), -.62 + .1 * sin(w * 2)), .08, .022, (1, 0, 0)), .05 if i % 4 else .93, .6)
    # Eisenplatten: Brust, Flanken, Kruppe
    for k in range(3):
        for s in (1, -1):
            for i in range(5):
                y = -.84 + .27 * i - .02 * k; z = 1.66 - .2 * k; x = s * (.325 + .035 * k); B.teil(quader((x, y, z), (.03, .25, .19), rot((0, 1, 0), s * -.12)), .12 if (i + k) % 2 else .17, .3, 0, None, 40); B.teil(quader((x + s * .012, y, z - .088), (.03, .25, .02), rot((0, 1, 0), s * -.12)), .6, GOLD)
    for i in range(5):
        x = -.28 + .14 * i; B.teil(quader((x, .9 - .5 * x * x, 1.5), (.13, .04, .34)), .13, .3, 0, None, 40); B.teil(quader((x, .92 - .5 * x * x, 1.34), (.13, .03, .025)), .6, GOLD)
    # Sattel, Decke, Zuegel
    B.teil(rohr([(0, -.34, 1.86), (0, -.2, 1.93), (0, .1, 1.9), (0, .3, 1.95), (0, .36, 1.9)], [(.2, .03), (.24, .05), (.22, .04), (.22, .05), (.14, .03)], 14), .55, .9); B.teil(rohr([(0, -.3, 1.8), (0, .3, 1.8)], [(.36, .11), (.36, .11)], 18), .7, .9)
    for s in (1, -1): B.teil(rohr([(s * .07, 1.5, 2.08), (s * .2, .96, 2.06), (s * .14, .34, 2.02)], [.013] * 3, 6), .62, GOLD); B.teil(rohr([(s * .37, -.02, 1.76), (s * .44, 0, 1.3)], [.014, .014], 6), .62, GOLD); B.teil(rohr([(s * .44 + .07 * cos(w), .0, 1.22 + .08 * sin(w)) for w in np.linspace(0, TAU, 13)], [.014] * 13, 6), .62, GOLD)
    for i in range(7): B.teil(kugel((-.24 + .08 * i, .9 - .03 * abs(i - 3), 1.72 - .035 * (3 - abs(i - 3))), (.028, .028, .028), 8, 6), .9, .9)
def oben(B, hinten):
    d = -1 if hinten else 1; B.teil(rohr([(0, 0, .08), (0, .02 * d, -.14), (0, .05 * d, -.38), (0, .03 * d, -.62)], [(.11, .17), (.115, .17), (.075, .095), (.062, .07)], 14), T, .6, winkel=60); B.teil(quader((0, .1, -.26), (.15, .035, .3)), .15, .3, 0, None, 40); B.teil(quader((0, .12, -.4), (.15, .03, .025)), .6, GOLD)
def unten(B):
    B.teil(kugel((0, 0, 0), (.068, .078, .08), 12, 10), T, .6); B.teil(rohr([(0, 0, 0), (0, .01, -.24), (0, -.01, -.5), (0, .03, -.62)], [(.058, .062), (.038, .042), (.046, .052), (.05, .055)], 12), T, .6, winkel=60)
    B.teil(rohr([(0, .03, -.6), (0, .055, -.72)], [(.06, .07), (.082, .098)], 14), .04, .2)
    for i in range(7): w = pi + pi * i / 6; a = V(.045 * cos(w), .01 + .05 * sin(w), -.48); B.teil(straehne(a, a + V(.05 * cos(w), .05 * sin(w), -.1), a + V(.07 * cos(w), .07 * sin(w), -.22), .04, .012, (1, 0, 0)), .93 if i % 2 else .6, .6)      # Behang
if __name__ == "__main__":
    for n, f in (("ross", leib), ("ross_vorn", lambda B: oben(B, False)), ("ross_hinten", lambda B: oben(B, True)), ("ross_unten", unten)): B = Bau(); f(B); B.schreib(n)
