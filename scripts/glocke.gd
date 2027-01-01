class_name Glocke extends Reiherin
# The Drowned Bell: der Moench, der die Dorfglocke nicht losliess. Jeder Schlag auf den Boden schickt einen goldenen Ring los, durch den nur der Dash traegt.
# Phase 1: Schwinger und einzelne Ringe. Phase 2, die Glocke ist gesprungen: drei Ringe hintereinander, Untertauchen, Haende aus dem Wasser
const ABLAUF_G := [
	[[["weit", .82], ["rueck", .6]], [["spalt", 1.]], [["laeuten", 1.05]], [["weit", .8], ["spalt", .8]], [["tauch", 1.6]], [["feger", 1.15]], [["flut", 1.]]],
	[[["weit", .7], ["rueck", .5], ["spalt", .72]], [["laeuten", .85]], [["tauch", 1.35], ["weit", .6]], [["flut", .8], ["spalt", .8]], [["kreisel", .9]], [["spalt", .82], ["spalt", .6], ["feger", .95]], [["tauch", 1.3], ["tauch", 1.1]]],
	[[["spalt", .7], ["spalt", .5], ["spalt", .5]], [["laeuten", .75], ["weit", .5], ["rueck", .42]], [["tauch", 1.1], ["spalt", .6]], [["kreisel", .75], ["feger", .8]], [["flut", .7], ["tauch", 1.]]]]
const WEIT_G := {"weit": 4., "rueck": 4., "spalt": 4.4, "laeuten": 9., "tauch": 12., "feger": 3.9, "flut": 12., "kreisel": 5.}
const NASS := Vector3(.1, .75, 1.); const RISS_ := 1.45
func _ketten() -> Array: return ABLAUF_G[abschnitt]
func _weit(k: String) -> float: return WEIT_G.get(k, 4.)
func _gestalt() -> void:
	S_ = Posen.glocke; satz = Posen.glocke; rang = 5; boss = true; helm = false; wer = 13; punkte = 3; punkteMax = 3; titel = "THE DROWNED BELL"; griffweite = .42; dick = .75; spitze = 1.5; tempo_ = 3.9; fern = 4.2; blockMax = 3; sicht = 13.; typ = SPEER; ruhe = "ruhe"; auf = false; halt = 2.2; wende = .7; leben_ = [98., 110., 78.]; ton_ = NASS; musik_ = "glocke"; fest = ["laeuten", "tauch", "flut", "kreisel"]
	lebenMax = _kraft(0); leben = lebenMax
	bau("samurai_glocke", "kopf_glocke", "glockenhammer"); Modell.netz("samurai_glocke+kopf_glocke2", Modell.misch("samurai_glocke", "kopf_glocke2"), true)
	setze("saat", saat); setze("da", 1.); setze("akzent", Vector3(.34, .66, .7)); setze("glut", Vector3(.55, .88, 1.)); scale = Vector3.ONE * 1.45
func _stiebe(o: Vector3, zahl: int, kraft := 1.) -> void: if zahl > 8: sp.fontaene(Vector3(o.x, 0, o.z), kraft)
func gerade() -> bool: return false
func gefaehrlich() -> bool: return schlagart in ["feger", "laeuten", "tauch", "flut", "spalt", "echo", "sog"]
func _klinge_von() -> Vector3: return griff + klinge * .5
func _klinge_bis() -> Vector3: return griff + klinge * 1.75
func _toent(o: Vector3, stark := 1.) -> void: sp.klang.spiel("glocke", o, 1.5 * stark, .8 if abschnitt == 0 else .72); sp.klang.spiel("wumm", o, 1., .8); sp.ruettel = maxf(sp.ruettel, .55 * stark); sp.blut.fleck(o, Vector2(2.6, 2.4), 4 + randi() % 4, randf() * TAU, .5, 0., false)

