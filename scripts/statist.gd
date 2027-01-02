class_name Statist extends Koerper
# Wer nur dasteht und redet: The Ink Seller und alle, die im Studio wohnen. Atmet, folgt dem Ninja mit dem Blick und sagt ab und zu etwas
# Wie jemand dasteht: [Leib, Kopf, Waffe, Akzent, Glut, Groesse, Grundhaltung], leere Haltung = der krumme Haendler
const WER := {
	"seller": ["samurai_haendler", "kopf_haendler", "", Vector3(.93, .6, .34), Vector3(1., .72, .3), .96, ""], "inkstone": ["samurai_alte", "kopf_tuschstein", "", Vector3(.3, .42, .52), Vector3(.5, .85, 1.), .96, ""],
	"heron": ["samurai_reiher", "kopf_reiher", "", Vector3.ZERO, Vector3.ZERO, 1.2, "reiher"], "gate": ["samurai_waechter", "kopf_waechter", "", Vector3.ZERO, Vector3.ZERO, 1.42, "tor"], "shade": ["samurai_schatten", "kopf_schatten", "", Vector3(.78, .3, .7), Vector3(1., .4, .85), 1.02, "schatten"],
	"painter": ["samurai_maler", "kopf_maler2", "", Vector3(.72, .03, .04), Vector3(1., .12, .08), 1.16, "kniet"]}
var art := ""; var hoehe := 3.6
var sp: Spiel; var schaut := Vector3.INF; var yaw := PI; var rede := ""; var redeT := 0.; var saat := randf() * 9.
func richte(leib: String, kopf: String, waffe: String) -> void:
	Posen.bereite(); bau(leib, kopf, waffe if waffe != "" else "katana"); schwert.visible = waffe != ""; setze("da", 1.); setze("akzent", Vector3(.93, .6, .34)); setze("glut", Vector3(1., .72, .3)); scale = Vector3.ONE * .96; stelle(_haltung(0.))
func werde(wer: String) -> void:
	var W: Array = WER[wer]; stimme = wer; art = W[6]; richte(W[0], W[1], W[2]); hoehe = 3.6 * float(W[5]); scale = Vector3.ONE * float(W[5]); var a: Vector3 = {"heron": Reiherin.TON, "gate": Waechter.ZIER}.get(wer, W[3]); var g: Vector3 = {"heron": Reiherin.AUGEN_, "gate": Waechter.AUGEN}.get(wer, W[4]); setze("akzent", a); setze("glut", g)
# Kleine Gesten zwischendurch, je Haltung: [Dauer, [[Zeit, was sich aendert, Schwung]...]]
const GESTEN := {
	"": [[4., [[.5, {"GW": -6, "GR": .46, "GH": -.34, "BN": 26, "KN": -8}, .8], [1., {"GW": 16, "GR": .5, "GH": -.34, "BN": 26, "KN": -8}, 1.], [1.5, {"GW": -8, "GR": .4, "GH": -.34, "BN": 27, "KN": -6}, 1.], [2., {"GW": 16, "GR": .5, "GH": -.34, "BN": 26, "KN": -8}, 1.], [2.5, {"GW": -8, "GR": .4, "GH": -.34, "BN": 27, "KN": -6}, 1.], [3.1, {"GW": 12, "GR": .5, "GH": -.32, "BN": 26}, 1.], [4., {}, 1.]]],
		[2.8, [[.5, {"LX": -.06, "LY": .4, "LZ": .18, "KN": -8, "KW": 14}, .8], [.8, {"LX": -.1, "LY": .46, "LZ": .14, "KN": -8, "KW": 16}, 1.], [1.1, {"LX": -.06, "LY": .4, "LZ": .18, "KN": -8, "KW": 14}, 1.], [1.4, {"LX": -.1, "LY": .46, "LZ": .14, "KN": -8, "KW": 16}, 1.], [1.9, {"LX": -.06, "LY": .4, "LZ": .18, "KW": 14}, 1.], [2.8, {}, 1.]]]],
	"reiher": [[4.4, [[.6, {"LX": -.18, "LY": .48, "LZ": .1, "KW": 22, "KN": 6}, .8], [1.3, {"LX": -.24, "LY": .16, "LZ": .08, "KW": 24, "KN": 8}, 1.2], [1.7, {"LX": -.18, "LY": .48, "LZ": .1, "KW": 22}, .8], [2.4, {"LX": -.24, "LY": .16, "LZ": .08, "KW": 24, "KN": 8}, 1.2], [2.8, {"LX": -.18, "LY": .48, "LZ": .1, "KW": 22}, .8], [3.5, {"LX": -.24, "LY": .14, "LZ": .08, "KW": 20}, 1.2], [4.4, {}, 1.]]],
		[4., [[.8, {"KN": -26, "BN": -6}, .8], [3., {"KN": -28, "BN": -6, "KW": 12}, 1.], [4., {}, 1.]]], [5., [[.7, {"FRY": .34, "FRZ": .1, "FRN": -20}, .8], [4.2, {"FRY": .34, "FRZ": .1, "FRN": -20}, 1.], [5., {}, 1.]]]],
	"tor": [[3., [[.35, {"GW": 4, "GR": .24, "GH": .4, "BN": -8, "KN": -6, "HY": .02}, .6], [1.9, {"GW": 4, "GR": .24, "GH": .4, "BN": -8, "KN": -6, "HY": .02}, 1.], [3., {}, 1.]]], [4.6, [[.7, {"KW": 52}, .8], [1.7, {"KW": 52}, 1.], [2.5, {"KW": -52}, .9], [3.6, {"KW": -52}, 1.], [4.6, {}, 1.]]]],
	"schatten": [[5.4, [[.6, {"GW": 24, "GR": .27, "GH": -.04, "LX": .1, "LY": -.1, "LZ": .26, "KW": -34, "BN": 0}, .8], [4.4, {"GW": 24, "GR": .27, "GH": -.04, "LX": .1, "LY": -.1, "LZ": .26, "KW": -26, "BN": 2}, 1.], [5.4, {}, 1.]]], [2.4, [[.4, {"LX": -.1, "LY": .44, "LZ": .2, "KN": 12}, .8], [1.5, {"LX": -.08, "LY": .43, "LZ": .22, "KN": 18}, 1.], [2.4, {}, 1.]]]]}
