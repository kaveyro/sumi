# Erzeugt alle Klaenge und die Trommeln.   blender -b --factory-startup -P werkzeug/klang.py
import numpy as np, wave, os
O = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "klang"); SR = 44100; Z = np.random.default_rng(3); T = lambda d: np.arange(int(d * SR)) / SR; R = lambda n: Z.standard_normal(n)
def schreib(n, x, spitze=.85):
    if NUR and not (n.startswith("laut_") and "laute" in __import__("sys").argv): return
    x = np.atleast_2d(x); x = np.vstack([x, x]) if len(x) == 1 else x; x = np.tanh(x / np.abs(x).max() * 1.3) / np.tanh(1.3) * spitze
    with wave.open(os.path.join(O, n + ".wav"), "wb") as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x.T * 32767).astype("<i2").tobytes())
NUR = bool({"laute", "welt", "boden"} & set(__import__("sys").argv))      # dann nur die Laute oder die Bruchklaenge am Ende schreiben
def filt(x, lo=0, hi=SR / 2, k=4):
    f = np.fft.rfftfreq(x.shape[-1], 1 / SR) + 1e-6; g = (1 / (1 + (lo / f) ** k) if lo else 1) / (1 + (f / hi) ** k); return np.fft.irfft(np.fft.rfft(x) * g, x.shape[-1])
def hall(x, s=1.6, m=.25, hell=5000, rund=False):
    x = np.atleast_2d(x); n = int(s * SR); L = x.shape[1] + (0 if rund else n); aus = []
    for c in range(2): ir = filt(R(n), 200, hell) * np.exp(-T(s)[:n] * 6.5 / s); ir /= np.sqrt((ir ** 2).sum()); q = x[min(c, len(x) - 1)]; d = np.zeros(L); d[:len(q)] = q; aus.append(d * (1 - m) + m * 1.4 * np.fft.irfft(np.fft.rfft(d) * np.fft.rfft(ir, L), L))
    return np.array(aus)
def leg(b, x, t, g=1., rund=False):
    i = int(t * SR); n = len(x)
    if rund: np.add.at(b, (i + np.arange(n)) % len(b), x * g)
    else: m = min(n, len(b) - i); b[i:i + m] += x[:m] * g
def zisch(d, f0, f1, q=.5, form=.35):
    t = T(d) / d; n = R(len(t)); a = np.zeros_like(t)
    for i in range(20): c = f0 * (f1 / f0) ** (i / 19); a += filt(n, c * (1 - q * .5), c * (1 + q)) * np.exp(-((t - i / 19) * 9) ** 2)
    return a * np.minimum(t / form, 1) ** 2 * np.clip((1 - t) / (1 - form), 0, 1) ** 1.3
def schlagk(f, d, k, tief=1.2, klick=.3): t = T(d); return (np.sin(TAU * (f * t + f * tief * (1 - np.exp(-t * 26)) / 26)) + .35 * np.sin(TAU * f * 1.59 * t) * np.exp(-t * 12) + .2 * np.sin(TAU * f * 2.3 * t) * np.exp(-t * 20)) * np.exp(-t * k) * np.minimum(t * 700, 1) + klick * filt(R(len(t)), 300, 3500) * np.exp(-t * 70)
TAU = 2 * np.pi
def metall(f, d, k): t = T(d); return sum(a * np.sin(TAU * f * r * t + r) * np.exp(-t * k * (1 + .35 * i)) for i, (r, a) in enumerate(((1, 1), (1.51, .7), (2.32, .8), (2.93, .5), (3.87, .45), (5.13, .35), (6.6, .22), (8.2, .14)))) * np.minimum(t * 2500, 1)
def nass(d, n, lo, hi, k=9):
    b = np.zeros(int(d * SR)); t = T(d); b += filt(R(len(b)), 250, 2600) * np.exp(-t * k) * .9
    for _ in range(n): dd = Z.uniform(.012, .05); f = Z.uniform(lo, hi); tt = T(dd); leg(b, np.sin(TAU * (f * tt + f * Z.uniform(4, 16) * tt ** 2)) * np.sin(np.pi * tt / dd) ** .5, Z.uniform(0, d * .7) * Z.random(), Z.uniform(.1, .5))
    return b
