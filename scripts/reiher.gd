class_name Reiherin extends Krieger
# The Heron, Boss zur Laufmitte. Zwei Phasen, jede endet mit einem Finisher:
# 1 sie steht still und schlaegt aus der Ruhe zu: Zuege quer ueber den Hof, Wurffedern, Sturz aus der Hoehe. 2 die Maske ist zerbrochen: laengere Zuege, Federregen
const TON := Vector3(.72, .5, 1.); const AUGEN_ := Vector3(.85, .5, 1.); const MASS := 1.22; const FEST := ["zug", "federn", "sturz", "tanz", "sturm"]
const ABLAUF := [
	[[["quer", .6], ["quer", .42], ["hoch", .62]], [["zug", .98]], [["federn", .85]], [["zug", .92], ["zug", .6]], [["sturz", 1.35]], [["tanz", .85]], [["feger", 1.1]], [["hoch", .64], ["zug", .74]]],
	[[["zug", .8], ["zug", .46], ["zug", .46]], [["federn", .64], ["federn", .5], ["zug", .64]], [["sturm", .9]], [["sturz", 1.2], ["tanz", .66]], [["quer", .48], ["quer", .34], ["quer", .34], ["feger", 1.]], [["tanz", .72], ["zug", .62]], [["stich", 1.], ["quer", .52]]]]
const NAH__ := {"quer": 3.3, "hoch": 3.2, "zug": 7.4, "federn": 9., "sturz": 10., "tanz": 4.4, "feger": 3.2, "sturm": 11., "stich": 4.9}
var leben_ := [70., 80.]; var fest := FEST; var ton_ := TON; var flug := "feder"; var fallart := "feder"; var musik_ := "reiher"
func _ketten() -> Array: return ABLAUF[abschnitt]
func _weit(k: String) -> float: return NAH__.get(k, 3.3)
func _kraft(i: int) -> float: return leben_[i] * (1.04 if punkteMax < 3 or rang == 11 else .96) * zf()
var abschnitt := 0; var letzte := -1; var szene := ""; var von := Vector3.ZERO; var ziel := Vector3.ZERO; var altT := -1.; var L := 5.; var fort_ := false; var treff := 0; var flaum: Array[Dictionary] = []

func _gestalt() -> void:
	S_ = Posen.reiher; satz = Posen.reiher.duplicate(); for k: String in ["hoch", "quer", "stich", "feger"]: satz.erase(k)      # diese vier kommen aus den Aufnahmen
	rang = 2; boss = true; helm = false; wer = 8; punkte = 2; punkteMax = 2; titel = "THE HERON"; griffweite = -.17; dick = .5; spitze = 1.15; tempo_ = 5.2; fern = 4.; blockMax = 2; sicht = 11.; typ = SPEER; ruhe = "ruhe"
	lebenMax = _kraft(0); leben = lebenMax; bau("samurai_reiher", "kopf_reiher", "nodachi"); setze("saat", saat); setze("da", 0.); setze("akzent", TON); setze("glut", AUGEN_); scale = Vector3.ONE * MASS; Modell.netz("samurai_reiher+kopf_reiher2", Modell.misch("samurai_reiher", "kopf_reiher2"), true)
func _klinge_von() -> Vector3: return griff + klinge * .15
func _klinge_bis() -> Vector3: return griff + klinge * 1.5
func naehe() -> float: return _w(kette[0][0])
func _w(k: String) -> float: return fass.weit(k) if fass != null and fass.macht(k) else _weit(k)
func lebt() -> bool: return super() and not fort_

