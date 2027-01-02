class_name Waechter extends Samurai
# The Gatekeeper, Boss im Burghof. Drei Phasen, jede endet mit einem Finisher:
# 1 weite Schwingen mit der Schwertlanze, 2 er schneidet Tor und Hof durch und kaempft am Abgrund, 3 Schaft und Helm sind zerbrochen, er kaempft schnell mit der kurzen Klinge
const ZIER := Vector3(1., .6, .16); const AUGEN := Vector3(1., .5, .06); const LEBEN_ := [62., 64., 58.]; const GROSS := 1.4; const TOR := Vector3(.3, 0, -7.1)
# Ketten je Phase: [Schlag, Ausholzeit]
const REIHEN := [
	[[["weit", .92], ["rueck", .6]], [["spalt", 1.], ["stiel", .46]], [["stiel", .5], ["weit", .66]], [["weit", .86], ["rueck", .56], ["spalt", .84]], [["stoss", 1.15]], [["sprung", 1.15]], [["feger", 1.15]]],
	[[["weit", .8], ["rueck", .5], ["stiel", .44], ["spalt", .8]], [["kreisel", .95], ["spalt", .72]], [["welle", .85], ["welle2", .55]], [["linien", .8]], [["sprung", 1.05], ["feger", .9]], [["stoss", 1.], ["rueck", .56]], [["stiel", .46], ["kreisel", .8]]],
	[[["quer", .5], ["quer", .34], ["hoch", .48], ["quer", .36]], [["hoch", .56], ["hoch", .44], ["feger_", .95]], [["quer", .46], ["quer", .32], ["quer", .32], ["stich", .9]], [["sprung", .95], ["quer", .44], ["quer", .34]], [["linien", .7]], [["stich", .9], ["quer", .5], ["hoch", .5]]]]
const NAH_ := {"stoss": 6.8, "sprung": 9., "welle": 7.5, "linien": 11., "kreisel": 5., "feger": 3.3, "stiel": 2.9, "weit": 4.1, "rueck": 4.1, "spalt": 4.3, "quer": 3.1, "hoch": 3.1, "stich": 4.6, "feger_": 3.}
var abschnitt := 0; var letzte := -1; var szene := ""; var von := Vector3.ZERO; var ziel := Vector3.ZERO; var altT := -1.; var treff := 0; var linien: Array[Dictionary] = []; var wellen: Array[Dictionary] = []; var welleTrifft := false; var trocken := 0.; static var _lq: PlaneMesh; static var _fq: PlaneMesh; var schatten := MeshInstance3D.new()

func _gestalt() -> void:
	S_ = Posen.wae; rang = 2; boss = true; helm = true; wer = 3; punkte = 3; punkteMax = 3; titel = "THE GATEKEEPER"; auf = false; griffweite = .5; dick = .7; spitze = 1.5; tempo_ = 4.4; fern = 4.4; blockMax = 2; ruhe = "ruhe"
	lebenMax = LEBEN_[0] * zf(); leben = lebenMax; bau("samurai_waechter", "kopf_waechter", "naginata"); setze("saat", saat); setze("da", 0.); setze("akzent", ZIER); setze("glut", AUGEN); scale = Vector3.ONE * GROSS
	Modell.netz("samurai_waechter+kopf_waechter2", Modell.misch("samurai_waechter", "kopf_waechter2"), true); for n: String in ["naginata_kurz", "naginata_rest"]: Modell.netz(n, Modell.lade(n))
func _licht_bau() -> void:
	super(); if _fq == null: _fq = PlaneMesh.new(); _fq.size = Vector2.ONE * (float(Posen.wae["sprung"]["radius"]) + .25) * 2.; _fq.material = Bilder.stoff("drohung", 0)
	schatten.mesh = _fq; schatten.top_level = true; schatten.visible = false; schatten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(schatten)
