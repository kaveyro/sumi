class_name Archivar extends Reiherin
# The Archivist, der Meister der Burning Library. Er traegt alles, was je gemalt wurde, auf dem Ruecken, und verbrennt es lieber, als es herzugeben.
# 1 er liest: Papiermesser, brennende Seiten, Regale stuerzen quer durch den Raum. 2 das Buch faengt Feuer: dazu Feuerringe, durch die man hindurchspringt. 3 er reisst das Verzeichnis heraus: alles auf einmal
const ABLAUF_A := [
	[[["quer", .54], ["quer", .4], ["hoch", .48]], [["zug", .78], ["quer", .44]], [["federn", .7], ["federn", .46]], [["reihe", 1.05], ["zug", .62]], [["feger", .98]], [["quer", .52], ["quer", .38], ["federn", .54]], [["tanz", .78]]],
	[[["zug", .68], ["zug", .44], ["zug", .44]], [["federn", .56], ["federn", .42], ["zug", .54]], [["kreis", 1.], ["quer", .46]], [["reihe", .88], ["zug", .56], ["zug", .42]], [["quer", .42], ["quer", .32], ["feger", .86]], [["sturz", 1.05], ["tanz", .6]], [["tanz", .66], ["federn", .46]]],
	[[["zug", .6], ["zug", .38], ["feger", .8]], [["kreis", .88], ["reihe", .74]], [["sturm", .8], ["zug", .5]], [["quer", .4], ["quer", .29], ["quer", .29], ["sturz", .96]], [["federn", .48], ["tanz", .56], ["zug", .46]], [["reihe", .76], ["federn", .46], ["zug", .44]]]]
var linien_: Array[Dictionary] = []; var ring := -1.; var ringF: Array[MeshInstance3D] = []; var brand_: Array[MeshInstance3D] = []; static var _lq: PlaneMesh
func _ketten() -> Array: return ABLAUF_A[abschnitt]
func _weit(k: String) -> float: return 12. if k == "reihe" else 9. if k == "kreis" else super(k)
func _gestalt() -> void:
	super(); rang = 13; wer = 30; titel = "THE ARCHIVIST"; leben_ = [96., 106., 88.]; punkte = 3; punkteMax = 3; musik_ = "archivar"; ton_ = Vector3(1., .62, .2); flug = "brandseite"; fallart = "brandseite"; feuerfest = true; fest = FEST + ["reihe", "kreis"]; satz["reihe"] = Posen.reiher["federn"]; satz["kreis"] = Posen.reiher["sturm"]
	lebenMax = _kraft(0); leben = lebenMax; tausche("samurai_archivar", "kopf_archivar", "papiermesser"); setze("akzent", Vector3(.95, .5, .16)); setze("glut", Vector3(1., .64, .16)); setze("da", 0.); scale = Vector3.ONE * 1.26; griffweite = .05; dick = .62; fern = 4.2; tempo_ = 4.8
	Modell.netz("samurai_archivar+kopf_archivar2", Modell.misch("samurai_archivar", "kopf_archivar2"), true)
func _stiebe(o: Vector3, zahl: int, kraft := 1.) -> void:      # Seiten statt Federn
	super(o, zahl / 2, kraft); for i in clampi(zahl / 12, 1, 3): sp.funke(o + Blut.zufall() * .5 * kraft, 1.2 * kraft, Vector3(1., .5, .08))