# ---- Federn, die beim Landen und Verschwinden aufstieben
func _stiebe(o: Vector3, zahl: int, kraft := 1.) -> void:
	for i in zahl:
		var m := MeshInstance3D.new(); m.mesh = Modell.netz("feder", Modell.lade("feder")); m.material_override = material(); m.top_level = true; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.set_instance_shader_parameter("akzent", TON); var w := randf() * TAU
		flaum.append({"m": m, "o": o + Vector3(cos(w), 0, sin(w)) * .2, "v": Vector3(cos(w), randf_range(.3, 1.4), sin(w)) * randf_range(2., 5.) * kraft, "t": 0., "d": randf_range(1.1, 2.), "w": randf() * TAU, "g": randf_range(.35, .75)})
	sp.blut.stoss(o, Vector3.ZERO, 2.4 * kraft, false, .5)
func _wehen(dt: float) -> void:
	for i in range(flaum.size() - 1, -1, -1):
		var x := flaum[i]; x["t"] += dt; x["v"] = (x["v"] as Vector3) * exp(-dt * 2.4) + Vector3(0, -2.2 * dt, 0); x["o"] += (x["v"] as Vector3) * dt; x["o"].y = maxf(x["o"].y, .06); x["w"] += dt * 2.6; var u: float = x["t"] / x["d"]
		if u >= 1.: (x["m"] as Node).queue_free(); flaum.remove_at(i); continue
		(x["m"] as Node3D).global_transform = Transform3D(Basis(Vector3.UP, x["w"]) * Basis(Vector3.RIGHT, .9 * sin(float(x["w"]) * 1.7) + 1.2) * Basis().scaled(Vector3.ONE * float(x["g"]) * (1. - u * u)), x["o"])

# ---- Szenen
func _bei(x: float) -> bool: return t >= x and altT < x
func _beginne(n: String) -> void: szene = n; zustand = EIGEN; t = 0.; altT = -1.; marke = false; kette = []; start = p.duplicate(); start[Posen.DR] = 0.; von = global_position; von.y = 0.; siegel = 0; innen = 0.; direkt = false; luft = 0.; fort_ = false; eigen = false; bann = 0.; _raeume()
func auftritt() -> void: global_position = Vector3(0, 0, -4.6); yaw = PI; stelle(S_["taucht"]); fx = PackedFloat32Array(); _beginne("auftritt"); von = Vector3(0, 0, -4.6); sp.ninja.unverwundbar = 3.; if get_script() == Reiherin: sp.auftritt("heron", self)
func steht_auf(d: Vector3) -> void:
	punkte -= 1; abschnitt += 1; lebenMax = _kraft(abschnitt); leben = lebenMax; amEnde = false; serie = 0; blockN = 0; letzte = -1; bl = .2; setze("blut", bl); schlagart = "hoch"; _beginne("maske"); ziel = d; zornig = abschnitt > 1 and rang not in [11, 13, 15, 17]
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; var hin := o; n.unverwundbar = maxf(n.unverwundbar, .3)
	match szene:
		"auftritt":
			setze("da", clampf((t - .35) / .12, 0., 1.)); luft = maxf(0., 4.4 * (1. - (t - .35) / .22)) if t < .57 else 0.; zeigt = t > 1.3
			if _bei(.36): _stiebe(o + Vector3(0, 4., 0), 10, .5)
			if _bei(.57): sp.klang.spiel("wumm", o, 0., .9); sp.druckwelle(o, 2.6, TON, .6, true); sp.ruettel = .7; _stiebe(o + Vector3(0, .5, 0), 26, 1.2)
			if _bei(1.1): sp.anzeige.boss("THE HERON", "She only strikes what moves."); sp.anzeige.einbl.zeige(9, false, true); sp.klang.spiel("gong", o, 0., .9); sp.klang.ziel = 1.
			if t > 3.: _los(); sp.vor("heron")
		"maske":
			hin = von + ziel * 2.2 * (1. - exp(-t * 4.))
			if _bei(.5): sp.blicke(Vector3(o.x, 0, o.z + .3), 1.9, -24., 9.5)
			if _bei(1.2):
				var k := global_transform * D[KOPF].origin; wer = 9; tausche("samurai_reiher", "kopf_reiher2", "nodachi"); sp.funke(k + Vector3(0, .2, 0), 3.4, TON); sp.klang.spiel("bruch", k, 3., 1.2); sp.klang.spiel("spalt", k, 0., 1.3); sp.stopp = .1; sp.umkehr = .07; sp.umkehrTon = Vector3(.86, .74, 1.); sp.anzeige.einbl.zeige(10, false, true); _stiebe(k, 34, 1.5)
			if _bei(1.5): sp.daemmerung()
			if t > 1.3: yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.))
			if _bei(1.9): sp.druckwelle(o, 4.2, TON, .6, true); sp.klang.spiel("welle", o, 2., 1.2)
			if t > 2.7: _los(); warte = .4
	if szene == "auftritt" and n.zustand != Ninja.SZENE: var fr := n.global_position - von + Vector3(-.02, 0, .05); fr.y = 0.; var fl := fr.length(); if fl < 4.: n.global_position = sp.halte(n.global_position + Vector3(fr.x, 0, maxf(fr.z, fl * .6)).normalized() * minf(4. - fl, dt * 9.), .4)
	altT = t; return (hin - o) / maxf(dt, .001)