def misch(d, *s): b = np.zeros(int(d * SR)); [leg(b, x, t, g) for x, t, g in s]; return b
def takt(bpm, takte, spur):
    L = int(60 / bpm * 4 * takte * SR); b = np.zeros(L); s = 60 / bpm / 4; [leg(b, x(), (i + Z.normal(0, .03)) * s, g, True) for i, x, g in spur]; return b
for i in range(3): schreib(f"hieb{i}", hall(misch(.4, (zisch(.2 + .02 * i, 700 + 150 * i, 5200, .6), 0, 1), (metall(2900 + 300 * i, .3, 14), .06, .035)), .7, .12), .6)
schreib("wirbel", hall(misch(.7, (zisch(.42, 350, 4200, .7, .5), 0, 1), (zisch(.25, 900, 6500, .5), .13, .8), (metall(2500, .4, 9), .16, .04)), .9, .18), .75)
for i in range(3): schreib(f"schnitt{i}", hall(misch(.6, (nass(.4, 26, 180, 900), .012, 1.), (filt(R(int(.05 * SR)), 2500, 11000) * np.exp(-T(.05) * 60), 0, 1.6), (schlagk(85 - 8 * i, .25, 16), 0, .8), (metall(3300 + 260 * i, .3, 16), 0, .1)), .6, .1), .85)
schreib("spalt", hall(misch(1.3, (filt(R(int(.08 * SR)), 1800, 12000) * np.exp(-T(.08) * 45), 0, 2.2), (nass(1.0, 80, 120, 800, 5), .02, 1.3), (schlagk(52, .7, 7), 0, 1.6), (filt(R(int(.16 * SR)), 500, 3000) * (Z.random(int(.16 * SR)) > .985) * 14 * np.exp(-T(.16) * 14), .015, .8), (metall(2700, .7, 7), 0, .13)), 1., .14), .95)
schreib("wumm", hall(misch(.9, (schlagk(41, .8, 6.5, 1.9, .25), 0, 2.), (filt(R(int(.12 * SR)), 60, 420) * np.exp(-T(.12) * 28), 0, 1.6)), .8, .1), .95)
schreib("platsch", hall(misch(.6, (nass(.45, 24, 110, 420, 11), 0, 1), (schlagk(60, .22, 18), 0, 1.2)), .5, .1), .7)
schreib("sprung", hall(misch(.45, (zisch(.26, 2600, 320, .8, .12), 0, 1), (filt(R(int(.09 * SR)), 100, 700) * np.exp(-T(.09) * 40), 0, 1.2)), .6, .12), .6)
for i in range(4): schreib(f"schritt{i}", misch(.14, (filt(R(int(.1 * SR)), 180 + 60 * i, 1500 + 200 * i) * np.exp(-T(.1) * 55), 0, 1), (schlagk(95 + 9 * i, .08, 45, 1, 0), 0, .5)), .35)
schreib("ting", hall(misch(1.1, (metall(3800, 1., 5), 0, 1), (metall(5710, .8, 7), 0, .4)), 1.6, .35, 9000), .5)
schreib("leer", misch(.2, (metall(900, .15, 30), 0, 1)), .3)
schreib("weh", hall(misch(.8, (schlagk(70, .5, 9), 0, 1.6), (nass(.5, 30, 150, 700), 0, 1), (metall(620, .5, 8), 0, .2)), 1., .2), .9)
schreib("zieh", hall(misch(.5, (filt(R(int(.34 * SR)), 3000, 9500) * np.linspace(.1, 1, int(.34 * SR)) ** 2, 0, .7), (metall(3100, .3, 8), .1, .22)), 1.2, .25, 9000), .6)
schreib("iai", hall(misch(1.6, (zisch(.16, 900, 9500, .7, .7), 0, 1.4), (metall(2350, 1.4, 3.2), .09, .5), (metall(4100, 1.2, 4), .1, .25), (schlagk(44, .9, 5), .1, 1.2)), 2.4, .35, 8000), .9)
schreib("einzug", hall(misch(.4, (metall(1500, .2, 25), .05, .6), (filt(R(int(.05 * SR)), 900, 5000) * np.exp(-T(.05) * 80), .05, 1.4), (filt(R(int(.05 * SR)), 2500, 7000) * T(.05) * 20, 0, .3)), 1.4, .25), .6)
schreib("gong", hall(sum(a * np.sin(TAU * f * T(6.) + 2.2 * np.sin(TAU * f * .37 * T(6.)) * np.exp(-T(6.) * 1.2)) * np.exp(-T(6.) * k) for f, a, k in ((62, 1, .6), (93.5, .8, .8), (131, .7, 1.), (188, .5, 1.3), (247, .4, 1.7), (351, .3, 2.2), (497, .2, 3))) * np.minimum(T(6.) * 90, 1) + np.pad(schlagk(48, 1.2, 4), (0, len(T(6.)) - len(T(1.2)))), 3.5, .35), .9)
schreib("welle", hall(misch(1.6, *[(schlagk(58, .8, 6, 1.3, .5), t, g) for t, g in ((0, .7), (.18, .8), (.36, 1.1), (.72, 1.6))]), 2., .28), .9)
D = lambda: schlagk(54 + Z.normal(0, .5), 1.2, 5, 1.3, .4); d = lambda: schlagk(82, .5, 10, 1., .4); k = lambda: misch(.12, (filt(R(int(.05 * SR)), 900, 4200) * np.exp(-T(.05) * 95), 0, 1), (np.sin(TAU * 1150 * T(.05)) * np.exp(-T(.05) * 90), 0, .5)); s = lambda: schlagk(190, .22, 22, .5, .8)
BP = 104; N = 8; G, K = [], []
for m in range(N):
    q = m * 16; G += [(q, D, 1.), (q + 6, D, .5), (q + 10, D, .75)] + ([(q + 14, d, .5), (q + 15, d, .6)] if m % 2 else []); mu = [0, 3, 4, 6, 8, 10, 11, 12, 14] if m % 4 < 3 else list(range(0, 16))
    K += [(q + i, d if i % 4 == 0 else s, .75 if i % 4 == 0 else .4 + .15 * (i % 2) + (.03 * i if m % 4 == 3 else 0)) for i in mu] + [(q + i, k, .35 if i % 4 != 2 else .55) for i in range(0, 16, 2)]