func auftritt() -> void: super(); sp.ninja.unverwundbar = 3.5; sp.auftritt("archivist", self)
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; n.unverwundbar = maxf(n.unverwundbar, .3); yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.)); var hin := o
	match szene:
		"auftritt":      # Seiten wirbeln zusammen, daraus richtet er sich auf
			luft = 0.; for i in 5: if _bei(.1 + .16 * i): _stiebe(o + Vector3(0, .3 + .4 * i, 0), 12, .7); sp.klang.spiel("laut_papier", o, -2., .6 + .1 * i)
			setze("da", smoothstep(.5, 1.2, t)); zeigt = t > 1.
			if _bei(1.25): sp.klang.spiel("wumm", o, -2., .7); sp.druckwelle(o, 3., ton_, .6, true); sp.ruettel = .6
			if _bei(1.7): sp.anzeige.boss("THE ARCHIVIST", "Nothing leaves this building."); sp.anzeige.einbl.zeige(31, false, true); sp.klang.spiel("gong", o, 0., .7); sp.klang.ziel = 1.
			if t > 3.3: _los(); warte = .6; sp.vor("archivist")
		"maske":
			hin = von + ziel * 1.8 * (1. - exp(-t * 4.)); if _bei(.1): _weg()
			if _bei(.5): sp.blicke(Vector3(o.x, 0, o.z + .3), 1.9, -24., 9.5)
			if _bei(1.2):
				var k := global_transform * D[KOPF].origin; sp.klang.spiel("zuend", k, 3., .7); sp.klang.spiel("spalt", k, 0., 1.1); sp.funke(k + Vector3(0, .2, 0), 3.6, ton_); sp.stopp = .1; sp.umkehr = .08; sp.umkehrTon = Vector3(1., .74, .4); _stiebe(k, 34, 1.5)
				if abschnitt == 1: wer = 31; tausche("samurai_archivar", "kopf_archivar2", "papiermesser"); sp.anzeige.einbl.zeige(32, false, true)
				for i in (4 if abschnitt == 1 else 3): brand_.append(sp.glut.flamme(k, [1.3, .9, 1., .8, 1.5, 1.2, 1.1][brand_.size()]))
			if _bei(1.9):
				sp.druckwelle(o, 4.4, ton_, .6, true); sp.klang.spiel("welle", o, 2., .9); for i in (6 if abschnitt == 1 else 10): var w := TAU * i / (6. if abschnitt == 1 else 10.); sp.glut.lege(o + Vector3(cos(w), 0, sin(w)) * (3.2 if i % 2 == 0 else 5.4))
			if t > 2.7: _los(); warte = .6
	altT = t; return (hin - o) / maxf(dt, .001)
func vollstreckt(f: Dictionary) -> void: _weg(); super(f); _aschen()
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void: _weg(); super(ebene, hoehe, d, wucht, wart); _aschen()
func _aschen() -> void: for m in brand_: if is_instance_valid(m): m.queue_free()
func _exit_tree() -> void: _aschen(); brand_.clear(); _weg()
func brich() -> void: super(); _weg()
func _weg() -> void:
	for l in linien_: if is_instance_valid(l["m"]): (l["m"] as Node).queue_free()
	linien_.clear(); ring = -1.; for m in ringF: if is_instance_valid(m): m.queue_free()
	ringF.clear()
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart == "reihe":
		dreh_ = 6. if t < ausT * .6 else 0.; if _bei(.05): _reihen()
		for l in linien_: (l["m"] as MeshInstance3D).set_instance_shader_parameter("t", clampf(t / ausT, 0., 1.))
		altT = t; if t > ausT: _ab_jetzt()
		return Vector3.ZERO
	if schlagart == "kreis":
		direkt = true; luft = .7 * smoothstep(.1, 1., t / ausT); if _bei(.1): sp.klang.spiel("zieh", global_position, 1., .5)
		if _bei(ausT * .55): sp.druckwelle(global_position, 1.6, Spiel.GOLD, .5, true)
		altT = t; if t > ausT: _ab_jetzt(); luft = 0.; _weg(); ring = .6; var o := global_position; o.y = 0.; von = o; sp.klang.spiel("wumm", o, 1., .6); sp.klang.spiel("zuend", o, 2., .8); sp.ruettel = .8; sp.druckwelle(o, 2.6, ton_, .5, true); for i in 22: ringF.append(sp.glut.flamme(o, 1.15))
		return Vector3.ZERO
	return super(dt, ab, r)
func _ab_jetzt() -> void: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; treff = 0
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart == "reihe":
		dreh_ = 0.; for i in linien_.size(): if _bei(.03 + .3 * i): _stuerzt(linien_[i]); treff = i + 1
		getan = treff >= linien_.size(); altT = t; if zustand != SCHLAG: return Vector3.ZERO
		if getan and t > .3 * linien_.size() + .15:
			_weg()
			if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
			else: _los()
		return Vector3.ZERO
	if schlagart == "kreis":
		direkt = false; var vorR := ring; ring += dt * (6.4 + .5 * abschnitt); var n := sp.ninja; var d := Vector2(n.global_position.x - von.x, n.global_position.z - von.z).length()
		for i in ringF.size(): var w := TAU * i / ringF.size() + ring * .12; ringF[i].global_position = von + Vector3(cos(w), 0, sin(w)) * ring; ringF[i].set_instance_shader_parameter("da", 1. - smoothstep(8.6, 9.8, ring))
		if d > vorR - .5 and d < ring + .35 and ring < 9.4 and not getan:
			if n.zustand == Ninja.SPRUNG: getan = true; sp.knapp()
			elif n.unverwundbar <= 0.: getan = true; n.treffer(von + (n.global_position - von) * .7, 1)
		altT = t
		if ring >= 9.8 or t > 2.4:
			_weg()
			if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
			else: _los()
		return Vector3.ZERO
	return super(dt, ab, r)