func _los() -> void: super(); fort_ = false; setze("da", 1.); warte = maxf(.15, randf_range(.46, .98) - .145 * abschnitt); altT = -1.

# ---- Angriffe
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .9]]; return
	var K := _ketten(); if fass != null: K = K + fass.ketten(abschnitt) + fass.ketten(abschnitt)
	var ab := global_position.distance_to(sp.ninja.global_position); var w: Array[int] = []
	for i in K.size(): if i != letzte: var weit_ := _w(K[i][0][0]) > 4.6; for j in (3 if weit_ == (ab > 4.6) else 1): w.append(i)
	letzte = w.pick_random(); kette = (K[letzte] as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["quer", .5], ["quer", .38]]
func _hole_aus(schnell := 1.) -> void:
	if kette.is_empty(): _waehle_kette()
	super(schnell); eigen = schlagart in fest; altT = -1.; treff = 0; start[Posen.DR] = 0.; von = global_position; von.y = 0.; ziel = von; fort_ = false; if fass != null: fass.beginnt()
	if not eigen: art = art.merged({"radius": float(art["radius"]) + .8}, true)
	elif schlagart == "zug": sp.klang.spiel("zieh", global_position, -5., .9)
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	var soll := Vector3.ZERO; dreh_ = 8. if t < ausT * .78 else 0.
	match schlagart:
		"tanz": if ab > 2.4: soll = r * 2.2
		"sturm": luft = .9 * smoothstep(.2, 1., t / ausT); direkt = true; soll = (Vector3(0, 0, -1.5) - global_position) * Vector3(1.6, 0, 1.6)
		"sturz":      # loest sich in Federn auf, der Schatten folgt dem Ninja, dann stuerzt sie herab
			direkt = true; if t < .34: luft = 0.; soll = Vector3.ZERO
			elif t < .62: luft = 3.6 * (t - .34) / .28; setze("da", 1. - clampf((t - .44) / .16, 0., 1.))
			if _bei(.34): sp.klang.spiel("sprung", global_position, 0., .8)
			if _bei(.46): fort_ = true; siegelT = maxf(siegelT, ausT); _stiebe(global_position + Vector3(0, 1.4, 0), 18)
			if t >= .62:
				if altT < .62: falle(sp.ninja.global_position, ausT - t, 2.35, fallart); faelle.back()["los"] = true
				var f := faelle.back() as Dictionary if not faelle.is_empty() else {}; if not f.is_empty():
					if t < ausT - .34: var z: Vector3 = f["o"]; z = sp.halte(z.lerp(sp.ninja.global_position, 1. - exp(-dt * 7.)), .5); z.y = 0.; f["o"] = z; (f["f"] as Node3D).global_position = z + Vector3(0, .1, 0)
					ziel = f["o"]
				var o := global_position; o.y = 0.; soll = (ziel - o) / maxf(dt, .001); luft = maxf(0., 4.6 * (ausT - t) / .2); setze("da", smoothstep(ausT - .22, ausT - .14, t))
	altT = t; if t > ausT: _schlaegt(ab)
	return soll