# Der Schaft ist lang: das Licht laeuft nur ueber die Klinge, beim Schaftstoss ueber das andere Ende
func _klinge_von() -> Vector3: return griff if schlagart == "stiel" else griff + klinge * maxf(.1, spitze - .8)
func _klinge_bis() -> Vector3: return griff - klinge * .95 if schlagart == "stiel" else griff + klinge * (spitze + .3)
func _drohe(dt: float) -> void: super(dt); schatten.visible = zustand == AUS and schlagart == "sprung" and not todgeweiht; schatten.set_instance_shader_parameter("t", clampf(t / ausT, 0., 1.))
func gefaehrlich() -> bool: return not welleTrifft and schlagart in ["stich", "feger", "stoss", "sprung", "linien", "baeumt", "pfiff"]
func naehe() -> float: return fass.weit(kette[0][0]) if fass != null and fass.macht(kette[0][0]) else float(NAH_[kette[0][0]])

# ---- Szenen: Auftritt und Uebergaenge. Solange ist er unverwundbar und greift nicht an
func _beginne(n: String) -> void: szene = n; zustand = EIGEN; t = 0.; altT = -1.; marke = false; kette = []; start = p.duplicate(); von = global_position; von.y = 0.; siegel = 0; innen = 0.; direkt = false; luft = 0.; _linien_weg()
func _bei(x: float) -> bool: return t >= x and altT < x
func auftritt() -> void: global_position = Vector3(0, 0, -7.6); yaw = PI; stelle(S_["steht"]); fx = PackedFloat32Array(); _beginne("auftritt"); start = S_["steht"].duplicate(); sp.ninja.unverwundbar = 3.; sp.auftritt("gate", self)
func steht_auf(d: Vector3) -> void:
	punkte -= 1; abschnitt += 1 if sp.lauf.paar == null else 2; lebenMax = LEBEN_[abschnitt] * zf(); leben = lebenMax; amEnde = false; serie = 0; blockN = 0; letzte = -1; bl = .15 * abschnitt; setze("blut", bl); schlagart = "hoch"; eigen = false
	_beginne("torschnitt" if abschnitt == 1 else "bruch"); ziel = d
	if abschnitt == 2: _schaft_bricht(d)
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; var hin := o; n.unverwundbar = maxf(n.unverwundbar, .3)
	match szene:
		"auftritt":
			setze("da", clampf(t / .5, 0., 1.)); zeigt = t > 1.25
			if _bei(.95): _stampf(3.4)
			if _bei(1.): sp.anzeige.boss("THE GATEKEEPER", "No one leaves the yard unwritten."); sp.anzeige.einbl.zeige(4, false, true); sp.klang.spiel("gong", o, 1., .62); sp.klang.ziel = 1.
			if t > 2.9: _los(); sp.vor("gate")
		"torschnitt":
			hin = von + ziel * 1.7 * (1. - exp(-t * 5.))
			if t > .95: var u := clampf((t - 1.2) / .62, 0., 1.); hin = (von + ziel * 1.7).lerp(TOR, u); luft = 14. * u * (1. - u); yaw = lerp_angle(yaw, PI if u > .4 else Ninja.winkel(TOR - o), 1. - exp(-dt * 12.))
			if _bei(.9): sp.blicke(Vector3(.4, 0, -4.4), 4.9, -28., 19.)
			if _bei(.95): sp.fahre("torschnitt", Vector3.ZERO); n.spiele("torschnitt", TOR)
			if _bei(1.2): sp.klang.spiel("sprung", o, 1., .6)
			if _bei(1.82): _stampf(3.)
			if _bei(2.1): sp.klang.spiel("ting", o, 0., .5); sp.klang.spiel("bruch", o, -6., .6); sp.anzeige.einbl.zeige(4, false, true)
			if _bei(3.):
				sp.abgrund.schneide(); var a := Abgrund.punkt(-13.); var l := Abgrund.laengs(); var h := Hieb.neu(sp, self, Basis(Vector3.UP, Ninja.winkel(l)), 1., 0, 0, 1, .9, .7, 26.); h.wer = null; h.faerbe(Spiel.GOLD); h.global_position = a + Vector3(0, .5, 0)
				var h2 := Hieb.neu(sp, self, Basis(Vector3.UP, PI) * Basis(Vector3.BACK, PI / 2.), 1.8, -170., 60., 4.6, 1.5, .5); h2.wer = null; h2.faerbe(Spiel.GOLD); sp.klang.spiel("iai", o, 3., .7); sp.klang.spiel("hieb0", o, 2., .6); sp.klang.spiel("gong", o, -2., .5); sp.stopp = .16; sp.umkehr = .1; sp.umkehrTon = Vector3(1., .78, .4); sp.ruettel = 1.
			if _bei(3.55): sp.klang.spiel("einzug", o, 2., .7); sp.klang.spiel("bruch", o, 0., .5)
			if _bei(3.75): sp.abgrund.falle(); sp.klang.spiel("wumm", o, 4., .5); sp.klang.spiel("spalt", o, 2., .5); sp.klang.spiel("wumm", o, 2., .35)
			if t > 3.75 and t < 5.: sp.ruettel = maxf(sp.ruettel, .55)
			if t > 5.9: _los(); warte = .4
		"bruch":
			hin = von + ziel * 2.4 * (1. - exp(-t * 4.))
			if _bei(.55): sp.blicke(Vector3(o.x, 0, o.z + .4), 1.7, -26., 10.5)
			if _bei(1.35): _helm_bricht()
			if _bei(1.6): sp.daemmerung()
			if t > 1.5 and t < 2.4: yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.)); if fmod(t, .3) < dt: sp.druckwelle(o, 3.2, Spiel.GOLD, .5, true); sp.ruettel = maxf(sp.ruettel, .5)
			if t > 2.6: _los(); warte = .35
	if n.zustand != Ninja.SZENE and (szene == "auftritt" or (szene == "torschnitt" and t > 1.2)): var fr := n.global_position - (TOR if szene == "torschnitt" else o) + Vector3(-.02, 0, .05); fr.y = 0.; var fl := fr.length(); if fl < 4.: n.global_position = sp.halte(n.global_position + (Vector3(fr.x, 0, maxf(fr.z, fl * .6))).normalized() * minf(4. - fl, dt * 9.), .4)      # der Ninja weicht zurueck
	altT = t; return (hin - o) / maxf(dt, .001)
