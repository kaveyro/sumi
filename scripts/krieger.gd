class_name Krieger extends Samurai
# Krieger mit eigenen Waffen: Speer (haelt auf Abstand), Bogen (schiesst, Pfeile lassen sich zurueckschlagen), Torschild (von vorn dicht).
# Dazu alles, was fliegt: Geschosse und fallende Pfeile. Davon lebt auch The Heron, siehe reiher.gd
enum {SPEER, BOGEN, TOR}
const FIGUR := [["samurai_speer", "kopf_speer", "yari"], ["samurai_bogen", "kopf_bogen", "yumi"], ["samurai_schild", "kopf_schild", "katana"]]
const FARBE := [Vector3(.66, .76, .1), Vector3(.92, .66, .3), Vector3(.92, .4, .16)]; const AUGE := [Vector3(.9, 1., .2), Vector3(1., .72, .1), Vector3(1., .5, .06)]
const GOLDEN := ["stich", "feger", "stoss", "ramme", "regen", "sturz", "sturm", "blitz", "wirbel_", "echo", "sog", "kreuz", "fang", "hand", "dreifach"]
const REIHE := [
	[[["stech", .74]], [["stech", .7], ["stech", .44]], [["weit", .86], ["stech", .54]], [["stech", .66], ["stech", .4], ["weit", .7]], [["stoss", 1.1]]],
	[[["pfeil", 1.05]], [["pfeil", 1.], ["pfeil", .5]], [["pfeil", .95], ["pfeil", .46], ["pfeil", .46]], [["regen", 1.1]]],
	[[["hoch", .74]], [["rempel", .62], ["hoch", .54]], [["rempel", .58], ["quer", .52]], [["ramme", 1.1]]]]
const WEITE := {"stech": 3.7, "weit": 3.6, "stoss": 5.6, "stiel": 2.3, "pfeil": 11., "regen": 11., "tritt": 2.4, "rempel": 2.7, "ramme": 7., "hoch": 2.7, "quer": 2.7}
const EIGENE := ["pfeil", "regen", "tritt", "ramme"]; const RENNT := 11.5
var typ := SPEER; var geschosse: Array[Dictionary] = []; var faelle: Array[Dictionary] = []; var fremd := false; var fremdGold := false; var schild := MeshInstance3D.new(); var schildDa := false; var offenT := 0.; var faden: Array[MeshInstance3D] = []; var pfeilM := MeshInstance3D.new(); var spann := 0.; var fehl := false; static var _dq: PlaneMesh; static var _fs: StandardMaterial3D

func _gestalt() -> void:
	var st := sp.lauf.st(); wer = 5 + typ; var F: Array = FIGUR[typ]; punkte = 1; punkteMax = 1; blockMax = randi_range(1, 3); ruhe = "ruhe"
	match typ:
		SPEER: S_ = Posen.speer; satz = Posen.speer; auf = false; griffweite = .5; spitze = 1.35; lebenMax = 9.5 + st * .9; fern = randf_range(3.8, 4.5); tempo_ = 4.8; wende = .8; halt = 2.1
		BOGEN: S_ = Posen.bogen; satz = Posen.bogen; lebenMax = 6. + st * .7; fern = randf_range(6.2, 7.4); sicht = 12.; tempo_ = 4.4; spitze = .9
		TOR: S_ = Posen.tor; satz = Posen.tor; helm = true; lebenMax = 11. + st * .9; fern = 3.1; tempo_ = 3.9; wende = .3; zaeh = .2; blockMax = randi_range(2, 4); schildDa = true
	lebenMax *= zf(); leben = lebenMax; bau(F[0], F[1], F[2]); scale = Vector3.ONE * ([1.02, .98, 1.1][typ] + randf_range(-.02, .02))
	for m: MeshInstance3D in [schild, pfeilM]: m.material_override = material(); add_child(m)
	schild.visible = typ == TOR; if typ == TOR: schild.mesh = Modell.netz("torschild", Modell.lade("torschild"))
	pfeilM.visible = false; if typ == BOGEN: pfeilM.mesh = Modell.netz("pfeil", Modell.lade("pfeil")); _sehne()
	setze("saat", saat); setze("da", 0.); setze("akzent", FARBE[typ]); setze("glut", AUGE[typ])
func setze(n: String, w: Variant) -> void:
	super(n, w); for m: MeshInstance3D in [schild, pfeilM]: if m.mesh != null: m.set_instance_shader_parameter(n, w)

