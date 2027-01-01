class_name Dieb extends Samurai
# Der Dieb mit deiner Boerse: greift nicht an, rennt weg, muss alle paar Sekunden Luft holen und faltet sich am Ende davon
const ZEIT := 20.; var flucht := ZEIT; var atem := 3.6; var beute := 30
func _gestalt() -> void:
	wer = 2; helm = false; rang = 0; lebenMax = 11. + sp.lauf.st() * .8; leben = lebenMax; tempo_ = 5.7; ruhe = "ruhe2"; bau("samurai_ertrunken", "kopf_tengu", "kunai"); setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(1., .5, .06)); setze("glut", Vector3(1., .6, .1)); scale = Vector3.ONE * .94; beute = mini(30, sp.lauf.mon); sp.lauf.mon -= beute
func rest_() -> float: return flucht
func deckt(_von: Vector3) -> bool: return false
func _lenke(_soll: Vector3, ab: float, r: Vector3) -> Vector3:
	marke = false; warte = 9.; if atem < 0.: return Vector3.ZERO
	var o := global_position; var weg_ := -r * clampf(6.5 - ab, .2, 4.); weg_ += r.cross(Vector3.UP) * seit * 1.6; var rand := o.length(); if rand > 6.5: weg_ += -o.normalized() * (rand - 6.5) * 2.2; var tang := o.cross(Vector3.UP).normalized(); weg_ += tang * signf(tang.dot(weg_) + .001) * 2.5
	return weg_.normalized() * tempo_
func _process(dt: float) -> void:
	super(dt); if not lebt() or zustand == KOMMT: return
	flucht -= dt; atem -= dt; if atem < -1.: atem = randf_range(3., 4.2); sp.klang.spiel("sprung", global_position, -6., 1.2)
	var n := sp.ninja.global_position - global_position; n.y = 0.; if atem >= 0. and zustand == NAH and v.length() > 1.: yaw = lerp_angle(yaw, Ninja.winkel(v), 1. - exp(-dt * 14.)); rotation.y = yaw
	if flucht <= 0. and zustand in [NAH, WEH]:
		var o := global_position; todgeweiht = true; sp.blut.stoss(o + Vector3(0, 1., 0), Vector3.ZERO, 3., false, .7); sp.klang.spiel("sprung", o, 0., .7); sp.gegner.erase(self); if sp.lauf.auftrag != null: sp.lauf.auftrag.verpasst()
		if sp.gegner.is_empty() and sp.zuSpawnen == 0: sp._welle_ende()
		queue_free()
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void: sp.lauf.mon += beute; beute = 0; super(ebene, hoehe, d, wucht, wart)
func vollstreckt(f: Dictionary) -> void: sp.lauf.mon += beute; beute = 0; super(f)
