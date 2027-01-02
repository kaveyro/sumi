class_name Traeger extends Krieger
# Lawinentraeger: langsam und schwer. Sein Schlegel schickt eine Lawine durch den Hof, der man nur ausweichen kann. Steht auch fuer das Duell auf halbem Weg (meister)
const KETTEN_T := [[["spalt", .98]], [["weit", .82], ["rueck", .6]], [["lawine", 1.25]], [["stampf", 1.1]], [["weit", .8], ["spalt", .78]]]
const KETTEN_M := [[["lawine", 1.1], ["spalt", .8]], [["weit", .74], ["rueck", .5], ["weit", .5]], [["stampf", .95], ["lawine", .9]], [["spalt", .86], ["stampf", .8]], [["kreisel", .95]]]
const KETTEN_W := [[["lawine", .95], ["lawine", .7]], [["stampf", .8], ["stampf", .6], ["spalt", .62]], [["weit", .62], ["rueck", .42], ["weit", .42], ["lawine", .8]], [["kreisel", .8], ["stampf", .74]]]
var meister := false; var altT := -1.; var bahnD := Vector3.FORWARD; var treff := 0
func _gestalt() -> void:
	S_ = Posen.glocke; satz = Posen.glocke.merged({"lawine": Posen.glocke["spalt"], "stampf": Posen.glocke["flut"]}, true); typ = SPEER; wer = 18; punkte = 2 if meister else 1; punkteMax = punkte; helm = meister; auf = false; griffweite = .42; spitze = 1.4; dick = .6; tempo_ = 3.5; fern = 3.6; blockMax = 3; zaeh = .25; wende = .6; halt = 2.1; sicht = 10.; ruhe = "ruhe"; titel = "THE LANDSLIDE"
	rang = 1 if meister else 0; lebenMax = (36. if meister else 13. + sp.lauf.st() * 1.15) * zf(); leben = lebenMax
	bau("samurai_traeger", "kopf_traeger", "hammer"); scale = Vector3.ONE * (1.36 if meister else 1.18); setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(.4, .62, .78)); setze("glut", Vector3(.45, .85, 1.))
func gerade() -> bool: return schlagart == "lawine"
func gefaehrlich() -> bool: return schlagart in ["lawine", "stampf"]
func naehe() -> float: return {"lawine": 9., "stampf": 5., "kreisel": 4.}.get(kette[0][0], 3.9)
func _klinge_von() -> Vector3: return griff + klinge * .5
func _klinge_bis() -> Vector3: return griff + klinge * 1.6
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, 1.]]; return
	var K: Array = (KETTEN_W if wut else KETTEN_M) if meister else KETTEN_T; kette = ([["lawine", 1.15]] if global_position.distance_to(sp.ninja.global_position) > 5. else K.pick_random() as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["stiel", .55]]
func _hole_aus(schnell := 1.) -> void: super(schnell); eigen = schlagart in ["lawine", "stampf", "kreisel"]; altT = -1.; treff = 0
func _bei(x: float) -> bool: return t >= x and altT < x
func _aus_eigen(_dt: float, ab: float, r: Vector3) -> Vector3:
	dreh_ = 6. if t < ausT * .78 else 0.; if t > ausT: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); getan = false; abgelenkt_ = false; bahnD = Ninja.richt(yaw)
	return r * 1.3 if schlagart == "kreisel" and ab > 2.6 else Vector3.ZERO
func _schlag_eigen(_dt: float, ab: float, r: Vector3) -> Vector3:
	var o := global_position; o.y = 0.; dreh_ = 0.; var soll := Vector3.ZERO
	match schlagart:
		"lawine":      # der Schnee bricht in einer Linie nach vorn auf, immer weiter weg
			if _bei(.09):
				sp.klang.spiel("wumm", o, 2., .6); sp.ruettel = maxf(sp.ruettel, .6); getan = true; if ab < 2.8 and bahnD.dot(r) > .5: _trifft(sp.ninja)
				var za := 3 if meister else 1
				for k in za:
					var d := bahnD.rotated(Vector3.UP, deg_to_rad((k - (za - 1) * .5) * 34.)); for i in 5: var z := o + d * (2.9 + 1.7 * i); if z.length() < Spiel.RAND: falle(z, .34 + .15 * i, 1.15 + .07 * i, "")
		"stampf": if _bei(.09): getan = true; sp.klang.spiel("wumm", o, 2., .7); sp.ruettel = maxf(sp.ruettel, .7); sp.ring(o, 6.2, 11. if meister else 8.)
		"kreisel":
			if t < .9: soll = r * 3.2 if ab > 1.6 else Vector3.ZERO
			for x: float in [.16, .46, .76]: if _bei(x): treff += 1; sp.klang.spiel("wirbel", o, -4., .7); _hieb(.9); sp.welt.rund(o, 2.6, 2); if ab < float(art["radius"]) + .3: _trifft(sp.ninja)
			getan = treff >= 3
	altT = t; if zustand != SCHLAG: return Vector3.ZERO
	if getan and t > .55 and kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
	elif t > (1.25 if schlagart != "kreisel" else 1.6): _los()
	return soll
func _pose_eigen() -> PackedFloat32Array:
	if zustand == SCHLAG: return Posen.ablauf(start, art["keys"], t)
	return super()
func rest() -> float:
	if eigen:
		var w := 9.; var n := sp.ninja.global_position; for x in faelle: if x["t"] < x["d"] and n.distance_to(x["o"]) < float(x["g"]) + .3: w = minf(w, float(x["d"]) - float(x["t"]))
		if schlagart == "kreisel": return ausT - t + .16 if zustand == AUS else ([.16, .46, .76][treff] - t if treff < 3 else w)
		if schlagart == "stampf": return minf(w, ausT - t + .2 if zustand == AUS else 9.)
		return minf(w, ausT - t + .09 if zustand == AUS else 9.)
	return super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart in ["lawine", "stampf"] else super(o)
# Er steht wie ein Fels: nur ein gebrochener Stand unterbricht ihn
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void: super(schaden, richtung, hiebdir, ebene, hoehe, wucht * .45)
