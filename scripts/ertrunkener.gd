class_name Ertrunkener extends Krieger
# Ertrunkener: kommt aus der Pfuetze, taucht unter und steigt unter dem Ninja wieder auf. Golden heisst auch hier: wegspringen
const KETTEN_E := [[["quer", .74], ["quer", .5]], [["hoch", .82]], [["tauch", 1.45]], [["quer", .66], ["hoch", .5], ["tauch", 1.3]], [["stich", 1.1]]]
var weg_ := false; var ziel_ := Vector3.ZERO; var altT_ := -1.
func _gestalt() -> void:
	S_ = Posen.tiefe; satz = {"tauch": Posen.tiefe["tauch"]}; typ = SPEER; wer = 10; punkte = 1; ruhe = ["ruhe", "ruhe1"].pick_random(); lebenMax = (8.5 + sp.lauf.st() * 1.05) * zf(); leben = lebenMax; tempo_ = 3.9; fern = randf_range(2.4, 3.2); blockMax = 3; zaeh = .8
	bau("samurai_ertrunken", "kopf_ertrunken", "katana"); scale = Vector3.ONE * randf_range(1., 1.06); setze("saat", saat); setze("da", 1.); setze("akzent", Vector3(.28, .56, .66)); setze("glut", Vector3(.6, .92, 1.)); luft = -2.; direkt = true
func gerade() -> bool: return schlagart == "stich"
func gefaehrlich() -> bool: return schlagart in ["stich", "feger", "tauch"]
func naehe() -> float: return {"tauch": 8., "stich": 4.6}.get(kette[0][0], 2.95)
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, 1.3 if probe == "tauch" else .8]]; return
	kette = ([["tauch", 1.4]] if global_position.distance_to(sp.ninja.global_position) > 4.6 and randf() < .6 else KETTEN_E.pick_random() as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["quer", .5]]
func lebt() -> bool: return super() and not weg_
func deckt(_von: Vector3) -> bool: return false      # sie wehren sich nicht, sie kommen nur wieder
func _hole_aus(schnell := 1.) -> void: super(schnell); eigen = schlagart == "tauch"; altT_ = -1.; weg_ = false
func _klinge_von() -> Vector3: return griff + klinge * .1
func _klinge_bis() -> Vector3: return griff + klinge * (spitze * 1.3)
func _los() -> void: super(); weg_ = false; luft = 0.; direkt = false
func brich() -> void: super(); weg_ = false; luft = 0.
func _aus_eigen(dt: float, _ab: float, _r: Vector3) -> Vector3:
	var o := global_position; o.y = 0.; dreh_ = 0.; direkt = true; var soll := Vector3.ZERO; var u := clampf((t - .1) / .4, 0., 1.); luft = -2.1 * u * u; weg_ = t > .28
	if altT_ < .12 and t >= .12: sp.fontaene(o, .6)
	if t >= .5:
		if altT_ < .5: ziel_ = sp.ninja.global_position; falle(ziel_, ausT - t, 1.75, ""); faelle.back()["los"] = true
		var f := faelle.back() as Dictionary if not faelle.is_empty() else {}
		if not f.is_empty():
			if t < ausT - .42: var z := sp.halte((f["o"] as Vector3).lerp(sp.ninja.global_position, 1. - exp(-dt * 5.)), .5); z.y = 0.; f["o"] = z; (f["f"] as Node3D).global_position = z + Vector3(0, .1, 0)
			ziel_ = f["o"]
		soll = (ziel_ - o) / maxf(dt, .001)
	altT_ = t; if t > ausT: zustand = SCHLAG; t = 0.; altT_ = -1.; start = p.duplicate(); getan = false; weg_ = false; abgelenkt_ = false; sp.fontaene(o, 1.1); sp.ruettel = maxf(sp.ruettel, .35); _hieb(.7)
	return soll
func _schlag_eigen(_dt: float, ab: float, _r: Vector3) -> Vector3:
	direkt = true; dreh_ = 0.; luft = minf(0., -2.1 + t * 32.) if t < .07 else .55 * sin(clampf((t - .07) / .33, 0., 1.) * PI); if not getan and t > .04: getan = true; if ab < 1.75: _trifft(sp.ninja)
	if t > 1.: _los()
	return Vector3.ZERO
func rest() -> float: return maxf(0., ausT - t + .04) if eigen and zustand == AUS else super()
func reicht(o: Vector3) -> bool: return o.distance_to(ziel_) < 2.2 if eigen and zustand == AUS and t > .5 else super(o)
func _pose_eigen() -> PackedFloat32Array: return Bewegung.misch(start, art["aus"], smoothstep(0., .3, t)) if zustand == AUS else (Posen.ablauf(start, art["keys"], t) if zustand == SCHLAG else p)
func _process(dt: float) -> void:
	if zustand == KOMMT:
		luft = -2. * (1. - smoothstep(.1, .8, t))
		if t < dt * 1.5: sp.fontaene(global_position, .8)
	elif not eigen and luft != 0. and zustand in [NAH, KREIS]: luft = 0.; direkt = false
	super(dt)