func _schlaegt(ab: float) -> void:
	zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; treff = 0; direkt = false; fort_ = false; setze("da", 1.); if schlagart != "sturm": luft = 0.
	ausfall = 0.; var o := global_position; o.y = 0.; var d := Ninja.richt(yaw)
	match schlagart:
		"zug":
			von = o; L = clampf(ab + 2.7, 4.2, 8.8); ziel = sp.halte(o + d * L, .5); L = maxf(.5, ziel.distance_to(o)); direkt = true; var h := Hieb.neu(sp, self, Basis(Vector3.UP, yaw), 1.2, 0, 0, 1, .62, .5, L + 1.4); h.wer = null; h.global_position = o + Vector3(0, 1.2, 0) - d * .6; sp.klang.spiel("iai", o, 0., 1.05); sp.klang.spiel("hieb0", o, -3., .8); _stiebe(o + Vector3(0, .6, 0), 5, .5)
		"federn":
			var za := 5 + 2 * abschnitt; for i in za: schiesse(o + Vector3(0, 1.25, 0) + d * .6, d.rotated(Vector3.UP, deg_to_rad((i - (za - 1) * .5) * 13.)), 11.5 if flug == "feder" else 15., flug)
			getan = true; sp.klang.spiel("wirbel", o, -2., 1.3)
		"sturz":
			sp.klang.spiel("wumm", o, 1., .8); sp.klang.spiel("stich", o, 0., .8); sp.druckwelle(o, 2.8, Spiel.GOLD, .5, true); sp.welt.rund(o, 2.2, 2); sp.ruettel = .8; _stiebe(o + Vector3(0, .3, 0), 14, 1.2); if ab < float(art["radius"]) + .2: _trifft(sp.ninja)
			getan = true
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	var o := global_position; o.y = 0.; var n := sp.ninja; dreh_ = 0.; var soll := Vector3.ZERO; var ende: float = art["ende"]; var weiter_ := .3
	match schlagart:
		"zug":
			if t < .17:
				var u := clampf(t / .16, 0., 1.); u = 1. - (1. - u) ** 2; soll = (von.lerp(ziel, u) - o) / maxf(dt, .001); var d := (ziel - von) / L; var z := n.global_position - von; z.y = 0.; var pr := z.dot(d)
				if not getan and u * L >= pr - .9: getan = true; if pr > -.4 and pr < L + .9 and (z - d * pr).length() < 1.05: _trifft(n)
			else: direkt = false; getan = true; if t > .24: dreh_ = 9.
			weiter_ = .34
		"tanz":
			var T: Array = art["mehr"]; if t < .9: soll = r * (float(art["zieht"]) if ab > 1.5 else .5); dreh_ = 5.
			if treff < T.size() and t > float(T[treff]) - .08 and altT <= float(T[treff]) - .08: _hieb(.9); sp.klang.spiel("wirbel", o, -5., 1.05)
			if treff < T.size() and t > float(T[treff]): treff += 1; angriffe += 1; sp.welt.faecher(o, yaw, -90., 90., float(art["radius"]) * .9, 2); if ab < float(art["radius"]) + .25: _trifft(n)
			getan = treff >= T.size(); weiter_ = 1.02
		"sturm":
			direkt = true; luft = .9 + .1 * sin(t * 5.) if t < 2.6 else maxf(0., .9 - (t - 2.6) * 9.); dreh_ = 3.; if _bei(2.72): sp.klang.spiel("wumm", o, -3.); sp.druckwelle(o, 1.8, TON, .4, true)
			for i in 7: if _bei(.1 + .34 * i): falle(n.global_position + n.v * (.2 + .06 * (i % 3)), .9, 1.35, fallart)
			if t > 2.75: direkt = false; getan = true; dreh_ = 0.
			weiter_ = 9.
		"sturz": weiter_ = .5
		"federn": weiter_ = .38
	altT = t; if zustand != SCHLAG: return Vector3.ZERO
	if getan and kettenI + 1 < kette.size() and t > weiter_: kettenI += 1; direkt = false; _hole_aus()
	elif getan and abgelenkt_ and t > .3 and kettenI + 1 >= kette.size(): zustand = PRALL; t = 0.; start = p.duplicate(); start[Posen.DR] = 0.; mische = 0.; direkt = false; luft = 0.
	elif t > ende: _los()
	return soll
