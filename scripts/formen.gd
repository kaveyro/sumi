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
# Eigene Hiebe: bild = zugrunde liegende Bewegung, hand = von Hand gebaute Haltungen statt Aufnahme, feld = Winkel, in dem getroffen wird, riss = Spalt im Boden, gerade = Stich statt Bogen
const HIEBE := {
	"stich": {"bild": "h1", "hand": "stich", "treffer": .12, "kette": .25, "ende": .52, "von": .06, "bis": .15, "schritt": 1.2, "radius": 3.3, "breite": .8, "w0": -6., "w1": 6., "kipp": 0., "hoehe": 1.12, "schaden": 1.1, "wucht": .8, "gerade": 3.3},
	"stich3": {"bild": "h3", "hand": "stich3", "treffer": .24, "kette": .5, "ende": .78, "von": .16, "bis": .28, "schritt": 2.6, "radius": 4.3, "breite": 1.3, "w0": -8., "w1": 8., "kipp": 0., "hoehe": 1.1, "schaden": 2.3, "wucht": 1.7, "gerade": 4.3},
	"spalt": {"bild": "h1", "hand": "spalt", "treffer": .17, "kette": .36, "ende": .66, "von": .08, "bis": .2, "schritt": .9, "radius": 2.4, "breite": 1., "w0": -140., "w1": 30., "kipp": 96., "hoehe": 1.05, "schaden": 1.15, "wucht": 1.3, "feld": [-34., 34.], "riss": 4.4},
	"spalt3": {"bild": "h3", "hand": "spalt3", "treffer": .3, "kette": .62, "ende": .9, "von": .14, "bis": .34, "schritt": 1.5, "radius": 2.7, "breite": 1.4, "w0": -150., "w1": 34., "kipp": 92., "hoehe": 1.1, "schaden": 2.4, "wucht": 2.2, "feld": [-44., 44.], "riss": 7.2},
	"rad": {"bild": "h3", "tempo": 1.75, "schritt": 1.5, "radius": 2.5, "breite": .9, "schaden": 1.2, "wucht": .9, "pfeile": true, "kette": .5, "ende": .74},
	"wurf_": {"bild": "h1", "hand": "stich", "treffer": .15, "kette": .33, "ende": .6, "von": .06, "bis": .16, "schritt": .6, "radius": 3.1, "breite": .7, "w0": -7., "w1": 7., "kipp": 0., "hoehe": 1.05, "schaden": 1.15, "wucht": 1., "gerade": 3.1, "stumpf": true},
	"zug": {"bild": "h3", "hand": "stich3", "treffer": .22, "kette": .46, "ende": .74, "von": .14, "bis": .26, "schritt": 1.2, "radius": 3.2, "breite": 1.4, "w0": -12., "w1": 12., "kipp": 0., "hoehe": 1.05, "schaden": 1.7, "wucht": 1.5, "gerade": 3.2}}
static var _hand := {}
static func hol(hn: String) -> Dictionary:
	if not HIEBE.has(hn): var r := (Posen.ninja[hn] as Dictionary).duplicate(); if Bewegung.an: r.merge(Bewegung.BOGEN[hn], true); r["name"] = hn; return r
	var F: Dictionary = HIEBE[hn]; var s := hol(F["bild"]); s.merge(F, true)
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
	_hand["spalt3"] = [[.2, h.call(o0, {"HY": .06, "HN": -22, "BN": -20, "FRY": .16}), .5], [.27, o1, 1.6], [.31, h.call(o2, {"HY": -.54, "KS": -30}), 1.3], [.58, h.call(o2, {"HY": -.52, "KS": -27}), .9], [.86, h.call(o2, {"HY": -.36, "KS": -12}), .6]]

# ---- Was die Hiebe ausser dem Treffer noch tun
static func hieb(sp: Spiel, n: Ninja, f: float, letzt: bool) -> void:
	var s := n.schlag; var o := n.global_position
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
