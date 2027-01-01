class_name Puppenspieler extends Reiherin
# The Puppeteer, der Meister des Shadow Theatre. Solange eine Puppe steht, fangen ihre Faeden jeden Hieb fuer ihn ab. Haengen alle oder sind sie zerschnitten, steht er allein auf der Buehne
# Phase 2: der Schleier faellt, und er holt die Huellen von The Heron und The Shade nach
const ABLAUF_P := [
	[[["quer", .58], ["hoch", .52]], [["zug", .88]], [["federn", .74]], [["feger", 1.05]], [["faeden", 1.]], [["tanz", .84]]],
	[[["zug", .74], ["zug", .46]], [["federn", .6], ["federn", .44]], [["faeden", .84], ["zug", .6]], [["quer", .48], ["quer", .34], ["feger", .95]], [["sturz", 1.15]], [["tanz", .7], ["federn", .5]]],
	[[["zug", .64], ["zug", .4], ["feger", .85]], [["faeden", .74], ["federn", .5]], [["quer", .42], ["quer", .3], ["quer", .3], ["sturz", 1.]], [["tanz", .6], ["zug", .5], ["faeden", .74]]]]
const FERN_P := [[["federn", .9]], [["faeden", 1.1]], [["faeden", 1.]]]
var truppe: Array[Puppe] = []; var schnuere: Array[MeshInstance3D] = []; var linien_: Array[Dictionary] = []; var allein := 0.; var rufe := 0; static var _lq: PlaneMesh
func _ketten() -> Array: return (FERN_P if fass == null else [[["hand", 1.]], [["faeden", 1.]], [["hand", .9]]]) if steht() and probe == "" else ABLAUF_P[abschnitt]
func _weit(k: String) -> float: return 12. if k in ["faeden", "ruf"] else super(k)
func _gestalt() -> void:
	super(); rang = 9; wer = 22; titel = "THE PUPPETEER"; leben_ = [80., 88., 66.]; punkte = 3; punkteMax = 3; musik_ = "spieler"; ton_ = Vector3(1., .8, .4); flug = "kunai"; fest = FEST + ["faeden", "ruf"]; satz["faeden"] = Posen.reiher["federn"]; satz["ruf"] = Posen.reiher["sturm"]
	lebenMax = _kraft(0); leben = lebenMax; tausche("samurai_spieler", "kopf_spieler", "kreuz"); setze("akzent", Vector3(.92, .66, .26)); setze("glut", Vector3(1., .8, .36)); setze("da", 0.); scale = Vector3.ONE * 1.24; griffweite = .1; fern = 4.4
	Modell.netz("samurai_spieler+kopf_spieler2", Modell.misch("samurai_spieler", "kopf_spieler2"), true); Puppe.faedeln(self, schnuere, 2)
# Steht noch eine Puppe, die nicht in den Faeden haengt?
func steht() -> bool: return truppe.any(func(g: Variant) -> bool: return is_instance_valid(g) and g.zustand != TOT and not g.todgeweiht and not g.haengt())
func _stiebe(o: Vector3, zahl: int, kraft := 1.) -> void: for i in clampi(zahl / 8, 1, 4): sp.blut.stoss(o + Blut.zufall() * .3 * kraft, Vector3.UP, 1.6 * kraft, false, .45)
func auftritt() -> void: super(); sp.blicke(Vector3(0, 0, -3.), 3.2, -24., 11.); sp.ninja.unverwundbar = 3.4
func rufe_(G: Array) -> void:
	truppe = truppe.filter(func(g: Variant) -> bool: return is_instance_valid(g) and g.zustand != TOT and not g.todgeweiht); rufe += 1
	for i in G.size():
		var g := Puppe.new(); g.sp = sp; g.gestalt = G[i]; var w := PI * (.25 + .5 * i) + randf_range(-.2, .2); var o := sp.halte(Vector3(cos(w) * 4.6, 0, sin(w) * 2.4 - .8), .8); if o.distance_to(sp.ninja.global_position) < 2.: o = sp.halte(-o, .8)
		sp.add_child(g); g.global_position = o; g.yaw = Ninja.winkel(sp.ninja.global_position - o); sp.gegner.append(g); truppe.append(g); sp.blut.stoss(o + Vector3(0, 1., 0), Vector3.ZERO, 2.4, false, .5); sp.druckwelle(o, 1.5, ton_, .45, true)
	sp.klang.spiel("einzug", global_position, -1., 1.1); allein = 0.