schreib("musik_grund", hall(takt(BP, N, G), 2.6, .3, 2600, True), .8); schreib("musik_kampf", hall(takt(BP, N, K), 1.8, .24, 4200, True), .7)
L = int(60 / BP * 4 * N * SR); tt = np.arange(L) / SR; dr = np.zeros(L)      # Bordun und Floete, nahtlos
for f, a in ((55, 1), (82.5, .5), (110, .35), (164.8, .12)): f = round(f * L / SR) * SR / L; dr += a * np.sin(TAU * f * tt + .8 * np.sin(TAU * 3 * tt * SR / L)) * (1 + .4 * np.sin(TAU * 2 * tt * SR / L + f))
fl = np.zeros(L); 
for t, n, l in ((.4, 0, 2.6), (3.2, 3, 1.2), (4.5, 5, 3.0), (9.6, 7, 1.6), (11.3, 5, .8), (12.2, 3, 3.4), (16.4, 0, 1.6)):
    f = 293.7 * 2 ** ([0, 1, 3, 5, 7, 8, 10, 12][n] / 12); x = T(l); hu = np.minimum(x / .18, 1) * np.clip((l - x) / .5, 0, 1); ph = np.cumsum(f * (1 - .05 * np.exp(-x * 9)) * (1 + .009 * np.sin(TAU * 5.2 * x) * np.clip(x - .5, 0, 1))) / SR
    leg(fl, (np.sin(TAU * ph) + .28 * np.sin(2 * TAU * ph) + .1 * np.sin(3 * TAU * ph) + .35 * filt(R(len(x)), f * .9, f * 4) * (.35 + np.exp(-x * 7))) * hu, t, 1, True)
schreib("musik_luft", hall(dr * .16 + fl * .3, 3.5, .45, 4000, True), .55)
n = 12 * SR; w = filt(R(n), 120, 900) * (1 + .6 * np.sin(TAU * 2 * np.arange(n) / n) + .3 * np.sin(TAU * 5 * np.arange(n) / n + 1)); schreib("wind", hall(w, 1, .2, 3000, True), .35); print("Klang fertig")

