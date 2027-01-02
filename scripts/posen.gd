class_name Posen
# Eine Haltung ist eine Zahlenreihe. Winkel in Grad: w Drehung nach links, n Neigung nach vorn, r Neigung nach rechts.
# H Becken, B Brust, K Kopf, G Griff (um die Brust: Winkel, Abstand, Hoehe), KL/KS/KO Klinge (Drehung, Steigung, Schneide), ZH beide Haende, L linke Hand frei, FL/FR Fuesse, DR ganze Drehung
enum {HX, HY, HZ, HW, HN, HR, BW, BN, BR, KW, KN, GW, GR, GH, KL, KS, KO, ZH, LX, LY, LZ, FLX, FLY, FLZ, FLW, FLN, FRX, FRY, FRZ, FRW, FRN, DR, N}
const NAMEN := ["HX", "HY", "HZ", "HW", "HN", "HR", "BW", "BN", "BR", "KW", "KN", "GW", "GR", "GH", "KL", "KS", "KO", "ZH", "LX", "LY", "LZ", "FLX", "FLY", "FLZ", "FLW", "FLN", "FRX", "FRY", "FRZ", "FRW", "FRN", "DR"]

static func h(basis: PackedFloat32Array, a: Dictionary) -> PackedFloat32Array:
	var p := basis.duplicate()
	if p.is_empty(): p.resize(N)
	for k: String in a: p[NAMEN.find(k)] = float(a[k])
	return p

static func misch(a: PackedFloat32Array, b: PackedFloat32Array, t: float) -> PackedFloat32Array:
	var p := PackedFloat32Array(); p.resize(N)
	for i in N: p[i] = a[i] + (b[i] - a[i]) * t
	return p

const STREU := [.8, 1.5, 2.2]; static var ninja := {}; static var gesten := {}
# Nur Becken drehen, Rumpf, Kopf und Arme, damit die Beine weiterlaufen
static func oben(q: PackedFloat32Array, z: PackedFloat32Array, u: float) -> PackedFloat32Array:
	var r := q.duplicate()
	for i in range(HW, FLX): r[i] = lerpf(q[i], z[i], u)
	return r
static var sam := {}
static var speer := {}; static var bogen := {}; static var tor := {}; static var reiher := {}      # Krieger mit eigenen Waffen und The Heron
static var wae := {}      # The Gatekeeper mit der Schwertlanze