# ---- Wann und womit
func gerade() -> bool: return schlagart in ["stich", "stech", "stoss", "pfeil", "ramme", "zug"]
func gefaehrlich() -> bool: return fremdGold if fremd else schlagart in GOLDEN
func naehe() -> float: return WEITE.get(kette[0][0], 2.95)
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .8]]; return
	var ab := global_position.distance_to(sp.ninja.global_position); if typ == BOGEN and ab < 2.9: kette = [["tritt", .52]]; return
	if typ == SPEER and ab < 2.1: kette = [["stiel", .5], ["weit", .66]]; return
	kette = ((REIHE[typ] as Array).filter(func(k: Array) -> bool: return sp.haerte() >= .9 or not k.any(func(x: Array) -> bool: return x[0] in GOLDEN)).pick_random() as Array).duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [[["stiel", "tritt", "rempel" if schildDa else "quer"][typ], .46]]
func _hole_aus(schnell := 1.) -> void:
	if kette.is_empty(): _waehle_kette()
	direkt = false; luft = 0.; fehl = false; eigen = kette[kettenI][0] in EIGENE; super(schnell)
func _los() -> void: super(); eigen = false; direkt = false; luft = 0.; start[Posen.DR] = 0.; if typ == BOGEN: warte = randf_range(.9, 1.9)
func brich() -> void: super(); eigen = false; direkt = false; luft = 0.; start[Posen.DR] = 0.; if schildDa: _schild_weg(-Ninja.richt(yaw))

# ---- Eigene Schlaege
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	dreh_ = 9. if t < ausT * .8 else 0.; var soll := Vector3.ZERO
	match schlagart:
		"pfeil": dreh_ = 0.; if t < ausT * .82: var n := sp.ninja; var z := n.global_position + n.v * (ab / 17.) * .55 - global_position; yaw = lerp_angle(yaw, Ninja.winkel(z), 1. - exp(-dt * 11.))
		"tritt": if ab > 1.9 and t < ausT * .7: soll = r * 2.4
		"ramme": dreh_ = 6. if t < ausT * .82 else 0.; if t < ausT * .6: soll = -r * .9
	if t > ausT: _schlaegt(ab)
	return soll
func _schlaegt(ab: float) -> void:
	zustand = SCHLAG; t = 0.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; ausfall = clampf(ab - 1.1, 0., weite()); var o := global_position
	match schlagart:
		"pfeil": getan = true; var d := Ninja.richt(yaw); schiesse(o + Vector3(0, 1.2, 0) + d * .7, d, 17., "pfeil"); sp.klang.spiel("hieb2", o, -3., 1.5); sp.klang.spiel("schritt1", o, -2., 1.9)
		"regen": sp.klang.spiel("hieb1", o, -3., 1.6)
		"tritt": sp.klang.spiel("hieb%d" % (randi() % 3), o, -8., 1.1); _hieb()
		"ramme": direkt = true; sp.klang.spiel("sprung", o, 0., .6); sp.klang.spiel("wumm", o, -4., 1.2)
