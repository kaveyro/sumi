class_name Maler extends Reiherin
# The Painter. Er zieht Striche ueber das Blatt, setzt Entwuerfe hin und radiert alles wieder aus. Zweimal faellt er, dann legt er den Pinsel weg: Was danach geschieht, entscheidet der Ninja
const ABLAUF_M := [
	[[["strich", 1.]], [["quer", .62], ["quer", .46]], [["zeichne", 1.15]], [["radiere", 1.15]], [["zug", .9]], [["federn", .82]], [["feger", 1.05]]],
	[[["strich", .84], ["zug", .62]], [["radiere", .95], ["strich", .9]], [["quer", .48], ["quer", .34], ["hoch", .5]], [["zeichne", .95]], [["federn", .62], ["federn", .46]], [["sturz", 1.15], ["radiere", 1.]], [["tanz", .72], ["feger", .95]]]]
const RING := 9.5      # so schnell laeuft der Radierring, Meter je Sekunde
var linien_: Array[Dictionary] = []; var truppe: Array = []; var ringR := -1.; var ringO := Vector3.ZERO; var ringM: MeshInstance3D; var ringTraf := false; var ringW := 0.; static var _lq: PlaneMesh; static var _rq: PlaneMesh
func _ketten() -> Array: return ABLAUF_M[mini(abschnitt, 1)]
func _weit(k: String) -> float: return 12. if k in ["strich", "zeichne", "radiere"] else super(k)
func _gestalt() -> void:
	super(); rang = 11; wer = 26; punkte = 3; punkteMax = 3; titel = "THE PAINTER"; leben_ = [104., 118., 9.]; musik_ = "maler"; ton_ = Vector3(1., .1, .08); flug = "kunai"; fest = FEST + ["strich", "zeichne", "radiere"]; for k: String in ["strich", "zeichne", "radiere"]: satz[k] = Posen.reiher["federn" if k != "radiere" else "sturm"]
	lebenMax = _kraft(0); leben = lebenMax; tausche("samurai_maler", "kopf_maler", "malpinsel"); setze("akzent", Vector3(.72, .03, .04)); setze("glut", Vector3(1., .12, .08)); setze("da", 0.); scale = Vector3.ONE * 1.16; fern = 4.2
	Modell.netz("samurai_maler+kopf_maler2", Modell.misch("samurai_maler", "kopf_maler2"), true); if _rq == null: _rq = PlaneMesh.new(); _rq.size = Vector2.ONE * 30.; _rq.material = Bilder.stoff("radier", 0, {"rausch": Bilder.hol("rausch")})
	ringM = MeshInstance3D.new(); ringM.mesh = _rq; ringM.top_level = true; ringM.visible = false; ringM.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ringM)
func _stiebe(o: Vector3, zahl: int, kraft := 1.) -> void: for i in clampi(zahl / 8, 1, 4): sp.blut.stoss(o + Blut.zufall() * .3 * kraft, Vector3.UP, 1.6 * kraft, false, .45)
func auftritt() -> void: super(); sp.blicke(Vector3(0, 0, -4.2), 3.4, -24., 11.); sp.ninja.unverwundbar = 3.6
func steht_auf(d: Vector3) -> void: super(d); if abschnitt == 2: szene = "knie"; _weg(); _alle_weg()
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; n.unverwundbar = maxf(n.unverwundbar, .3); yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 5.)); var hin := o; luft = 0.
	match szene:
		"auftritt":
			setze("da", smoothstep(.3, 1.3, t)); zeigt = t > 1.7
			if _bei(1.7): sp.anzeige.boss("THE PAINTER", "He has been waiting for someone to look back."); sp.anzeige.einbl.zeige(27, false, true); sp.klang.spiel("gong", o, 0., 1.1); sp.klang.ziel = 1.
			if t > 3.5: _los(); warte = .8; sp.vor("painter")
		"maske":
			hin = von + ziel * 1.8 * (1. - exp(-t * 4.)); if _bei(.1): _alle_weg()
			if _bei(.6): sp.blicke(Vector3(o.x, 0, o.z + .3), 2., -24., 9.5)
			if _bei(1.2): var k := global_transform * D[KOPF].origin; wer = 27; tausche("samurai_maler", "kopf_maler2", "malpinsel"); sp.klang.spiel("platsch", k, 2., .7); sp.klang.spiel("laut_atem", k, 3., .6); sp.stopp = .1; sp.umkehr = .1; sp.umkehrTon = Vector3(1., .3, .26); sp.anzeige.einbl.zeige(28, false, true); sp.blut.spritz(k, Vector3.UP, 1.6); sp.blut.lache(o, 2.4)
			if _bei(1.9): sp.druckwelle(o, 4.4, ton_, .6, true); sp.klang.spiel("welle", o, 2., .9)
			if t > 2.8: _los(); warte = .6
		"knie":      # er sinkt hin, der Pinsel rollt weg. Mehr Widerstand kommt nicht
			hin = von + ziel * 1.2 * (1. - exp(-t * 3.)); if _bei(.2): sp.klang.ziel = 0.; sp.klang.boss = 0; sp.lahm = 1.2; sp.lahmF = .35
			if _bei(.9): schwert.visible = false; sp.klang.spiel("klapper" if sp.klang._s.has("klapper") else "schritt1", o, 0., .6)
			if t > 2.4: _nieder(); return Vector3.ZERO
	altT = t; return (hin - o) / maxf(dt, .001)