static func bereite() -> void:
	if not ninja.is_empty(): return
	var g := h([], {"HY": -.17, "HN": 16, "HW": -28, "BW": -8, "BN": 8, "KN": 6, "GW": -72, "GR": .42, "GH": -.32, "KL": -118, "KS": -12, "KO": 0, "LX": -.24, "LY": -.16, "LZ": .3, "FLX": -.17, "FLZ": .33, "FLW": 6, "FRX": .2, "FRZ": -.33, "FRW": -48})
	ninja["ruhe"] = g
	ninja["lauf"] = h(g, {"HY": -.13, "HN": 34, "HW": 0, "BW": 0, "BN": 10, "KN": 2, "GW": -128, "GR": .42, "GH": -.12, "KL": -168, "KS": 14, "LX": -.3, "LY": -.12, "LZ": -.36, "FLX": -.09, "FRX": .09, "FLZ": 0, "FRZ": 0, "FLW": 0, "FRW": 0})
	ninja["sprung"] = h(g, {"HY": -.34, "HZ": .1, "HN": 58, "HW": -10, "BW": -12, "BN": 14, "KN": 0, "GW": -140, "GR": .45, "GH": .0, "KL": -172, "KS": 8, "LX": -.3, "LY": -.05, "LZ": -.45, "FLX": -.1, "FLZ": .42, "FLY": .1, "FLW": 0, "FRX": .1, "FRZ": -.62, "FRY": .22, "FRN": 55, "FRW": 0})
	# Schlag 1: waagrecht von rechts nach links
	var s := h(g, {"KN": 4, "LX": -.32, "LY": -.1, "LZ": -.05})
	var a1 := h(s, {"HY": -.2, "HW": -42, "BW": -38, "HN": 10, "GW": -98, "GR": .36, "GH": .0, "KL": -178, "KS": 18, "KO": 90, "LX": -.12, "LZ": .4, "FLZ": .22, "FRZ": -.36, "FRW": -40})
	var a2 := h(a1, {"HW": -4, "BW": -6, "HN": 18, "GW": -28, "GR": .53, "GH": -.05, "KL": -50, "KS": 2, "HZ": .1, "LX": -.32, "LZ": .1, "FRZ": .15, "FRY": .1, "FRW": -10})
	var a3 := h(a2, {"HY": -.27, "HW": 26, "BW": 30, "HN": 22, "GW": 58, "GR": .5, "GH": -.12, "KL": 88, "KS": -8, "HZ": .16, "LX": -.34, "LZ": -.25, "FRZ": .52, "FRY": 0, "FRW": 5, "FLZ": -.36, "FLW": 35, "FLN": 25})
	var a4 := h(a3, {"HY": -.29, "HW": 34, "BW": 42, "GW": 88, "GR": .44, "KL": 142, "KS": -12, "HR": -5})
	ninja["h1"] = {"keys": [[.1, a1, .55], [.13, a2, 1.6], [.16, a3, 1.], [.225, a4, .4], [.46, h(a4, {"KL": 152, "HY": -.24, "HN": 16}), .6]], "treffer": .13, "kette": .285, "ende": .58, "von": .08, "bis": .19, "schritt": 1.15, "radius": 2.35, "breite": .85, "w0": -105., "w1": 100., "kipp": 9., "hoehe": 1.12, "schaden": 1, "wucht": 1.}
	# Schlag 2: steigend von links nach rechts
	var b1 := h(a4, {"HW": 40, "BW": 46, "GW": 104, "GR": .38, "GH": -.32, "KL": 172, "KS": -24, "KO": -90, "HY": -.33, "LX": -.05, "LZ": .2})
	var b2 := h(b1, {"HW": 12, "BW": 10, "GW": 30, "GR": .53, "GH": -.12, "KL": 52, "KS": -6, "FLZ": .1, "FLY": .1, "FLN": 0, "FRZ": .3, "HY": -.22})
	var b3 := h(b2, {"HW": -26, "BW": -32, "GW": -58, "GR": .52, "GH": .18, "KL": -84, "KS": 20, "FLZ": .55, "FLY": 0, "FLW": 0, "FRZ": -.25, "FRW": -45, "HY": -.12, "HN": 10, "HZ": .14, "LX": -.4, "LZ": .1, "LY": -.05})
	var b4 := h(b3, {"HW": -36, "BW": -42, "GW": -88, "GH": .26, "KL": -138, "KS": 34, "HR": 5})
	ninja["h2"] = {"keys": [[.09, b1, .55], [.12, b2, 1.6], [.15, b3, 1.], [.215, b4, .4], [.46, h(b4, {"KL": -148, "HY": -.18}), .6]], "treffer": .12, "kette": .285, "ende": .58, "von": .07, "bis": .18, "schritt": 1.2, "radius": 2.4, "breite": .9, "w0": 105., "w1": -105., "kipp": 24., "hoehe": 1.15, "schaden": 1, "wucht": 1.1}
	# Schlag 3: tiefer Wirbel
	var c1 := h(b4, {"HY": -.4, "HW": -48, "BW": -46, "HN": 20, "GW": -104, "GR": .34, "GH": -.05, "KL": -190, "KS": 8, "KO": 90, "FLX": -.24, "FLZ": .3, "FRX": .28, "FRZ": -.3, "LX": -.05, "LZ": .4, "DR": -14, "FLW": 0})
	var c2 := h(c1, {"HY": -.3, "HW": -10, "BW": -10, "GW": -35, "GR": .55, "KL": -60, "KS": 0, "DR": 60, "FRY": .16, "FRX": .3, "FRZ": .0, "LX": -.45, "LZ": -.1})
	var c3 := h(c2, {"HW": 5, "BW": 8, "GW": 5, "KL": 12, "DR": 245, "FRY": .1, "FRZ": .3, "FLY": .05, "HY": -.3})
	var c4 := h(c3, {"HY": -.44, "HW": 25, "BW": 34, "HN": 26, "GW": 72, "GR": .5, "GH": -.16, "KL": 108, "KS": -4, "DR": 360, "FRY": 0, "FLY": 0, "FRX": .3, "FRZ": .55, "FRW": 0, "FLX": -.3, "FLZ": -.45, "FLW": 45, "HZ": .1, "LX": -.42, "LZ": -.3})
	ninja["h3"] = {"keys": [[.17, c1, .5], [.225, c2, 1.5], [.295, c3, 1.], [.35, c4, .7], [.42, h(c4, {"GW": 90, "KL": 140, "HY": -.5}), .4], [.66, h(c4, {"GW": 92, "KL": 146, "HY": -.42}), 1.]], "treffer": .245, "kette": .58, "ende": .82, "von": .15, "bis": .35, "schritt": 1.7, "radius": 2.95, "breite": 1.15, "w0": -120., "w1": 215., "kipp": 3., "hoehe": .95, "schaden": 2, "wucht": 1.9}
	# Iai: Ziehen im Vorbeigleiten
	var i1 := h(g, {"HY": -.4, "HN": 34, "HW": 38, "BW": 30, "KN": -4, "GW": 66, "GR": .3, "GH": -.34, "KL": 158, "KS": -8, "KO": -90, "LX": -.2, "LY": -.4, "LZ": .12, "FRX": .16, "FRZ": .45, "FRW": 0, "FLX": -.16, "FLZ": -.42, "FLW": 40})
	var i2 := h(i1, {"HY": -.42, "HN": 30, "HW": -30, "BW": -34, "GW": -78, "GR": .54, "GH": .02, "KL": -98, "KS": 6, "FRZ": .68, "FLZ": -.62, "FLN": 35, "LX": -.3, "LY": -.1, "LZ": -.4, "HZ": .1})
	ninja["iai0"] = i1; ninja["iai1"] = i2; ninja["iai2"] = h(i2, {"HY": -.1, "HN": 6, "HW": -14, "BW": -10, "GW": -50, "GH": -.25, "GR": .45, "KL": -40, "KS": -38, "KN": 12, "FRZ": .22, "FLZ": -.22, "FLN": 0, "LX": -.26, "LY": -.42, "LZ": .0})
	ninja["weh"] = h(g, {"HN": -22, "BN": -18, "HW": 10, "KN": -10, "GW": -100, "GR": .45, "GH": .0, "KL": -120, "KS": 30, "LX": -.45, "LY": .05, "LZ": .2, "FRZ": -.45, "HY": -.15})
	ninja["tot"] = h(g, {"HY": -.5, "HN": 38, "BN": 34, "KN": 60, "HW": 0, "BW": 0, "GW": -50, "GR": .45, "GH": -.55, "KL": -60, "KS": -20, "LX": -.28, "LY": -.5, "LZ": .2, "FLX": -.14, "FRX": .16, "FLZ": .18, "FRZ": -.32, "FRN": 60, "FRW": 0, "FRY": .03})

	# Parade: gegen den Schlag von oben Klinge quer ueber dem Kopf, gegen den seitlichen Klinge senkrecht
	var pa := h(g, {"HY": -.3, "HN": 2, "BN": 2, "HW": -6, "BW": -8, "KN": -8, "GW": -40, "GR": .4, "GH": .36, "KL": 84, "KS": 12, "LX": -.14, "LY": .3, "LZ": .44, "FRX": .2, "FRZ": .36, "FRW": -10, "FLX": -.17, "FLZ": -.34, "FLW": 40, "FLN": 20})
	ninja["par_hoch"] = pa; ninja["par_quer"] = h(pa, {"GW": 14, "GR": .44, "GH": -.02, "KL": 12, "KS": 78, "HW": 20, "BW": 20, "LX": -.2, "LY": .06, "LZ": .46})
	ninja["ab_hoch"] = h(pa, {"HY": -.24, "HW": -26, "BW": -30, "HN": -4, "GW": -86, "GR": .48, "GH": .2, "KL": -118, "KS": 26, "LX": -.42, "LY": .0, "LZ": .2}); ninja["ab_quer"] = h(pa, {"HY": -.24, "HW": 30, "BW": 32, "HN": -2, "GW": 66, "GR": .48, "GH": .16, "KL": 104, "KS": 34, "LX": -.4, "LY": -.05, "LZ": -.1})

	var w := h([], {"HY": -.1, "HN": 5, "HW": -16, "BW": -6, "BN": 3, "KN": 4, "GW": -5, "GR": .4, "GH": -.24, "KL": 3, "KS": 34, "ZH": 1, "LX": -.2, "LY": -.2, "LZ": .3, "FRX": .15, "FRZ": .24, "FRW": 0, "FLX": -.17, "FLZ": -.26, "FLW": 38})
	sam["ruhe"] = w; sam["ruhe1"] = h(w, {"GW": -40, "GR": .3, "GH": .1, "KL": -10, "KS": 78, "HW": -34, "BW": -10}); sam["ruhe2"] = h(w, {"GW": -52, "GR": .4, "GH": -.4, "KL": -140, "KS": -14, "HW": -40, "BW": -12, "HY": -.18})
	sam["lauf"] = h(w, {"HN": 18, "HW": 0, "BW": 0, "FLX": -.12, "FRX": .12, "FLZ": 0, "FRZ": 0, "FLW": 0, "KS": 62, "GW": -28, "GR": .33, "GH": -.08})
	var o1 := h(w, {"HY": -.02, "HN": -10, "BN": -12, "GW": 0, "GR": .16, "GH": .58, "KL": 4, "KS": 128, "HW": -8, "BW": 0, "FRZ": .1, "KN": 8})
	var o2 := h(o1, {"HY": -.24, "HN": 24, "BN": 20, "GR": .53, "GH": .1, "KS": 28, "FRZ": .55, "HZ": .16, "FLN": 25})
	var o3 := h(o2, {"HY": -.32, "HN": 34, "BN": 26, "GR": .5, "GH": -.46, "KS": -34, "FRZ": .66, "HZ": .2})
	sam["hoch"] = {"aus": o1, "keys": [[.05, o2, 1.4], [.1, o3, 1.], [.16, h(o3, {"GH": -.5, "KS": -40}), .5], [.6, o3, 1.]], "treffer": .07, "ende": .75, "w0": -125., "w1": 48., "kipp": 90., "radius": 2.0, "winkel": 36.}
	var q1 := h(w, {"HY": -.16, "HW": -50, "BW": -34, "GW": -96, "GR": .36, "GH": .02, "KL": -165, "KS": 14, "KO": 90, "HN": 8, "FRZ": -.1, "FLZ": .1, "FLW": 0, "FRW": -50, "KN": 6})
	var q2 := h(q1, {"HW": 0, "BW": 0, "GW": -10, "GR": .5, "KL": -20, "KS": 0, "HN": 16, "FRZ": .4, "FLZ": -.2, "ZH": .4})
	var q3 := h(q2, {"HY": -.26, "HW": 28, "BW": 30, "GW": 60, "GR": .46, "KL": 100, "KS": -6, "FRZ": .5, "FLZ": -.35, "FRW": 0, "FLW": 35, "HZ": .12})
	sam["quer"] = {"aus": q1, "keys": [[.05, q2, 1.4], [.1, q3, 1.], [.17, h(q3, {"KL": 128, "GW": 72}), .5], [.6, q3, 1.]], "treffer": .07, "ende": .75, "w0": -95., "w1": 90., "kipp": 5., "radius": 2.1, "winkel": 80.}
	# Stoss: Klinge an der Huefte zurueckgezogen, dann weiter Ausfallschritt. Feger: flacher Hieb gegen die Beine
	var t1 := h(w, {"HY": -.22, "HW": -58, "BW": -26, "GW": -104, "GR": .36, "GH": .02, "KL": 0, "KS": 3, "HN": 4, "FRX": .16, "FRZ": -.42, "FRW": -60, "FLZ": .36, "FLW": 0, "KN": 4, "ZH": .6})
	var t2 := h(t1, {"HY": -.3, "HZ": .26, "HW": 24, "BW": 22, "GW": -6, "GR": .62, "GH": .06, "KS": 1, "HN": 24, "FRZ": .74, "FRW": 0, "FLZ": -.5, "FLN": 30, "FLW": 30, "ZH": 0, "LX": -.4, "LY": -.05, "LZ": -.25})
	sam["stich"] = {"aus": t1, "keys": [[.07, t2, 1.5], [.5, h(t2, {"GR": .56, "GH": 0}), .6], [.8, t1, 1.]], "treffer": .1, "ende": .95, "w0": -10., "w1": 10., "kipp": 0., "radius": 2.2, "winkel": 20., "ausfall": 3.2}
	sam["feger"] = sam["quer"].merged({"radius": 2.7, "winkel": 100., "hoehe": .34, "kipp": 0., "ausfall": 1.}, true)
	sam["block"] = h(ninja["par_quer"], {"ZH": 1, "HW": 8, "BW": 8, "HN": 6}); sam["block2"] = h(ninja["par_hoch"], {"HY": -.18, "HN": 0})
	ninja["wurf0"] = h(g, {"HY": -.2, "HW": 26, "BW": 38, "BN": 4, "ZH": 0, "LX": .16, "LY": .16, "LZ": .1, "GW": -70, "GH": -.4, "KL": -120, "KW": 0}); ninja["wurf1"] = h(g, {"HY": -.26, "HZ": .12, "HW": -22, "BW": -46, "BN": 22, "ZH": 0, "LX": -.2, "LY": .06, "LZ": .62, "GW": -110, "GH": -.35, "KL": -160, "KW": 0})
	ninja["trink"] = h(g, {"HY": -.1, "BN": -8, "KN": -26, "LX": -.02, "LY": .4, "LZ": .26, "GW": -100, "GH": -.4})
	sam["weh0"] = h(w, {"HN": -26, "BN": -26, "HW": 24, "BW": 34, "KN": -22, "ZH": 0, "GW": -95, "GR": .48, "GH": .06, "KL": -110, "KS": 20, "LX": -.45, "LY": .1, "LZ": .15, "FRZ": -.05, "FLZ": -.5, "HY": -.16, "HZ": -.1})
	sam["weh1"] = h(w, {"HN": -14, "BN": -16, "HR": 16, "BR": 18, "HW": -30, "BW": -40, "KN": -14, "ZH": 0, "GW": -110, "GR": .45, "GH": -.2, "KL": -150, "KS": -10, "LX": .0, "LY": .05, "LZ": .45, "FRX": .3, "FRZ": -.25, "FLZ": -.2, "HY": -.2})
	sam["weh2"] = h(w, {"HN": 40, "BN": 30, "KN": 34, "ZH": 0, "GW": -60, "GR": .4, "GH": -.4, "KL": -60, "KS": -30, "LX": .02, "LY": -.4, "LZ": .2, "HY": -.26, "FRZ": .1, "FLZ": -.35})
	ninja["wandel0"] = h(g, {"HY": -.46, "HN": 44, "HW": 0, "BN": 46, "BW": 0, "KN": 34, "GW": -40, "GR": .34, "GH": -.3, "KL": -60, "KS": -40, "ZH": 0, "LX": .02, "LY": -.1, "LZ": .32, "FLX": -.24, "FLZ": .2, "FRX": .26, "FRZ": -.26}); ninja["wandel1"] = h(g, {"HY": -.24, "HN": -14, "HW": 0, "BN": -26, "BW": 0, "KN": -26, "GW": -96, "GR": .56, "GH": -.05, "KL": -104, "KS": -24, "ZH": 0, "LX": -.62, "LY": -.02, "LZ": .12, "FLX": -.34, "FLZ": .14, "FLW": 24, "FRX": .36, "FRZ": -.16, "FRW": -34})
	ninja["wank"] = h(sam["weh2"], {"HY": -.4, "ZH": 0})
	# Klinge weggeschlagen, danach gebrochene Haltung: auf einem Knie, Schwert als Kruecke
	sam["prall"] = h(w, {"HY": -.1, "HZ": -.12, "HN": -22, "BN": -20, "HW": -18, "BW": -24, "KN": -14, "ZH": 0, "GW": -68, "GR": .42, "GH": .46, "KL": -122, "KS": 60, "LX": -.5, "LY": .14, "LZ": .1, "FRZ": -.3, "FLZ": .08})
	sam["offen"] = h(w, {"HY": -.42, "HN": 22, "BN": 24, "KN": 30, "HR": 4, "HW": -8, "ZH": 0, "GW": -22, "GR": .44, "GH": -.42, "KL": -14, "KS": -50, "LX": -.22, "LY": -.46, "LZ": .22, "FRX": .16, "FRZ": .34, "FLX": -.15, "FLZ": -.3, "FLY": .03, "FLN": 62, "FLW": 12})

	# Ruhegesten, nur fuers Auge: Blut abschlagen, Hut, Nacken, Klinge auf der Schulter, und wer lange wartet, kniet sich hin
	var ab := h(g, {"HY": -.1, "HN": 6, "GW": -30, "GR": .5, "GH": .22, "KL": -24, "KS": 58, "BW": 10}); var ab2 := h(g, {"HY": -.22, "HN": 20, "HW": -36, "BW": -24, "GW": -92, "GR": .56, "GH": -.3, "KL": -104, "KS": -34, "KN": 10})
	var hut := h(g, {"HY": -.1, "HN": 4, "BN": 2, "KN": 18, "LX": -.06, "LY": .5, "LZ": .3}); var auf1 := h(g, {"HY": -.05, "HN": 0, "BN": -2, "KN": -4, "HW": -14, "BW": -4, "GW": -44, "GR": .34, "GH": .06, "KL": -176, "KS": 42, "LX": -.3, "LY": -.34, "LZ": .02, "FLZ": .16, "FRZ": -.14, "FRW": -30})
	var sitz := h(g, {"HY": -.56, "HN": 4, "HW": 0, "BW": 0, "BN": 4, "KN": 12, "GW": -62, "GR": .42, "GH": -.46, "KL": -8, "KS": -4, "LX": -.2, "LY": -.42, "LZ": .3, "FLX": -.14, "FLZ": -.34, "FLY": .06, "FLN": 72, "FLW": 0, "FRX": .14, "FRZ": -.34, "FRY": .06, "FRN": 72, "FRW": 0})
	gesten = {"ab": [1.5, [[.2, ab, .7], [.3, ab2, 1.6], [.85, ab2, 1.], [1.5, g, 1.]]], "hut": [2.1, [[.35, hut, .7], [.9, h(hut, {"KN": 24, "LY": .46}), 1.], [1.4, h(hut, {"KW": 16}), 1.], [2.1, g, 1.]]], "nacken": [2.4, [[.5, h(g, {"HY": -.08, "HN": 4, "KW": 30, "KN": -6, "BR": -5}), .8], [1.2, h(g, {"HY": -.08, "HN": 4, "KW": -32, "KN": 8, "BR": 6}), .9], [1.7, h(g, {"HY": -.06, "HN": 0, "BN": -8, "KN": -18, "LX": -.44, "LY": -.2, "LZ": -.1}), .9], [2.4, g, 1.]]],
		"schulter": [5., [[.5, auf1, .7], [2.2, h(auf1, {"KW": 24, "HX": .04, "HR": 3}), 1.], [4.2, h(auf1, {"KW": -22, "HX": -.04, "HR": -3}), 1.], [5., g, 1.]]], "sitz": [9999., [[.9, sitz, .8], [9999., h(sitz, {"KN": 16}), 1.]]]}
	# Fische fuettern: in die Hocke, in den Beutel greifen, dreimal streuen, zusehen. Gestreut wird bei STREU
	var hock := h(g, {"HY": -.44, "HN": 10, "HW": 0, "BW": 0, "BN": 10, "KN": 20, "GW": -74, "GR": .42, "GH": -.44, "KL": -104, "KS": -6, "LX": -.2, "LY": -.4, "LZ": .26, "FLX": -.14, "FLZ": -.3, "FLY": .06, "FLN": 72, "FLW": 0, "FRX": .17, "FRZ": .26, "FRY": 0, "FRN": 0, "FRW": -10})
	var beutel := h(hock, {"LX": -.06, "LY": -.5, "LZ": .2, "KN": 30, "HW": -8, "BW": -8}); var hol := h(hock, {"LX": .02, "LY": -.22, "LZ": .34, "BW": -24, "KN": 14, "KW": -6}); var streu := h(hock, {"LX": -.46, "LY": -.04, "LZ": .56, "BW": 20, "BN": 18, "KN": 12, "KW": 8}); var F := [[.45, beutel, .8]]
	for k in 3: var t0: float = STREU[k]; F.append_array([[t0 - .14, hol, 1.], [t0 + .08, streu, .6], [t0 + .22, h(streu, {"LY": -.12, "LZ": .5}), 1.], [t0 + .46, beutel if k < 2 else hock, 1.2]])
	F.append_array([[3.4, h(hock, {"KN": 26, "KW": 10}), 1.], [4.3, h(hock, {"KN": 24, "KW": -10}), 1.], [5., g, 1.]]); gesten["futter"] = [5., F]
	# An den Stationen: aufheben, geben, streicheln, schoepfen, wischen, trinken, Koto spielen. Immer die linke Hand, rechts bleibt das Schwert
	var tief_ := h(hock, {"HY": -.5, "HN": 22, "BN": 22, "KN": 10, "LX": -.1, "LY": -.5, "LZ": .5}); gesten["heb"] = [1.5, [[.4, tief_, .7], [.55, tief_, 1.], [.95, h(hock, {"LX": -.02, "LY": -.1, "LZ": .36, "KN": 22}), 1.], [1.5, g, 1.]]]
	var reich := h(g, {"HY": -.08, "HN": 14, "BN": 6, "KN": 6, "LX": -.12, "LY": -.06, "LZ": .62, "GW": -70, "GR": .4, "GH": -.4, "KL": -110, "KS": -14}); gesten["gib"] = [2., [[.4, reich, .7], [1.4, h(reich, {"KN": 12}), 1.], [2., g, 1.]]]
	var krault := h(hock, {"HY": -.5, "HN": 20, "BN": 20, "KN": 12, "LX": -.14, "LY": -.42, "LZ": .5}); F = [[.45, krault, .7]]; for k in 4: F.append_array([[.45 + .5 * k + .25, h(krault, {"LZ": .6, "LX": -.05, "KW": 8}), 1.], [.45 + .5 * k + .5, h(krault, {"LZ": .46, "LX": -.2, "KW": -6}), 1.]])
	F.append([3.1, g, 1.]); gesten["streichel"] = [3.1, F]
	var mund := h(hock, {"HN": 2, "BN": -2, "KN": -14, "LX": .02, "LY": .16, "LZ": .28}); gesten["schoepf"] = [3.4, [[.5, tief_, .7], [.8, h(tief_, {"LY": -.56, "LX": .0}), 1.], [1.4, mund, .9], [2.2, h(mund, {"KN": -22}), 1.], [2.7, hock, 1.], [3.4, g, 1.]]]
	gesten["wisch"] = [1.7, [[.35, h(tief_, {"LX": -.5, "LZ": .3, "BW": -24}), .7], [.8, h(tief_, {"LX": .1, "LZ": .56, "BW": 26, "KW": 10}), .6], [1.1, h(tief_, {"LX": .14, "BW": 28}), 1.], [1.7, g, 1.]]]
	var tasse := h(sitz, {"LX": -.08, "LY": -.24, "LZ": .42, "KN": 18}); var schluck := h(sitz, {"LX": .0, "LY": .15, "LZ": .28, "KN": -12, "BN": -2}); gesten["trink"] = [6.6, [[.9, tasse, .8], [1.5, tasse, 1.], [2., schluck, .9], [2.8, h(schluck, {"KN": -18}), 1.], [3.4, tasse, 1.], [4.3, h(tasse, {"KW": 20}), 1.], [4.8, schluck, .9], [5.6, schluck, 1.], [6.6, g, 1.]]]
	var koto := h(sitz, {"BN": 14, "KN": 20, "LX": -.24, "LY": -.34, "LZ": .46, "GW": -30, "GR": .5, "GH": -.38, "KL": -96, "KS": -10}); F = [[.8, koto, .8]]; for k in 7: F.append([.9 + .4 * k, h(koto, {"LX": -.34 + .07 * ((k * 3) % 5), "LY": -.24, "KW": 6. * (k % 3 - 1)}), .6]); F.append([1.05 + .4 * k, h(koto, {"LX": -.34 + .07 * ((k * 3) % 5)}), .6])
	F.append_array([[4.1, koto, 1.], [4.9, g, 1.]]); gesten["koto"] = [4.9, F]
	# Was Gegner tun, die gerade nicht dran sind. Nur der Oberkoerper, die Beine laufen weiter
	sam["g_zeig"] = h(w, {"ZH": 0, "HW": -24, "BW": -20, "BN": -2, "KN": -4, "GW": 8, "GR": .6, "GH": .16, "KL": 4, "KS": 4, "LX": -.34, "LY": -.3, "LZ": .0}); sam["g_schulter"] = h(w, {"ZH": 0, "HW": -10, "BN": -6, "KN": -8, "GW": -46, "GR": .34, "GH": .08, "KL": -174, "KS": 44, "LX": -.4, "LY": -.14, "LZ": .2})
	sam["g_wink"] = h(w, {"ZH": 0, "HW": 14, "BW": 14, "BN": 2, "GW": -84, "GR": .44, "GH": -.3, "KL": -120, "KS": -20, "LX": -.1, "LY": .1, "LZ": .56}); sam["g_angst"] = h(w, {"HN": -12, "BN": -14, "KN": 6, "GW": -4, "GR": .3, "GH": .02, "KL": 6, "KS": 52, "HW": -6})
	_waechter(w); _krieger(w); _tiefe(w); _wolf(w)

