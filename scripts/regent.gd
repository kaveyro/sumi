class_name Regent extends Reiherin
# The Faceless Regent, der Meister am Court of Masks. Er hat nie ein Gesicht gehabt, nur geliehene.
# 1 die weisse Maske: er wartet und antwortet. Wer in seine Verbeugung schlaegt, bekommt den Hieb zurueck, wer wartet, findet ihn offen. 2 die rote Maske: schwer, und der Hof teilt sich. 3 gar keines mehr: drei Masken kreisen um ihn, und vor jeder Kette setzt er eine auf
const WEISS_ := [[["quer", .58], ["quer", .42], ["hoch", .5]], [["beuge", 1.75]], [["zug", .84], ["quer", .46]], [["stich", .98]], [["beuge", 1.5], ["zug", .5]], [["quer", .5], ["quer", .36], ["quer", .36]]]
const ROT_ := [[["hoch", .72], ["hoch", .56], ["feger", .92]], [["teilung", 1.25]], [["sturz", 1.15]], [["feger", .9], ["hoch", .6]], [["zug", .74], ["sturz", 1.]], [["teilung", 1.1], ["zug", .6]]]
const FUCHS_ := [[["federn", .6], ["federn", .42]], [["zug", .62], ["zug", .4], ["zug", .4]], [["tanz", .66], ["federn", .46]], [["federn", .52], ["zug", .48], ["quer", .38]]]
var maske := "noh"; var kreist: Array[MeshInstance3D] = []; var flaeche: MeshInstance3D; var fO := Vector3.ZERO; var fW := 0.; var fS := 1.; var fB := 0.; var gereizt := false; static var _fq: PlaneMesh
func _ketten() -> Array: return [WEISS_, ROT_, {"noh": [[["quer", .44], ["quer", .31], ["quer", .31], ["zug", .5]], [["beuge", 1.3], ["zug", .44]], [["stich", .82], ["quer", .38]]], "oni": [[["teilung", .98]], [["hoch", .58], ["feger", .78], ["sturz", .95]], [["sturz", .96], ["teilung", .92]]], "fuchs": FUCHS_ + [[["sturm", .8]]]}[maske]][abschnitt]
func _weit(k: String) -> float: return 12. if k in ["teilung", "beuge"] else super(k)
func _gestalt() -> void:
	super(); rang = 15; wer = 36; titel = "THE FACELESS REGENT"; leben_ = [86., 96., 82.]; punkte = 3; punkteMax = 3; musik_ = "regent"; ton_ = Vector3(.72, .8, 1.15); flug = "fuchsfeuer"; fallart = "fuchsfeuer"; fest = FEST + ["beuge", "teilung"]; satz["beuge"] = (Posen.reiher["zug"] as Dictionary).duplicate(); satz["teilung"] = Posen.reiher["sturm"]
	lebenMax = _kraft(0); leben = lebenMax; _gesicht(); setze("da", 0.); scale = Vector3.ONE * 1.3; griffweite = -.16; dick = .58; fern = 4.2; tempo_ = 4.8; spitze = 1.2; for k: String in ["regent2", "regent3", "regent4"]: Modell.netz("samurai_regent+kopf_" + k, Modell.misch("samurai_regent", "kopf_" + k), true)
	for a: String in Hof.ARTEN: var k := MeshInstance3D.new(); k.mesh = Hof.netz(a); k.material_override = material(); k.top_level = true; k.visible = false; add_child(k); Hof.faerbe(k, a); kreist.append(k)
func _gesicht() -> void:
	tausche("samurai_regent", "kopf_regent" + {"noh": "", "oni": "2", "fuchs": "3", "": "4"}[maske], "zepter"); setze("akzent", {"noh": Vector3(.56, .3, .86), "oni": Vector3(.86, .1, .1), "fuchs": Vector3(.96, .62, .14), "": Vector3(.95, .7, .3)}[maske]); setze("glut", Hof.TON[maske] if maske != "" else Vector3(1., .8, .4)); ton_ = Hof.TON[maske] if maske != "" else Vector3(1., .8, .4)