func _hieb(breite := .5) -> void: var h := Hieb.neu(sp, self, Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, deg_to_rad(float(art["kipp"]))), float(art.get("hoehe", 1.15)), float(art["w0"]), float(art["w1"]), float(art["radius"]), breite, .26); if gefaehrlich(): h.faerbe(Spiel.GOLD)
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	dreh_ = 0.; var n := sp.ninja
	match schlagart:
		"pfeil":
			if kettenI + 1 < kette.size() and t > .24: kettenI += 1; _hole_aus()
			elif t > .6: _los()
		"regen":
			for i in 3: if t >= .12 + .34 * i and t - dt < .12 + .34 * i: falle(n.global_position + n.v * (.25 + .1 * i), .95, 1.35, "pfeil"); getan = true
			if t > 1.3: _los()
		"tritt":
			if t > float(art["treffer"]) and not getan: getan = true; sp.welt.faecher(global_position, yaw, -50., 50., float(art["radius"]) * .85); if ab < float(art["radius"]) + .25 and absf(angle_difference(Ninja.winkel(r), yaw)) < 1.: _trifft(n)
			if zustand != SCHLAG: return Vector3.ZERO
			if abgelenkt_ and t > .1: zustand = PRALL; t = 0.; start = p.duplicate(); mische = 0.; luft = 0.; direkt = false; return Vector3.ZERO
			if t > .24 and t < .66: direkt = true; var u := (t - .24) / .42; luft = 3.4 * u * (1. - u); return -Ninja.richt(yaw) * 10.5      # Satz nach hinten, zurueck auf Schussweite
			direkt = false; luft = 0.; if t > .85: _los(); warte = .35
			return Ninja.richt(yaw) * (ausfall / .1 if t < .1 else 0.)
		"ramme":
			if not getan and t < .85:
				if t < .3: yaw = lerp_angle(yaw, Ninja.winkel(r), 1. - exp(-dt * 1.6))
				var d := Ninja.richt(yaw); var o := global_position + d * RENNT * dt; if sp.halte(o, dick).distance_to(o) > .05 and t > .08: _anprall(); return Vector3.ZERO
				if fmod(t, .1) < dt: sp.schritt(self, int(t * 10.) % 2, 1.); sp.blut.stoss(global_position + Vector3(0, .1, 0), -d * 2., .9, false, .3)
				if ab < 1.35 and d.dot(r) > .25: getan = true; t = .85; _trifft(n); sp.klang.spiel("wumm", global_position, 0.)
				return d * RENNT
			if direkt: direkt = false; getan = true; fehl = true
			if t > 1.75: _los(); return Vector3.ZERO
			return Ninja.richt(yaw) * RENNT * exp(-(t - .85) * 7.) if t < 1.3 else Vector3.ZERO
	return Vector3.ZERO
# Gegen Mauer oder Fels gerannt: er steht benommen da
func _anprall() -> void: getan = true; direkt = false; var o := global_position; sp.klang.spiel("wumm", o, 3., .7); sp.klang.spiel("bruch", o, -4., .8); sp.ruettel = maxf(sp.ruettel, .8); sp.blut.stoss(o + Vector3(0, .8, 0), Vector3.ZERO, 2.6, false, .5); haltung -= 2.5; haltungT = 2.; zustand = PRALL; t = -.9; start = p.duplicate(); mische = 0.; eigen = false; offenT = 1.8; if haltung <= 0.: brich()
func _pose_eigen() -> PackedFloat32Array:
	if zustand == SCHLAG:
		if schlagart == "ramme" and not getan: var q := Posen.ablauf(start, art["keys"], t); return Koerper.gang(q, fposmod(t * 2.6, 1.), Vector3(0, 0, -1), 1.2, .2)
		return Posen.ablauf(start, art["keys"], t)
	if zustand != AUS: return p
	var q_ := Bewegung.misch(start, art["aus"], 1. - (1. - clampf(t / (ausT * .62), 0., 1.)) ** 3); if t > ausT * .7: q_[Posen.HW] += sin(t * 90.) * 1.
	return q_
func rest() -> float:
	var w := 9.; var n := sp.ninja.global_position
	for x in geschosse: if not x["zurueck"]: var z: Vector3 = n - (x["o"] as Vector3); z.y = 0.; var u := z.dot(x["d"]); if u > -.9 and (z - (x["d"] as Vector3) * u).length() < .9: w = minf(w, maxf(0., u - .5) / float(x["v"]))
	for x in faelle: if x["t"] < x["d"] and n.distance_to(x["o"]) < float(x["g"]) + .3: w = minf(w, float(x["d"]) - float(x["t"]))
	if w < 9.: return w
	var ab := global_position.distance_to(n)
	match schlagart if eigen else "":
		"pfeil": return ausT - t + ab / 17. if zustand == AUS else 9.
		"regen": return 9.
		"ramme": return ausT - t + maxf(0., ab - 1.35) / RENNT if zustand == AUS else (maxf(0., ab - 1.35) / RENNT if zustand == SCHLAG and not getan else 9.)
	return super()
func reicht(o: Vector3) -> bool:
	if not geschosse.is_empty() or not faelle.is_empty(): return true
	return true if eigen and schlagart in ["pfeil", "ramme"] else super(o)

# ---- Schild: von vorn kommt nichts durch. Offen ist er im Ruecken, nach einer Parade und nach verfehltem Ansturm
func deckt(von: Vector3) -> bool:
	if typ == BOGEN: return false
	if not schildDa: return super(von)
	if offenT > 0. or zustand in [PRALL, OFFEN, FINAL, TOT, EIGEN, WEH, KOMMT] or fehl or bann > 0.: return false
	var r := von - global_position; r.y = 0.; return Ninja.richt(yaw).dot(r.normalized()) > .05
