class_name Formen
# Zweite Haltung je Waffe: eigene Schlagfolge und ein eigener Kniff. Frei, sobald man mit der Waffe einen Meister besiegt hat; am Staender nimmt man sie ein zweites Mal in die Hand.
# Ein Eintrag ueberschreibt die Werte aus Werk.WAFFEN
const HALTUNG := {
	"katana": {"haltung": "Crane Stance", "satz": "Three long thrusts in one line. Narrow, but they reach far and hurt whoever is drawing back.", "folge": ["stich", "stich", "stich3"], "dash": "stich3", "tempo": 1.05, "schaden": .95, "fenster": .8, "bruch": 1.5},
	"nodachi": {"haltung": "Falling Tree", "satz": "Only overhead blows. Each one splits the ground ahead of you.", "folge": ["spalt", "spalt", "spalt3"], "dash": "spalt", "tempo": .82, "schaden": 1.5, "weite": 1.15, "bruch": 2.5},
	"kodachi": {"haltung": "Two Wheels", "satz": "You spin instead of striking. It cuts all round and knocks arrows out of the air.", "folge": ["rad", "rad", "rad", "h3"], "dash": "rad", "tempo": 1.15, "schaden": .6},
	"kusarigama": {"haltung": "The Weight", "satz": "You throw the weight straight and very far. It crushes stances, and is weak up close.", "folge": ["wurf_", "wurf_", "h3"], "dash": "wurf_", "schaden": .78, "bruch": 1.8},
	"faecher": {"haltung": "Storm Fan", "satz": "Every stroke shoves, the last one hurls. The fan never leaves your hand.", "folge": ["h1", "h2", "h1", "h3"], "wucht": 2.6, "schaden": .7, "tempo": 1.12},
	"pinsel": {"haltung": "Dry Brush", "satz": "Your strokes do not wait for anyone. They fly.", "folge": ["h1", "h2", "h1", "h2", "zug"], "tempo": 1.08, "schaden": .6}}
