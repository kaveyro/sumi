class_name Szenen
# Kleine Auftritte des Ninja, in denen ihn niemand steuert: er kommt an einen festen Platz und spielt dort mit. Zeiten in Sekunden ab Beginn.
# W Weg [t, x, z, Hoehe], der erste Punkt wird von dort aus erreicht, wo er gerade steht. N Haltungen [t, Haltung, Kurve], eine leere Haltung heisst gehen oder stehen. salto [von, bis, Drehungen] rueckwaerts.
# K Klang [t, Name, dB, Tempo], R Ring am Boden [t, Groesse], S Staub [t, Menge], blick Punkt, auf den er schaut, ende
static var alle := {}
# Fahrten der Kamera je Auftritt: [t, Punkt neben dem Meister, Neigung, Abstand, Drehung]
const FAHRT := {
	"heron": [[0., Vector3(0, 3.2, 0), -4., 6.6, .5], [.55, Vector3(0, 1.5, 0), -10., 6.4, .38], [1.5, Vector3(0, 1.5, .4), -13., 7.4, -.1], [2.3, Vector3(.3, 1.3, 2.6), -14., 8.6, -.5], [3.1, Vector3(0, .9, 3.2), -36., 11., 0.]],
	"gate": [[0., Vector3(0, .5, .4), -6., 5.6, -.5], [.9, Vector3(0, 1.2, .2), -8., 6.4, -.34], [1.5, Vector3(0, 1.7, .6), -7., 7.6, -.12], [2.3, Vector3(.3, 1.3, 4.2), -14., 9.6, -.44], [3.1, Vector3(0, .9, 4.6), -34., 12., 0.]],
	"bell": [[0., Vector3(0, .1, 1.4), -38., 7.4, .3], [1., Vector3(0, .7, .8), -18., 7.2, .2], [2.1, Vector3(0, 2., 0), -8., 7.8, -.1], [2.9, Vector3(.3, 1.4, 2.8), -14., 9., -.46], [3.8, Vector3(0, 1., 3.3), -34., 11.6, 0.]],
	"shade": [[0., Vector3(0, 1.2, 4.), -12., 6.4, -.6], [1., Vector3(0, 1.1, 1.6), -13., 6.8, -.36], [1.7, Vector3(0, 1.1, 2.2), -15., 7.6, .4], [2.5, Vector3(0, .9, 2.8), -36., 10.5, 0.]],
	"twin": [[0., Vector3(0, 1.2, 2.8), -6., 7.6, 1.15], [1.4, Vector3(0, 1.2, 2.6), -8., 7.4, .9], [2.5, Vector3(0, 1.2, 2.6), -9., 7.2, .8], [3.3, Vector3(0, .9, 2.8), -36., 10.5, 0.]],
	"puppeteer": [[0., Vector3(-1.6, 1.3, 1.4), -10., 6., -.4], [.9, Vector3(1.4, 1.4, 1.2), -10., 6., .25], [1.7, Vector3(0, 2., 0), -6., 7.2, .05], [2.6, Vector3(.3, 1.3, 2.6), -14., 8.6, .5], [3.5, Vector3(0, .9, 3.2), -36., 11., 0.]],
	"archivist": [[0., Vector3(0, .5, 1.), -14., 6.4, .5], [1., Vector3(0, 1.2, .4), -8., 6.4, .3], [1.9, Vector3(0, 2., 0), -5., 6.8, -.08], [2.7, Vector3(.3, 1.4, 2.6), -14., 8.8, -.46], [3.5, Vector3(0, .9, 3.2), -36., 11.4, 0.]],
	"regent": [[0., Vector3(0, 2.4, 0), -4., 6., .4], [1.1, Vector3(0, 2.2, 0), -5., 6.2, .15], [1.9, Vector3(0, 1.6, .2), -9., 7., -.1], [2.7, Vector3(.3, 1.4, 2.6), -14., 8.8, -.4], [3.5, Vector3(0, .9, 3.2), -36., 11.4, 0.]],
	"ferry": [[0., Vector3(0, .8, 1.6), -6., 7.6, .5], [1.2, Vector3(0, 1.2, 1.2), -8., 7., .25], [1.9, Vector3(0, 1.7, .2), -9., 6.8, -.05], [2.7, Vector3(.3, 1.3, 2.8), -14., 8.8, -.46], [3.6, Vector3(0, .9, 3.3), -36., 11.4, 0.]],
	"shogun": [[0., Vector3(0, .6, 5.6), -5., 7.4, .25], [1.3, Vector3(0, 1.3, 3.), -7., 7.6, .5], [2.1, Vector3(0, 1.8, .2), -7., 6.6, -.06], [2.8, Vector3(.3, 1.3, 2.8), -13., 8.6, -.46], [3.5, Vector3(0, .9, 3.2), -36., 11., 0.]],
	"painter": [[0., Vector3(0, .7, 5.4), -8., 6.6, -.3], [1.5, Vector3(0, 1.3, 1.4), -12., 7.4, -.3], [2.2, Vector3(0, 1.5, 0), -10., 6.2, .08], [2.9, Vector3(.3, 1.3, 2.8), -14., 8.6, .46], [3.7, Vector3(0, .9, 3.2), -36., 11., 0.]],
	# Zeiten ab dem Absprung des Ninja, Punkte im Hof
	"torschnitt": [[0., Vector3(0, .9, -1.6), -34., 10., 0.], [.55, Vector3(-2.2, 1.1, .3), -16., 5.6, .3], [1.05, Vector3(-2.6, .9, 1.1), -11., 4.6, .5], [1.6, Vector3(-1.3, 1.5, -2.2), -10., 6.8, -.34], [2.6, Vector3(-1., 1.6, -2.4), -11., 7.2, -.38], [3.3, Vector3(-.2, .7, -.6), -24., 8., -.5], [4.1, Vector3(-.6, .6, -.2), -27., 8.4, -.42], [4.9, Vector3(0, .9, -1.), -40., 11., 0.]]}