func _los() -> void:
	super(); eigen = false; direkt = false; luft = 0.; start[Posen.DR] = 0.; if abschnitt < 2: warte = maxf(.15, randf_range(.5, 1.05) - .145 * abschnitt)
	else: warte = randf_range(.4, .8)
func _stampf(gr: float) -> void: var o := global_position; sp.welt.rund(o, gr * .8, 3); sp.druckwelle(o, gr, Spiel.GOLD, .6, true); sp.klang.spiel("wumm", o, 2., .6); sp.ruettel = .9; sp.blut.stoss(o + Vector3(0, .3, 0), Vector3.ZERO, 3.2, false, .6); sp.blut.fleck(o, Vector2(3., 2.8), randi() % 4, randf() * TAU, .45, 0., false)
# Der Schaft ist durch: die untere Haelfte fliegt davon, die Klinge bleibt ihm in der Hand
func _schaft_bricht(d: Vector3) -> void:
	var T := schwert.global_transform; var r := Modell.netz("naginata_rest", Modell.lade("naginata_rest")); var h := PackedVector3Array(); for x: float in [-.04, .04]: for y: float in [-.7, .7]: for z: float in [-.04, .04]: h.append(Vector3(x, y, z))
	sp.schnitt._koerper(r, h, T.orthonormalized(), d * 2. + Vector3(1.5, 5., 1.), Vector3(4, 7, 5), 0., 0.); sp.funke(T.origin, 3., Spiel.GOLD); tausche("samurai_waechter", "kopf_waechter", "naginata_kurz"); griffweite = -.15; spitze = .8; auf = true; S_ = Posen.sam; tempo_ = 5.6; fern = 3.3; dick = .6
