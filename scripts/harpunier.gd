class_name Harpunier extends Krieger
# Harpunier: wirft eine Harpune am Seil. Trifft sie, zieht er dich heran. Parierst du sie, reisst das Seil ihn zu dir. Als meister steht er im Duell: The Helmsman mit dem Anker, und er ruft die Flut
const KETTEN_A := [[["wurf", .95]], [["stech", .74], ["stech", .48]], [["weit", .86]], [["wurf", .9], ["weit", .6]]]
const KETTEN_M := [[["wurf", .8], ["weit", .5]], [["weit", .74], ["weit", .54]], [["stech", .62], ["stech", .42], ["weit", .6]], [["stoss", 1.]], [["wurf", .74], ["stoss", .84]]]
const KETTEN_W := [[["wurf", .66], ["wurf", .6]], [["weit", .6], ["stech", .42], ["weit", .5]], [["stoss", .86], ["weit", .5]], [["wurf", .62], ["weit", .44], ["stoss", .8]]]
var meister := false; var seil_ := MeshInstance3D.new(); var leine := 0.; var spitzeO := Vector3.ZERO; var gezogen := 0
func _gestalt() -> void:
	typ = SPEER; super(); satz = Posen.speer.duplicate(); satz["wurf"] = (Posen.speer["stoss"] as Dictionary).duplicate(); wer = 42; titel = "THE HELMSMAN"; rang = 1 if meister else 0; punkte = 2 if meister else 1; punkteMax = punkte; fern = randf_range(4.6, 5.8); sicht = 11.; helm = meister; tempo_ = 4.6 if meister else 4.3; blockMax = 2
	lebenMax = (40. if meister else 9. + sp.lauf.st() * .95) * zf(); leben = lebenMax; bau("samurai_harpunier", "kopf_harpunier", "anker" if meister else "harpune"); scale = Vector3.ONE * (1.22 if meister else randf_range(1.02, 1.06)); griffweite = .42; spitze = 1.3
	setze("saat", saat); setze("da", 0.); setze("akzent", Vector3(.9, .5, .16) if meister else Vector3(.2, .46, .7)); setze("glut", Vector3(1., .5, .16) if meister else Vector3(.5, .9, 1.1))
	var b := BoxMesh.new(); b.size = Vector3(.028, 1., .028); b.material = sehnenstoff(); seil_.mesh = b; seil_.top_level = true; seil_.visible = false; seil_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(seil_)
func naehe() -> float: return 8.5 if kette[0][0] == "wurf" else super()
func gerade() -> bool: return schlagart == "wurf" or super()
func _waehle_kette() -> void:
	kettenI = 0; if probe != "": kette = [[probe, .85]]; return
	var K: Array = (KETTEN_W if wut else KETTEN_M) if meister else KETTEN_A; var ab := global_position.distance_to(sp.ninja.global_position)
	kette = (K.filter(func(k: Array) -> bool: return (k[0][0] == "wurf") == (ab > 3.4) or randf() < .25) + [K[0] if ab > 3.4 else K[1]]).pick_random().duplicate()
func _gegenschlag() -> void: kettenI = 0; kette = [["stiel", .46]]
func _hole_aus(schnell := 1.) -> void:
	super(schnell); if schlagart == "wurf": eigen = true; sp.klang.spiel("zieh", global_position, -6., .8)
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart != "wurf": return super(dt, ab, r)
	dreh_ = 0.; if t < ausT * .84: var z := sp.ninja.global_position + sp.ninja.v * (ab / 19.) * .5 - global_position; yaw = lerp_angle(yaw, Ninja.winkel(z), 1. - exp(-dt * 11.))
	if t > ausT:
		zustand = SCHLAG; t = 0.; start = p.duplicate(); start[Posen.DR] = 0.; getan = true; abgelenkt_ = false; var d := Ninja.richt(yaw); schiesse(global_position + Vector3(0, 1.15, 0) + d * .8, d, 19., "harpune"); leine = 1.; sp.klang.spiel("stich", global_position, 0., .8); sp.klang.spiel("hieb1", global_position, -3., .7)
	return Vector3.ZERO
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	if schlagart != "wurf": return super(dt, ab, r)
	dreh_ = 0.; if leine <= 0. and t > .35:
		if kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
		elif t > .6: _los()
	return Vector3.ZERO
func _pose_eigen() -> PackedFloat32Array: return Posen.ablauf(start, art["keys"], minf(t, .3)) if schlagart == "wurf" and zustand == SCHLAG else super()
func rest() -> float: return ausT - t + maxf(0., global_position.distance_to(sp.ninja.global_position) - 1.) / 19. if eigen and schlagart == "wurf" and zustand == AUS else super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart == "wurf" else super(o)
# Getroffen: das Seil strafft sich, und der Ninja steht vor ihm
func _sitzt(n: Ninja) -> void:
	gezogen += 1; var d := global_position - n.global_position; d.y = 0.; var l := d.length(); d = d.normalized(); n.v = d * clampf((l - 1.7) * 7.6, 0., 44.); sp.klang.spiel("sprung", n.global_position, 0., .7); sp.funke(n.global_position + Vector3(0, 1.1, 0), 2., Vector3(.5, .9, 1.1)); leine = .35
# Pariert: die Harpune bleibt, wo sie ist, und das Seil zieht in die andere Richtung
func _zurueck(d: Vector3, _x: Dictionary) -> void:
	leine = .35; var o := global_position + Vector3(0, 1.2, 0); sp.funke(o, 2.2, Spiel.JADE); sp.klang.spiel("sprung", o, 1., .8); sp.treffer_gezaehlt(1); haltung -= 3. if meister else 4.5; haltungT = 2.4; ruckeln(-d, 1.); if haltung <= 0.: brich(); v = -d * 9.; return
	zustand = PRALL; t = -.5; start = p.duplicate(); start[Posen.DR] = 0.; mische = 0.; eigen = false; direkt = false; marke = false; var l := global_position.distance_to(sp.ninja.global_position); v = -d * clampf((l - 1.5) * 5.2, 0., 24.)
func steht_auf(d: Vector3) -> void: super(d); if meister: sp.meer.ruf()
func _raeume() -> void: super(); leine = 0.; seil_.visible = false; schwert.visible = true
func _process(dt: float) -> void:
	super(dt); var fliegt := false
	for x in geschosse: if x["art"] == "harpune": fliegt = true; spitzeO = x["o"]
	if not fliegt and leine > 0.: leine = maxf(0., leine - dt * (1.8 if leine <= .36 else 2.6)); spitzeO = spitzeO.lerp(global_position + Vector3(0, 1.1, 0), 1. - exp(-dt * 7.))
	var da := leine > 0. and zustand != TOT and visible; seil_.visible = da; schwert.visible = not (da and not meister) and zustand != TOT or zustand == TOT
	if not da: return
	var a := global_transform * D[HANDR].origin; var q := spitzeO - a; if q.length() < .05: seil_.visible = false; return
	var y := q.normalized(); var s := y.cross(Vector3.UP); s = s.normalized() if s.length() > .01 else Vector3.RIGHT; seil_.global_transform = Transform3D(Basis(s, q, s.cross(y)), (a + spitzeO) * .5)