# Parade und Finisher (eigener Zufall, damit die Klaenge oben gleich bleiben)
Z = np.random.default_rng(11)
schreib("parade", hall(misch(1.5, (filt(R(int(.03 * SR)), 2000, 14000) * np.exp(-T(.03) * 130), 0, 2.4), (metall(1870, 1.3, 4.2), 0, .9), (metall(2790, 1.1, 5), .004, .6), (metall(4420, .9, 6), .002, .35), (schlagk(74, .3, 15), 0, 1.3)), 1.8, .28, 9500), .95)
schreib("bruch", hall(misch(1.6, (filt(R(int(.1 * SR)), 700, 9000) * np.exp(-T(.1) * 40), 0, 2.), (schlagk(46, 1., 5, 1.6, .4), 0, 2.), (metall(740, 1.1, 5), .01, .6), (metall(1310, .9, 6), .015, .4), (filt(R(int(.3 * SR)), 1500, 8000) * (Z.random(int(.3 * SR)) > .99) * 18 * np.exp(-T(.3) * 9), .02, .7)), 1.8, .28), .95)
schreib("blink", hall(misch(.3, (metall(5200, .25, 16), 0, 1), (metall(7600, .2, 20), .01, .5)), .7, .3, 12000), .3)
schreib("stich", hall(misch(.8, (zisch(.1, 1500, 7000, .6, .6), 0, .6), (nass(.55, 40, 140, 700, 7), .05, 1.4), (schlagk(66, .4, 11), .05, 1.6), (metall(2100, .5, 9), .05, .2)), .8, .14), .9)
print("Parade fertig")

# Glocke, Muenze, Nadel (wieder eigener Zufall)
Z = np.random.default_rng(23)
schreib("glocke", hall(sum(a * np.sin(TAU * f * T(5.) + 1.1 * np.sin(TAU * f * .5 * T(5.)) * np.exp(-T(5.) * 2)) * np.exp(-T(5.) * k) for f, a, k in ((98, 1, .7), (117.5, .55, .9), (196, .8, 1.1), (233, .4, 1.5), (293, .45, 1.8), (392, .35, 2.4), (523, .25, 3.2), (784, .15, 4.5))) * np.minimum(T(5.) * 400, 1) + np.pad(misch(.9, (schlagk(52, .8, 6), 0, 1.6), (metall(1180, .6, 9), 0, .25)), (0, len(T(5.)) - int(.9 * SR))), 3.2, .34), .9)
schreib("muenze", hall(misch(.5, (metall(2640, .4, 11), 0, 1), (metall(3520, .4, 10), .055, .8)), .8, .2, 11000), .4)
schreib("nadel", hall(misch(.4, (zisch(.13, 2200, 8200, .5, .2), 0, 1), (metall(4600, .2, 20), 0, .12)), .5, .12, 11000), .45)
print("Glocke fertig")

# Wortlose Laute der Figuren und die Katze (eigener Zufall).  Nur diese:  ... -P werkzeug/klang.py -- laute
Z = np.random.default_rng(37)
schreib("laut_stein", hall(misch(.16, (schlagk(310, .12, 42, .5, .15), 0, 1), (filt(R(int(.05 * SR)), 400, 1800) * np.exp(-T(.05) * 90), 0, .8)), .3, .12), .4)
schreib("laut_glas", hall(misch(.3, (metall(1180, .26, 15), 0, 1), (metall(1770, .2, 20), .004, .3)), .6, .2, 9000), .22)
schreib("laut_papier", hall(misch(.14, (filt(R(int(.1 * SR)), 1400, 6500) * np.exp(-T(.1) * 34) * (.5 + .5 * np.abs(np.sin(T(.1) * 190))), 0, 1), (np.sin(TAU * 260 * T(.07)) * np.exp(-T(.07) * 50), 0, .5)), .3, .1), .32)
schreib("laut_tief", hall(misch(.3, (np.sin(TAU * 118 * T(.26) + .9 * np.sin(TAU * 59 * T(.26))) * np.sin(np.pi * T(.26) / .26) ** .6, 0, 1), (filt(R(int(.26 * SR)), 90, 420) * np.sin(np.pi * T(.26) / .26), 0, .5)), .6, .2, 2200), .5)
schreib("laut_atem", hall(misch(.2, (filt(R(int(.16 * SR)), 500, 2400) * np.sin(np.pi * T(.16) / .16) ** 1.4, 0, 1), (np.sin(TAU * (330 * T(.14) + 260 * T(.14) ** 2)) * np.sin(np.pi * T(.14) / .14), .01, .32)), .4, .18), .34)
schreib("laut_tropf", hall(misch(.24, (np.sin(TAU * (420 * T(.16) + 1500 * T(.16) ** 2)) * np.exp(-T(.16) * 24), 0, 1), (np.sin(TAU * 210 * T(.1)) * np.exp(-T(.1) * 40), 0, .6)), .6, .22), .38)
t = T(2.2); schreib("laut_schnurr", hall(filt(R(len(t)), 60, 520) * (.25 + np.maximum(0, np.sin(TAU * 25 * t)) ** 2) * (np.sin(np.pi * t / 2.2) ** .5) * (.7 + .3 * np.sin(TAU * .9 * t)), .5, .1, 1500), .5)
print("Laute fertig")