func auftritt() -> void: global_position = Vector3(0, 0, -4.2); yaw = PI; stelle(S_["steht"]); fx = PackedFloat32Array(); _beginne("auftritt"); luft = -3.4; von = Vector3(0, 0, -4.2); sp.blicke(Vector3(0, 0, -3.6), 3.6, -24., 12.5); sp.ninja.unverwundbar = 4.
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; var hin := o; n.unverwundbar = maxf(n.unverwundbar, .3)
	match szene:
		"auftritt":      # erst nur Ringe auf dem Wasser, dann steigt er heraus
			luft = -3.4 * (1. - smoothstep(.9, 2., t)); for x: float in [.1, .5]: if _bei(x): sp.druckwelle(o, 3.4, NASS, .8, true); sp.klang.spiel("gong", o, -6., .7)
			if _bei(.9): sp.fontaene(o, 1.6); sp.ruettel = .5
			zeigt = t > 1.9; if _bei(1.9): sp.anzeige.boss("THE DROWNED BELL", "Every toll is a name."); sp.anzeige.einbl.zeige(14, false, true); _toent(o); sp.klang.ziel = 1.
			if t > 3.6: luft = 0.; _los(); sp.vor("bell")
			var fr := n.global_position - von + Vector3(-.02, 0, .05); fr.y = 0.; if fr.length() < 4.2: n.global_position = sp.halte(n.global_position + fr.normalized() * minf(4.2 - fr.length(), dt * 9.), .4)
		"maske":      # die Glocke springt
			hin = von + ziel * 1.8 * (1. - exp(-t * 4.)); luft = 0.; if _bei(.4): sp.blicke(Vector3(o.x, 0, o.z + .3), 2.2, -26., 11.)
			if _bei(1.2):
				var k := global_transform * D[KOPF].origin; wer = 14; tausche("samurai_glocke", "kopf_glocke2", "glockenhammer")
				sp.funke(k + Vector3(0, .3, 0), 4., NASS); sp.klang.spiel("bruch", k, 4., .7); _toent(o, 1.4); sp.stopp = .12; sp.umkehr = .08; sp.umkehrTon = Vector3(.6, .9, 1.); sp.anzeige.einbl.zeige(15, false, true)
			if _bei(1.5): sp.daemmerung()
			if t > 1.4: yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.))
			if t > 2.8: _los(); warte = .5
	altT = t; return (hin - o) / maxf(dt, .001)
func _gegenschlag() -> void: kettenI = 0; kette = [["stiel", .55]]
func _hole_aus(schnell := 1.) -> void: super(schnell); if not eigen: art = (satz[schlagart] as Dictionary)
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	var o := global_position; o.y = 0.; var soll := Vector3.ZERO; dreh_ = 5. if t < ausT * .8 else 0.
	match schlagart:
		"kreisel": if ab > 2.6: soll = r * 1.6
		"tauch":
			direkt = true; dreh_ = 0.; var u := clampf((t - .15) / .45, 0., 1.); luft = -3.6 * u * u; if _bei(.2): sp.fontaene(o, 1.3)
			fort_ = t > .4; if fort_: siegelT = maxf(siegelT, .3)
			if t >= .6:
				if altT < .6: falle(sp.ninja.global_position, ausT - t, 2.6, ""); faelle.back()["los"] = true
				var f := faelle.back() as Dictionary if not faelle.is_empty() else {}
				if not f.is_empty():
					if t < ausT - .4: var z := sp.halte((f["o"] as Vector3).lerp(sp.ninja.global_position, 1. - exp(-dt * 5.)), .7); z.y = 0.; f["o"] = z; (f["f"] as Node3D).global_position = z + Vector3(0, .1, 0)
					ziel = f["o"]
				soll = (ziel - o) / maxf(dt, .001)
	altT = t; if t > ausT: _schlaegt(ab)
	return soll