# Regale stuerzen quer durch den Raum: gleichlaufende Streifen, der mittlere durch den Ninja. In den gefallenen hineinspringen, dann ist man sicher
func _reihen() -> void:
	_weg()
	if _lq == null: _lq = PlaneMesh.new(); _lq.size = Vector2(26., 2.1); _lq.material = Bilder.stoff("linie", 0)
	var za := 3 + int(abschnitt > 0); var d := Vector3.RIGHT.rotated(Vector3.UP, randf_range(-.7, .7) + (PI * .5 if randf() < .4 else 0.)); var q := Vector3(-d.z, 0, d.x); var o := sp.ninja.global_position; o.y = 0.; var rf := [0, 1, -1, 2] if randf() < .5 else [0, -1, 1, -2]
	for i in za:
		var m := MeshInstance3D.new(); m.mesh = _lq; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.top_level = true; add_child(m); var w: Vector3 = o + q * 2.3 * float(rf[i])
		m.global_transform = Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), Vector3(w.x, .11, w.z)); m.set_instance_shader_parameter("t", .2); m.set_instance_shader_parameter("riss", Vector3(0, 0, 99.)); linien_.append({"o": w, "d": d, "m": m}); sp.klang.spiel("knack", w, -5., .6 + .1 * i)
func _ab(l: Dictionary, o: Vector3) -> float: var r := o - (l["o"] as Vector3); r.y = 0.; return absf(r.cross(l["d"]).y)
func _stuerzt(l: Dictionary) -> void:
	var d: Vector3 = l["d"]; var o: Vector3 = l["o"]; var h := Hieb.neu(sp, self, Basis(Vector3.UP, Ninja.winkel(d)), 1.5, 0, 0, 1, .7, .7, 24.); h.wer = null; h.faerbe(Vector3(1., .5, .1)); h.global_position = o + Vector3(0, .5, 0) - d * 12.; sp.klang.spiel("wumm", o, 0., .8); sp.klang.spiel("knack", o, -2., .6); sp.ruettel = minf(sp.ruettel + .35, .9); sp.welt.bahn(o - d * 9., o + d * 9., .9, 2)
	(l["m"] as Node3D).visible = false; for i in 5: var w := o + d * (-7. + 3.5 * i); if w.length() < Spiel.RAND: sp.funke(w + Vector3(0, .4, 0), 1.5, Vector3(1., .5, .08)); _stiebe(w + Vector3(0, .4, 0), 3, .7)
	if _ab(l, sp.ninja.global_position) < 1.02: sp.ninja.treffer(o, 1)
	elif abschnitt > 0: sp.glut.lege(o + d * randf_range(-5., 5.), .2)
func gefaehrlich() -> bool: return true if schlagart in ["reihe", "kreis"] and zustand in [AUS, SCHLAG] else super()
func rest() -> float:
	if eigen and schlagart == "kreis":
		if zustand == AUS: return 9.
		var ab := Vector2(sp.ninja.global_position.x - von.x, sp.ninja.global_position.z - von.z).length(); return (ab - ring) / 6.4 if zustand == SCHLAG and not getan and ring > 0. and ab > ring - .4 else 9.
	if eigen and schlagart == "reihe":
		if linien_.is_empty(): return 9.
		var w := 9.; for i in linien_.size(): if i >= treff and _ab(linien_[i], sp.ninja.global_position) < 1.15: w = minf(w, (ausT - t if zustand == AUS else -t) + .03 + .3 * i)
		return w
	return super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart in ["reihe", "kreis"] else super(o)
func _process(dt: float) -> void:
	super(dt); if brand_.is_empty(): return
	var k := global_transform * D[KOPF].origin; var b := sp.kam.global_basis; for i in brand_.size(): if is_instance_valid(brand_[i]): brand_[i].global_position = k + b.x * [0., -.34, .34, .0, -.5, .5, .1][i] + Vector3(0, [.1, -.1, -.05, .4, -.6, -.5, .7][i], 0) + b.z * (-.2 if i != 3 else .1); brand_[i].set_instance_shader_parameter("da", 1. if zeigt and zustand != EIGEN or szene == "maske" else 0.)