func _helm_bricht() -> void:
	wer = 4; var o := global_transform * D[KOPF].origin; tausche("samurai_waechter", "kopf_waechter2", "naginata_kurz"); sp.funke(o + Vector3(0, .3, 0), 4., Spiel.GOLD); sp.klang.spiel("bruch", o, 3., .8); sp.klang.spiel("gong", o, 0., .55); sp.stopp = .1; sp.umkehr = .07; sp.umkehrTon = Vector3(1., .78, .4); sp.anzeige.einbl.zeige(5, false, true)
	for i in 40: sp.blut.tropfen(o, Blut.zufall() * 6. + Vector3.UP * 3., randf_range(.03, .1), false)

# ---- Angriffe
func _waehle_kette() -> void:
	var K: Array = REIHEN[abschnitt] if fass == null else (fass.ketten(abschnitt) if abschnitt == 0 else REIHEN[abschnitt] + fass.ketten(abschnitt)); var ab := global_position.distance_to(sp.ninja.global_position); var w: Array[int] = []; kettenI = 0
	if probe != "": kette = [[probe, .9]]; return
	for i in K.size(): if i != letzte: var weit_ := float(NAH_.get(K[i][0][0], 12.)) > 4.5; for j in (3 if weit_ == (ab > 5.) else 1): w.append(i)
	letzte = w.pick_random(); kette = (K[letzte] as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["stiel", .5], ["weit", .6]] if abschnitt < 2 else [["quer", .5], ["quer", .36]]
func _hole_aus(schnell := 1.) -> void:
	if kette.is_empty(): _waehle_kette()
	treff = 0; luft = 0.; direkt = false; _linien_weg(); if kette[kettenI][0] == "feger_": kette[kettenI] = ["feger", kette[kettenI][1]]; eigen = false
	else: eigen = Posen.wae.has(kette[kettenI][0]) or satz.has(kette[kettenI][0])
	super(schnell); start[Posen.DR] = 0.; von = global_position; von.y = 0.; ziel = von; if fass != null: fass.beginnt()
	if not eigen: art = art.merged({"radius": float(art["radius"]) + .75}, true)
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	dreh_ = 6. if t < ausT * .8 else 0.; var soll := Vector3.ZERO
	if schlagart == "sprung":
		var ho := .32; if t < ho + .3: ziel = sp.halte(sp.ninja.global_position, dick); dreh_ = 8.
		else: dreh_ = 0.
		schatten.global_position = Vector3(ziel.x, .1, ziel.z); if t > ho: direkt = true; if altT < ho or altT > t: sp.klang.spiel("sprung", global_position, 0., .65)
		var u := clampf((t - ho) / maxf(ausT - ho, .1), 0., 1.); luft = 11. * u * (1. - u); var o := global_position; o.y = 0.; soll = (von.lerp(ziel, u) - o) / maxf(dt, .001) if t > ho else Vector3.ZERO
	elif schlagart == "linien": dreh_ = 4.
	elif schlagart != "stoss" and ab > 2.6 and t < ausT * .7: soll = r * (1.3 if kettenI == 0 else 3.)
	altT = t
	if t > ausT: _schlaegt(ab)
	return soll
func _schlaegt(ab: float) -> void:
	zustand = SCHLAG; t = 0.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; treff = 0; direkt = false; luft = 0.; ausfall = clampf(ab - 1.7, 0., weite()); var B := Basis(Vector3.UP, yaw); var o := global_position
	match schlagart:
		"stoss": var h := Hieb.neu(sp, self, B, 1.4, 0, 0, 1, .7, .4, ausfall + 3.6); h.wer = null; h.faerbe(Spiel.GOLD); h.global_position = o + Vector3(0, 1.4, 0); sp.klang.spiel("stich", o, 0., .8)
		"sprung": _stampf(float(art["radius"]) + .3); _hiebbild()
		"linien": _neue_linie(0)
		"kreisel": pass
		_: _hiebbild(); sp.klang.spiel("hieb%d" % (randi() % 3), o, -5., .62)
