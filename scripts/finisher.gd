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
	# 9 Stern: dreimal durch ihn hindurch, hin, zurueck und wieder hin. Erst wenn die Klinge steckt, zerfaellt er
	var d := func(q: PackedFloat32Array, w: float, m := {}) -> PackedFloat32Array: return h.call(q, {"DR": w}.merged(m))
	alle["stern"] = {"mag": "kodachi", "W": [[.1, -1.6, 0, 0], [.17, -1.6, -.3, 0], [.23, 1.5, -.5, 0], [.33, 1.65, -.1, 0], [.39, -1.55, .55, 0], [.49, -1.6, .2, 0], [.55, 1.7, -.3, 0], [1.4, 1.85, -.3, 0]], "N": [[.13, P["iai0"], .6], [.21, P["iai1"], 1.4], [.32, d.call(P["iai0"], 180.), .8], [.38, d.call(P["iai1"], 180.), 1.4], [.48, P["iai0"], .8], [.55, P["iai1"], 1.4], [.86, P["iai1"], 1.], [1.08, P["iai2"], 1.], [1.4, P["iai2"], 1.]],
		"S": [[.13, auf, .6], [.25, S["weh0"], .6], [.41, S["weh1"], .6], [.58, auf, .7], [1.3, auf, 1.]], "H": [[.19, 9, 1.35, 3.4], [.36, -24, 1.05, 3.4], [.52, 32, .85, 3.6]], "B": [[.22, "hals", 90, .6], [.38, "brust", -90, .6], [.54, "bauch", 80, .7]], "K": [[.18, "iai", -4, 1.15], [.35, "iai", -4, 1.3], [.51, "iai", -2, 1.], [1.06, "einzug", 3, 1.]], "schnitt": .56, "E": [["hals", .02, 9, 0], ["brust", -.06, -24, 15], ["bauch", .05, 32, -10]], "fall": .52, "stoss": [25, 1.8], "ende": 1.38}
	# 10 Ueberschlag: ueber seinen Kopf hinweg, die Klinge zieht im Scheitel durch, Landung im Ruecken
	var kugel := h.call(P["ruhe"], {"HY": .05, "HN": 150, "BN": 26, "KN": 14, "HW": 0, "BW": 0, "GW": -30, "GR": .42, "GH": -.3, "KL": -60, "KS": -40, "ZH": 0, "LX": -.24, "LY": -.2, "LZ": .3, "FLX": -.12, "FLY": .55, "FLZ": .1, "FRX": .12, "FRY": .6, "FRZ": .16, "FLN": 30, "FRN": 30}) as PackedFloat32Array
	var land := h.call(P["iai1"], {"HN": 384, "HY": -.5, "HW": -10, "BW": -16}) as PackedFloat32Array
	alle["salto"] = {"W": [[.1, -1.7, 0, 0], [.2, -1.3, 0, .55], [.36, -.1, 0, 1.25], [.52, 1.2, 0, .4], [.58, 1.45, 0, 0], [1.1, 1.6, 0, 0]], "N": [[.1, duck, .6], [.2, h.call(ueber, {"HN": 20, "GH": .2}), 1.], [.36, kugel, 1.], [.5, h.call(kugel, {"HN": 330, "GW": -70, "GR": .55, "KL": -90, "KS": 0}), 1.], [.58, land, 1.2], [.92, land, 1.], [1.1, h.call(P["iai2"], {"HN": 366}), 1.]],
		"S": [[.2, auf, .6], [.42, h.call(auf, {"KN": -34, "HN": -14}), .7], [1., auf, 1.]], "H": [[.33, 90, 1.95, 150, -110, 1.3, .8], [.4, 6, 1.42, -140, 120, 1.7, .8]], "B": [[.4, "hals", 20, .8]], "K": [[.2, "sprung", -3, 1.2], [.58, "wumm", -5, 1.3]], "schnitt": .4, "E": [["hals", .02, 6, 0]], "fall": .28, "stoss": [170, 2.2], "ende": 1.1}
	# 11 Rutsch: unter der Klinge durch, die Beine weg, und im Aufstehen von hinten hoch
	var tief_ := h.call(P["iai0"], {"HY": -.66, "HN": -34, "BN": 20, "KN": 20, "HW": 34, "BW": 20, "GW": 40, "GR": .5, "GH": -.2, "KL": 80, "KS": 0, "FRX": .2, "FRY": .1, "FRZ": .95, "FRN": -50, "FLX": -.2, "FLY": .12, "FLZ": .42, "FLW": 30, "LX": -.5, "LY": -.3, "LZ": -.35}) as PackedFloat32Array
	alle["rutsch"] = {"W": [[.1, -1.9, 0, 0], [.16, -1.7, .1, 0], [.34, .85, .28, 0], [.46, 1.15, .25, 0], [.62, .95, .1, 0], [1.1, 1.15, .1, 0]], "N": [[.14, tief_, .7], [.22, h.call(tief_, {"GW": -10, "KL": -10}), 1.], [.3, h.call(tief_, {"GW": -80, "KL": -110}), 1.], [.46, d.call(k.call("h2", 0, {"HY": -.3}), 180.), .8], [.56, d.call(k.call("h2", 2), 180.), 1.4], [.64, d.call(k.call("h2", 3), 180.), .5], [1.05, d.call(k.call("h2", 4), 180.), 1.]],
		"S": [[.2, auf, .6], [.32, S["offen"], .8], [.52, hohl, .9], [.7, hohl, 1.]], "H": [[.2, -3, .42, -130, 120, 1.7, .8], [.5, 148, 1.1, 75, -285, 2.2, .9]], "B": [[.25, "knie", 90, .9]], "K": [[.14, "sprung", -4, .8]], "schnitt": .54, "E": [["knie", .1, 3, 0], ["brust", 0, 36, 0]], "fall": .1, "stoss": [-150, 2.8], "ende": 1.05}
	# 12 Gnade: er kniet, der Ninja tritt neben ihn, hebt die Klinge, wartet, ein Schnitt
	var heb := h.call(ueber, {"FLY": 0, "FRY": 0, "FLN": 10, "HY": -.06, "HN": -4, "DR": 90}) as PackedFloat32Array; var gna := h.call(nieder, {"DR": 90, "GH": -.24, "KS": -8, "HY": -.3}) as PackedFloat32Array
	alle["gnade"] = {"W": [[.16, -1.3, .6, 0], [.34, -.05, 1.25, 0], [.74, -.05, 1.2, 0], [.8, -.05, 1.05, 0], [1.45, -.05, 1.15, 0]], "N": [[.16, h.call(P["ruhe"], {"GH": -.3}), .8], [.38, heb, .8], [.72, h.call(heb, {"KS": 150, "HN": -9}), 1.], [.8, gna, 2.], [1.1, gna, 1.], [1.4, d.call(P["iai2"], 90.), 1.]],
		"S": [[.3, knie, .7], [.6, h.call(knie, {"KN": 34, "HN": 16, "BN": 14}), .8], [1.4, h.call(knie, {"KN": 34, "HN": 16, "BN": 14}), 1.]], "H": [[.75, 90, 1.2, -118, 40, 1.9, .9]], "B": [[.8, "hals", 0, .9]], "K": [[.4, "zieh", -6, .7], [1.3, "einzug", 2, .9]], "schnitt": .79, "E": [["hals", .0, 4, 0]], "fall": .12, "stoss": [20, 1.], "ende": 1.42}
	# 13 Nur Nodachi: ganz ausholen, einmal um sich selbst, die obere Haelfte fliegt
	alle["sense"] = {"waffe": "nodachi", "W": [[.14, -2., 0, 0], [.3, -1.9, 0, 0], [.46, -1.2, .1, 0], [.6, -1., .2, 0], [1.2, -1.15, .2, 0]], "N": [[.14, k.call("h3", 0), .6], [.3, k.call("h3", 0, {"HW": 14, "BW": 12, "HY": -.1}), 1.], [.37, k.call("h3", 1), 1.6], [.44, k.call("h3", 2), 1.], [.52, k.call("h3", 3), .7], [.62, k.call("h3", 4), .4], [1.15, k.call("h3", 5), 1.]],
		"S": [[.16, auf, .6], [.34, h.call(auf, {"HZ": -.1}), .7], [1., auf, 1.]], "H": [[.34, 2, 1.0, -160, 235, 3.1, 1.3]], "B": [[.42, "bauch", -90, 1.3]], "K": [[.16, "zieh", 0, .6], [.4, "wumm", 1, .8]], "schnitt": .43, "E": [["bauch", .05, 5, 0]], "fall": .04, "stoss": [-75, 7.], "ende": 1.18}
	# 14 Nur Zwillinge: ein Wirbel aus sechs Schnitten, der letzte ueber Kreuz
	alle["hagel"] = {"waffe": "kodachi", "W": [[.1, -1.1, 0, 0], [.3, -1., .15, 0], [.5, -.95, -.15, 0], [.7, -.95, 0, 0], [.78, -.7, 0, 0], [1.25, -1.2, 0, 0]], "N": [[.09, k.call("h1", 0), .6], [.15, k.call("h1", 2), 1.3], [.24, k.call("h2", 0), .9], [.3, k.call("h2", 2), 1.3], [.39, k.call("h1", 0, {"GH": .3}), .9], [.45, k.call("h1", 2, {"GH": -.3}), 1.3], [.54, k.call("h2", 0, {"GH": .4, "KS": 40}), .9], [.6, k.call("h2", 2, {"GH": -.3, "KS": -30}), 1.3], [.72, h.call(ueber, {"FLY": 0, "FRY": 0, "FLN": 20, "HY": -.1}), .8], [.79, nieder, 1.6], [1.2, nieder, 1.]],
		"S": [[.12, auf, .6], [.18, S["weh0"], .6], [.32, S["weh1"], .6], [.47, S["weh0"], .6], [.62, S["weh1"], .6], [.76, auf, .7]], "H": [[.11, 20, 1.25, -105, 100, 1.7, .6], [.26, -20, 1.2, 105, -105, 1.7, .6], [.41, 46, 1.1, -105, 100, 1.7, .6], [.56, -46, 1.1, 105, -105, 1.7, .6], [.74, 52, 1.2, -118, 60, 1.9, .8], [.75, 128, 1.2, -118, 60, 1.9, .8]], "B": [[.14, "brust", -90, .5], [.29, "brust", 90, .5], [.44, "bauch", -70, .5], [.59, "bauch", 70, .5]], "schnitt": .78, "E": [["brust", -.02, 46, 0], ["brust", -.04, -46, 0]], "fall": .08, "stoss": [0, 4.2], "ende": 1.2}
	# 15 Kehle: von hinten gepackt, die Klinge quer, ein Zug
	var griff := h.call(P["ruhe"], {"HY": -.02, "HN": 6, "HW": 8, "BW": 6, "GW": 24, "GR": .5, "GH": .24, "KL": 92, "KS": 6, "ZH": 0, "LX": .02, "LY": .16, "LZ": .56, "FRZ": .24, "FLZ": -.26}) as PackedFloat32Array
	alle["kehle"] = {"hinten": true, "W": [[.14, -.75, 0, 0], [.5, -.66, 0, 0], [.64, -1., 0, 0], [1.2, -1.45, 0, 0]], "N": [[.14, griff, .7], [.44, h.call(griff, {"GR": .44, "HN": -4}), 1.], [.54, h.call(griff, {"GW": 84, "HW": 34, "BW": 24, "KL": 128, "GR": .56}), 1.5], [1.15, P["iai2"], .8]],
		"S": [[.18, hohl, .8], [.5, h.call(hohl, {"KN": -44}), 1.], [.62, krumm, .7], [1., krumm, 1.]], "H": [[.46, 4, 1.42, -60, 100, 1.3, .6]], "B": [[.5, "hals", 0, 1.2], [.58, "hals", 30, .7]], "K": [[.16, "zieh", -2, 1.3]], "schnitt": .6, "E": [["hals", .0, 12, 0]], "fall": .22, "stoss": [0, 1.4], "ende": 1.16}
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
# Jede Waffe hat einen eigenen und einen, den sie mag. Was gerade lief, kommt so schnell nicht wieder
static func waehle(hinten: bool, helm: bool, waffe := "katana") -> Dictionary:
	bereite(); var l := []
	for n: String in alle: if not alle[n].has("nur") and alle[n].get("hinten", false) == hinten and not n in _zuletzt and alle[n].get("waffe", waffe) == waffe:
		l.append(n); if helm and n in ["spalt", "stich"]: l.append(n)
		if alle[n].get("mag", alle[n].get("waffe", "")) == waffe: l.append(n)
	if l.is_empty(): l = ["ruecken", "kehle"] if hinten else ["kopf"]
	var w: String = l.pick_random(); _zuletzt.append(w); if _zuletzt.size() > 7: _zuletzt.pop_front()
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