# Die Kette des Daemons, mit jeder Waffe dieselbe: linke Klaue, Klinge, beide ueber Kreuz, und von oben in den Boden
const DAEMON := ["d_klaue", "d_klinge", "d_kreuz", "d_sturz"]
# Eigene Hiebe: bild = zugrunde liegende Bewegung, hand = von Hand gebaute Haltungen statt Aufnahme, feld = Winkel, in dem getroffen wird, riss = Spalt im Boden, gerade = Stich statt Bogen
const HIEBE := {
	# Die Schlaege aus waffenprobe.gd
	"t_katana0": {"bild": "h3", "hand": "t_zug", "treffer": .29, "kette": .58, "ende": .88, "von": .24, "bis": .34, "schritt": 1.5, "radius": 3., "breite": 1.1, "w0": 100., "w1": -100., "kipp": 4., "hoehe": 1.1, "schaden": 2.2, "wucht": 1.5, "fern": [1, 0., 8., .6]},
	"t_katana1": {"bild": "h3", "hand": "t_salto", "treffer": .3, "kette": .56, "ende": .8, "von": .08, "bis": .44, "schritt": 3.1, "w0": -140., "w1": 130., "kipp": 8., "hoehe": 1.1, "hoch": 1.3, "ganz": true, "radius": 2.4, "breite": 1., "schaden": 2., "wucht": 1.3},
	"t_katana2": {"bild": "h3", "tempo": 1.3, "schritt": .4, "radius": 3., "breite": 1.1, "schaden": 1.6, "wucht": 1., "nach": [2, .12, 3.1, .5], "ganz": true},
	"t_nodachi0": {"bild": "h3", "hand": "spalt3", "treffer": .3, "kette": .7, "ende": 1., "von": .14, "bis": .34, "schritt": 1.7, "radius": 2.9, "breite": 1.7, "w0": -150., "w1": 34., "kipp": 92., "hoehe": 1.1, "schaden": 2.6, "wucht": 2.4, "feld": [-60., 60.], "riss": 9.5, "bruch": 1.6},
	"t_nodachi1": {"bild": "h1", "hand": "t_knauf", "treffer": .12, "kette": .34, "ende": .6, "von": .05, "bis": .15, "schritt": 1.3, "radius": 2.2, "breite": .6, "w0": -50., "w1": 50., "kipp": 0., "hoehe": 1.2, "schaden": .9, "wucht": 2.6, "banne": 1.5, "bruch": 2.},
	"t_nodachi2": {"bild": "h3", "tempo": .95, "schritt": .3, "radius": 3.3, "breite": 1.5, "schaden": 2.4, "wucht": 2., "sog": 6.5, "ganz": true},
	"t_kodachi0": {"bild": "h3", "hand": "t_zug", "treffer": .29, "kette": .58, "ende": .88, "von": .24, "bis": .34, "schritt": .9, "radius": 2.5, "breite": .9, "w0": 100., "w1": -100., "kipp": 30., "hoehe": 1.15, "schaden": 2., "wucht": 1., "fern": [2, 16., 7.5, .7]},
	"t_kodachi1": {"bild": "h3", "hand": "t_salto", "treffer": .3, "kette": .56, "ende": .8, "von": .08, "bis": .44, "schritt": 3.1, "w0": -140., "w1": 130., "kipp": 8., "hoehe": 1.1, "hoch": 1.3, "ganz": true, "radius": 2.2, "breite": .8, "schaden": 1.6, "wucht": .9, "regen": 3},
	"t_kodachi2": {"bild": "h1", "hand": "stich", "treffer": .1, "kette": .46, "ende": .7, "von": .05, "bis": .13, "schritt": .8, "radius": 2.5, "breite": .7, "w0": -80., "w1": 80., "kipp": 40., "hoehe": 1.15, "schaden": 1.6, "wucht": .6, "regen": 6},
	"t_kusarigama0": {"bild": "h3", "tempo": 1.1, "schritt": .3, "radius": 2.9, "breite": .9, "schaden": 1.4, "wucht": .5, "sog": 7.5, "ganz": true},
	"t_kusarigama1": {"bild": "h1", "hand": "stich3", "treffer": .2, "kette": .46, "ende": .74, "von": .12, "bis": .22, "schritt": .4, "radius": 3.4, "breite": .9, "w0": -14., "w1": 14., "kipp": 0., "hoehe": 1.1, "schaden": 1.7, "wucht": .9, "gerade": 3.4, "stumpf": true, "bruch": 3.5},
	"t_kusarigama2": {"bild": "h3", "tempo": 1.2, "schritt": .3, "radius": 2.5, "breite": .9, "schaden": 1.7, "wucht": 1.1, "nach": [1, .2, 4.4, .8], "ganz": true},
	"t_faecher0": {"bild": "h3", "hand": "t_zug", "treffer": .29, "kette": .58, "ende": .88, "von": .24, "bis": .34, "schritt": .6, "radius": 2.8, "breite": 1.5, "w0": 110., "w1": -110., "kipp": 2., "hoehe": 1.1, "schaden": 1.7, "wucht": 2.6, "boe": true, "sturm": true},
	"t_faecher1": {"bild": "h1", "hand": "t_knauf", "treffer": .12, "kette": .34, "ende": .6, "von": .05, "bis": .15, "schritt": 1.1, "radius": 2.5, "breite": .8, "w0": -70., "w1": 70., "kipp": 0., "hoehe": 1.2, "schaden": 1.3, "wucht": 2.2, "banne": 1.1, "sturm": true},
	"t_faecher2": {"bild": "h3", "hand": "t_zurueck", "treffer": .26, "kette": .56, "ende": .8, "von": .05, "bis": .3, "schritt": -2.6, "radius": 2.5, "breite": .9, "w0": 100., "w1": -100., "kipp": 6., "hoehe": 1.1, "hoch": .8, "schaden": 1.6, "wucht": 1., "fern": [3, 22., 8., .75]},
	"t_pinsel0": {"bild": "h3", "tempo": 1.05, "schritt": .4, "radius": 3.4, "breite": 1.6, "schaden": 1.7, "wucht": 1., "signiert": true, "ganz": true},
	"t_pinsel1": {"bild": "h3", "hand": "stich3", "treffer": .22, "kette": .46, "ende": .74, "von": .14, "bis": .26, "schritt": 1.6, "radius": 4., "breite": 1.5, "w0": -12., "w1": 12., "kipp": 0., "hoehe": 1.05, "schaden": 2.1, "wucht": 1.5, "gerade": 4., "signiert": true, "bruch": 1.5},
	"t_pinsel2": {"bild": "h3", "hand": "spalt3", "treffer": .3, "kette": .62, "ende": .9, "von": .14, "bis": .34, "schritt": 1., "radius": 2.8, "breite": 1.8, "w0": -150., "w1": 34., "kipp": 92., "hoehe": 1.1, "schaden": 2., "wucht": 1.6, "feld": [-50., 50.], "riss": 7., "signiert": true},
	"stich": {"bild": "h1", "hand": "stich", "treffer": .12, "kette": .25, "ende": .52, "von": .06, "bis": .15, "schritt": 1.2, "radius": 3.3, "breite": .8, "w0": -6., "w1": 6., "kipp": 0., "hoehe": 1.12, "schaden": 1.1, "wucht": .8, "gerade": 3.3},
	"stich3": {"bild": "h3", "hand": "stich3", "treffer": .24, "kette": .5, "ende": .78, "von": .16, "bis": .28, "schritt": 2.6, "radius": 4.3, "breite": 1.3, "w0": -8., "w1": 8., "kipp": 0., "hoehe": 1.1, "schaden": 2.3, "wucht": 1.7, "gerade": 4.3},
	"spalt": {"bild": "h1", "hand": "spalt", "treffer": .17, "kette": .36, "ende": .66, "von": .08, "bis": .2, "schritt": .9, "radius": 2.4, "breite": 1., "w0": -140., "w1": 30., "kipp": 96., "hoehe": 1.05, "schaden": 1.15, "wucht": 1.3, "feld": [-34., 34.], "riss": 4.4},
	"spalt3": {"bild": "h3", "hand": "spalt3", "treffer": .3, "kette": .62, "ende": .9, "von": .14, "bis": .34, "schritt": 1.5, "radius": 2.7, "breite": 1.4, "w0": -150., "w1": 34., "kipp": 92., "hoehe": 1.1, "schaden": 2.4, "wucht": 2.2, "feld": [-44., 44.], "riss": 7.2},
	"rad": {"bild": "h3", "tempo": 1.75, "schritt": 1.5, "radius": 2.5, "breite": .9, "schaden": 1.2, "wucht": .9, "pfeile": true, "kette": .5, "ende": .74},
	"d_klaue": {"bild": "h2", "hand": "d_klaue", "krallen": 1, "treffer": .12, "kette": .25, "ende": .52, "von": .05, "bis": .17, "schritt": 1.5, "radius": 2.5, "breite": .8, "w0": 110., "w1": -110., "kipp": -14., "hoehe": 1.1, "schaden": 1.1, "wucht": 1.2},
	"d_klinge": {"bild": "h1", "krallen": 1, "treffer": .13, "kette": .26, "ende": .54, "von": .06, "bis": .18, "schritt": 1.5, "radius": 2.6, "breite": .9, "w0": -110., "w1": 110., "kipp": 20., "hoehe": 1.15, "schaden": 1.15, "wucht": 1.2},
	"d_kreuz": {"bild": "h2", "hand": "d_kreuz", "krallen": 2, "treffer": .2, "kette": .36, "ende": .66, "von": .12, "bis": .25, "schritt": 1.9, "radius": 2.7, "breite": 1.1, "w0": 105., "w1": -95., "kipp": 38., "hoehe": 1.15, "schaden": 1.5, "wucht": 1.5},
	"d_sturz": {"bild": "h3", "hand": "d_sturz", "hoch": 1.15, "krallen": 3, "treffer": .36, "kette": .6, "ende": .9, "von": .1, "bis": .34, "schritt": 2.2, "radius": 3., "breite": 1.5, "w0": -130., "w1": 58., "kipp": 90., "hoehe": 1.2, "feld": [-50., 50.], "schaden": 2.4, "wucht": 2.2},
	"wurf_": {"bild": "h1", "hand": "stich", "treffer": .15, "kette": .33, "ende": .6, "von": .06, "bis": .16, "schritt": .6, "radius": 3.1, "breite": .7, "w0": -7., "w1": 7., "kipp": 0., "hoehe": 1.05, "schaden": 1.15, "wucht": 1., "gerade": 3.1, "stumpf": true},
	"zug": {"bild": "h3", "hand": "stich3", "treffer": .22, "kette": .46, "ende": .74, "von": .14, "bis": .26, "schritt": 1.2, "radius": 3.2, "breite": 1.4, "w0": -12., "w1": 12., "kipp": 0., "hoehe": 1.05, "schaden": 1.7, "wucht": 1.5, "gerade": 3.2}}