func _nieder() -> void:
	zustand = TOT; var o := global_position; o.y = 0.; sp.gegner.erase(self); sp.getoetet_n += 1; visible = false; sp.lauf.kniet = o; if sp.lauf.ring == null and sp.gegner.is_empty(): sp._welle_ende()
	queue_free()
func _pose_eigen() -> PackedFloat32Array:
	if zustand == EIGEN and szene == "knie": return Bewegung.misch(start, Posen.reiher["hocke"], 1. - (1. - clampf(t / .8, 0., 1.)) ** 3)
	return super()
func _alle_weg() -> void:
	for g: Variant in truppe: if is_instance_valid(g) and (g as Samurai).lebt(): var e := g as Samurai; sp.blut.stoss(e.global_position + Vector3(0, 1, 0), Vector3.ZERO, 2.8, false, .5); sp.gegner.erase(e); e.queue_free()
	truppe.clear()
func vollstreckt(f: Dictionary) -> void: _weg(); super(f); _alle_weg()
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void: _weg(); super(ebene, hoehe, d, wucht, wart); _alle_weg()
func brich() -> void: super(); _weg()
func _weg() -> void:
	for l in linien_: if is_instance_valid(l["m"]): (l["m"] as Node).queue_free()
	linien_.clear(); ringR = -1.; ringM.visible = false
var gegen := 0
# Wer nur draufschlaegt, bekommt nicht immer dieselbe Antwort
func _gegenschlag() -> void: kettenI = 0; gegen += 1; kette = ([[["quer", .5], ["quer", .38]], [["radiere", .9]], [["hoch", .52], ["feger", .9]], [["strich", .9]]][gegen % 4] as Array).duplicate()
func _waehle_kette() -> void:
	super(); if probe == "" and kette[0][0] == "zeichne" and truppe.any(func(g: Variant) -> bool: return is_instance_valid(g) and (g as Samurai).lebt()): kette = [["strich", .9]]
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	match schlagart:
		"strich":
			dreh_ = 6. if t < ausT * .7 else 0.; for i in 2 + abschnitt: if _bei(.1 + .17 * i): _ziehe(i)
			for l in linien_: (l["m"] as MeshInstance3D).set_instance_shader_parameter("t", clampf(t / ausT, 0., 1.))
		"zeichne": dreh_ = 5.; if _bei(.15): sp.klang.spiel("zieh", global_position, 0., .6)
		"radiere": dreh_ = 3.; direkt = true; luft = .35 * smoothstep(.2, 1., t / ausT); if _bei(.1): sp.druckwelle(global_position * Vector3(1, 0, 1), 2.6, Spiel.GOLD, ausT, true); sp.klang.spiel("einzug", global_position, 0., .6)
		_: return super(dt, ab, r)
	altT = t; if t > ausT:
		zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; treff = 0
		if schlagart == "zeichne": getan = true; _setze_hin()
		elif schlagart == "radiere": ringR = .4; ringW = 0.; ringO = global_position * Vector3(1, 0, 1); ringTraf = false; ringM.global_position = ringO + Vector3(0, .09, 0); ringM.visible = true; sp.klang.spiel("wumm", ringO, 0., .7); sp.klang.spiel("laut_papier", ringO, 4., .5); sp.ruettel = .6
	return Vector3.ZERO
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	var ende := 0.
	match schlagart:
		"strich": dreh_ = 0.; ende = .17 * linien_.size() + .3; for i in linien_.size(): if _bei(.03 + .17 * i): _trocknet(linien_[i]); treff = i + 1
		"zeichne": ende = .7
		"radiere": luft = maxf(0., .35 - t * 3.); direkt = luft > 0.; ende = .85
		_: return super(dt, ab, r)
	altT = t; if zustand != SCHLAG: return Vector3.ZERO
	if schlagart == "strich" and treff >= linien_.size(): getan = true
	if t > ende:
		getan = true; if schlagart == "strich": _weg()
		direkt = false; luft = 0.; if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
		else: _los()
	return Vector3.ZERO