func _schlaegt(ab: float) -> void:
	zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; treff = 0; direkt = false; fort_ = false; ausfall = 0.; var o := global_position; o.y = 0.
	if schlagart == "tauch": sp.welt.rund(o, 2.6, 3); sp.fontaene(o, 1.9); sp.klang.spiel("wumm", o, 2., .7); sp.ruettel = .8; if ab < 2.75: _trifft(sp.ninja)
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	var o := global_position; o.y = 0.; var n := sp.ninja; dreh_ = 0.; var soll := Vector3.ZERO; var ende: float = art["ende"]; var weiter_ := .4
	match schlagart:
		"laeuten":
			var za := 2 + abschnitt
			for i in za: if _bei(.07 + .62 * i): var h := o + Ninja.richt(yaw) * 1.7; _toent(h); sp.ring(h, 6.6 + .8 * abschnitt, 13.); if n.global_position.distance_to(h) < 1.3: _trifft(n)
			dreh_ = 3. if fmod(t, .62) > .2 and t < 1.2 else 0.; getan = t > .07 + .62 * (za - 1); if getan and t < 1.9 and za < 3 and t > .69 + .4: t = maxf(t, 1.9)
			weiter_ = 9.
		"tauch":
			direkt = true; luft = minf(0., -3.6 + t * 50.) if t < .07 else 1.1 * sin(clampf((t - .07) / .27, 0., 1.) * PI); if _bei(.35): getan = true; _toent(o); sp.ring(o, 6.4, 12.)
			if t > .4: direkt = false; luft = 0.
			weiter_ = 1.
		"flut":      # Haende greifen aus dem Wasser: Kreise unter und um den Ninja
			var za := 4 + 3 * abschnitt; for i in za: if _bei(.1 + .17 * i): var w := randf() * TAU; falle(n.global_position + (n.v * .4 if i % 2 == 0 else Vector3(cos(w), 0, sin(w)) * randf_range(1.5, 3.)), .95, 1.3, "")
			getan = t > .1 + .17 * za; weiter_ = 1.5
		"kreisel":
			var T: Array = art["mehr"]; if t < .95: soll = r * (float(art["zieht"]) if ab > 1.8 else .5); dreh_ = 5.
			if treff < T.size() and t > float(T[treff]) - .08 and altT <= float(T[treff]) - .08: _hieb(.9); sp.klang.spiel("wirbel", o, -3., .8)
			if treff < T.size() and t > float(T[treff]): treff += 1; angriffe += 1; sp.welt.faecher(o, yaw, -90., 90., float(art["radius"]) * .9, 3); if ab < float(art["radius"]) + .25: _trifft(n)
			getan = treff >= T.size(); weiter_ = 1.2
	altT = t; if zustand != SCHLAG: return Vector3.ZERO
	if getan and kettenI + 1 < kette.size() and t > weiter_: kettenI += 1; direkt = false; luft = 0.; _hole_aus()
	elif t > ende: _los()
	return soll
func _pose_eigen() -> PackedFloat32Array:
	var W := Posen.glocke
	if zustand == SCHLAG: return Posen.ablauf(start, art["keys"], t)
	if zustand == AUS: return Bewegung.misch(start, art["aus"], 1. - (1. - clampf(t / (ausT * .6), 0., 1.)) ** 3)
	if szene == "auftritt": return W["steht"] if t < 2.8 else Bewegung.misch(W["steht"], W["ruhe"], smoothstep(2.8, 3.3, t))
	return Bewegung.misch(start, W["knie"], smoothstep(0., .35, t)) if t < 1.2 else Bewegung.misch(W["knie"], W["stampf"], smoothstep(1.2, 1.4, t)) if t < 2.2 else Bewegung.misch(W["stampf"], W["ruhe"], smoothstep(2.2, 2.7, t))
# Der goldene Schlag von oben schickt ebenfalls einen Ring los
var _spalt := false
func _process(dt: float) -> void:
	super(dt); if zustand == AUS: _spalt = false
	if zustand == SCHLAG and schlagart == "spalt" and getan and not _spalt: _spalt = true; var h := global_position + Ninja.richt(yaw) * 2.; h.y = 0.; _toent(h); sp.ring(h, 6.2 + abschnitt, 10.)
func rest() -> float:
	var w := sp.ring_rest(); if w < .5: return w
	if eigen and zustand == AUS and schlagart == "tauch": return maxf(0., ausT - t)
	if eigen and schlagart in ["laeuten", "flut"]: var f := 9.; for x in faelle: if x["t"] < x["d"] and sp.ninja.global_position.distance_to(x["o"]) < float(x["g"]) + .3: f = minf(f, float(x["d"]) - float(x["t"]))
	if eigen and schlagart in ["laeuten", "flut", "tauch"]: return 9.
	if eigen and schlagart == "kreisel": var T: Array = art["mehr"]; return ausT - t + float(T[0]) if zustand == AUS else (float(T[treff]) - t if treff < T.size() else 9.)
	return (ausT - t + float(art["treffer"]) if zustand == AUS else (float(art["treffer"]) - t if zustand == SCHLAG and not getan else 9.))
func reicht(o: Vector3) -> bool: return true if sp.ring_rest() < .5 else super(o)