static var _hand := {}
static func hol(hn: String) -> Dictionary:
	if not HIEBE.has(hn): var r := (Posen.ninja[hn] as Dictionary).duplicate(); if Bewegung.an: r.merge(Bewegung.BOGEN[hn], true); r["name"] = hn; return r
	var F: Dictionary = HIEBE[hn]; var s := hol(F["bild"]); s.merge(F, true); if hn.begins_with("t_"): s["technik"] = true
	if F.has("hand"): s["keys"] = _keys(F["hand"])
	return s
static func _keys(n: String) -> Array:
	if _hand.is_empty(): _baue()
	return _hand[n]
static func _baue() -> void:
	var h := Posen.h; var g: PackedFloat32Array = Posen.ninja["ruhe"]
	# Stich: Klinge flach zurueck an die Huefte, dann der ganze Koerper hinterher
	var s0 := h.call(g, {"HY": -.27, "HW": -44, "BW": -38, "HN": 14, "BN": 6, "GW": -70, "GR": .26, "GH": .02, "KL": -6, "KS": 2, "KO": 90, "LX": -.1, "LY": .04, "LZ": .46, "FLX": -.12, "FLZ": .3, "FRX": .18, "FRZ": -.42, "FRW": -46}) as PackedFloat32Array
	var s1 := h.call(s0, {"HY": -.34, "HZ": .24, "HW": 24, "BW": 30, "HN": 28, "GW": 2, "GR": .68, "GH": .04, "KL": 0, "KS": 0, "LX": -.38, "LY": -.1, "LZ": -.4, "FRZ": .66, "FRW": 0, "FLZ": -.5, "FLW": 38, "FLN": 28}) as PackedFloat32Array
	_hand["stich"] = [[.07, s0, .6], [.125, s1, 1.7], [.24, h.call(s1, {"GR": .64}), .8], [.5, h.call(s1, {"GR": .5, "HY": -.26, "KS": -6}), .6]]
	_hand["stich3"] = [[.16, h.call(s0, {"HY": -.4, "HW": -56, "BW": -46, "GR": .2}), .5], [.235, h.call(s1, {"HY": -.46, "HN": 36, "FRZ": .8, "FLZ": -.66}), 1.8], [.44, h.call(s1, {"HY": -.44, "HN": 34, "FRZ": .8, "FLZ": -.66, "GR": .66}), .8], [.72, h.call(s1, {"GR": .48, "HY": -.3}), .7]]
	# Spalthieb: weit ueber den Kopf, dann bis auf den Boden
	var o0 := h.call(g, {"ZH": 1, "HY": -.06, "HN": -16, "BN": -14, "HW": -8, "BW": -8, "KN": -6, "GW": -14, "GR": .22, "GH": .62, "KL": -174, "KS": 34, "FLZ": .34, "FRZ": -.3}) as PackedFloat32Array
	var o1 := h.call(o0, {"HY": -.24, "HN": 26, "BN": 12, "HW": 4, "BW": 6, "GW": -2, "GR": .58, "GH": .1, "KL": -2, "KS": 24, "FRZ": .3, "FLZ": -.1}) as PackedFloat32Array
	var o2 := h.call(o1, {"HY": -.44, "HN": 40, "BN": 26, "HW": 8, "GR": .5, "GH": -.36, "KL": 2, "KS": -26, "FRZ": .56, "FLZ": -.42, "FLW": 36, "FLN": 26}) as PackedFloat32Array
	_hand["spalt"] = [[.1, o0, .6], [.15, o1, 1.6], [.18, o2, 1.2], [.34, h.call(o2, {"KS": -22}), .8], [.6, h.call(o2, {"HY": -.34, "KS": -10}), .6]]
	var P := Posen.ninja; var i0: PackedFloat32Array = P["iai0"]; var i1: PackedFloat32Array = P["iai1"]
	# Daemon: tief und breit, die Klauen weit vom Leib
	var d0 := h.call(g, {"HY": -.3, "HN": 16, "BN": 8, "KN": -12, "HW": 36, "BW": 42, "GW": -50, "GR": .4, "GH": -.2, "KL": -100, "KS": -20, "LX": -.52, "LY": .22, "LZ": -.2, "FLX": -.2, "FLZ": -.3, "FRX": .22, "FRZ": .42}) as PackedFloat32Array
	var d1 := h.call(d0, {"HY": -.38, "HZ": .2, "HN": 32, "HW": -24, "BW": -34, "GW": -112, "GR": .5, "KL": -160, "LX": .02, "LY": -.02, "LZ": .66, "FLZ": .6, "FLW": 0, "FRZ": -.5, "FRW": -40}) as PackedFloat32Array
	_hand["d_klaue"] = [[.075, d0, .6], [.125, d1, 1.8], [.19, h.call(d1, {"HW": -44, "BW": -52, "LX": .36, "LY": -.22, "LZ": .42}), 1.1], [.5, h.call(d1, {"HW": -30, "BW": -36, "LX": .1, "LY": -.3, "LZ": .4, "HY": -.3}), .7]]
	var x0 := h.call(d0, {"HY": -.12, "HW": 0, "BW": 0, "HN": -12, "BN": -26, "KN": -6, "GW": -108, "GR": .58, "GH": .3, "KL": -150, "KS": 40, "LX": -.64, "LY": .3, "LZ": -.16, "FLZ": .36, "FRZ": -.36}) as PackedFloat32Array
	var x1 := h.call(x0, {"HY": -.42, "HZ": .24, "HN": 38, "BN": 24, "KN": -24, "GW": 34, "GR": .56, "GH": -.16, "KL": 84, "KS": -20, "LX": .26, "LY": -.2, "LZ": .54, "FLZ": -.56, "FLW": 30, "FRZ": .66, "FRW": 0}) as PackedFloat32Array
	_hand["d_kreuz"] = [[.13, x0, .6], [.205, x1, 1.8], [.32, h.call(x1, {"GW": 62, "KL": 120, "LX": .34, "LZ": .38}), 1.], [.64, h.call(x1, {"GW": -30, "GR": .5, "KL": -60, "LX": -.4, "LZ": .3, "HY": -.3}), .7]]
	var y0 := h.call(x0, {"HY": .02, "HN": -18, "BN": -22, "GW": -16, "GR": .24, "GH": .6, "KL": -20, "KS": 120, "LX": -.2, "LY": .56, "LZ": .1, "FLX": -.16, "FLY": .4, "FLZ": -.2, "FLN": 50, "FRX": .16, "FRY": .5, "FRZ": .24, "FRW": 0}) as PackedFloat32Array
	var y1 := h.call(y0, {"HY": -.56, "HN": 44, "BN": 32, "KN": -34, "GW": -22, "GR": .56, "GH": -.46, "KL": -10, "KS": -30, "LX": -.26, "LY": -.3, "LZ": .5, "FLX": -.3, "FLY": 0, "FLZ": -.4, "FLN": 30, "FRX": .3, "FRY": 0, "FRZ": .5}) as PackedFloat32Array
	_hand["d_sturz"] = [[.12, h.call(d0, {"HY": -.5, "HW": 0, "BW": 0, "HN": 30, "LX": -.3, "LY": -.3, "LZ": -.2}), .6], [.26, y0, .8], [.36, y1, 2.], [.62, h.call(y1, {"HY": -.6}), 1.], [.9, h.call(d0, {"HW": 0, "BW": 0}), .8]]
	# Ziehen aus der Huefte, lange gehalten
	_hand["t_zug"] = [[.1, i0, .6], [.255, h.call(i0, {"HY": -.56}), 1.], [.31, i1, 1.8], [.56, h.call(i1, {"HY": -.46}), .8], [.86, P["iai2"], .8]]
	# Ueber den Gegner hinweg, Kopf nach unten, die Klinge zieht im Scheitel durch
	Finisher.bereite(); var S: Array = Finisher.alle["salto"]["N"]; _hand["t_salto"] = [[.07, S[0][1], .6], [.15, S[1][1], 1.], [.27, S[2][1], 1.], [.39, S[3][1], 1.], [.46, S[4][1], 1.2], [.78, S[4][1], .9]]
	# Knauf voran aus der Schulter
	var k0 := h.call(P["par_hoch"], {"HY": -.2, "HW": -30, "BW": -26}) as PackedFloat32Array; var k1 := h.call(k0, {"HY": -.34, "HZ": .22, "HW": 26, "BW": 28, "HN": 24, "GW": 10, "GR": .6, "GH": .12, "KL": 170, "KS": 30, "FRZ": .56, "FLZ": -.5, "FLN": 26}) as PackedFloat32Array
	_hand["t_knauf"] = [[.06, k0, .6], [.12, k1, 1.8], [.3, h.call(k1, {"GR": .54}), .8], [.58, h.call(k1, {"HY": -.24, "GR": .46}), .7]]
	# Sprung nach hinten, im Flug der Zug
	var r0 := h.call(i0, {"HY": .02, "HN": -12, "FLY": .34, "FRY": .44, "FLZ": .2, "FRZ": .4}) as PackedFloat32Array
	_hand["t_zurueck"] = [[.07, h.call(i0, {"HY": -.6}), .6], [.2, r0, .8], [.27, h.call(i1, {"HY": -.04, "FLY": .22, "FRY": .2}), 1.7], [.36, h.call(i1, {"HY": -.5}), 1.], [.56, h.call(i1, {"HY": -.44}), .8], [.78, P["iai2"], .8]]
	_hand["spalt3"] = [[.2, h.call(o0, {"HY": .06, "HN": -22, "BN": -20, "FRY": .16}), .5], [.27, o1, 1.6], [.31, h.call(o2, {"HY": -.54, "KS": -30}), 1.3], [.58, h.call(o2, {"HY": -.52, "KS": -27}), .9], [.86, h.call(o2, {"HY": -.36, "KS": -12}), .6]]