# Was in der Welt kaputtgeht (eigener Zufall).  Nur diese:  ... -P werkzeug/klang.py -- welt
Z = np.random.default_rng(53); NUR = "laute" in __import__("sys").argv
knirsch = lambda d, dicht, lo, hi, k: filt(R(int(d * SR)) * (Z.random(int(d * SR)) > dicht), lo, hi) * np.exp(-T(d) * k)
schreib("knack", hall(misch(.5, (filt(R(int(.02 * SR)), 900, 9000) * np.exp(-T(.02) * 190), 0, 2.), (schlagk(420, .12, 34, .9, .3), 0, 1.2), (schlagk(690, .08, 48, .6, .2), .012, .6), (knirsch(.2, .985, 1200, 6000, 16), .01, 2.)), .5, .14, 8000), .6)
schreib("splitter", hall(misch(.8, (schlagk(120, .3, 15, 1.2, .5), 0, 1.5), (filt(R(int(.05 * SR)), 500, 7000) * np.exp(-T(.05) * 75), 0, 2.), (schlagk(340, .1, 36), .03, .7), (schlagk(260, .12, 30), .09, .6), (knirsch(.5, .99, 700, 5200, 8), .01, 3.)), .6, .14, 7000), .75)
schreib("brocken", hall(misch(1., (schlagk(62, .5, 10, 1.6, .5), 0, 1.9), (filt(R(int(.09 * SR)), 250, 3800) * np.exp(-T(.09) * 42), 0, 2.), (knirsch(.75, .992, 300, 2600, 5.5), .03, 4.), (schlagk(190, .1, 30), .16, .6), (schlagk(150, .1, 30), .29, .45)), .8, .16, 5000), .85)
schreib("scherbe", hall(misch(.8, (filt(R(int(.03 * SR)), 1800, 12000) * np.exp(-T(.03) * 110), 0, 2.), *[(metall(f, .18, 24), t, g) for f, t, g in ((1510, 0, .8), (2240, .02, .6), (3170, .06, .45), (1930, .13, .4), (2750, .21, .3))], (schlagk(170, .16, 24), 0, .9)), .6, .16, 9000), .65)
print("Welt fertig")
# Schritte je Untergrund und Treffer je Waffe (eigener Zufall).  Nur diese:  ... -- boden
Z = np.random.default_rng(71); NUR = "laute" in __import__("sys").argv or "welt" in __import__("sys").argv
for i in range(4):
    f = 1 + .07 * i
    schreib("schritt_holz%d" % i, misch(.2, (schlagk(168 * f, .12, 34, 1.1, .25), 0, 1.3), (schlagk(402 * f, .06, 62, .5, .2), .003, .5), (filt(R(int(.03 * SR)), 900, 5200) * np.exp(-T(.03) * 130), 0, .5)), .36)
    schreib("schritt_schnee%d" % i, misch(.24, (knirsch(.2, .93, 900, 5200, 17 + i), 0, 1.5), (knirsch(.12, .9, 400, 2200, 22), .045, 1.2), (filt(R(int(.1 * SR)), 120, 500) * np.exp(-T(.1) * 40), 0, .6)), .34)
    schreib("schritt_nass%d" % i, misch(.3, (filt(R(int(.14 * SR)), 500, 3800) * np.exp(-T(.14) * 26) * (1 - np.exp(-T(.14) * 300)), 0, 1.), *[(np.sin(TAU * ((520 + 210 * j + 60 * i) * T(.035) + 5200 * T(.035) ** 2)) * np.sin(np.pi * T(.035) / .035), .03 + .035 * j, .3) for j in range(3)], (schlagk(90 * f, .08, 45, 1, 0), 0, .5)), .34)
    schreib("schritt_papier%d" % i, misch(.16, (filt(R(int(.1 * SR)), 1500, 8000) * np.exp(-T(.1) * 42) * (.5 + .5 * np.abs(np.sin(TAU * (24 + 5 * i) * T(.1)))), 0, 1.), (schlagk(130 * f, .06, 60, .8, .1), 0, .45)), .28)
    schreib("schritt_stein%d" % i, misch(.16, (filt(R(int(.04 * SR)), 1200, 7000) * np.exp(-T(.04) * 120), 0, 1.), (schlagk(240 * f, .05, 80, .8, .2), 0, .7), (knirsch(.09, .97, 1500, 7000, 30), .012, .8)), .33)