func blockt(schaden: float, d: Vector3, kontert := true) -> bool:
	if schildDa and zustand in [AUS, SCHLAG]:      # mitten im eigenen Angriff laesst er sich nicht aus dem Tritt bringen
		haltung -= zaeh * schaden; haltungT = 1.6; zitter = .06; if haltung <= 0.: brich()
		return false
	return super(schaden, d, kontert)
func abgeprallt(d: Vector3, kraft: float) -> void:
	if fremd: return
	super(d, kraft); offenT = 1.1
func _schild_weg(d: Vector3) -> void:
	schildDa = false; schild.visible = false; wende = 1.; zaeh = .55; tempo_ = 4.6; var h := PackedVector3Array(); for x: float in [-.4, .4]: for y: float in [-.6, .6]: for z: float in [-.08, .1]: h.append(Vector3(x, y, z))
	sp.schnitt._koerper(schild.mesh, h, schild.global_transform.orthonormalized(), d * 2.5 + Vector3(randf_range(-1.5, 1.5), 4., 0), Vector3(randf_range(-5, 5), 3, randf_range(-5, 5)), 0., saat); sp.klang.spiel("spalt", global_position, 1., .7)
# Der Schild sitzt an der linken Hand, auch wenn die Bewegung aus der Aufnahme kommt
func _fein(q: PackedFloat32Array) -> PackedFloat32Array:
	if typ == BOGEN: q[Posen.ZH] = 0.
	if not schildDa: return q
	var P := Posen; q[P.ZH] = 0.; if zustand in [NAH, KREIS, KOMMT, BLOCK, AUS, SCHLAG] and not eigen and schlagart != "rempel" or zustand in [NAH, KREIS, KOMMT]: q[P.LX] = -.2; q[P.LY] = -.14 + (.1 if zustand == BLOCK else 0.); q[P.LZ] = .44; if zustand == SCHLAG or offenT > 0.: q[P.LX] = -.46; q[P.LZ] = .16; q[P.LY] = -.2
	return q
func _setze_waffen() -> void:
	var vor := Vector3(0, 0, -1)
	if schildDa:
		var h := D[HANDL].origin; var a := h - D[BRUST].origin; a.y = 0.; a = (a.normalized() * .8 + vor).normalized() if a.length() > .05 else vor; var ne := .1 + clampf(p[Posen.HN], 0., 40.) * .008; var y := (Vector3.UP - a * ne * -1.).normalized(); var x := y.cross(-a).normalized(); schild.transform = Transform3D(Basis(x, y, x.cross(y)), Vector3(h.x, clampf(h.y - .16, .66, 1.3), h.z) + a * .08)
	if typ != BOGEN: return
	var l := D[HANDL].origin; var r := D[HANDR].origin; var zieh := zustand == AUS and schlagart in ["pfeil", "regen"]; spann = move_toward(spann, 1. if zieh else 0., .12 if zieh else .5); var ziel := (l - r).normalized() if zieh else vor; var z := vor.lerp(ziel, spann).normalized(); var oben := Vector3(-.55, 1., .1).lerp(Vector3(.16, 1., 0), spann); var x := oben.cross(z).normalized(); var yy := z.cross(x).normalized()
	schwert.transform = Transform3D(Basis(x, yy, z), l); var ha := zieh and t > .12; pfeilM.visible = ha and netz.visible; if ha: var px := z.cross(yy).normalized(); pfeilM.transform = Transform3D(Basis(px, z, px.cross(z)), r - z * .03)
	var mitte := r if ha else schwert.transform * Vector3(0, .13, -.21); griff = r; klinge = z
	for i in 2: var e := schwert.transform * Vector3(0, .97 if i == 0 else -.71, -.21); var d := mitte - e; var q := d.cross(z); q = q.normalized() if q.length() > .01 else Vector3.RIGHT; faden[i].transform = Transform3D(Basis(q, d, q.cross(d.normalized())), (e + mitte) * .5)
static func sehnenstoff() -> StandardMaterial3D:
	if _fs == null: _fs = StandardMaterial3D.new(); _fs.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _fs.albedo_color = Color(.02, .02, .02)
	return _fs
func _sehne() -> void:
	for i in 2: var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(.011, 1., .011); b.material = sehnenstoff(); m.mesh = b; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); faden.append(m)