# Rechte Hand hinten an der Huefte, linke weit vorn am Schaft: die Schwingen gehen um den ganzen Koerper
static func _waechter(w: PackedFloat32Array) -> void:
	var r := h(w, {"HY": -.13, "HN": 6, "HW": -40, "BW": -12, "BN": 4, "KN": 4, "GW": -72, "GR": .3, "GH": -.3, "KL": 10, "KS": 14, "KO": 0, "ZH": 1, "FLX": -.19, "FLZ": .34, "FLW": 4, "FRX": .22, "FRZ": -.34, "FRW": -58})
	wae["ruhe"] = r; wae["ruhe1"] = r; wae["ruhe2"] = r
	wae["lauf"] = h(r, {"HW": 0, "BW": 0, "HN": 20, "GW": -78, "GR": .34, "GH": -.2, "KL": -160, "KS": 24, "ZH": 0, "FLX": -.13, "FRX": .13, "FLZ": 0, "FRZ": 0, "FLW": 0, "FRW": 0})
	wae["steht"] = h(r, {"HY": -.01, "HN": 0, "BN": -4, "KN": 10, "HW": 0, "BW": 0, "GW": -68, "GR": .46, "GH": -.12, "KL": 0, "KS": 90, "ZH": 0, "LX": -.42, "LY": -.4, "LZ": .06, "FLX": -.2, "FLZ": .02, "FLW": 14, "FRX": .2, "FRZ": .0, "FRW": -14})
	wae["stampf"] = h(wae["steht"], {"GH": .16, "HY": .02, "BN": -8}); wae["knie"] = h(sam["offen"], {"GW": -40, "GR": .42, "GH": -.16, "KL": 0, "KS": 84, "KN": 34, "BN": 28})
	# weite Schwinge von rechts nach links und zurueck
	var a := h(r, {"HY": -.22, "HW": -58, "BW": -40, "HN": 10, "GW": -104, "GR": .34, "GH": -.04, "KL": -150, "KS": 10, "KO": 90, "ZH": .55, "FRZ": -.42, "FLZ": .26})
	var b := h(a, {"HW": -6, "BW": -4, "HN": 18, "GW": -22, "GR": .5, "GH": -.08, "KL": -26, "KS": 0, "ZH": 1, "FRZ": .1, "FRY": .08, "HZ": .1})
	var c := h(b, {"HY": -.3, "HW": 32, "BW": 36, "GW": 54, "GR": .46, "GH": -.14, "KL": 96, "KS": -4, "FRZ": .5, "FRY": 0, "FRW": 0, "FLZ": -.38, "FLW": 40, "FLN": 20, "HZ": .16})
	wae["weit"] = {"aus": a, "keys": [[.06, b, 1.5], [.13, c, 1.], [.22, h(c, {"KL": 122, "GW": 66, "HW": 38}), .5], [.7, c, 1.]], "treffer": .08, "ende": .85, "w0": -120., "w1": 112., "kipp": 5., "radius": 3.3, "winkel": 88., "hoehe": 1.2, "ausfall": 1.2}
	var a2 := h(c, {"HW": 46, "BW": 44, "GW": 78, "GR": .4, "GH": .02, "KL": 142, "KS": 14, "KO": -90}); var b2 := h(a2, {"HW": 8, "BW": 6, "GW": 24, "GR": .52, "KL": 30, "KS": 2, "FLZ": .1, "FLY": .1, "FLN": 0, "FRZ": .3})
	var c2 := h(b2, {"HW": -34, "BW": -36, "GW": -58, "GR": .5, "GH": .06, "KL": -98, "KS": 8, "FLZ": .52, "FLY": 0, "FLW": 0, "FRZ": -.36, "FRW": -50, "HZ": .14})
	wae["rueck"] = {"aus": a2, "keys": [[.06, b2, 1.5], [.13, c2, 1.], [.22, h(c2, {"KL": -120, "GW": -68}), .5], [.7, c2, 1.]], "treffer": .08, "ende": .85, "w0": 118., "w1": -116., "kipp": -9., "radius": 3.3, "winkel": 88., "hoehe": 1.2, "ausfall": 1.2}
	# von oben
	var o := h(r, {"HY": .0, "HN": -14, "BN": -14, "KN": 12, "HW": -10, "BW": -6, "GW": -10, "GR": .2, "GH": .5, "KL": 4, "KS": 136, "ZH": .7, "FRZ": .02, "FLZ": .2, "FRW": -20})
	var o2 := h(o, {"HY": -.26, "HN": 26, "BN": 20, "GW": -6, "GR": .52, "GH": .06, "KS": 24, "ZH": 1, "FRZ": .56, "FRW": 0, "FLZ": -.3, "FLN": 25, "HZ": .16}); var o3 := h(o2, {"HY": -.4, "HN": 36, "BN": 28, "GR": .5, "GH": -.44, "KS": -14, "FRZ": .68, "HZ": .2})
	wae["spalt"] = {"aus": o, "keys": [[.06, o2, 1.5], [.11, o3, 1.], [.2, h(o3, {"GH": -.5, "KS": -17}), .5], [.75, o3, 1.]], "treffer": .09, "ende": .95, "w0": -125., "w1": 42., "kipp": 90., "radius": 3.5, "winkel": 30., "ausfall": 1.4}
	# Stoss mit dem Schaftende
	var s := h(r, {"HY": -.18, "HW": 24, "BW": 22, "GW": 24, "GR": .26, "GH": -.05, "KL": 172, "KS": 6, "ZH": 0, "LX": -.4, "LY": -.1, "LZ": .2}); wae["stiel"] = {"aus": s, "keys": [[.05, h(s, {"HW": -22, "BW": -26, "GW": -4, "GR": .58, "GH": .04, "KL": 178, "KS": -4, "HN": 20, "HZ": .2, "FRZ": .3}), 1.5], [.34, h(s, {"GR": .5, "HN": 14}), .7]], "treffer": .05, "ende": .5, "w0": -30., "w1": 30., "kipp": 8., "radius": 2.2, "winkel": 45., "hoehe": 1.3, "ausfall": 1.2}
	# goldener Stoss: weiter Ausfallschritt. Feger: tiefe Drehung rundum
	var t := h(r, {"HY": -.28, "HW": -66, "BW": -26, "GW": -112, "GR": .44, "GH": -.06, "KL": 0, "KS": 2, "HN": 4, "ZH": 1, "FRZ": -.56, "FRW": -64, "FLZ": .42}); var t2 := h(t, {"HY": -.36, "HZ": .3, "HW": 26, "BW": 24, "GW": -4, "GR": .6, "GH": .04, "KS": 0, "HN": 26, "ZH": 0, "LX": -.44, "LY": .0, "LZ": -.3, "FRZ": .8, "FRW": 0, "FLZ": -.56, "FLN": 32, "FLW": 30})
	wae["stoss"] = {"aus": t, "keys": [[.07, t2, 1.5], [.55, h(t2, {"GR": .56}), .6], [.9, t, 1.]], "treffer": .11, "ende": 1.05, "w0": -8., "w1": 8., "kipp": 0., "radius": 3.1, "winkel": 17., "ausfall": 5.}
	var f := h(a, {"HY": -.48, "HN": 26, "GH": -.3, "KS": -3, "KL": -120, "GW": -80, "FLX": -.3, "FRX": .32}); var f2 := h(f, {"GW": 0, "GR": .54, "KL": 0, "HW": 0, "BW": 0, "ZH": .4})
	wae["feger"] = {"aus": f, "keys": [[.06, h(f2, {"DR": 60}), 1.4], [.2, h(f2, {"DR": 300}), 1.], [.27, h(f2, {"DR": 400, "HY": -.5}), .7], [.75, h(f2, {"DR": 406, "HY": -.46}), 1.]], "treffer": .12, "ende": .95, "w0": -120., "w1": 238., "kipp": 0., "radius": 3.7, "winkel": 181., "hoehe": .4, "ausfall": .3}
	# Kreisel: drei Umdrehungen im Vorgehen, jede trifft einzeln
	wae["kreisel"] = {"aus": h(a, {"HY": -.3, "GH": .08, "KS": 4}), "keys": [[1.02, h(f2, {"HY": -.24, "HN": 10, "GH": .02, "KS": 0, "DR": 1170}), 1.], [1.14, h(f2, {"HY": -.3, "HN": 14, "GH": -.04, "KS": -2, "DR": 1215}), .5], [1.7, h(f2, {"HY": -.26, "HN": 10, "GH": -.1, "KS": -4, "DR": 1218}), 1.]], "treffer": .16, "mehr": [.16, .5, .84], "ende": 1.6, "w0": -170., "w1": 180., "kipp": 3., "radius": 3.1, "winkel": 181., "hoehe": 1.25, "ausfall": 0., "zieht": 3.4}
	# Sprung: hocken, in der Luft ausholen, Klinge in den Boden
	wae["hocke"] = h(r, {"HY": -.46, "HN": 34, "HW": -20, "GW": -90, "GR": .36, "GH": -.1, "KL": -150, "KS": 20, "ZH": .4}); wae["luft"] = h(o, {"FLY": .36, "FLZ": -.2, "FLN": 46, "FRY": .44, "FRZ": .26, "HY": .05})
	wae["sprung"] = {"aus": o, "keys": [[.04, h(o3, {"HY": -.5, "KS": -26}), 1.2], [.6, h(o3, {"HY": -.5, "KS": -28}), 1.], [.95, o3, 1.]], "treffer": .03, "ende": 1.1, "w0": -125., "w1": 60., "kipp": 90., "radius": 2.9, "winkel": 181., "ausfall": 0.}
	# Welle: die weite Schwinge schickt eine Sichel aus Tusche los
	wae["welle"] = (wae["weit"] as Dictionary).merged({"ausfall": .2, "radius": 2.6}, true); wae["welle2"] = (wae["rueck"] as Dictionary).merged({"ausfall": .2, "radius": 2.6}, true)
	# Schnittlinien: er reisst den Boden auf, waehrend er im Wechsel schwingt
	wae["linien"] = {"aus": h(o, {"KS": 100, "GH": .56, "ZH": 1}), "keys": [[.12, c, 1.4], [.42, a2, .8], [.5, c2, 1.4], [.8, a, .8], [.88, c, 1.4], [1.4, r, 1.]], "treffer": .75, "mehr": [.75, 1.05, 1.35], "ende": 1.75, "w0": 0., "w1": 1., "kipp": 5., "radius": 2., "winkel": 181., "ausfall": 0.}
	wae["block"] = h(r, {"HY": -.2, "HW": 4, "BW": 4, "GW": -30, "GR": .4, "GH": .1, "KL": 80, "KS": 20, "ZH": 1}); wae["block2"] = h(r, {"HY": -.2, "HW": 0, "BW": 0, "GW": -20, "GR": .46, "GH": -.06, "KL": 20, "KS": 78, "ZH": .4})
	for k: String in ["prall", "weh0", "weh1", "weh2", "offen"]: wae[k] = h(sam[k], {"HY": sam[k][HY] - .02})
	wae["offen"] = h(wae["offen"], {"GW": -34, "GR": .44, "GH": -.1, "KL": -10, "KS": 80})