func _trupp() -> Array: return [["schatten"], ["reiher"], ["reiher", "schatten"]][rufe % 3] if fass != null else ["", ""] if abschnitt == 0 else ([["reiher"], ["schatten"], ["reiher", "schatten"]][mini(rufe - 1, 2)] if rufe > 0 else ["reiher"])
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; n.unverwundbar = maxf(n.unverwundbar, .3); yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.)); var hin := o
	match szene:
		"auftritt":      # erst haengen zwei Puppen im Licht, dann merkt man, dass hinter ihnen jemand steht
			if _bei(.25): rufe_(["", ""]); for g in truppe: g.warte = 3.5
			setze("da", smoothstep(1., 1.7, t)); zeigt = t > 1.6; luft = 0.
			if _bei(1.6): sp.anzeige.boss("THE PUPPETEER", "Cut the strings, or nothing stays down."); sp.anzeige.einbl.zeige(23, false, true); sp.klang.spiel("gong", o, 0., .8); sp.klang.ziel = 1.
			if t > 3.3: _los(); warte = 2.; sp.vor("puppeteer")
		"maske":
			hin = von + ziel * 1.8 * (1. - exp(-t * 4.)); if _bei(.1): _alle_weg()
			if _bei(.6): sp.blicke(Vector3(o.x, 0, o.z + .3), 1.9, -24., 9.5)
			if _bei(1.2):
				var k := global_transform * D[KOPF].origin; wer = 23; tausche("samurai_spieler", "kopf_spieler2", "kreuz"); sp.funke(k + Vector3(0, .2, 0), 3.2, ton_); sp.klang.spiel("laut_papier", k, 3., .8); sp.klang.spiel("spalt", k, 0., 1.1); sp.stopp = .1; sp.umkehr = .08; sp.umkehrTon = Vector3(1., .9, .7); sp.anzeige.einbl.zeige(24, false, true); _stiebe(k, 34, 1.5)
			if _bei(1.9): sp.druckwelle(o, 4., ton_, .6, true); sp.klang.spiel("welle", o, 2., 1.1); rufe = 1; rufe_(["reiher"])
			if t > 2.7: _los(); warte = 1.
	altT = t; return (hin - o) / maxf(dt, .001)
func _alle_weg() -> void: for g: Variant in truppe.duplicate(): if is_instance_valid(g): (g as Puppe).reisst(((g as Puppe).global_position - global_position).normalized())
func vollstreckt(f: Dictionary) -> void: _weg(); super(f); _alle_weg()
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void: _weg(); super(ebene, hoehe, d, wucht, wart); _alle_weg()
func brich() -> void: super(); _weg()
func _weg() -> void:
	for l in linien_: if is_instance_valid(l["m"]): (l["m"] as Node).queue_free()
	linien_.clear(); for m in schnuere: m.visible = false
func _waehle_kette() -> void:
	if probe == "" and not steht() and allein > (8.5 if abschnitt == 0 else 7.): kettenI = 0; kette = [["ruf", 1.15]]; return
	super()
# Mit stehenden Puppen bleibt er hinten und zieht
func _lenke(soll: Vector3, ab: float, r: Vector3) -> Vector3: return soll if not steht() or marke else r * clampf((ab - 7.2) * 1.5, -2.6, 2.4) + Vector3(-r.z, 0, r.x) * seit * .9
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart == "faeden":
		dreh_ = 6. if t < ausT * .7 else 0.; var za := 2 + abschnitt + int(not steht())
		for i in za: if _bei(.1 + .16 * i): _faden_(i)
		for l in linien_: (l["m"] as MeshInstance3D).set_instance_shader_parameter("t", clampf(t / ausT, 0., 1.))
		altT = t; if t > ausT: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; treff = 0
		return Vector3.ZERO
	if schlagart == "ruf":
		direkt = true; luft = .5 * smoothstep(.1, 1., t / ausT); dreh_ = 4.; if _bei(.1): sp.klang.spiel("zieh", global_position, 0., .6)
		altT = t; if t > ausT: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); getan = true; abgelenkt_ = false; rufe_(_trupp())
		return Vector3.ZERO
	return super(dt, ab, r)
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart == "faeden":
		dreh_ = 0.; for i in linien_.size(): if _bei(.03 + .17 * i): _schneidet(linien_[i]); treff = i + 1
		if treff >= linien_.size(): getan = true
		altT = t; if zustand != SCHLAG: return Vector3.ZERO
		if getan and t > .17 * linien_.size() + .2: _weg(); if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
		if zustand == SCHLAG and getan and linien_.is_empty() and t > .17 * treff + .5: _los()
		return Vector3.ZERO
	if schlagart == "ruf": direkt = true; luft = maxf(0., .5 - t * 2.); dreh_ = 0.; if t > .7: direkt = false; luft = 0.; _los(); warte = 1.2
	if schlagart == "ruf": return Vector3.ZERO
	return super(dt, ab, r)
