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
	var W: Array = WER[wer]; art = W[6]; richte(W[0], W[1], W[2]); hoehe = 3.6 * float(W[5]); scale = Vector3.ONE * float(W[5]); var a: Vector3 = {"heron": Reiherin.TON, "gate": Waechter.ZIER}.get(wer, W[3]); var g: Vector3 = {"heron": Reiherin.AUGEN_, "gate": Waechter.AUGEN}.get(wer, W[4]); setze("akzent", a); setze("glut", g)
func sage(s: String) -> void: rede = s; redeT = 5.5
func _haltung(t: float) -> PackedFloat32Array:
	var a := sin(t * 1.7 + saat)
	match art:
		"reiher": return Posen.h(Posen.reiher["ruhe"], {"HY": -.03 + a * .01, "BN": 2. + a * 1.5, "KW": sin(t * .5 + 1.) * 10., "GW": -70, "GR": .3, "GH": -.3, "LX": -.14, "LY": -.34, "LZ": .2, "FLY": 0, "FLZ": .06, "FRZ": -.06})
		"tor": return Posen.h(Posen.wae["steht"], {"HY": -.02 + a * .012, "BN": -3. + a * 1.5, "GW": -66, "GR": .34, "GH": -.34, "LX": -.3, "LY": -.42, "LZ": .12})
		"schatten": return Posen.h(Posen.sam["ruhe2"], {"HY": -.04 + a * .012, "BN": 6. + a * 2., "KW": sin(t * .7) * 14., "GW": -60, "GR": .26, "GH": -.3, "LX": -.16, "LY": -.3, "LZ": .18})
		"kniet": return Posen.h(Posen.reiher["hocke"], {"HY": -.5 + a * .008, "BN": 16. + a * 1.5, "KN": -8. + a, "GW": -40, "GR": .24, "GH": -.34, "LX": -.14, "LY": -.34, "LZ": .2})
	return Posen.h(Posen.sam["ruhe"], {"HY": -.2 + a * .012, "HN": 20, "BN": 20. + a * 2., "KN": -20, "HW": sin(t * .4) * 5., "KW": sin(t * .5 + 1.) * 12., "ZH": 0, "GW": -28, "GR": .3, "GH": -.3 + a * .01, "LX": -.12, "LY": -.32, "LZ": .28, "FRX": .16, "FRZ": .1, "FLX": -.17, "FLZ": -.12, "FLW": 14})
func _process(dt: float) -> void:
	redeT -= dt; var z := (schaut if schaut != Vector3.INF else sp.ninja.global_position) - global_position; z.y = 0.; if z.length() > .3: yaw = lerp_angle(yaw, Ninja.winkel(z), 1. - exp(-dt * 2.5))
	rotation.y = yaw; folge(_haltung(sp.zeit), dt, 1., Vector3.ZERO, false)