static func _krieger(w: PackedFloat32Array) -> void:
	# Speer: Haltung des Torwaechters, kurze Stoesse statt weiter Schwingen
	for k: String in ["ruhe", "ruhe1", "ruhe2", "lauf", "weh0", "weh1", "weh2", "prall", "offen", "block", "block2", "stiel"]: speer[k] = wae[k]
	speer["ruhe"] = h(wae["ruhe"], {"GH": -.2, "KS": 6, "HY": -.17, "GW": -80, "KL": 4}); var s := h(wae["stoss"]["aus"], {"HY": -.2, "FRZ": -.42, "FLZ": .3, "GR": .4}); var s2 := h(wae["stoss"]["keys"][0][1], {"HY": -.26, "HZ": .2, "FRZ": .5, "FLZ": -.42, "ZH": .5})
	speer["stech"] = {"aus": s, "keys": [[.06, s2, 1.5], [.18, h(s2, {"GR": .56}), .6], [.55, s, 1.]], "treffer": .08, "ende": .62, "w0": -8., "w1": 8., "kipp": 0., "radius": 2.7, "winkel": 19., "ausfall": 1.5}
	speer["weit"] = (wae["weit"] as Dictionary).merged({"radius": 2.9}, true); speer["stoss"] = (wae["stoss"] as Dictionary).merged({"radius": 2.8, "ausfall": 4.4}, true)
	# Bogen: links der Bogen, rechts die Sehne. Seitlich zum Ziel, der Kopf schaut hin
	for k: String in ["weh0", "weh1", "weh2", "prall", "offen", "block", "block2"]: bogen[k] = h(sam[k], {"ZH": 0})
	var r := h(w, {"ZH": 0, "HY": -.1, "HW": -36, "BW": -14, "HN": 4, "GW": -58, "GR": .36, "GH": -.34, "KL": -30, "KS": -40, "LX": -.34, "LY": -.28, "LZ": .26, "FLX": -.16, "FLZ": .28, "FLW": 0, "FRX": .18, "FRZ": -.26, "FRW": -60}); bogen["ruhe"] = r; bogen["ruhe1"] = r; bogen["ruhe2"] = r
	bogen["lauf"] = h(r, {"HN": 18, "HW": 0, "BW": 0, "GW": -60, "GH": -.2, "LX": -.4, "LY": -.2, "LZ": .12, "FLX": -.12, "FRX": .12, "FLZ": 0, "FRZ": 0, "FRW": 0})
	var a := h(r, {"HY": -.16, "HW": -62, "BW": -14, "HN": 0, "BN": -3, "KN": 2, "GW": -66, "GR": .26, "GH": .17, "KL": 0, "KS": 0, "LX": -.68, "LY": .16, "LZ": .17, "FLZ": .38, "FRZ": -.36})
	bogen["pfeil"] = {"aus": a, "keys": [[.05, h(a, {"GW": -104, "GR": .5, "GH": .12, "BW": -22}), .6], [.5, r, 1.4]], "treffer": .02, "ende": .6, "w0": -4., "w1": 4., "kipp": 0., "radius": 9., "winkel": 4., "ausfall": 0.}
	var u := h(a, {"BN": -16, "KN": -26, "HN": -8, "LX": -.44, "LY": .52, "LZ": .12, "GW": -80, "GR": .24, "GH": .04, "KS": 66, "HY": -.2}); bogen["regen"] = {"aus": u, "keys": [[.06, h(u, {"GH": -.14, "GR": .44}), .6], [.9, h(u, {"GH": -.2, "GR": .4}), 1.], [1.3, r, 1.]], "treffer": .1, "ende": 1.3, "w0": 0., "w1": 1., "kipp": 0., "radius": 1.3, "winkel": 181., "ausfall": 0.}
	var k0 := h(r, {"HY": -.2, "HW": 34, "BW": 20, "LX": -.1, "LY": .1, "LZ": .34, "GH": -.2}); bogen["tritt"] = {"aus": k0, "keys": [[.07, h(k0, {"HW": -44, "BW": -30, "LX": -.6, "LY": .0, "LZ": .3, "HN": 14, "FLZ": .5}), 1.5], [.24, h(k0, {"HW": -50, "BW": -30, "LX": -.62, "LZ": .2, "HY": -.34}), .6], [.45, h(r, {"FLY": .3, "FRY": .34, "FLN": 30, "FRN": 30, "HN": 16}), .8], [.68, h(r, {"HY": -.34, "HN": 20}), 1.], [.85, r, 1.]], "treffer": .07, "ende": .85, "w0": 70., "w1": -80., "kipp": -6., "radius": 1.9, "winkel": 60., "hoehe": 1.2, "ausfall": .9}
	# Torschild: die linke Seite vorn
	for k: String in ["weh0", "weh1", "weh2", "prall", "offen", "lauf"]: tor[k] = h(sam[k], {"ZH": 0})
	var g := h(w, {"ZH": 0, "HY": -.16, "HW": -24, "BW": -8, "HN": 8, "KN": 4, "GW": -84, "GR": .42, "GH": -.2, "KL": -20, "KS": 40, "LX": -.2, "LY": -.14, "LZ": .44, "FLX": -.2, "FLZ": .28, "FLW": 0, "FRX": .22, "FRZ": -.28, "FRW": -50}); tor["ruhe"] = g; tor["ruhe1"] = g; tor["ruhe2"] = g; tor["lauf"] = h(tor["lauf"], {"LX": -.2, "LY": -.14, "LZ": .44}); tor["block"] = h(g, {"HY": -.24, "HN": 14, "LY": .0, "LZ": .38}); tor["block2"] = h(tor["block"], {"HW": -34})
	var b := h(g, {"HY": -.24, "HW": 16, "BW": 12, "HN": 4, "LX": -.24, "LY": -.1, "LZ": .24, "FLZ": .1}); var b2 := h(g, {"HY": -.24, "HZ": .22, "HW": -44, "BW": -26, "HN": 22, "LX": -.42, "LY": -.02, "LZ": .5, "FLZ": .56, "FRZ": -.4})
	tor["rempel"] = {"aus": b, "keys": [[.06, b2, 1.5], [.22, b2, 1.], [.55, g, 1.]], "treffer": .07, "ende": .62, "w0": -46., "w1": 46., "kipp": 0., "radius": 1.8, "winkel": 48., "hoehe": 1.05, "ausfall": 1.7}
	tor["ramme"] = {"aus": h(b, {"HY": -.4, "HN": 30, "HW": -20, "LZ": .3, "FRZ": -.56, "FLZ": .3, "KN": -10}), "keys": [[.1, h(b2, {"HN": 34, "HY": -.26, "KN": -14, "LX": -.3, "FLZ": 0, "FRZ": 0}), 1.2], [.85, h(b2, {"HN": 34, "HY": -.26, "KN": -14, "LX": -.3, "FLZ": 0, "FRZ": 0}), 1.], [1.05, h(b2, {"HN": 44, "BN": 20, "HY": -.34}), .7], [1.75, g, 1.4]], "treffer": .2, "ende": 1.75, "w0": -40., "w1": 40., "kipp": 0., "radius": 2.6, "winkel": 60., "ausfall": 4.}
	# The Heron: steht auf einem Bein, das lange Schwert ruht hinter ihr
	for k: String in ["weh0", "weh1", "weh2", "prall", "offen", "block", "block2", "hoch", "quer", "stich", "feger"]: reiher[k] = sam[k]
	var st := h(w, {"HY": -.02, "HN": -2, "BN": -4, "KN": 6, "HW": -30, "BW": -12, "ZH": 0, "GW": -112, "GR": .5, "GH": -.06, "KL": -168, "KS": -14, "LX": -.36, "LY": .1, "LZ": .36, "FLX": -.05, "FLY": .34, "FLZ": .16, "FLN": 34, "FLW": 0, "FRX": .04, "FRZ": -.03, "FRW": -30})
	reiher["steht"] = st; var rr := h(st, {"HY": -.1, "FLY": 0, "FLX": -.12, "FLZ": .34, "FLN": 0, "FRX": .12, "FRZ": -.24, "HN": 6, "GH": -.16, "LY": -.04}); reiher["ruhe"] = rr; reiher["ruhe1"] = rr; reiher["ruhe2"] = rr
	reiher["lauf"] = h(sam["lauf"], {"ZH": 0, "GW": -124, "GR": .5, "GH": -.1, "KL": -172, "KS": 8, "LX": -.44, "LY": .02, "LZ": -.2, "HN": 26}); var fl := h(rr, {"HY": .0, "HN": -10, "BN": -14, "KN": -8, "HW": 0, "BW": 0, "ZH": 0, "GW": -88, "GR": .62, "GH": .34, "KL": -96, "KS": 26, "LX": -.66, "LY": .3, "LZ": .06, "FLX": -.06, "FRX": .06, "FLZ": .0, "FRZ": -.1, "FLN": 40, "FRN": 40}); reiher["fluegel"] = fl
	reiher["zug"] = {"aus": h(ninja["iai0"], {"HY": -.42, "FRZ": .4, "FLZ": -.5}), "keys": [[.05, ninja["iai1"], 1.4], [.42, h(ninja["iai1"], {"HY": -.38}), 1.], [.8, rr, 1.2]], "treffer": .1, "ende": .85, "w0": -8., "w1": 8., "kipp": 4., "radius": 2., "winkel": 40., "ausfall": 6.4, "hoehe": 1.1}
	var fe := h(rr, {"HY": -.16, "HW": 44, "BW": 34, "HN": 8, "LX": .1, "LY": .12, "LZ": .4, "GW": -100, "GH": .1}); reiher["federn"] = {"aus": fe, "keys": [[.08, h(fe, {"HW": -30, "BW": -30, "LX": -.6, "LY": .16, "LZ": .26, "HN": 16, "FLZ": .44}), 1.4], [.3, h(fe, {"HW": -36, "BW": -34, "LX": -.64, "LZ": .1}), .6], [.6, rr, 1.]], "treffer": .05, "ende": .62, "w0": -30., "w1": 30., "kipp": 0., "radius": 8., "winkel": 40., "ausfall": 0.}
	reiher["hocke"] = h(rr, {"HY": -.48, "HN": 34, "HW": 0, "BW": 0, "KN": -10, "GW": -110, "GH": -.1, "LX": -.5, "LZ": -.3}); var sz := h(sam["hoch"]["keys"][1][1], {"HY": -.46, "HN": 38, "FRZ": .6, "FLZ": -.5, "ZH": 1}); reiher["taucht"] = h(rr, {"HY": .1, "HN": 62, "BN": 14, "KN": -30, "HW": 0, "BW": 0, "ZH": 1, "GW": 0, "GR": .5, "GH": -.3, "KL": 0, "KS": -60, "FLY": .5, "FRY": .5, "FLZ": -.5, "FRZ": -.44, "FLN": 70, "FRN": 70})
	reiher["sturz"] = {"aus": rr, "keys": [[.04, sz, 1.2], [.7, sz, 1.], [1.05, rr, 1.]], "treffer": .02, "ende": 1.1, "w0": -125., "w1": 60., "kipp": 90., "radius": 2.5, "winkel": 181., "ausfall": 0.}
	reiher["tanz"] = (wae["kreisel"] as Dictionary).merged({"radius": 2.6, "zieht": 4.2, "mehr": [.14, .44, .74], "treffer": .14}, true); reiher["sturm"] = {"aus": fl, "keys": [[2.7, fl, 1.], [2.9, reiher["hocke"], 1.], [3.8, rr, 1.4]], "treffer": .1, "ende": 3.8, "w0": 0., "w1": 1., "kipp": 0., "radius": 1.3, "winkel": 181., "ausfall": 0.}