# Ein Faden spannt sich quer ueber die Buehne, durch den Ort, an dem der Ninja steht. Golden: nur ausweichen
func _faden_(i: int) -> void:
	if _lq == null: _lq = PlaneMesh.new(); _lq.size = Vector2(26., 1.6); _lq.material = Bilder.stoff("linie", 0)
	var o := sp.ninja.global_position + sp.ninja.v * .15; o.y = 0.; var d := Vector3.RIGHT.rotated(Vector3.UP, [.3, -.9, 1.45, -.2][i % 4] + randf_range(-.25, .25)); var m := MeshInstance3D.new(); m.mesh = _lq; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.top_level = true; add_child(m)
	m.global_transform = Transform3D(Basis(Vector3.UP, atan2(-d.z, d.x)), Vector3(o.x, .11, o.z)); m.set_instance_shader_parameter("t", .3); m.set_instance_shader_parameter("riss", Vector3(0, 0, 99.)); linien_.append({"o": o, "d": d, "m": m}); sp.klang.spiel("ting", o, -4., 1.2 + .15 * i)
func _ab(l: Dictionary, o: Vector3) -> float: var r := o - (l["o"] as Vector3); r.y = 0.; return absf(r.cross(l["d"]).y)
func _schneidet(l: Dictionary) -> void:
	var d: Vector3 = l["d"]; var h := Hieb.neu(sp, self, Basis(Vector3.UP, Ninja.winkel(d)), .7, 0, 0, 1, .7, .4, 24.); h.wer = null; h.faerbe(Spiel.GOLD); h.global_position = (l["o"] as Vector3) + Vector3(0, .6, 0) - d * 12.; sp.klang.spiel("iai", l["o"], -2., 1.25); sp.ruettel = minf(sp.ruettel + .25, .8)
	(l["m"] as Node3D).visible = false; if _ab(l, sp.ninja.global_position) < .75: sp.ninja.treffer(l["o"], 1)
func gefaehrlich() -> bool: return true if schlagart == "faeden" and zustand in [AUS, SCHLAG] else super()
func rest() -> float:
	if eigen and schlagart == "ruf": return 9.
	if eigen and schlagart == "faeden":
		if treff >= linien_.size() and zustand == SCHLAG or linien_.is_empty(): return 9.
		var w := 9.; for i in linien_.size(): if i >= treff and _ab(linien_[i], sp.ninja.global_position) < 1.: w = minf(w, (ausT - t if zustand == AUS else -t) + .03 + .17 * i)
		return w
	return super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart in ["faeden", "ruf"] else super(o)
# Die Faeden fangen ab, was ihm gilt
func treffer(schaden: float, richtung: Vector3, hiebdir: Vector3, ebene: Basis, hoehe: float, wucht: float) -> void:
	if steht() and zustand not in [OFFEN, PRALL]: schaden *= .18; sp.druckwelle(global_position + Vector3(0, 1.2, 0), 1.1, ton_, .3); sp.klang.spiel("ting", global_position, -4., 1.6); if sp.anzeige.has_method("gelernt"): sp.anzeige.gelernt("faeden")
	super(schaden, richtung, hiebdir, ebene, hoehe, wucht)
func _process(dt: float) -> void:
	super(dt); if zustand in [TOT, EIGEN] or todgeweiht: for m in schnuere: m.visible = false
	if zustand == TOT or todgeweiht: return
	allein = 0. if steht() else allein + dt; var i := 0
	for g: Variant in truppe:      # vom Kreuz zu jeder stehenden Puppe laeuft ein Faden
		if i < schnuere.size() and is_instance_valid(g) and g.zustand != TOT and not g.todgeweiht and not g.haengt() and zeigt: schnuere[i].visible = true; Puppe.spanne(schnuere[i], global_transform * (griff + klinge * 1.), g.global_transform * g.D[BRUST].origin, .8); i += 1
	while i < schnuere.size(): schnuere[i].visible = false; i += 1