func _hiebbild() -> void:
	sp.welt.faecher(global_position, yaw, -85., 85., float(art["radius"]) * .9, 3)
	var gold := gefaehrlich(); var h := Hieb.neu(sp, self, Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, deg_to_rad(float(art["kipp"]))), float(art.get("hoehe", 1.5)), float(art["w0"]), float(art["w1"]), float(art["radius"]), 1.05, .34); if gold: h.faerbe(Spiel.GOLD)
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	var T: Array = art.get("mehr", [art["treffer"]]); dreh_ = 0.; var soll := Ninja.richt(yaw) * (ausfall / .12 if t < .12 else 0.); var n := sp.ninja
	if schlagart == "kreisel" and t < 1.: soll = r * (float(art["zieht"]) if ab > 1.6 else .4); dreh_ = 5.
	if schlagart == "kreisel" and treff < T.size() and t > float(T[treff]) - .09 and altT <= float(T[treff]) - .09: _hiebbild(); sp.klang.spiel("wirbel", global_position, -4., .8)
	if schlagart == "linien": for i in [1, 2]: if t >= .3 * i and linien.size() == i: _neue_linie(i)
	altT = t
	if treff < T.size() and t > float(T[treff]):
		if schlagart == "linien": _linie_schlaegt(treff)
		else:
			var w := absf(angle_difference(Ninja.winkel(r), yaw)); if ab < float(art["radius"]) + .25 and w < deg_to_rad(float(art["winkel"])): _trifft(n)
			sp.koop.auch(self, float(art["radius"]) + .25, deg_to_rad(float(art["winkel"])))
			if schlagart in ["welle", "welle2"]: _welle(ab)
		treff += 1; angriffe += 1; getan = treff >= T.size(); if zustand != SCHLAG: return Vector3.ZERO
	if getan and kettenI + 1 < kette.size() and t > float(T.back()) + .2: kettenI += 1; start[Posen.DR] = 0.; _hole_aus()
	elif getan and abgelenkt_ and t > float(T.back()) + .06 and kettenI + 1 >= kette.size(): zustand = PRALL; t = 0; start = p.duplicate(); start[Posen.DR] = 0.; mische = 0
	elif t > float(art["ende"]): _los()
	return soll
func rest() -> float:
	var w := 9.; for x in wellen: if not x["zurueck"]: w = minf(w, maxf(0., (sp.ninja.global_position - (x["o"] as Vector3)).dot(x["d"]) - .5) / 9.)
	if w < 9.: return w
	if not eigen or zustand not in [AUS, SCHLAG]: return super()
	var T: Array = art.get("mehr", [art["treffer"]]); if zustand == AUS: return ausT - t + float(T[0])
	return float(T[treff]) - t if treff < T.size() else 9.
func reicht(o: Vector3) -> bool:
	if zustand not in [AUS, SCHLAG]: return not wellen.is_empty()
	match schlagart:
		"sprung": return o.distance_to(ziel) < 3.3
		"linien": return zustand == SCHLAG and treff < linien.size() and _abstand(linien[treff], o) < 1.1
	return super(o) or not wellen.is_empty()

# Schnittlinien quer durch den Hof, jede durch den Ort, an dem der Ninja gerade steht
func linie(o: Vector3, d: Vector3) -> MeshInstance3D:
	if _lq == null: _lq = PlaneMesh.new(); _lq.size = Vector2(26., 1.6); _lq.material = Bilder.stoff("linie", 0)
	var m := MeshInstance3D.new(); m.mesh = _lq; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.top_level = true; add_child(m); m.global_transform = Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), Vector3(o.x, .11, o.z)); m.set_instance_shader_parameter("t", .5); m.set_instance_shader_parameter("riss", Vector3(Abgrund.N.x, Abgrund.N.y, Abgrund.D if sp.abgrund.offen else 99.)); return m