func _stiebe(o: Vector3, zahl: int, kraft := 1.) -> void: for i in clampi(zahl / 8, 1, 4): sp.blut.stoss(o + Blut.zufall() * .3 * kraft, Vector3.UP, 1.5 * kraft, false, .45); sp.funke(o + Blut.zufall() * .5 * kraft, .9 * kraft, ton_)
func auftritt() -> void: super(); sp.ninja.unverwundbar = 3.6; sp.auftritt("regent", self)
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; n.unverwundbar = maxf(n.unverwundbar, .3); yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.)); var hin := o; var k := global_transform * D[KOPF].origin
	match szene:
		"auftritt":      # erst kreisen nur drei Masken in der Luft. Dann steht jemand darunter
			luft = 0.; setze("da", smoothstep(1.1, 1.9, t)); zeigt = t > 1.8; if _bei(.2): sp.klang.spiel("gong", o, -6., 1.3)
			for i in 3: if _bei(.3 + .22 * i): sp.klang.spiel("knack", k, -3., .9 + .2 * i); sp.funke(k + Vector3(.9 * (i - 1), .2, 0), 2., Hof.TON[Hof.ARTEN[i]])
			if _bei(1.5): sp.klang.spiel("einzug", k, 0., .8); sp.druckwelle(o, 3., ton_, .6, true); sp.ruettel = .5; _stiebe(k, 20, 1.2)
			if _bei(1.9): sp.anzeige.boss("THE FACELESS REGENT", "Lend me yours."); sp.anzeige.einbl.zeige(37, false, true); sp.klang.spiel("gong", o, 0., .6); sp.klang.ziel = 1.
			if t > 3.4: _los(); warte = .6; sp.vor("regent")
		"maske":
			hin = von + ziel * 1.8 * (1. - exp(-t * 4.)); if _bei(.1): _weg()
			if _bei(.5): sp.blicke(Vector3(o.x, 0, o.z + .3), 1.9, -24., 9.5)
			if _bei(.75): sp.hof.wirf(k, maske, ziel.rotated(Vector3.UP, .8)); maske = ""; _gesicht(); sp.klang.spiel("bruch", k, 1., 1.3)
			if _bei(1.3):
				if abschnitt == 1: maske = "oni"; _gesicht()
				wer = 37 if abschnitt == 1 else 39; sp.klang.spiel("spalt", k, 0., 1.1); sp.klang.spiel("einzug", k, 2., .7); sp.funke(k + Vector3(0, .2, 0), 3.6, ton_); sp.stopp = .1; sp.umkehr = .08; sp.umkehrTon = Vector3(1., .6, .5) if abschnitt == 1 else Vector3(1., .9, .6); sp.anzeige.einbl.zeige(38 if abschnitt == 1 else 40, false, true); _stiebe(k, 34, 1.5)
			if _bei(1.9): sp.druckwelle(o, 4.4, ton_, .6, true); sp.klang.spiel("welle", o, 2., .9); _rufe(2 if abschnitt == 1 else 1)
			if t > 2.7: _los(); warte = .7
	altT = t; return (hin - o) / maxf(dt, .001)
# Leere Gewaender loesen sich aus den Vorhaengen. Sie wollen die Maske, die er gerade verloren hat
func _rufe(zahl: int) -> void:
	for i in zahl:
		var g := Hoefling.new(); g.sp = sp; g.maske = ""; var w := PI * (.2 + .6 * i) + randf_range(-.2, .2); var o := sp.halte(Vector3(cos(w) * 7.4, 0, -sin(w) * 6.4), .8); o.y = 0.; sp.add_child(g); g.global_position = o; g.yaw = Ninja.winkel(sp.ninja.global_position - o); sp.gegner.append(g); sp.blut.stoss(o + Vector3(0, 1., 0), Vector3.ZERO, 2.2, false, .5); sp.druckwelle(o, 1.5, ton_, .45, true)
func _alle_weg() -> void: for g: Variant in sp.gegner.duplicate(): if is_instance_valid(g) and g is Hoefling and g.zustand != TOT: (g as Hoefling).stirb(Basis(Vector3.BACK, .3), 1.1, (g.global_position - global_position).normalized(), .4, 0.)
func vollstreckt(f: Dictionary) -> void: _weg(); _ohne(); super(f); _alle_weg()
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void: _weg(); _ohne(); super(ebene, hoehe, d, wucht, wart); _alle_weg()
func _exit_tree() -> void: _weg(); _ohne()
func _ohne() -> void:
	for m in kreist: if is_instance_valid(m): m.queue_free()
	kreist.clear()