static var tiefe := {}      # was im ertrunkenen Dorf lebt
static func _tiefe(w: PackedFloat32Array) -> void:
	# Ertrunkener: haengt schief, ein Arm schleift. Taucht unter und kommt mit einem Hieb von unten wieder hoch
	for k: String in ["weh0", "weh1", "weh2", "prall", "offen", "block", "block2"]: tiefe[k] = sam[k]
	var r := h(w, {"HY": -.2, "HN": 26, "HR": 9, "BN": 14, "KN": 4, "BR": 8, "ZH": 0, "GW": -46, "GR": .46, "GH": -.44, "KL": -40, "KS": -52, "LX": -.26, "LY": -.44, "LZ": .34}); tiefe["ruhe"] = r; tiefe["ruhe1"] = h(r, {"HR": -8, "BR": -10, "KN": 14}); tiefe["ruhe2"] = tiefe["ruhe1"]; tiefe["lauf"] = h(r, {"HN": 32, "FLX": -.12, "FRX": .12, "FLZ": 0, "FRZ": 0, "FLW": 0, "GW": -70})
	var u := h(r, {"HY": -.5, "HN": 48, "BN": 30, "GW": -30, "GH": -.5, "LX": -.1, "LZ": .4}); var o := h(w, {"HY": .04, "HN": -14, "BN": -16, "KN": -12, "ZH": 0, "GW": 10, "GR": .5, "GH": .4, "KL": 20, "KS": 78, "LX": -.56, "LY": .3, "LZ": .1, "FLY": .2, "FRY": .24, "FLN": 40, "FRN": 40})
	tiefe["taucht"] = u; tiefe["tauch"] = {"aus": u, "keys": [[.07, o, 1.4], [.24, h(o, {"HY": .1}), 1.], [.42, u, 1.], [.95, r, 1.2]], "treffer": .04, "ende": 1., "w0": -120., "w1": 60., "kipp": -88., "radius": 1.7, "winkel": 181., "ausfall": 0.}
	# Moench: Stab in der Mitte gefasst, zum Segen hoch erhoben
	moench = speer.duplicate(); var st := h(wae["steht"], {"HY": -.05, "HN": 8, "KN": 14, "GR": .4, "GH": -.2}); moench["ruhe"] = st; moench["ruhe1"] = st; moench["ruhe2"] = st
	var hoch := h(wae["stampf"], {"GH": .34, "GR": .36, "KN": -18, "BN": -12, "LX": -.5, "LY": .34, "LZ": .2}); moench["segen"] = {"aus": hoch, "keys": [[.08, h(st, {"GH": -.34, "HY": -.2, "KN": 24, "BN": 16}), 1.4], [.8, st, 1.]], "treffer": .06, "ende": .9, "w0": 0., "w1": 1., "kipp": 0., "radius": 1., "winkel": 181., "ausfall": 0.}; moench["ring"] = moench["segen"]
	# The Drowned Bell: Haltung des Torwaechters mit dem Hammer, Glockenschlaege aus dem Stand
	glocke = wae.duplicate(); var lh := h(wae["spalt"]["aus"], {"HY": .02, "HN": -18, "BN": -18}); var ls := h(wae["spalt"]["keys"][1][1], {"HY": -.44, "KS": -30}); glocke["laeuten"] = {"aus": lh, "keys": [[.07, ls, 1.4], [.42, lh, .7], [.62, lh, 1.], [.69, ls, 1.4], [1.04, lh, .7], [1.24, lh, 1.], [1.31, ls, 1.4], [2.1, ls, 1.], [2.5, wae["ruhe"], 1.]], "treffer": .06, "ende": 2.5, "w0": 0., "w1": 1., "kipp": 90., "radius": 2.4, "winkel": 181., "ausfall": 0.}
	glocke["flut"] = {"aus": h(wae["stampf"], {"GH": .3, "BN": -14, "KN": -16}), "keys": [[.08, h(wae["knie"], {"HY": -.44}), 1.4], [1.6, h(wae["knie"], {"HY": -.42}), 1.], [2., wae["ruhe"], 1.]], "treffer": .06, "ende": 2., "w0": 0., "w1": 1., "kipp": 0., "radius": 1., "winkel": 181., "ausfall": 0.}
	glocke["tauch"] = {"aus": h(wae["hocke"], {"HY": -.5}), "keys": [[.07, h(o, {"ZH": 1, "GH": .5, "KS": 110}), 1.3], [.26, h(o, {"ZH": 1, "GH": .52, "KS": 120}), 1.], [.36, h(ls, {"HY": -.5}), 1.4], [1.1, ls, 1.], [1.5, wae["ruhe"], 1.]], "treffer": .04, "ende": 1.5, "w0": -120., "w1": 60., "kipp": 90., "radius": 2.6, "winkel": 181., "ausfall": 0.}
