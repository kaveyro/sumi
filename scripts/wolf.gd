class_name Wolf extends Krieger
# Wolfskrieger: jagt im Rudel. Springt einer, setzt der naechste sofort nach. Faellt einer, heulen die anderen auf und werden schneller
const KETTEN_W := [[["satz", .62]], [["quer", .42], ["quer", .28]], [["satz", .56], ["quer", .36]], [["quer", .44], ["quer", .28], ["quer", .28]], [["satz", .6], ["satz", .46]]]
var ziel_ := Vector3.ZERO; var von_ := Vector3.ZERO
func _gestalt() -> void:
	S_ = Posen.wolf; satz = {"satz": Posen.wolf["satz"]}; typ = SPEER; wer = 17; punkte = 1; helm = false; spitze = .34; ruhe = "ruhe"; lebenMax = (5.6 + sp.lauf.st() * .62) * zf(); leben = lebenMax; tempo_ = 6.; fern = randf_range(3.2, 4.2); blockMax = 9; zaeh = .9; sicht = 8.
	bau("samurai_wolf", "kopf_wolf", "kralle"); scale = Vector3.ONE * randf_range(.95, 1.02); setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(.5, .56, .66)); setze("glut", Vector3(1., .75, .2))
func gerade() -> bool: return false
func gefaehrlich() -> bool: return false
func deckt(_von: Vector3) -> bool: return false      # Woelfe decken sich nicht
func naehe() -> float: return 5.4 if kette[0][0] == "satz" else 2.5
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .6]]; return
	kette = (KETTEN_W[0] if global_position.distance_to(sp.ninja.global_position) > 3.6 and randf() < .6 else KETTEN_W.pick_random() as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["quer", .4]]
func _klinge_von() -> Vector3: return griff
func _klinge_bis() -> Vector3: return griff + klinge * .6
func _hole_aus(schnell := 1.) -> void:
	super(schnell); eigen = schlagart == "satz"; if eigen: sp.klang.spiel("laut_atem", global_position, -4., 1.5)
func _rudel() -> Array[Wolf]:
	var r: Array[Wolf] = []; for g in sp.gegner: if is_instance_valid(g) and g is Wolf and g != self and g.lebt(): r.append(g)
	return r
func _los() -> void:
	super(); warte = randf_range(.9, 1.6); for w in _rudel(): if w.zustand in [NAH, KREIS] and not w.marke: w.warte = minf(w.warte, .05); sp.angriffT = minf(sp.angriffT, .12); break
func _aus_eigen(_dt: float, _ab: float, r: Vector3) -> Vector3:
	dreh_ = 9. if t < ausT * .85 else 0.
	if t > ausT:
		zustand = SCHLAG; t = 0.; start = p.duplicate(); getan = false; abgelenkt_ = false; von_ = global_position; von_.y = 0.; var n := sp.ninja; var z := n.global_position - von_; z.y = 0.; ziel_ = sp.halte(von_ + Ninja.richt(yaw) * clampf(z.length() + .3, 1.5, 6.2), .4); sp.klang.spiel("sprung", von_, -2., 1.2); sp.blut.schnee(von_ + Vector3(0, .1, 0), -r, 1.2, .4)
	return -r * .7 if zustand == AUS else Vector3.ZERO
func _schlag_eigen(dt: float, ab: float, _r: Vector3) -> Vector3:
	dreh_ = 0.; const F := .3; var o := global_position; o.y = 0.
	if t < F: var u := t / F; direkt = true; luft = 4.4 * u * (1. - u); if u > .72 and not getan: getan = true; _hieb(.5); sp.klang.spiel("hieb1", o, -6., 1.3); if ab < 1.9: _trifft(sp.ninja)
	if zustand != SCHLAG: return Vector3.ZERO
	if t < F: return (von_.lerp(ziel_, t / F) - o) / maxf(dt, .001)
	if direkt: direkt = false; luft = 0.; sp.blut.schnee(global_position + Vector3(0, .1, 0), Vector3.ZERO, 1.5, .4)
	if t > .42 and abgelenkt_ and kettenI + 1 >= kette.size(): zustand = PRALL; t = 0.; start = p.duplicate(); mische = 0.; return Vector3.ZERO
	if t > .46 and kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
	elif t > .85: _los()
	return Vector3.ZERO
func rest() -> float: return (ausT - t + .22 if zustand == AUS else (.22 - t if zustand == SCHLAG and not getan else 9.)) if eigen else super()
func reicht(o: Vector3) -> bool: return o.distance_to(global_position) < 6.4 if eigen else super(o)
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void: _heule(); super(ebene, hoehe, d, wucht, wart)
func vollstreckt(f: Dictionary) -> void: _heule(); super(f)
func _heule() -> void:
	var R := _rudel(); if R.is_empty(): return
	sp.klang.spiel("laut_tief", R[0].global_position, 1., 1.9); for w in R: w.hetze = 5.; w.warte = minf(w.warte, .5); sp.druckwelle(w.global_position + Vector3(0, 1., 0), 1.3, Vector3(1., .7, .2), .4)