func brich() -> void: super(); _weg()
func _weg() -> void:
	if is_instance_valid(flaeche): flaeche.queue_free()
	flaeche = null; fB = 0.
# In der dritten Phase liegt das naechste Gesicht schon auf, bevor er sich ruehrt: so weiss man, was kommt
func _los() -> void:
	super(); gereizt = false; _weg(); if abschnitt < 2 or zustand == TOT: return
	var A := Hof.ARTEN.filter(func(a: String) -> bool: return a != maske); maske = A.pick_random(); _gesicht(); warte = maxf(warte, .45); setze("da", 1.); var k := global_transform * D[KOPF].origin; sp.funke(k, 2., ton_); sp.klang.spiel("knack", k, -4., 1.3)
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void:
	if schlagart == "beuge" and eigen and zustand == AUS and t > .28:      # in die Verbeugung geschlagen
		if gereizt: return
		gereizt = true; var k := global_position + Vector3(0, 1.4, 0); sp.klang.spiel("parade", k, 2., .7); sp.klang.spiel("gong", k, -4., 1.6); sp.funke(k, 2.8, Hof.TON["noh"]); sp.stopp = .08; sp.ninja.abgelenkt((sp.ninja.global_position - global_position).normalized()); kettenI = 0; kette = [["zug", .5], ["quer", .36]]; _hole_aus(); return
	super(schaden, richtung, hiebdir, ebene, hoehe, wucht)
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart == "beuge":
		dreh_ = 5.; if _bei(.28): sp.druckwelle(global_position, 2.4, Hof.TON["noh"], .6, true); sp.klang.spiel("ting", global_position, 0., .6)
		if _bei(.9): sp.druckwelle(global_position, 2.4, Hof.TON["noh"], .6, true)
		altT = t; if t > ausT: haltung -= 5.; haltungT = 2.; var d := (global_position - sp.ninja.global_position).normalized(); sp.klang.spiel("bruch", global_position, -6., 1.5); sp.funke(global_position + Vector3(0, 1.4, 0), 1.6, Spiel.JADE); _nach_beuge(d)
		return Vector3.ZERO
	if schlagart == "teilung":
		direkt = true; luft = .7 * smoothstep(.1, 1., t / ausT); dreh_ = 4.; if _bei(.05): _lege_flaeche(ausT)
		if is_instance_valid(flaeche): flaeche.set_instance_shader_parameter("t", clampf(t / ausT, 0., 1.))
		altT = t; if t > ausT: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; treff = 0
		return Vector3.ZERO
	return super(dt, ab, r)
func _nach_beuge(d: Vector3) -> void:
	if haltung <= 0.: brich(); return
	if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus(); return
	zustand = PRALL; t = -.35; start = p.duplicate(); start[Posen.DR] = 0.; mische = 0.; v = d * 1.5; eigen = false; schlagart = "hoch"
func _lege_flaeche(_d: float) -> void:
	_weg(); if _fq == null: _fq = PlaneMesh.new(); _fq.size = Vector2.ONE * 48.; _fq.material = Bilder.stoff("haelfte", 0)
	var n := sp.ninja.global_position; n.y = 0.; fW = randf() * TAU; var q := Vector3.RIGHT.rotated(Vector3.UP, fW); if n.length() > 3.: q = -n.normalized().rotated(Vector3.UP, randf_range(-.7, .7)); fW = atan2(-q.z, q.x)      # zur Mitte hin bleibt immer Platz
	fO = n + q * randf_range(1.2, 1.8); fS = -1.; if abschnitt > 1: fO += Vector3.FORWARD.rotated(Vector3.UP, fW) * 1.4 * (1. if randf() < .5 else -1.); var lo := (n - fO) * Basis(Vector3.UP, fW); fS = signf(lo.x * lo.z)
	flaeche = MeshInstance3D.new(); flaeche.mesh = _fq; flaeche.top_level = true; flaeche.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(flaeche); flaeche.global_transform = Transform3D(Basis(Vector3.UP, fW), Vector3(fO.x, .1, fO.z)); flaeche.set_instance_shader_parameter("viertel", float(abschnitt > 1)); flaeche.set_instance_shader_parameter("seite", fS); flaeche.set_instance_shader_parameter("t", 0.); flaeche.set_instance_shader_parameter("blitz", 0.); flaeche.set_instance_shader_parameter("rand", Spiel.RAND + .6); sp.klang.spiel("zieh", n, 0., .6)