static func bereite() -> void:
	if not alle.is_empty(): return
	Posen.bereite(); var P := Posen.ninja; var h := Posen.h; var R: PackedFloat32Array = P["ruhe"]; var geh := PackedFloat32Array()
	var duck := h.call(R, {"HY": -.44, "HN": 40, "HW": 0, "BW": 0, "GW": -70, "GR": .42, "GH": -.3, "KL": -150, "KS": -8, "LX": -.34, "LY": -.1, "LZ": -.4}) as PackedFloat32Array
	var rolle := h.call(R, {"HY": .02, "HN": 46, "BN": 30, "KN": 26, "HW": 0, "BW": 0, "GW": -60, "GR": .44, "GH": -.24, "KL": -110, "KS": -20, "LX": -.3, "LY": -.34, "LZ": .36, "FLX": -.14, "FLY": .5, "FLZ": .2, "FRX": .14, "FRY": .58, "FRZ": .24, "FLN": 24, "FRN": 30}) as PackedFloat32Array
	var hand := h.call(R, {"HY": -.56, "HN": 50, "BN": 16, "KN": -40, "HW": -16, "BW": -14, "GW": -116, "GR": .55, "GH": .16, "KL": -150, "KS": 30, "LX": -.14, "LY": -.62, "LZ": .5, "FLX": -.26, "FLZ": .42, "FRX": .34, "FRZ": -.46, "FRW": -60}) as PackedFloat32Array      # Landung, drei Punkte am Boden
	var schild := h.call(P["par_hoch"], {"HY": -.34, "HN": 26, "BN": 18, "KN": 14, "FRZ": -.62, "FLZ": .42, "LX": -.02, "LY": .3, "LZ": .42}) as PackedFloat32Array
	var knie := h.call(R, {"HY": -.52, "HN": 30, "BN": 22, "KN": -6, "HW": 0, "BW": 0, "KW": -38, "GW": -30, "GR": .5, "GH": -.3, "KL": -20, "KS": -74, "LX": -.3, "LY": -.56, "LZ": .36, "FLX": -.18, "FLZ": .34, "FRX": .18, "FRZ": -.42, "FRN": 50}) as PackedFloat32Array
	var kampf := h.call(R, {"HY": -.28, "HN": 22, "BN": 12, "KN": -4, "GW": -40, "GR": .46, "GH": -.14, "KL": -24, "KS": 26, "ZH": 1, "FLZ": .42, "FRZ": -.46}) as PackedFloat32Array
	# Torschnitt: weg von der Naht, Salto auf die Seite, die stehen bleibt, Landung, die Druckwelle abfangen, am Abgrund in die Knie
	alle["torschnitt"] = {"W": [[.16, -1.6, -.9, 0], [.2, -1.7, -.8, .3], [.46, -2.4, .1, 1.9], [.7, -2.6, .6, .2], [.74, -2.62, .66, 0], [1.1, -2.7, 1.1, 0], [2.05, -2.7, 1.1, 0], [2.5, -2.95, 1.75, 0], [5.4, -2.95, 1.75, 0]], "salto": [.18, .7, 1.],
		"N": [[.14, duck, .6], [.24, h.call(rolle, {"HN": 10, "FLY": .2, "FRY": .1}), .8], [.42, rolle, 1.], [.64, h.call(rolle, {"FLY": .2, "FRY": .2, "HN": 30}), 1.], [.76, hand, 1.4], [1.08, h.call(hand, {"HY": -.5}), 1.], [1.45, kampf, .8], [1.9, kampf, 1.], [2.06, schild, 1.6], [2.55, h.call(schild, {"HY": -.42, "HN": 34}), .8], [2.8, schild, 1.], [2.96, h.call(knie, {"HY": -.44, "HR": 14}), 1.4], [3.2, knie, .8], [4.1, h.call(knie, {"KW": -46, "KN": 6}), 1.], [4.6, kampf, .8], [4.95, kampf, 1.]],
		"K": [[.16, "sprung", -1, 1.1], [.74, "wumm", -6, 1.4], [.8, "zieh", -12, .7], [2.06, "parade", -2, .7], [2.95, "wumm", -7, 1.1], [4.3, "blink", -12, .8]], "R": [[.74, 1.5], [2.95, 1.2]], "S": [[.76, 1.1], [.9, .7], [1.04, .5], [2.1, .9], [2.3, .7], [2.96, .8]], "ende": 4.95}
	var hoch := h.call(R, {"KN": -34, "BN": -4, "KW": 0, "HW": -10}) as PackedFloat32Array; var fang := h.call(hoch, {"LX": -.06, "LY": .3, "LZ": .5, "KN": -12}) as PackedFloat32Array
	var z := [[1.3, 0., 2.1, 0.], [4., 0., 2.1, 0.]]
	alle["heron"] = {"W": z, "N": [[.2, geh, 1.], [1.25, geh, 1.], [1.5, hoch, .8], [1.8, fang, .8], [2.15, h.call(fang, {"KN": 16, "LY": .2}), 1.], [2.45, kampf, .7], [2.7, kampf, 1.]], "K": [[2.3, "zieh", -9, 1.2]], "ende": 2.7}
	alle["gate"] = {"W": [[1.1, 0., 1.6, 0.], [1.16, 0., 1.6, 0.], [1.6, 0., 2.5, 0.], [4., 0., 2.5, 0.]], "N": [[.2, geh, 1.], [.9, geh, 1.], [1.02, schild, 1.5], [1.6, h.call(schild, {"HY": -.4}), .8], [2.1, kampf, .8], [2.7, kampf, 1.]], "K": [[1.02, "parade", -6, .7]], "S": [[1.1, .8], [1.3, .6]], "ende": 2.7}
	var lausch := h.call(R, {"KW": 30, "KN": 12, "LX": -.22, "LY": .46, "LZ": .12, "HN": 20}) as PackedFloat32Array
	alle["bell"] = {"W": [[1.5, 0., 2.4, 0.], [5., 0., 2.4, 0.]], "N": [[.2, geh, 1.], [1.4, geh, 1.], [1.7, hoch, .8], [1.9, hoch, 1.], [2.05, lausch, 1.4], [2.7, lausch, 1.], [3.05, kampf, .8], [3.4, kampf, 1.]], "K": [[2.85, "zieh", -9, .8]], "ende": 3.4}
	alle["shade"] = {"W": [[.9, 0., 1.6, 0.], [4., 0., 1.6, 0.]], "N": [[.2, geh, 1.], [.8, geh, 1.], [1., h.call(R, {"KW": 62, "BW": 26}), .8], [1.35, h.call(R, {"KW": -30, "BW": -20, "HN": 22}), 1.2], [1.6, kampf, .8], [2.1, kampf, 1.]], "K": [[1.42, "zieh", -9, 1.3]], "ende": 2.1}
	# The Pale Twin macht jede Bewegung mit, also macht der Ninja groessere
	var weit := h.call(R, {"HY": -.1, "HN": 4, "BN": -6, "GW": -96, "GR": .58, "GH": .34, "KL": -96, "KS": 50, "LX": -.5, "LY": .2, "LZ": .1, "ZH": 0}) as PackedFloat32Array; var tiefe := h.call(P["iai0"], {"HY": -.44}) as PackedFloat32Array
	alle["twin"] = {"W": [[.9, 0., 1.8, 0.], [5., 0., 1.8, 0.]], "N": [[.2, geh, 1.], [.85, geh, 1.], [1.2, weit, .8], [1.6, weit, 1.], [1.95, tiefe, .8], [2.5, tiefe, 1.], [2.8, kampf, .8], [3., kampf, 1.]], "K": [[1.1, "zieh", -8, 1.1], [1.9, "einzug", -6, 1.1]], "ende": 3.}
	var s1: Array = P["h1"]["keys"]
	alle["puppeteer"] = {"W": [[1.1, 0., 1.9, 0.], [5., 0., 1.9, 0.]], "N": [[.2, geh, 1.], [1.05, geh, 1.], [1.3, h.call(s1[0][1], {"GH": .4, "KN": -20}), .7], [1.38, h.call(s1[2][1], {"GH": .44}), 1.5], [1.7, h.call(s1[3][1], {"GH": .3}), .7], [2.1, hoch, .9], [2.5, hoch, 1.], [2.8, kampf, .8], [3.1, kampf, 1.]], "K": [[1.32, "hieb1", -4, 1.3], [1.36, "ting", -3, 1.6]], "ende": 3.1}
	alle["archivist"] = {"W": [[1.1, 0., 2.3, 0.], [5., 0., 2.3, 0.]], "N": [[.2, geh, 1.], [1.05, geh, 1.], [1.3, schild, 1.2], [1.75, h.call(schild, {"HY": -.4}), .8], [2.2, hoch, .9], [2.5, hoch, 1.], [2.85, kampf, .8], [3.1, kampf, 1.]], "K": [[2.7, "zieh", -8, .9]], "S": [[1.3, .7]], "ende": 3.1}
	var beug := h.call(R, {"HY": -.06, "HN": 46, "BN": 22, "KN": 26, "HW": 0, "BW": 0, "GW": -96, "GR": .34, "GH": -.44, "KL": -170, "KS": -20, "LX": -.26, "LY": -.4, "LZ": .12, "FLX": -.1, "FRX": .1, "FLZ": .02, "FRZ": -.02, "FRW": 0, "FLW": 0}) as PackedFloat32Array
	alle["ferry"] = {"W": [[1.5, 0., 2.4, 0.], [5., 0., 2.4, 0.]], "N": [[.2, geh, 1.], [1.4, geh, 1.], [1.7, lausch, .8], [2.1, lausch, 1.], [2.5, hoch, .9], [2.75, schild, 1.4], [3.05, kampf, .8], [3.4, kampf, 1.]], "K": [[3., "zieh", -9, .8]], "S": [[2.75, .7]], "ende": 3.4}
	alle["shogun"] = {"W": [[1.2, 0., 2.2, 0.], [5., 0., 2.2, 0.]], "N": [[.2, geh, 1.], [1.1, geh, 1.], [1.45, h.call(beug, {"HN": 6, "BN": 4, "KN": 4}), .8], [1.8, beug, .8], [2.2, beug, 1.], [2.55, h.call(beug, {"HN": 6, "BN": 4, "KN": 0}), .8], [2.9, kampf, .8], [3.1, kampf, 1.]], "K": [[2.65, "zieh", -7, .8]], "ende": 3.1}
	alle["regent"] = {"W": [[1.2, 0., 2.2, 0.], [5., 0., 2.2, 0.]], "N": [[.2, geh, 1.], [1.1, geh, 1.], [1.45, h.call(beug, {"HN": 6, "BN": 4, "KN": 4}), .8], [1.8, beug, .8], [2.2, beug, 1.], [2.55, h.call(beug, {"HN": 6, "BN": 4, "KN": 0}), .8], [2.9, kampf, .8], [3.1, kampf, 1.]], "K": [[2.65, "zieh", -7, .8]], "ende": 3.1}
	var senk := h.call(R, {"HY": -.08, "HN": 8, "BN": 6, "KN": 24, "GW": -60, "GH": -.44, "KL": -60, "KS": -66}) as PackedFloat32Array
	alle["painter"] = {"W": [[1.4, 0., 2.3, 0.], [5., 0., 2.3, 0.]], "N": [[.2, geh, 1.], [1.3, geh, 1.], [1.65, senk, .8], [2., senk, 1.], [2.4, h.call(senk, {"KN": -12}), .9], [2.7, h.call(senk, {"KN": -10, "LX": -.1, "LY": .0, "LZ": .5}), .9], [3.1, kampf, .8], [3.3, kampf, 1.]], "K": [[2.9, "zieh", -7, .9]], "ende": 3.3}
# Haltung zur Zeit t, leere Eintraege nehmen den Gang
static func haltung(start: PackedFloat32Array, keys: Array, t: float, gang: PackedFloat32Array) -> PackedFloat32Array:
	var a := start; var t0 := 0.
	for k: Array in keys:
		var b: PackedFloat32Array = gang if (k[1] as PackedFloat32Array).is_empty() else k[1]
		if t < float(k[0]): return Bewegung.misch(a, b, pow(clampf((t - t0) / (float(k[0]) - t0), 0., 1.), float(k[2])))
		a = b; t0 = float(k[0])
	return a