var geste: Array = []; var gT := 0.; var gAb := randf_range(2., 9.)
func _mit(q: PackedFloat32Array, dt: float) -> PackedFloat32Array:
	gAb -= dt; if geste.is_empty():
		if gAb < 0. and GESTEN.has(art) and redeT < 0.: geste = (GESTEN[art] as Array).pick_random(); gT = 0.
		return q
	gT += dt; if gT >= float(geste[0]): geste = []; gAb = randf_range(5., 13.); return q
	return Posen.ablauf(q, (geste[1] as Array).map(func(k: Array) -> Array: return [k[0], Posen.h(q, k[1]), k[2]]), gT)
var stimme := ""
func sage(s: String) -> void:
	rede = s; redeT = 5.5; if stimme != "" and sp != null: Stimme.satz(sp, stimme, s, global_position)
func _haltung(t: float) -> PackedFloat32Array:
	var a := sin(t * 1.7 + saat)
	match art:
		"reiher": return Posen.h(Posen.reiher["ruhe"], {"HY": -.03 + a * .01, "BN": 2. + a * 1.5, "KW": sin(t * .5 + 1.) * 10., "GW": -70, "GR": .3, "GH": -.3, "LX": -.14, "LY": -.34, "LZ": .2, "FLY": 0, "FLZ": .06, "FRZ": -.06})
		"tor": return Posen.h(Posen.wae["steht"], {"HY": -.02 + a * .012, "BN": -3. + a * 1.5, "GW": -66, "GR": .34, "GH": -.34, "LX": -.3, "LY": -.42, "LZ": .12})
		"schatten": return Posen.h(Posen.sam["ruhe2"], {"HY": -.04 + a * .012, "BN": 6. + a * 2., "KW": sin(t * .7) * 14., "GW": -60, "GR": .26, "GH": -.3, "LX": -.16, "LY": -.3, "LZ": .18})
		"kniet": return Posen.h(Posen.reiher["hocke"], {"HY": -.5 + a * .008, "BN": 16. + a * 1.5, "KN": -8. + a, "GW": -40, "GR": .24, "GH": -.34, "LX": -.14, "LY": -.34, "LZ": .2})
	return Posen.h(Posen.sam["ruhe"], {"HY": -.2 + a * .012, "HN": 20, "BN": 20. + a * 2., "KN": -20, "HW": sin(t * .4) * 5., "KW": sin(t * .5 + 1.) * 12., "ZH": 0, "GW": -28, "GR": .3, "GH": -.3 + a * .01, "LX": -.12, "LY": -.32, "LZ": .28, "FRX": .16, "FRZ": .1, "FLX": -.17, "FLZ": -.12, "FLW": 14})
# Zu Fuss unterwegs: Wegpunkte abgehen, dann in die Richtung schauen, um die es dort geht
var pfad := PackedVector3Array(); var tempo := 1.1; var phase := randf(); var v := 0.; var wartet := false; var partner: Statist; var blick_ := Vector3.INF
func geh_hin(w: PackedVector3Array, blick: Vector3, schnell: float) -> void: pfad = w; blick_ = blick; tempo = schnell; schaut = blick if w.is_empty() else schaut
func _geht(dt: float) -> void:
	var soll := 0.
	if not pfad.is_empty():
		var d := pfad[0] - global_position; d.y = 0.; var l := d.length()
		if l < .12:
			pfad.remove_at(0); if pfad.is_empty(): schaut = blick_
		elif not wartet:
			var a := Ninja.winkel(d); yaw = lerp_angle(yaw, a, 1. - exp(-dt * 5.)); var rest := l; for i in pfad.size() - 1: rest += pfad[i].distance_to(pfad[i + 1])
			soll = tempo * clampf(1.15 - absf(angle_difference(yaw, a)), .15, 1.) * clampf(rest * 1.6, .35, 1.); global_position += d.normalized() * minf(l, v * dt)
	v = lerpf(v, soll, 1. - exp(-dt * 6.)); phase = fposmod(phase + v * dt / (Bewegung.GEH * scale.y), 1.)
func _process(dt: float) -> void:
	_geht(dt); redeT -= dt; var z := (schaut if schaut != Vector3.INF else sp.ninja.global_position) - global_position; z.y = 0.; if z.length() > .3 and (pfad.is_empty() or wartet): yaw = lerp_angle(yaw, Ninja.winkel(z), 1. - exp(-dt * 2.5))
	rotation.y = yaw; var q := _haltung(sp.zeit); var g := smoothstep(.1, .8, v); if g > 0.: q = Bewegung.geh(q, phase, Vector3(0, 0, -1), g)
	folge(_mit(q, dt) if g < .05 else q, dt, 1., Vector3.ZERO, false)