func _neue_linie(i: int) -> void:
	var o := sp.ninja.global_position + sp.ninja.v * .18; var d := Vector3.RIGHT.rotated(Vector3.UP, [.5, -.75, 1.7][i] + randf_range(-.2, .2)); linien.append({"o": o, "d": d, "t": 0., "m": linie(o, d)}); sp.klang.spiel("ting", o, -4., .7 + .15 * i)
func _abstand(l: Dictionary, o: Vector3) -> float: var r := o - (l["o"] as Vector3); r.y = 0.; return absf(r.cross(l["d"]).y)
func _linie_schlaegt(i: int) -> void:
	if i >= linien.size(): return
	var l := linien[i]; var d: Vector3 = l["d"]; var h := Hieb.neu(sp, self, Basis(Vector3.UP, Ninja.winkel(d)), .7, 0, 0, 1, .8, .42, 24.); h.wer = null; h.faerbe(Spiel.GOLD); h.global_position = (l["o"] as Vector3) + Vector3(0, .6, 0) - d * 12.; sp.klang.spiel("iai", l["o"], -2., .9 + .1 * i); sp.klang.spiel("wumm", l["o"], -4.); sp.ruettel = minf(sp.ruettel + .4, .9)
	if is_instance_valid(l["m"]): l["m"].queue_free()
	if _abstand(l, sp.ninja.global_position) < .8: _trifft(sp.ninja)
func _linien_weg() -> void:
	for l in linien: if is_instance_valid(l["m"]): l["m"].queue_free()
	linien.clear()

# Welle: eine Sichel aus Tusche. Pariert fliegt sie zu ihm zurueck
func _welle(ab: float) -> void:
	if ab < float(art["radius"]) + .25: return
	var d := Ninja.richt(yaw); var o := global_position + d * 1.8; var h := Hieb.neu(sp, self, Basis(Vector3.UP, yaw), 1., -58, 58, 2.1, .95, 1.6); h.wer = null; h.flug = d * 9.; h.global_position = o + Vector3(0, .9, 0) - d * 1.2; h.faerbe(Vector3(.9, .82, .7)); wellen.append({"o": o, "d": d, "t": 0., "h": h, "zurueck": false})
func _wellen(dt: float) -> void:
	var n := sp.ninja
	for i in range(wellen.size() - 1, -1, -1):
		var x := wellen[i]; var d: Vector3 = x["d"]; x["t"] += dt; x["o"] += d * (15. if x["zurueck"] else 9.) * dt; var fort: bool = x["t"] > 1.5
		if x["zurueck"]:
			var z := global_position - (x["o"] as Vector3); z.y = 0.
			if z.length() < 1.3: fort = true; if lebt(): _zurueckgeworfen(d)
		else:
			var z := n.global_position - (x["o"] as Vector3); z.y = 0.; var u := z.dot(d)
			if u < .45 and u > -.5 and (z - d * u).length() < 1.6 and n.unverwundbar <= 0. and n.zustand != Ninja.FINAL:
				welleTrifft = true; var alt_ := yaw; var was := n.wehrt(self)
				if was >= 2: x["zurueck"] = true; x["t"] = 0.; if art.is_empty(): art = S_["weit"]
				match was:
					1: n.geblockt(self); fort = true
					2: n.pariert(self)
					_: n.treffer(x["o"], 1); fort = true
				welleTrifft = false; yaw = alt_; if x["zurueck"]: var b := (global_position - (x["o"] as Vector3)); b.y = 0.; b = b.normalized(); x["d"] = b; if is_instance_valid(x["h"]): x["h"].queue_free()
				if x["zurueck"]: var h := Hieb.neu(sp, self, Basis(Vector3.UP, Ninja.winkel(x["d"])), 1., -58, 58, 2.1, .95, 1.2); h.wer = null; h.flug = (x["d"] as Vector3) * 15.; h.global_position = (x["o"] as Vector3) + Vector3(0, 1., 0) - (x["d"] as Vector3) * 1.2; h.faerbe(Spiel.JADE); x["h"] = h
		if fort: if is_instance_valid(x["h"]): x["h"].queue_free()
		if fort: wellen.remove_at(i)