# ---- Anzeige: das Licht laeuft beim Speer nur ueber die Spitze, beim Bogen den Pfeil entlang
func _klinge_von() -> Vector3:
	if typ == SPEER: return griff if schlagart == "stiel" else griff + klinge * .55
	return griff
func _klinge_bis() -> Vector3:
	if typ == SPEER: return griff - klinge * .7 if schlagart == "stiel" else griff + klinge * 1.75
	return griff + klinge * (1.25 if typ == BOGEN else spitze * 1.3)
func _drohe(dt: float) -> void: super(dt); if typ == TOR: schild.material_overlay = netz.material_overlay

# ---- Was fliegt
func schiesse(o: Vector3, d: Vector3, tempo: float, art_: String) -> void:
	d.y = 0.; d = d.normalized(); var m := MeshInstance3D.new(); m.mesh = Modell.netz(art_, Modell.lade(art_)); m.material_override = material(); m.top_level = true; add_child(m); m.set_instance_shader_parameter("akzent", FARBE[1] if typ == BOGEN else Vector3.ONE); m.scale = Vector3.ONE
	var s := MeshInstance3D.new(); s.mesh = _kq; s.top_level = true; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.extra_cull_margin = 3.; add_child(s); geschosse.append({"o": o, "d": d, "v": tempo, "t": 0., "m": m, "s": s, "zurueck": false, "knapp": false, "art": art_, "vor": global_position, "bis": maxf(.35, (sp.ninja.global_position - global_position).length() / tempo + randf_range(-.06, .14)) if art_ == "brandseite" else 2.2}); _lege(geschosse.back())
func _lege(x: Dictionary) -> void:
	var o: Vector3 = x["o"]; var d: Vector3 = x["d"]; var q := d.cross(Vector3.UP).normalized(); var gr := 1.25; (x["m"] as Node3D).global_transform = Transform3D(Basis(q, d, q.cross(d)).scaled_local(Vector3.ONE * gr), o - d * .6 * gr); _stab(x["s"], o + d * .3, o - d * minf(3.2, .5 + float(x["t"]) * float(x["v"])), .2, 1., Spiel.JADE if x["zurueck"] else BLAU)
func _fliege(dt: float) -> void:
	var n := sp.ninja
	for i in range(geschosse.size() - 1, -1, -1):
		var x := geschosse[i]; n = sp.koop.nah(x["o"]); var d: Vector3 = x["d"]; x["t"] += dt; x["o"] += d * float(x["v"]) * dt; var o: Vector3 = x["o"]; var vor: Vector3 = x["vor"]; x["vor"] = o; var fort: bool = x["t"] > float(x["bis"]) and (not x["zurueck"] or x["t"] > 2.2)
		if x["zurueck"]:
			var z := global_position + Vector3(0, 1.2, 0) - o
			if z.length() < 1.1:
				fort = true; if lebt(): _zurueck(d, x)
			else: z.y = 0.; x["d"] = z.normalized()
		else:
			var nah := Spiel.streift(vor, o + d * .2, n.global_position, .5) and (n.global_position - vor).dot(d) > -.3
			if nah and n.zustand == Ninja.SPRUNG and not x["knapp"]:
				x["knapp"] = true
				if x["art"] == "pfeil" or i == 0: sp.knapp()
			elif nah and n.unverwundbar <= 0. and n.zustand != Ninja.FINAL and n.zustand != Ninja.TOT:
				fremd = true; if art.is_empty(): art = Posen.sam["quer"]
				match n.wehrt(self):
					1: n.geblockt(self); fort = true
					2: n.pariert(self); Waffenprobe.zaehl(sp, "pfeile"); x["zurueck"] = true; x["t"] = 0.; x["v"] = 27.; sp.schliff.geworfen(); sp.anzeige.gelernt("pfeil")
					_:
						fort = true; if n.treffer(o, 1): _sitzt(n)
				fremd = false
			if sp.draussen(o, 1.): fort = true
			for k: Array in sp.kreise: if Vector2(o.x - float(k[0]), o.z - float(k[1])).length() < float(k[2]) - .05: fort = true; sp.klang.spiel("schritt2", o, -6., 1.6); break
		if fort and x["art"] == "brandseite" and not x["zurueck"] and Brand.drin(sp): sp.glut.lege(o, .35)
		if fort: (x["m"] as Node).queue_free(); (x["s"] as Node).queue_free(); geschosse.remove_at(i)
		else: _lege(x)
	for i in range(faelle.size() - 1, -1, -1):
		var x := faelle[i]; n = sp.koop.nah(x["o"]); x["t"] += dt; var u: float = x["t"] / x["d"]; var o: Vector3 = x["o"]; (x["f"] as MeshInstance3D).set_instance_shader_parameter("t", clampf(u, 0., 1.)); (x["f"] as Node3D).visible = u < 1.
		for j in (x["p"] as Array).size(): var m: MeshInstance3D = x["p"][j]; var y := maxf(0., (float(x["d"]) - float(x["t"]) + .012 * j) * 34.); m.visible = y < 9.; var ri := Vector3(.16 * sin(j * 2.1), -1., .16 * cos(j * 1.7)).normalized(); var q := ri.cross(Vector3.RIGHT).normalized(); m.global_transform = Transform3D(Basis(q, ri, q.cross(ri)).scaled_local(Vector3.ONE * 1.2), o + Vector3(sin(j * 2.4), 0, cos(j * 2.4)) * float(x["g"]) * (.62 if j > 0 else 0.) + Vector3(0, y + .8, 0) - ri * y * 0.); m.set_instance_shader_parameter("da", 1. - smoothstep(float(x["d"]) + .7, float(x["d"]) + 1.1, float(x["t"])))
		if u >= 1. and not x["los"]:
			x["los"] = true; sp.klang.spiel("stich", o, -4., 1.2); sp.klang.spiel("wumm", o, -9., 1.3); sp.druckwelle(o, float(x["g"]), Spiel.GOLD, .3, true); if (x["p"] as Array).is_empty(): sp.fontaene(o)
			sp.ruettel = maxf(sp.ruettel, .3); if n.global_position.distance_to(o) < float(x["g"]) + .1: n.treffer(o, 1)
		if x["t"] > float(x["d"]) + 1.15: (x["f"] as Node).queue_free(); for m: Node in x["p"]: m.queue_free()
		if x["t"] > float(x["d"]) + 1.15: faelle.remove_at(i)