fleisch = lambda g=1.: filt(R(int(.16 * SR)), 180, 2600) * np.exp(-T(.16) * 24) * g
schreib("treff_schwer", hall(misch(.6, (schlagk(58, .32, 13, 1.6, .5), 0, 1.9), (fleisch(), .004, 1.4), (filt(R(int(.05 * SR)), 1200, 8000) * np.exp(-T(.05) * 90), 0, 1.3), (knirsch(.22, .985, 500, 4200, 14), .03, 2.2)), .5, .12, 6000), .85)
schreib("treff_kette", hall(misch(.7, *[(metall(f, .16, 30), t, g) for f, t, g in ((2150, 0, .8), (3020, .022, .6), (2610, .05, .5), (3480, .085, .35))], (schlagk(120, .14, 28, 1.2, .3), 0, 1.3), (fleisch(.8), .01, 1.)), .5, .14, 9000), .7)
schreib("treff_leicht", hall(misch(.35, (filt(R(int(.05 * SR)), 2600, 13000) * np.exp(-T(.05) * 95), 0, 1.6), (fleisch(.7), .004, .9), (metall(3900, .14, 34), 0, .3)), .4, .1, 9500), .62)
schreib("treff_faecher", hall(misch(.45, (filt(R(int(.12 * SR)), 1500, 9000) * np.exp(-T(.12) * 36) * (.4 + .6 * np.abs(np.sin(TAU * 34 * T(.12)))), 0, 1.5), (schlagk(310, .07, 50, .5, .3), 0, .9), (fleisch(.6), .01, .8)), .4, .12, 9000), .62)
schreib("treff_pinsel", hall(misch(.5, (filt(R(int(.2 * SR)), 300, 2400) * np.exp(-T(.2) * 17) * (1 - np.exp(-T(.2) * 160)), 0, 1.5), *[(np.sin(TAU * ((380 + 170 * j) * T(.05) + 3800 * T(.05) ** 2)) * np.sin(np.pi * T(.05) / .05), .04 + .04 * j, .35) for j in range(4)], (schlagk(85, .16, 24, 1.3, .2), 0, 1.2)), .5, .12, 6000), .7)
schreib("zuend", hall(misch(.9, (filt(R(int(.7 * SR)), 120, 2200) * np.exp(-T(.7) * 5.5) * (1 - np.exp(-T(.7) * 26)), 0, 1.6), (knirsch(.8, .9965, 900, 7000, 4), .06, 2.6), (schlagk(70, .2, 18, 1.4, .3), 0, .7)), .6, .14, 7000), .6)
schreib("zisch", hall(misch(.8, (filt(R(int(.7 * SR)), 2600, 11000) * np.exp(-T(.7) * 6.5) * (1 - np.exp(-T(.7) * 90)), 0, 1.2), (filt(R(int(.3 * SR)), 300, 1500) * np.exp(-T(.3) * 14), 0, .6)), .5, .14, 9000), .5)
print("Boden fertig")