func _pose_eigen() -> PackedFloat32Array:
	var W := Posen.reiher; var weich := func(a: PackedFloat32Array, b: PackedFloat32Array, u: float) -> PackedFloat32Array: return Bewegung.misch(a, b, 1. - (1. - clampf(u, 0., 1.)) ** 3)
	if zustand == SCHLAG: return Posen.ablauf(start, art["keys"], t)
	if zustand == AUS:
		if schlagart == "sturz": return weich.call(start, W["hocke"], t / .24) if t < .32 else (weich.call(W["hocke"], W["fluegel"], (t - .32) / .16) if t < .64 else W["taucht"])
		var q: PackedFloat32Array = weich.call(start, art["aus"], t / (ausT * .6)); if t > ausT * .7: q[Posen.HW] += sin(t * 90.) * 1.
		return q
	match szene:
		"auftritt":
			if t < .57: return W["taucht"]
			return weich.call(W["taucht"], W["hocke"], (t - .57) / .08) if t < 1. else weich.call(W["hocke"], W["steht"], (t - 1.) / .5) if t < 2.6 else weich.call(W["steht"], W["ruhe"], (t - 2.6) / .4)
		"maske":
			if t < 1.2: return weich.call(start, W["offen"], t / .35)
			return weich.call(W["offen"], W["fluegel"], (t - 1.2) / .3) if t < 2.2 else weich.call(W["fluegel"], W["ruhe"], (t - 2.2) / .5)
	return p
func rest() -> float:
	var w := 9.; for x in faelle: if schlagart == "sturz": w = maxf(0., ausT - t) if zustand == AUS and global_position.distance_to(sp.ninja.global_position) < 3.2 else 9.
	if w < 9.: return w
	if eigen and zustand in [AUS, SCHLAG]:
		var ab := global_position.distance_to(sp.ninja.global_position); var fl := super(); if fl < .8 and (not geschosse.is_empty() or not faelle.is_empty()): return fl
		match schlagart:
			"zug": var u := clampf((ab - .9) / maxf(L if zustand == SCHLAG else ab + 2.7, .5), 0., 1.); var tz := .16 * (1. - sqrt(1. - u)); return ausT - t + tz if zustand == AUS else (tz - t if not getan else 9.)
			"federn": return ausT - t + maxf(0., ab - 1.) / 11.5 if zustand == AUS else 9.
			"tanz": var T: Array = art["mehr"]; return ausT - t + float(T[0]) if zustand == AUS else (float(T[treff]) - t if treff < T.size() else 9.)
			"sturm", "sturz": return 9.
	return super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart in ["zug", "federn", "sturz", "sturm", "tauch", "laeuten", "flut"] else super(o)
func gefaehrlich() -> bool: return super() if schlagart != "sturm" or zustand in [AUS, SCHLAG] else false
func brich() -> void: super(); fort_ = false; setze("da", 1.)
func _zurueck(d: Vector3, _x: Dictionary) -> void:
	var o := global_position + Vector3(0, 1.4, 0); sp.funke(o, 2., Spiel.JADE); sp.klang.spiel("stich", o, 0., 1.1); sp.treffer_gezaehlt(1); haltung -= 1.6; haltungT = 2.; ruckeln(d, .6); _stiebe(o, 5, .6); if haltung <= 0.: brich()
func _process(dt: float) -> void:
	super(dt); _wehen(dt)
