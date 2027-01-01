class_name Statist extends Koerper
# Wer nur dasteht und redet: The Ink Seller. Atmet, folgt dem Ninja mit dem Blick und sagt ab und zu etwas
var sp: Spiel; var schaut := Vector3.INF; var yaw := PI; var rede := ""; var redeT := 0.; var saat := randf() * 9.
func richte(leib: String, kopf: String, waffe: String) -> void:
	Posen.bereite(); bau(leib, kopf, waffe if waffe != "" else "katana"); schwert.visible = waffe != ""; setze("da", 1.); setze("akzent", Vector3(.93, .6, .34)); setze("glut", Vector3(1., .72, .3)); scale = Vector3.ONE * .96; stelle(_haltung(0.))
func sage(s: String) -> void: rede = s; redeT = 5.5
func _haltung(t: float) -> PackedFloat32Array:
	var a := sin(t * 1.7 + saat); return Posen.h(Posen.sam["ruhe"], {"HY": -.2 + a * .012, "HN": 20, "BN": 20. + a * 2., "KN": -20, "HW": sin(t * .4) * 5., "KW": sin(t * .5 + 1.) * 12., "ZH": 0, "GW": -28, "GR": .3, "GH": -.3 + a * .01, "LX": -.12, "LY": -.32, "LZ": .28, "FRX": .16, "FRZ": .1, "FLX": -.17, "FLZ": -.12, "FLW": 14})
func _process(dt: float) -> void:
	redeT -= dt; var z := (schaut if schaut != Vector3.INF else sp.ninja.global_position) - global_position; z.y = 0.; if z.length() > .3: yaw = lerp_angle(yaw, Ninja.winkel(z), 1. - exp(-dt * 2.5))
	rotation.y = yaw; folge(_haltung(sp.zeit), dt, 1., Vector3.ZERO, false)
