class_name Finisher
# Vollstreckungen als Daten. Zeiten in Sekunden, Strecken in Metern entlang der Achse Ninja -> Gegner (0 = Gegner, minus = davor).
# W Weg des Ninja [t, laengs, quer (+ rechts), hoehe], G Weg des Gegners [t, laengs], N/S Haltungen, H Hiebe [t, kipp, hoehe, von, bis, radius, breite] oder [t, kipp, hoehe, laenge],
# B Blut [t, Koerperteil, Winkel zur Achse, Menge], K Klang [t, Name, dB, Tempo], schnitt = Zeitpunkt, E Ebenen [Koerperteil, Hoehe dazu, Kipp, Drehung], fall = Sekunden bis zum Auseinanderfallen, stoss [Winkel, Kraft]
static var alle := {}
const TEILE := {"hals": Koerper.KOPF, "brust": Koerper.BRUST, "bauch": Koerper.BAUCH, "knie": Koerper.SCHIENR}

static func _dazu(p: PackedFloat32Array, d: Dictionary) -> PackedFloat32Array:
	var q := p.duplicate()
	for x: String in d: q[Posen.NAMEN.find(x)] += float(d[x])
	return q
static func bereite() -> void:
	if not alle.is_empty(): return
	Posen.bereite(); var P := Posen.ninja; var S := Posen.sam; var h := Posen.h
	var k := func(s: String, i: int, d := {}) -> PackedFloat32Array: return _dazu(P[s]["keys"][i][1], d)
	var auf := h.call(S["ruhe"], {"HY": -.03, "HN": -8, "BN": -6, "KN": -12, "ZH": 0, "GW": -62, "GR": .44, "GH": -.3, "KL": -60, "KS": -42, "LX": -.4, "LY": -.32, "LZ": .06, "FRZ": .16, "FLZ": -.16}) as PackedFloat32Array
	var krumm := h.call(S["ruhe"], {"HY": -.14, "HN": 36, "BN": 34, "KN": -14, "ZH": 0, "GW": -40, "GR": .46, "GH": -.22, "KL": -40, "KS": -50, "LX": -.06, "LY": -.22, "LZ": .5, "FRZ": .12, "FLZ": -.24}) as PackedFloat32Array
	var knie := h.call(S["offen"], {"HN": 2, "BN": 0, "KN": -18}) as PackedFloat32Array
	var tritt := h.call(S["ruhe"], {"HY": -.14, "HZ": -.16, "HN": 36, "BN": 28, "KN": 22, "ZH": 0, "GW": -34, "GR": .52, "GH": .1, "KL": -40, "KS": 40, "LX": -.2, "LY": .02, "LZ": .54, "FRZ": .3, "FLZ": .16}) as PackedFloat32Array
	var hohl := h.call(S["weh0"], {"HN": -24, "BN": -24, "HW": 0, "BW": 0, "KN": -30, "HZ": .1}) as PackedFloat32Array
	# 1 Kopf: im Vorbeigehen
	alle["kopf"] = {"W": [[.1, -1.4, 0, 0], [.17, -1.3, -.1, 0], [.25, .95, -.55, 0], [.95, 1.3, -.6, 0]], "N": [[.11, k.call("h1", 0, {"GH": .28}), .6], [.18, k.call("h1", 1, {"GH": .34, "HY": .06}), 1.5], [.24, k.call("h1", 2, {"GH": .3, "HY": .06}), 1.], [.32, k.call("h1", 3, {"GH": .22}), .5], [.55, k.call("h1", 4, {"GH": .1}), 1.], [.92, P["iai2"], 1.]],
		"S": [[.13, auf, .6], [.9, auf, 1.]], "H": [[.15, 8, 1.42, -105, 100, 1.95, .8]], "B": [[.2, "hals", 90, .7]], "schnitt": .2, "E": [["hals", .02, 8, 0]], "fall": .2, "stoss": [40, 2.6], "ende": .98}
	# 2 Kreuz: zwei Hiebe, vier Teile
	alle["kreuz"] = {"W": [[.1, -1.35, 0, 0], [.3, -1.2, .1, 0], [.42, -1.05, 0, 0], [.9, -1.3, 0, 0]], "N": [[.1, k.call("h1", 0, {"GH": .35, "KS": 34}), .55], [.17, k.call("h1", 2, {"GH": -.2, "KS": -26}), 1.4], [.25, k.call("h2", 0, {"GH": .62, "KS": 60}), .7], [.33, k.call("h2", 2, {"GH": -.48, "KS": -44, "HY": -.12}), 1.4], [.41, k.call("h2", 3, {"GH": -.56, "KS": -56, "HY": -.14}), .5], [.75, k.call("h2", 4, {"GH": -.5, "KS": -56}), 1.]],
		"S": [[.13, auf, .6], [.22, S["weh1"], .5], [.34, S["weh0"], .7]], "H": [[.11, 40, 1.2, -105, 100, 2.1, .85], [.27, -40, 1.2, 105, -105, 2.2, .95]], "B": [[.15, "brust", -90, .8]], "schnitt": .31, "E": [["brust", -.06, 42, 0], ["bauch", .06, -42, 0]], "fall": .12, "stoss": [0, 3.4], "ende": .9}
	# 3 Spalter: Sprung, von oben bis unten
	var duck := h.call(P["ruhe"], {"HY": -.42, "HN": 36, "HW": 0, "BW": 0, "GW": -60, "GR": .4, "GH": -.3, "KL": -150, "KS": -8, "LX": -.3, "LY": -.1, "LZ": -.3}) as PackedFloat32Array
	var ueber := h.call(P["ruhe"], {"HY": 0, "HN": -14, "BN": -16, "KN": 16, "HW": 0, "BW": 0, "GW": 0, "GR": .2, "GH": .52, "KL": 0, "KS": 132, "ZH": 1, "FLX": -.14, "FLZ": -.28, "FLY": .32, "FLN": 45, "FLW": 0, "FRX": .14, "FRZ": .24, "FRY": .38, "FRW": 0}) as PackedFloat32Array
	var nieder := h.call(ueber, {"HY": -.44, "HN": 32, "BN": 24, "KN": -8, "GR": .52, "GH": -.42, "KS": -24, "FRZ": .5, "FRY": 0, "FLZ": -.42, "FLY": 0, "FLN": 45}) as PackedFloat32Array
	alle["spalt"] = {"W": [[.1, -1.75, 0, 0], [.27, -1.35, 0, .95], [.38, -1.1, 0, .12], [.42, -1.1, 0, 0], [1., -1.25, 0, 0]], "N": [[.1, duck, .6], [.27, ueber, .7], [.38, nieder, 1.7], [.95, nieder, 1.]], "S": [[.2, knie, .6], [.6, knie, 1.]], "H": [[.3, 90, 1.25, -118, 52, 2.0, .9]], "B": [], "schnitt": .36, "E": [["brust", 0, 90, 0]], "fall": .14, "stoss": [0, 1.1], "ende": 1.}
	# 4 Stich: durchbohren, halten, herausreissen
	var z0 := h.call(P["ruhe"], {"HY": -.26, "HN": 8, "HW": -48, "BW": -38, "KN": 4, "GW": -100, "GR": .3, "GH": -.22, "KL": -4, "KS": 2, "LX": -.22, "LY": .02, "LZ": .46, "FRX": .18, "FRZ": -.4, "FRW": -50, "FLX": -.16, "FLZ": .34, "FLW": 0}) as PackedFloat32Array
	var z1 := h.call(z0, {"HY": -.3, "HN": 24, "HW": 26, "BW": 26, "GW": 0, "GR": .55, "GH": -.2, "KL": 2, "KS": 2, "HZ": .14, "FRZ": .6, "FRW": 0, "FLZ": -.42, "FLW": 40, "FLN": 30, "LX": -.32, "LY": -.05, "LZ": -.32}) as PackedFloat32Array
	alle["stich"] = {"W": [[.1, -1.5, 0, 0], [.18, -1.15, 0, 0], [.46, -1.02, 0, 0], [.6, -1.35, .15, 0], [1., -1.5, .15, 0]], "N": [[.1, z0, .55], [.17, z1, 1.5], [.46, h.call(z1, {"HN": 30, "GR": .5}), 1.], [.57, k.call("h2", 2), 1.4], [.65, k.call("h2", 3), .5], [1., k.call("h2", 4), 1.]],
		"S": [[.16, auf, .6], [.21, krumm, .8], [.5, krumm, 1.], [.62, S["weh1"], .7]], "H": [[.5, 20, 1.1, 60, -105, 2.0, .8]], "B": [[.18, "bauch", 0, 1.], [.3, "bauch", 10, .4], [.4, "bauch", -10, .4]], "K": [[.15, "stich", 0, 1.]], "schnitt": .56, "E": [["bauch", .04, 14, 0]], "fall": .08, "stoss": [-70, 3.2], "ende": 1.}
	# 5 Scheiben: vorbei, einstecken, dann faellt er auseinander
	alle["scheiben"] = {"W": [[.1, -1.5, 0, 0], [.17, -1.5, -.3, 0], [.23, 1.25, -.5, 0], [1.1, 1.5, -.5, 0]], "N": [[.12, P["iai0"], .6], [.21, P["iai1"], 1.4], [.5, P["iai1"], 1.], [.74, P["iai2"], 1.], [1.15, P["iai2"], 1.]],
		"S": [[.13, auf, .6], [.9, auf, 1.]], "H": [[.19, 5, .62, 3.2], [.23, -7, 1.12, 3.2], [.27, 8, 1.46, 3.2]], "B": [[.24, "hals", 80, .35], [.3, "bauch", -80, .35]], "K": [[.2, "iai", -2, 1.1], [.72, "einzug", 2, 1.]], "schnitt": .24, "E": [["knie", .12, 6, 0], ["bauch", .07, -9, 12], ["hals", .02, 9, -10]], "fall": .5, "stoss": [30, 1.5], "ende": 1.12}
	# 6 Rueckstich: von hinten hinein und nach oben heraus
	alle["ruecken"] = {"hinten": true, "W": [[.1, -1.4, 0, 0], [.18, -1.05, 0, 0], [.42, -1., 0, 0], [.6, -1.2, 0, 0], [1., -1.35, 0, 0]], "N": [[.1, z0, .55], [.17, z1, 1.5], [.4, h.call(z1, {"KS": 14}), 1.], [.54, h.call(ueber, {"HY": -.12, "FLY": 0, "FRY": 0, "FLN": 20, "HN": -4}), 1.5], [1., h.call(ueber, {"HY": -.16, "FLY": 0, "FRY": 0, "FLN": 20, "HN": 0, "KS": 146}), 1.]],
		"S": [[.18, hohl, .8], [.5, hohl, 1.]], "H": [[.46, 90, 1.25, 20, -118, 1.9, .8]], "B": [[.18, "bauch", 0, 1.], [.3, "bauch", 0, .5]], "K": [[.15, "stich", 0, .92]], "schnitt": .5, "E": [["brust", 0, 90, 0]], "fall": .1, "stoss": [0, 1.6], "ende": .98}
	# 7 Wirbel: Beine und Rumpf in einer Drehung
	alle["wirbel"] = {"W": [[.1, -1.25, 0, 0], [.3, -1.1, .35, 0], [.6, -1., .5, 0], [1., -1.05, .5, 0]], "N": [[.11, k.call("h3", 0), .5], [.18, k.call("h3", 1), 1.5], [.25, k.call("h3", 2), 1.], [.32, k.call("h3", 3), .7], [.4, k.call("h3", 4), .4], [.85, k.call("h3", 5), 1.]],
		"S": [[.14, auf, .6], [.6, auf, 1.]], "H": [[.15, 3, .62, -120, 215, 2.35, .95], [.2, 26, 1.2, -120, 180, 2.1, .8]], "B": [[.22, "knie", -90, .6]], "schnitt": .25, "E": [["knie", .1, 4, 0], ["brust", -.03, 27, 0]], "fall": .12, "stoss": [-80, 3.], "ende": .9}
	# 8 Tritt: wegtreten, hinterher, aufsteigend durch
	var t0 := h.call(P["ruhe"], {"HY": -.1, "HN": -4, "HW": 12, "BW": -14, "FLX": -.06, "FLZ": .0, "FLW": 30, "FRX": .06, "FRZ": .3, "FRY": .52, "FRN": 10, "FRW": 0, "GW": -100, "GH": -.1, "LX": -.42, "LY": .0, "LZ": .2}) as PackedFloat32Array
	var t1 := h.call(t0, {"HY": -.06, "HN": -26, "BN": -4, "HZ": .1, "HW": 24, "FRZ": .92, "FRY": .86, "FRN": -30, "FLN": 10, "LX": -.5, "LZ": -.1}) as PackedFloat32Array
	alle["tritt"] = {"W": [[.1, -1.15, 0, 0], [.3, -1.05, 0, 0], [.38, -.95, 0, 0], [.48, -.15, .1, 0], [.95, -.2, .15, 0]], "G": [[.15, 0], [.3, .85], [.48, 1.]], "N": [[.1, t0, .55], [.16, t1, 1.5], [.27, t1, 1.], [.39, k.call("h2", 0), .7], [.48, k.call("h2", 2), 1.4], [.55, k.call("h2", 3), .5], [.95, k.call("h2", 4), 1.]],
		"S": [[.14, auf, .6], [.19, tritt, .8], [.44, S["weh1"], .8]], "H": [[.42, 30, 1.15, 105, -105, 2.3, .95]], "B": [], "K": [[.15, "wumm", -2, 1.25]], "schnitt": .47, "E": [["brust", -.04, 32, 0]], "fall": .07, "stoss": [-50, 5.], "ende": .92}
	# Boss am Tor: der Schaft der Lanze wird durchtrennt, zuletzt auf die Schultern, Klinge in den Nacken, hinter ihm landen
	var W := Posen.wae; var halt := h.call(W["block"], {"GH": .34, "KS": 8, "KL": 88, "HN": -4}) as PackedFloat32Array; var hin := h.call(W["weh0"], {"ZH": 0}) as PackedFloat32Array; var hoch_ := h.call(ueber, {"FLY": 0, "FRY": 0, "FLN": 20, "HY": -.12}) as PackedFloat32Array
	alle["schaft"] = {"nur": true, "W": [[.12, -2.2, 0, 0], [.2, -1.55, .1, 0], [.36, -1.6, 0, 0], [.52, -1.2, 0, 0], [1.05, -1.9, 0, 0]], "N": [[.12, k.call("h2", 0), .55], [.2, k.call("h2", 2), 1.4], [.28, k.call("h2", 3), .5], [.42, hoch_, .7], [.52, nieder, 1.7], [1.05, nieder, 1.]],
		"S": [[.16, halt, .6], [.46, halt, 1.], [.58, hin, .6]], "H": [[.14, 24, 1.3, 105, -105, 2.4, .9], [.46, 90, 1.5, -118, 52, 2.4, 1.05]], "B": [], "K": [[.18, "parade", 0, .8], [.5, "bruch", 1, .7], [.5, "parade", 1, .6]], "schnitt": .5, "E": [["brust", 0, 90, 0]], "fall": .1, "stoss": [0, 1.], "ende": 1.05}
	var reiten := h.call(nieder, {"HY": -.34, "FRZ": .16, "FRX": .2, "FRW": -10, "FLZ": -.12, "FLX": -.2, "FLN": 10, "GR": .4, "GH": -.3, "KS": -78, "HN": 40, "BN": 30}) as PackedFloat32Array; var krumm2 := h.call(W["knie"], {"HN": 40, "BN": 34, "HY": -.34}) as PackedFloat32Array
	alle["tor"] = {"nur": true, "W": [[.12, -2.3, 0, 0], [.2, -2.2, 0, 0], [.38, -.42, 0, 1.75], [.86, -.38, 0, 1.6], [1.02, .7, 0, 2.3], [1.16, 2.1, 0, 0], [2.2, 2.3, 0, 0]], "N": [[.18, duck, .6], [.32, ueber, .7], [.4, reiten, 1.5], [.86, h.call(reiten, {"HN": 48}), 1.], [1., ueber, .8], [1.15, P["iai1"], 1.3], [1.75, P["iai1"], 1.], [2.05, P["iai2"], 1.], [2.2, P["iai2"], 1.]],
		"S": [[.3, W["block2"], .7], [.44, W["weh2"], .8], [.8, hohl, 1.], [1.1, krumm2, .7], [2.2, krumm2, 1.]], "H": [[.3, 90, 2.2, -118, 40, 1.8, .8], [1.04, 90, 1.7, 110, -120, 2.6, 1.1], [1.1, -34, 1.5, 105, -105, 2.7, 1.1]], "B": [[.41, "hals", 0, 1.1], [.56, "hals", 35, .6], [.7, "hals", -35, .6]], "K": [[.39, "stich", 1, .7], [.4, "wumm", 0, .8], [1.05, "iai", 0, .8], [1.72, "einzug", 3, .85]], "schnitt": 1.12, "E": [["brust", 0, 90, 0], ["bauch", .06, -26, 0], ["hals", .0, 10, 0]], "fall": .68, "stoss": [0, 2.2], "ende": 2.2}
	for n: String in alle:
		var f: Dictionary = alle[n]; f["name"] = n; var e := []
		for x: Array in f["H"]: e.append([x[0], "hieb", x])
		for x: Array in f["B"]: e.append([x[0], "blut", x])
		for x: Array in f.get("K", []): e.append([x[0], "klang", x])
		e.append([f["schnitt"], "schnitt", []]); e.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); f["ablauf"] = e

static var _zuletzt: Array[String] = []
static func waehle(hinten: bool, helm: bool) -> Dictionary:
	bereite(); var l := []
	for n: String in alle: if not alle[n].has("nur") and alle[n].get("hinten", false) == hinten and not n in _zuletzt: l.append(n); if helm and n in ["spalt", "stich"]: l.append(n)
	if l.is_empty(): l = ["ruecken"] if hinten else ["kopf"]
	var w: String = l.pick_random(); if not hinten: _zuletzt.append(w); if _zuletzt.size() > 4: _zuletzt.pop_front()
	return alle[w]
# Wert einer Spur zur Zeit t, weich zwischen den Punkten
static func spur(k: Array, t: float, i: int) -> float:
	if k.is_empty(): return 0.
	var a: Array = k[0]
	if t <= float(a[0]): return float(a[i])
	for b: Array in k:
		if t < float(b[0]): var u := (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), .001); return lerpf(float(a[i]), float(b[i]), u * u * (3. - 2. * u))
		a = b
	return float(a[i])