# Ein breiter Strich quer ueber das Blatt, durch den Ort, an dem der Ninja steht
func _ziehe(i: int) -> void:
	if _lq == null: _lq = PlaneMesh.new(); _lq.size = Vector2(26., 2.1); _lq.material = Bilder.stoff("linie", 0)
	var o := sp.ninja.global_position + sp.ninja.v * .18; o.y = 0.; var d := Vector3.RIGHT.rotated(Vector3.UP, [.25, -1.05, 1.5, -.3][i % 4] + randf_range(-.25, .25)); var m := MeshInstance3D.new(); m.mesh = _lq; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.top_level = true; add_child(m)
	m.global_transform = Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), Vector3(o.x, .11, o.z)); m.set_instance_shader_parameter("t", .2); m.set_instance_shader_parameter("riss", Vector3(0, 0, 99.)); linien_.append({"o": o, "d": d, "m": m}); sp.klang.spiel("wirbel", o, -5., .7 + .12 * i)
func _ab(l: Dictionary, o: Vector3) -> float: var r := o - (l["o"] as Vector3); r.y = 0.; return absf(r.cross(l["d"]).y)
func _trocknet(l: Dictionary) -> void:
	var d: Vector3 = l["d"]; var o: Vector3 = l["o"]; var h := Hieb.neu(sp, self, Basis(Vector3.UP, Ninja.winkel(d)), .5, 0, 0, 1, 1.5, .45, 24.); h.wer = null; h.faerbe(ton_ if abschnitt > 0 else Vector3.ONE * .04); h.global_position = o + Vector3(0, .5, 0) - d * 12.
	for i in 9: var z := o + d * (i - 4) * 2.3 + Vector3(randf_range(-.2, .2), 0, randf_range(-.2, .2)); if z.length() < 11.: sp.blut.fleck(z, Vector2(3., 1.9), randi() % 4, atan2(-d.z, d.x), .32, .3, abschnitt > 0); if sp.gemalt.an: sp.gemalt.male(z, 1.3, 255.)
	sp.klang.spiel("hieb0", o, 0., .7); sp.klang.spiel("platsch", o, -3., .8); sp.ruettel = minf(sp.ruettel + .3, .85); (l["m"] as Node3D).visible = false; if _ab(l, sp.ninja.global_position) < .98: sp.ninja.treffer(o, 1)
func _setze_hin() -> void:
	truppe = truppe.filter(func(g: Variant) -> bool: return is_instance_valid(g) and (g as Samurai).lebt())
	for i in 1 + abschnitt:
		var g := Entwurf.new(); g.sp = sp; var w := randf() * TAU; var o := sp.halte(Vector3(cos(w), 0, sin(w)) * 4.4, .8); if o.distance_to(sp.ninja.global_position) < 2.4: o = sp.halte(-o, .8)
		sp.add_child(g); g.global_position = o; g.yaw = Ninja.winkel(sp.ninja.global_position - o); g.lebenMax *= .6; g.leben = g.lebenMax; sp.gegner.append(g); truppe.append(g); sp.blut.stoss(o + Vector3(0, 1., 0), Vector3.ZERO, 2.4, false, .5); sp.druckwelle(o, 1.5, Vector3.ONE * .1, .45, true)
func gefaehrlich() -> bool: return true if schlagart in ["strich", "radiere"] and zustand in [AUS, SCHLAG] else super()
func rest() -> float:
	if not eigen or schlagart not in ["strich", "zeichne", "radiere"]: return super()
	var ab := sp.ninja.global_position.distance_to(ringO if ringR >= 0. else global_position)
	if schlagart == "radiere": return ausT - t + maxf(0., ab - .8) / RING if zustand == AUS else (maxf(0., ab - ringR - .4) / RING if ringR >= 0. and not ringTraf and ringR < ab + .5 else 9.)
	if schlagart == "strich" and zustand in [AUS, SCHLAG] and not (zustand == SCHLAG and treff >= linien_.size()):
		var w := 9.; for i in linien_.size(): if i >= treff and _ab(linien_[i], sp.ninja.global_position) < 1.2: w = minf(w, (ausT - t if zustand == AUS else -t) + .03 + .17 * i)
		return w
	return 9.
func reicht(o: Vector3) -> bool: return true if eigen and schlagart in ["strich", "zeichne", "radiere"] else super(o)
func _process(dt: float) -> void:
	super(dt); if ringR < 0. or zustand == TOT: return
	var alt_ := ringR; ringR += RING * dt; (ringM as MeshInstance3D).set_instance_shader_parameter("r", ringR)
	if ringR - ringW > .5: sp.gemalt.radiere(ringO, ringW - .7, ringR - .2); ringW = ringR
	var n := sp.ninja; var ab := n.global_position.distance_to(ringO)
	if not ringTraf and ab > alt_ - .25 and ab < ringR + .3:
		if n.zustand == Ninja.SPRUNG: ringTraf = true; sp.knapp()
		elif n.unverwundbar <= 0.: ringTraf = true; n.treffer(ringO, 1)
	if ringR > 13.: ringR = -1.; ringM.visible = false