# ---- Was die Hiebe ausser dem Treffer noch tun
static func wie(w: String, f: int) -> Dictionary: return {} if f == 0 else HALTUNG[w] if f == 1 else Meisterwaffe.ALLE[w]
static func hieb(sp: Spiel, n: Ninja, f: float, letzt: bool) -> void:
	var s := n.schlag; var o := n.global_position
	if str(s["name"]).begins_with("t_") or s.has("technik"): Waffenprobe.wirke(n, s, f)
	if s.has("riss"): _spalte(sp, n, float(s["riss"]) * sp.reichweite(), float(s["schaden"]) * f * (.62 if letzt else .5))
	if n.waffe == "faecher" and n.form == 1 and letzt: sp.umbau.boe(n)
	if s.has("pfeile"): fange(sp, o, float(s["radius"]) * sp.reichweite() + .7)
# Der Boden reisst in gerader Linie auf
static func _spalte(sp: Spiel, n: Ninja, weit: float, schaden: float) -> void:
	var o := n.global_position; var d := n.ziel; var h := Hieb.neu(sp, n, Basis(Vector3.UP, Ninja.winkel(d)), .07, 0, 0, 1, .9, .7, weit); h.wer = null; h.global_position = o + d * .9 + Vector3(0, .07, 0)
	sp.welt.bahn(o, o + d * weit, .7, 2); sp.klang.spiel("wumm", o, -5., 1.3); sp.ruettel = minf(sp.ruettel + .22, .9)
	for i in int(weit / .8): var u := 1.2 + .8 * i; sp.nach(.02 * i, func() -> void: sp.blut.stoss(o + d * u + Vector3(0, .1, 0), Vector3.UP * 2.4, .7, false, .35))
	for g in sp.platz.nahe(o, weit + .6):
		var r := g.global_position - o; r.y = 0.; var u := r.dot(d); if u > 0. and (r - d * u).length() < .95 + g.dick * .3 and r.length() > float(n.schlag["radius"]) * sp.reichweite() + .35: h.blutig(); g.haltung -= .8; g.haltungT = 2.; sp.trifft(g, schaden / 1.6, d, 1.1)
