class_name Taenzerin extends Krieger
# Faechertaenzerin: schnelle Hiebe, geworfene Faecher (parierbar, kommen zurueck) und ein Tanz aus drei Drehungen. Als meister steht sie im Duell: The Understudy
const KETTEN_T := [[["quer", .52], ["quer", .36]], [["wurf", .8]], [["tanz", .85]], [["quer", .5], ["wurf", .56]]]
const KETTEN_M := [[["quer", .46], ["quer", .32], ["tanz", .6]], [["wurf", .7], ["wurf", .44]], [["tanz", .74], ["wurf", .5]], [["zug", .78], ["quer", .42]], [["feger", .95]], [["wurf", .66], ["zug", .6]]]
const KETTEN_W := [[["wurf", .58], ["wurf", .36], ["wurf", .36]], [["tanz", .6], ["tanz", .46]], [["zug", .64], ["zug", .4], ["quer", .36]], [["quer", .4], ["quer", .28], ["feger", .8]], [["wurf", .56], ["zug", .44], ["tanz", .5]]]
var meister := false; var wirft := "faecher"; var altT := -1.; var treff := 0; var von := Vector3.ZERO; var ziel := Vector3.ZERO; var L := 4.
func _gestalt() -> void:
	S_ = Posen.sam; satz = {"wurf": Posen.reiher["federn"], "tanz": (Posen.reiher["tanz"] as Dictionary).merged({"radius": 2.1}, true), "zug": Posen.reiher["zug"]}; typ = SPEER; wer = 21; helm = meister; auf = true; rang = 1 if meister else 0; spitze = .5; griffweite = -.1; tempo_ = 5.6; fern = randf_range(3.6, 4.8); sicht = 10.; blockMax = 2; ruhe = "ruhe2"; titel = "THE UNDERSTUDY"; punkte = 2 if meister else 1; punkteMax = punkte
	lebenMax = (33. if meister else 7.5 + sp.lauf.st() * .85) * zf(); leben = lebenMax; bau("samurai_taenzerin", "kopf_taenzerin", "faecher"); scale = Vector3.ONE * (1.14 if meister else .99); setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(.95, .24, .2)); setze("glut", Vector3(1., .4, .3))
func gerade() -> bool: return schlagart in ["wurf", "zug"]
func gefaehrlich() -> bool: return schlagart == "feger"
func naehe() -> float: return {"wurf": 8., "tanz": 4.2, "zug": 7.}.get(kette[0][0], 2.9)
func _klinge_von() -> Vector3: return griff + klinge * .1
func _klinge_bis() -> Vector3: return griff + klinge * .7
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .85]]; return
	kette = (((KETTEN_W if wut else KETTEN_M) if meister else KETTEN_T).pick_random() as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["tanz", .5]]
func _hole_aus(schnell := 1.) -> void:
	if kette.is_empty(): _waehle_kette()
	super(schnell); eigen = schlagart in ["wurf", "tanz", "zug"]; altT = -1.; treff = 0; start[Posen.DR] = 0.
func _bei(x: float) -> bool: return t >= x and altT < x
func _aus_eigen(_dt: float, ab: float, r: Vector3) -> Vector3:
	dreh_ = 8. if t < ausT * .8 else 0.; altT = t
	if t > ausT:
		zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); getan = false; abgelenkt_ = false; treff = 0; var o := global_position; o.y = 0.; var d := Ninja.richt(yaw)
		if schlagart == "wurf":
			var za := 5 if meister else 3; for i in za: schiesse(o + Vector3(0, 1.15, 0) + d * .6, d.rotated(Vector3.UP, deg_to_rad((i - (za - 1) * .5) * 17.)), 10.5, wirft)
			getan = true; sp.klang.spiel("wirbel", o, -3., 1.5)
		elif schlagart == "zug":
			von = o; L = clampf(ab + 2., 3., 7.); ziel = sp.halte(o + d * L, .5); L = maxf(.5, ziel.distance_to(o)); direkt = true
			var h := Hieb.neu(sp, self, Basis(Vector3.UP, yaw), 1.2, 0, 0, 1, .5, .45, L + 1.); h.wer = null; h.global_position = o + Vector3(0, 1.2, 0) - d * .6; sp.klang.spiel("iai", o, -3., 1.3)
	return r * 2. if schlagart == "tanz" and ab > 2.4 else Vector3.ZERO
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	var o := global_position; o.y = 0.; dreh_ = 0.; var soll := Vector3.ZERO; var n := sp.ninja; var weiter_ := .4; var ende := .8
	match schlagart:
		"tanz":
			var T: Array = art["mehr"]; weiter_ = .98; ende = 1.5; dreh_ = 5. if t < .8 else 0.; if t < .8: soll = r * (4.6 if ab > 1.4 else .4)
			if treff < T.size() and t > float(T[treff]) - .07 and altT <= float(T[treff]) - .07: _hieb(.7); sp.klang.spiel("wirbel", o, -6., 1.35)
			if treff < T.size() and t > float(T[treff]): treff += 1; angriffe += 1; sp.welt.faecher(o, yaw, -90., 90., 2., 2); if ab < 2.35: _trifft(n)
			getan = treff >= T.size()
		"zug":
			if t < .17:
				var u := clampf(t / .16, 0., 1.); u = 1. - (1. - u) ** 2; soll = (von.lerp(ziel, u) - o) / maxf(dt, .001); var d := (ziel - von) / L; var z := n.global_position - von; z.y = 0.; var pr := z.dot(d)
				if not getan and u * L >= pr - .9: getan = true; if pr > -.4 and pr < L + .9 and (z - d * pr).length() < 1.: _trifft(n)
			else: direkt = false; getan = true
	altT = t; if zustand != SCHLAG: return Vector3.ZERO
	if getan and t > weiter_ and kettenI + 1 < kette.size(): kettenI += 1; direkt = false; _hole_aus()
	elif getan and abgelenkt_ and t > .3 and kettenI + 1 >= kette.size(): zustand = PRALL; t = 0.; start = p.duplicate(); start[Posen.DR] = 0.; mische = 0.; direkt = false
	elif t > ende: _los()
	return soll
func _pose_eigen() -> PackedFloat32Array: return Posen.ablauf(start, art["keys"], t) if zustand == SCHLAG else super()
func rest() -> float:
	if not eigen: return super()
	var ab := global_position.distance_to(sp.ninja.global_position)
	match schlagart:
		"tanz": var T: Array = art["mehr"]; return ausT - t + float(T[0]) if zustand == AUS else (float(T[treff]) - t if treff < T.size() else 9.)
		"zug": return ausT - t + .1 * clampf(ab / 5., .2, 1.) if zustand == AUS else 9.
	return minf(super(), ausT - t + ab / 10.5) if zustand == AUS else super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart in ["wurf", "zug"] else super(o)
# Der Faecher dreht sich flach durch die Luft
func _lege(x: Dictionary) -> void: super(x); dreh_faecher(x)
static func dreh_faecher(x: Dictionary) -> void: if x["art"] in ["faecher", "brandseite"]: (x["m"] as Node3D).global_transform = Transform3D((Basis(Vector3.UP, float(x["t"]) * 24.) * Basis(Vector3.BACK, PI / 2.)).scaled_local(Vector3.ONE * .95), x["o"])