func _zurueckgeworfen(d: Vector3) -> void: var o := global_position + Vector3(0, 1.5, 0); sp.funke(o, 2.6, Spiel.JADE); sp.druckwelle(o, 1.8, Spiel.JADE, .4); sp.klang.spiel("wumm", o, 0.); super.abgeprallt(d, 4.)
func abgeprallt(d: Vector3, kraft: float) -> void: if not welleTrifft: super(d, kraft)
func brich() -> void: super(); luft = 0.; direkt = false; eigen = false; start[Posen.DR] = 0.; _linien_weg()

func _process(dt: float) -> void:
	super(dt); _wellen(dt); sp.blut.boden = 1. if punkte <= 1 and zustand in [FINAL, TOT] else .28; trocken += dt; if trocken > 3.: trocken = 0.; sp.blut.verblasse(3)
	if not linien.is_empty() and zustand not in [AUS, SCHLAG]: _linien_weg()
	for l in linien: l["t"] += dt; if is_instance_valid(l["m"]): (l["m"] as MeshInstance3D).set_instance_shader_parameter("t", clampf(float(l["t"]) / .75, 0., 1.))
func _pose_eigen() -> PackedFloat32Array:
	var W := Posen.wae; var weich := func(a: PackedFloat32Array, b: PackedFloat32Array, u: float) -> PackedFloat32Array: return Bewegung.misch(a, b, 1. - (1. - clampf(u, 0., 1.)) ** 3)
	if zustand == SCHLAG: return Posen.ablauf(start, art["keys"], t)
	if zustand == AUS:
		if schlagart == "sprung": return weich.call(start, W["hocke"], t / .26) if t < .32 else weich.call(W["hocke"], W["luft"], (t - .32) / .3)
		var q: PackedFloat32Array = weich.call(start, art["aus"], t / (ausT * .7)); if t > ausT * .7: q[Posen.HW] += sin(t * 90.) * 1.2
		return q
	match szene:
		"auftritt":
			if t < .72: return W["steht"]
			return weich.call(W["steht"], W["stampf"], (t - .72) / .16) if t < .9 else (weich.call(W["stampf"], W["steht"], (t - .9) / .06) if t < 2.3 else weich.call(W["steht"], W["ruhe"], (t - 2.3) / .5))
		"torschnitt":
			if t < .95: return weich.call(start, W["knie"], t / .3)
			if t < 1.2: return weich.call(W["knie"], W["hocke"], (t - .95) / .22)
			if t < 1.82: return weich.call(W["hocke"], W["luft"], (t - 1.2) / .3)
			if t < 2.1: return weich.call(W["luft"], W["hocke"], (t - 1.82) / .1)
			if t < 2.98: var q: PackedFloat32Array = weich.call(W["hocke"], W["spalt"]["aus"], (t - 2.1) / .6); q[Posen.HX] += sin(t * 80.) * .012; return q
			return Posen.ablauf(W["spalt"]["aus"], W["sprung"]["keys"], t - 2.98) if t < 4.2 else weich.call(W["sprung"]["keys"][2][1], W["ruhe"], (t - 4.2) / .7)
		"bruch":
			var S := Posen.sam; if t < 1.3: return weich.call(start, S["offen"], t / .35)
			return weich.call(S["offen"], Posen.h(S["ruhe"], {"HN": -20, "BN": -22, "KN": -26, "ZH": 0, "GW": -80, "GR": .5, "GH": .1, "KL": -70, "KS": 30, "LX": -.55, "LY": .12, "LZ": .2, "HY": -.12}), (t - 1.3) / .3) if t < 2.3 else weich.call(p, S["ruhe"], (t - 2.3) / 1.2)
	return p