func getroffen_(o: Vector3) -> bool: var lo := (o - fO) * Basis(Vector3.UP, fW); return (lo.x * lo.z if abschnitt > 1 else lo.x) * fS > 0.
func schlaege() -> int: return 2 + int(abschnitt > 1)
const SCHLAGT := .82
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart != "teilung": return super(dt, ab, r)
	direkt = true; luft = .7 + .08 * sin(t * 5.); dreh_ = 0.; var n := sp.ninja
	if treff < schlaege() and t >= .04 + SCHLAGT * treff and is_instance_valid(flaeche):
		treff += 1; fB = 1.; var o := n.global_position; sp.klang.spiel("wumm", o, 1., .8); sp.klang.spiel("iai", o, -1., .7); sp.klang.spiel("bruch", o, -5., .8); sp.ruettel = maxf(sp.ruettel, .8); sp.stopp = .05
		if getroffen_(o):
			if n.zustand == Ninja.SPRUNG: sp.knapp()
			elif n.unverwundbar <= 0.: n.treffer(global_position, 1)
		for i in 7: var w := Vector3(randf_range(-9., 9.), .2, randf_range(-9., 9.)); if w.length() < Spiel.RAND and getroffen_(w): sp.funke(w, 1.6, Vector3(1., .5, .06)); sp.blut.stoss(w, Vector3.UP, 1.2, false, .35)
	if is_instance_valid(flaeche):
		if fB > 0.: fB = maxf(0., fB - dt * 4.5); flaeche.set_instance_shader_parameter("blitz", fB); if fB <= 0. and treff < schlaege(): fS = -fS; flaeche.set_instance_shader_parameter("seite", fS)
		if fB <= 0.: flaeche.set_instance_shader_parameter("t", clampf(1. - (.04 + SCHLAGT * treff - t) / SCHLAGT, 0., 1.)); flaeche.visible = treff < schlaege()
	altT = t; if treff >= schlaege() and t > SCHLAGT * (schlaege() - 1) + .45:
		_weg(); luft = 0.; direkt = false; getan = true
		if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
		else: _los()
	return Vector3.ZERO
func _pose_eigen() -> PackedFloat32Array:
	if schlagart == "beuge" and zustand == AUS: var q := Bewegung.misch(start, Posen.h(Posen.reiher["ruhe"], {"HY": -.16, "HN": 34, "BN": 24, "KN": 30}), smoothstep(0., .3, t)); return q
	if schlagart == "teilung": var W := Posen.reiher; return Bewegung.misch(start, W["fluegel"], smoothstep(0., .5, t / maxf(ausT, .1)) if zustand == AUS else 1.)
	return super()
func gefaehrlich() -> bool: return true if schlagart == "teilung" and zustand in [AUS, SCHLAG] else false if schlagart == "beuge" else super()
func rest() -> float:
	if eigen and schlagart == "beuge": return 9.
	if eigen and schlagart == "teilung":
		if not getroffen_(sp.ninja.global_position) == (fB <= 0.): return 9.
		return ausT - t + .04 if zustand == AUS else .04 + SCHLAGT * treff - t if treff < schlaege() else 9.
	return super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart == "teilung" else super(o)
func _process(dt: float) -> void:
	super(dt); if kreist.is_empty(): return
	var h := (global_transform * D[KOPF]).origin; var auftr := szene == "auftritt" and zustand == EIGEN
	for i in 3:
		var a: String = Hof.ARTEN[i]; var m := kreist[i]; var da := (auftr and t > .3 + .22 * i or zustand != EIGEN and not auftr or szene == "maske" and abschnitt == 2 and t > 1.3) and a != maske and (abschnitt != 1 or a != "noh") and zustand != TOT or auftr and t > .3 + .22 * i and t < 1.5
		m.visible = da and visible and not fort_; var w := sp.zeit * (1.2 + .5 * abschnitt) + TAU * i / 3.; var R := 1.05 if not auftr else lerpf(1.7, 1.05, smoothstep(.8, 1.6, t)); m.global_transform = Transform3D(Basis(Vector3.UP, w + PI / 2.).scaled(Vector3.ONE * 1.5), h + Vector3(cos(w) * R, .25 + .1 * sin(w * 2.), -sin(w) * R))