# Nimmt Geschosse im Umkreis aus der Luft
static func fange(sp: Spiel, o: Vector3, weit: float) -> int:
	var z := 0
	for g: Samurai in sp.gegner:
		if not is_instance_valid(g) or not g is Krieger: continue
		for x in (g as Krieger).geschosse:
			if x["zurueck"] or float(x["t"]) > 5. or Vector2((x["o"] as Vector3).x - o.x, (x["o"] as Vector3).z - o.z).length() > weit: continue
			x["t"] = 9.; z += 1; sp.funke(x["o"], 1.2, Umbau.STAHL); sp.klang.spiel("parade", x["o"], -6., 1.7)
	return z
static func takt(sp: Spiel, n: Ninja) -> void:
	if n.zustand == Ninja.HIEB and n.schlag.has("pfeile") and n.t < .4: fange(sp, n.global_position, float(n.schlag["radius"]) * sp.reichweite() + .7)
static func faktor(n: Ninja, g: Samurai) -> float:
	var s := n.schlag; if n.zustand != Ninja.HIEB: return 1.
	if s.has("stumpf") and n.global_position.distance_to(g.global_position) > 2.9: g.haltung -= 1.4; g.haltungT = 2.2; if g.haltung <= 0. and g.zustand not in [Samurai.PRALL, Samurai.OFFEN]: g.brich()
	if s.has("gerade") and n.waffe == "katana" and g.zustand == Samurai.AUS: g.haltung -= 1.; g.haltungT = 2.2; return 1.6
	return 1.