static var moench := {}; static var glocke := {}; static var wolf := {}
# Wolfskrieger: tief auf den Ballen, eine Hand fast am Boden. Der Satz fliegt gestreckt auf den Ninja zu
static func _wolf(w: PackedFloat32Array) -> void:
	for k: String in ["weh0", "weh1", "weh2", "prall", "offen", "block", "block2"]: wolf[k] = sam[k]
	var r := h(w, {"HY": -.36, "HN": 44, "BN": 6, "KN": -34, "HW": -14, "BW": -10, "ZH": 0, "GW": -62, "GR": .5, "GH": -.3, "KL": -40, "KS": -10, "LX": -.3, "LY": -.5, "LZ": .36, "FLX": -.2, "FRX": .22, "FLZ": .3, "FRZ": -.36}); wolf["ruhe"] = r; wolf["ruhe1"] = r; wolf["ruhe2"] = r
	wolf["lauf"] = h(r, {"HY": -.3, "HN": 56, "KN": -44, "HW": 0, "BW": 0, "GW": -110, "GR": .46, "GH": -.2, "KL": -150, "LZ": -.2, "LY": -.3, "FLX": -.1, "FRX": .1, "FLZ": 0, "FRZ": 0})
	var aus := h(r, {"HY": -.54, "HN": 50, "HZ": -.14, "GW": -130, "GR": .42, "GH": .06, "KL": -150, "KS": 30}); var flug := h(r, {"HY": .04, "HN": 66, "KN": -50, "GW": -20, "GR": .62, "GH": .22, "KL": -14, "KS": 24, "LX": -.24, "LY": .16, "LZ": .62, "FLY": .34, "FRY": .3, "FLZ": -.5, "FRZ": -.66, "FLN": 70, "FRN": 76})
	var hieb_ := h(r, {"HY": -.42, "HN": 52, "HW": 26, "BW": 24, "GW": 46, "GR": .52, "GH": -.34, "KL": 60, "KS": -30, "LX": -.4, "LY": -.3, "LZ": -.1, "FLZ": .5, "FRZ": -.3})
	wolf["satz"] = {"aus": aus, "keys": [[.1, flug, 1.2], [.22, flug, 1.], [.31, hieb_, 1.4], [.5, hieb_, 1.], [.85, r, 1.2]], "treffer": .22, "ende": .9, "w0": -70., "w1": 70., "kipp": 40., "radius": 2., "winkel": 90., "ausfall": 0., "hoehe": 1.}
static func ablauf(start: PackedFloat32Array, keys: Array, t: float) -> PackedFloat32Array:
	var a := start; var t0 := 0.
	for k: Array in keys:
		if t < float(k[0]): return misch(a, k[1], pow(clampf((t - t0) / (float(k[0]) - t0), 0, 1), float(k[2])))
		a = k[1]; t0 = float(k[0])
	return a