# Schatten am Boden, dann schlaegt es ein: nur ausweichen
func falle(o: Vector3, dauer: float, gr: float, art_: String) -> void:
	if _dq == null: _dq = PlaneMesh.new(); _dq.size = Vector2.ONE * 2.; _dq.material = Bilder.stoff("drohung", 0)
	o = sp.halte(o, .3); o.y = 0.; var f := MeshInstance3D.new(); f.mesh = _dq; f.top_level = true; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(f); f.global_transform = Transform3D(Basis().scaled(Vector3(gr, 1, gr)), o + Vector3(0, .1, 0)); var P := []
	for j in (5 if art_ != "" else 0): var m := MeshInstance3D.new(); m.mesh = Modell.netz(art_, Modell.lade(art_)); m.material_override = material(); m.top_level = true; m.visible = false; add_child(m); P.append(m)
	faelle.append({"o": o, "t": 0., "d": dauer, "g": gr, "f": f, "p": P, "los": false}); sp.klang.spiel("ting", o, -9., 1.4)
func _sitzt(_n: Ninja) -> void: pass      # das Geschoss hat getroffen
# Der eigene Pfeil kommt zurueck
func _zurueck(d: Vector3, _x: Dictionary) -> void:
	var o := global_position + Vector3(0, 1.25, 0); sp.funke(o, 2., Spiel.JADE); sp.klang.spiel("stich", o, 0., 1.1); sp.treffer_gezaehlt(1); sp.stopp = maxf(sp.stopp, .06); haltung -= 2.4; treffer(2.4, d, d.cross(Vector3.UP), Basis(Vector3.UP, Ninja.winkel(d)), 1.25, 1.1); if not lebt(): sp.tat("pfeil")
func _raeume() -> void:
	for x in geschosse: (x["m"] as Node).queue_free(); (x["s"] as Node).queue_free()
	for x in faelle: (x["f"] as Node).queue_free(); for m: Node in x["p"]: m.queue_free()
	geschosse.clear(); faelle.clear()
func _process(dt: float) -> void:
	offenT -= dt; super(dt); if zustand == TOT or todgeweiht: if not geschosse.is_empty() or not faelle.is_empty(): _raeume()
	if zustand == TOT: return
	_setze_waffen(); _fliege(dt)
