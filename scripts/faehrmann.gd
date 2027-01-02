class_name Faehrmann extends Glocke
# The Ferryman, der Meister am Ink Sea. Jeder zahlt einmal. Er hat keine Eile, denn das Meer arbeitet fuer ihn.
# 1 mit Hut: weite Schlaege mit dem Ruder, eine Welle, sein Boot. 2 der Hut ist fort, darunter haengt eine Laterne: die Flut kommt oefter. 3 das Wasser bleibt, und das Boot kommt zweimal
const ABLAUF_F := [
	[[["weit", .84], ["rueck", .62]], [["spalt", 1.]], [["woge", 1.25]], [["weit", .8], ["spalt", .82]], [["boot", 1.35]], [["feger", 1.1]]],
	[[["boot", 1.15], ["boot", .8]], [["woge", 1.05], ["weit", .7], ["rueck", .5]], [["flut", .85], ["spalt", .8]], [["kreisel", .9]], [["weit", .66], ["rueck", .5], ["spalt", .7]], [["spalt", .8], ["feger", .9]]],
	[[["woge", .9], ["boot", .9]], [["kreisel", .76], ["feger", .82]], [["boot", 1.], ["boot", .7], ["spalt", .6]], [["flut", .7], ["woge", .9]], [["weit", .6], ["rueck", .44], ["weit", .5], ["spalt", .62]]]]
const LATERNE := Vector3(1., .66, .2); const RAST := 15.; static var _lq: PlaneMesh
var boot := MeshInstance3D.new(); var spur_: MeshInstance3D; var da_ := 0.; var bA := Vector3.ZERO; var bD := Vector3.FORWARD; var bL := 16.; var hell := OmniLight3D.new()
func _ketten() -> Array: return ABLAUF_F[abschnitt]
func _weit(k: String) -> float: return 13. if k in ["woge", "boot"] else super(k)
func _gestalt() -> void:
	super(); rang = 17; wer = 43; titel = "THE FERRYMAN"; leben_ = [94., 102., 88.]; musik_ = "faehrmann"; ton_ = LATERNE; fest = ["woge", "boot", "flut", "kreisel"]; satz = Posen.glocke.duplicate(); satz["woge"] = Posen.glocke["laeuten"]; satz["boot"] = Posen.glocke["weit"]; lebenMax = _kraft(0); leben = lebenMax; griffweite = .46; dick = .6; spitze = 1.35; tempo_ = 4.2; fern = 4.4
	bau("samurai_faehrmann", "kopf_faehrmann", "ruder"); Modell.netz("samurai_faehrmann+kopf_faehrmann2", Modell.misch("samurai_faehrmann", "kopf_faehrmann2"), true); setze("saat", saat); setze("da", 1.); setze("akzent", Vector3(.95, .62, .2)); setze("glut", LATERNE); scale = Vector3.ONE * 1.42
	boot.mesh = Modell.netz("geisterboot", Modell.lade("geisterboot")); boot.material_override = material(); boot.top_level = true; boot.visible = false; add_child(boot); boot.set_instance_shader_parameter("glut", LATERNE); boot.set_instance_shader_parameter("akzent", Vector3(.1, .42, .62))
func gefaehrlich() -> bool: return schlagart in ["feger", "woge", "boot", "flut", "spalt"]
func _toent(o: Vector3, stark := 1.) -> void: sp.fontaene(Vector3(o.x, 0, o.z), .9 * stark); sp.klang.spiel("wumm", o, 1., .7); sp.klang.spiel("platsch", o, 2., .6); sp.ruettel = maxf(sp.ruettel, .5 * stark)
func auftritt() -> void: global_position = Vector3(0, 0, -11.5); yaw = PI; stelle(S_["steht"]); fx = PackedFloat32Array(); _beginne("auftritt"); von = Vector3(0, 0, -4.2); sp.ninja.unverwundbar = 4.4; sp.auftritt("ferry", self); da_ = 1.
func _szene(dt: float) -> Vector3:
	var n := sp.ninja; var o := global_position; o.y = 0.; var hin := o; n.unverwundbar = maxf(n.unverwundbar, .3)
	match szene:
		"auftritt":      # ein Licht auf dem Wasser, dann ein Boot, dann er
			var u := clampf(t / 2.1, 0., 1.); u = 1. - (1. - u) ** 2; hin = Vector3(.0, 0, lerpf(-11.5, -4.2, u)); direkt = true; luft = .34 if t < 2.3 else .34 + 1.1 * sin(clampf((t - 2.3) / .42, 0., 1.) * PI) - .34 * clampf((t - 2.3) / .42, 0., 1.); if t > 2.72: luft = 0.
			if t < 2.3:
				_fahre(o + Vector3(0, 0, .1), Vector3(0, 0, 1)); if fmod(t, .5) < dt: sp.klang.spiel("platsch", o, -12., .7)
			elif da_ > 0.:
				da_ = maxf(0., da_ - dt * 1.5); _fahre(Vector3(0, -.6 * (1. - da_), -4.6 - 1.4 * (1. - da_)), Vector3(0, 0, 1))
			zeigt = t > 1.9; if _bei(.2): sp.klang.spiel("glocke", o, -7., 1.1)
			if _bei(1.9): sp.anzeige.boss("THE FERRYMAN", "Everyone pays once."); sp.anzeige.einbl.zeige(44, false, true); sp.klang.spiel("glocke", o, 0., .7); sp.klang.ziel = 1.
			if _bei(2.72): _toent(o + Vector3(0, 0, .8)); sp.welt.rund(o, 1.6, 2)
			if t > 3.7: luft = 0.; direkt = false; da_ = 0.; boot.visible = false; _los(); sp.vor("ferry")
			var fr := n.global_position - von + Vector3(-.02, 0, .05); fr.y = 0.; if fr.length() < 4.2: n.global_position = sp.halte(n.global_position + fr.normalized() * minf(4.2 - fr.length(), dt * 9.), .4)
		"maske":      # der Hut fliegt fort. Da ist kein Gesicht, da haengt eine Laterne
			hin = von + ziel * 1.8 * (1. - exp(-t * 4.)); luft = 0.; if _bei(.1): _boot_weg()
			if _bei(.4): sp.blicke(Vector3(o.x, 0, o.z + .3), 2.2, -26., 10.)
			if _bei(1.2):
				var k := global_transform * D[KOPF].origin; if wer == 43: wer = 44; tausche("samurai_faehrmann", "kopf_faehrmann2", "ruder")
				sp.funke(k + Vector3(0, .3, 0), 4., LATERNE); sp.klang.spiel("bruch", k, 3., 1.1); sp.klang.spiel("zuend", k, 1., .8); _toent(o, 1.3); sp.stopp = .12; sp.umkehr = .08; sp.umkehrTon = Vector3(1., .8, .5); sp.anzeige.einbl.zeige(45, false, true); setze("glut", LATERNE * (1.3 if abschnitt < 2 else 1.9))
			if _bei(1.5): sp.meer.halten = abschnitt > 1; sp.meer.ruf(true); var d := (n.global_position - o).normalized(); sp.meer.welle(d, o, .7)
			if t > 1.4: yaw = lerp_angle(yaw, Ninja.winkel(n.global_position - o), 1. - exp(-dt * 6.))
			if t > 2.8: _los(); warte = .6
	altT = t; return (hin - o) / maxf(dt, .001)
# Boot unter ihm, Bug nach d
func _fahre(o: Vector3, d: Vector3) -> void:
	boot.visible = visible; var b := Basis(d, Vector3.UP, d.cross(Vector3.UP)); boot.global_transform = Transform3D(b.rotated(d, .05 * sin(sp.zeit * 2.3)).scaled(Vector3.ONE * 1.15), o + Vector3(0, -.2 + .05 * sin(sp.zeit * 1.9), 0))
func _boot_weg() -> void:
	if is_instance_valid(spur_): spur_.queue_free()
	spur_ = null; if boot.visible: sp.fontaene(boot.global_position * Vector3(1, 0, 1), 1.); boot.visible = false
func _los() -> void: super(); _boot_weg()
func brich() -> void: super(); _boot_weg(); direkt = false; luft = 0.
func stirb(ebene: Basis, hoehe: float, d: Vector3, wucht: float, wart: float) -> void: _ende(); super(ebene, hoehe, d, wucht, wart)
func vollstreckt(f: Dictionary) -> void: _ende(); super(f)
func _ende() -> void: _boot_weg(); sp.meer.leere(); sp.meer.halten = false
func _exit_tree() -> void: if is_instance_valid(spur_): spur_.queue_free()
func _lege_spur() -> void:
	if _lq == null: _lq = PlaneMesh.new(); _lq.size = Vector2(1, 1); _lq.material = Bilder.stoff("linie", 0)
	if is_instance_valid(spur_): spur_.queue_free()
	spur_ = MeshInstance3D.new(); spur_.mesh = _lq; spur_.top_level = true; spur_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(spur_); _richte_spur()
func _richte_spur() -> void:
	var w := atan2(-bD.z, bD.x); spur_.global_transform = Transform3D(Basis(Vector3.UP, w).scaled_local(Vector3(bL, 1., 2.3)), bA + bD * bL * .5 + Vector3(0, .1, 0))
func _ziele() -> void:
	bA = global_position; bA.y = 0.; var z := sp.ninja.global_position - bA; z.y = 0.; bD = z.normalized() if z.length() > .2 else Ninja.richt(yaw); bL = clampf(z.length() + 5.5, 7., 17.)
	for i in 30: if (bA + bD * bL).length() > Spiel.RAND - .6 and bL > 4.: bL -= .4
func _aus_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	match schlagart:
		"woge":
			dreh_ = 6. if t < ausT * .55 else 0.; if _bei(ausT * .3): var d := Ninja.richt(yaw); sp.meer.welle(d, global_position - d * .6, ausT * .7 + .06); sp.klang.spiel("einzug", global_position, 0., .6); sp.fontaene(global_position + d * .5, 1.)
			altT = t; if t > ausT: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; direkt = false
			return Vector3.ZERO
		"boot":
			direkt = true; dreh_ = 0.; if _bei(.02): _ziele(); _lege_spur(); sp.fontaene(bA, 1.2); sp.klang.spiel("glocke", bA, -6., 1.2)
			if t < ausT - .36 and t > .03: _ziele(); _richte_spur()
			yaw = lerp_angle(yaw, Ninja.winkel(bD), 1. - exp(-dt * 10.)); luft = .34 * smoothstep(.05, .4, t); _fahre(global_position * Vector3(1, 0, 1) + Vector3(0, -.9 * (1. - smoothstep(.05, .4, t)), 0), bD); if is_instance_valid(spur_): spur_.set_instance_shader_parameter("t", clampf(t / ausT, 0., 1.))
			altT = t; if t > ausT: zustand = SCHLAG; t = 0.; altT = -1.; start = p.duplicate(); start[Posen.DR] = 0.; getan = false; abgelenkt_ = false; von = global_position; von.y = 0.; sp.klang.spiel("welle", von, 1., 1.1); sp.klang.spiel("sprung", von, 0., .6)
			return Vector3.ZERO
	return super(dt, ab, r)
func _schlag_eigen(dt: float, ab: float, r: Vector3) -> Vector3:
	match schlagart:
		"woge":
			dreh_ = 0.; if _bei(.05): _toent(global_position + Ninja.richt(yaw) * 1.6, 1.2); if abschnitt > 1: sp.meer.welle(-Ninja.richt(yaw), Vector3.INF, 1.)
			altT = t; getan = t > .3
			if t > .62 and kettenI + 1 < kette.size(): kettenI += 1; _hole_aus()
			elif t > 1.05: _los()
			return Vector3.ZERO
		"boot":
			direkt = true; dreh_ = 0.; luft = .34; var o := global_position; o.y = 0.; var n := sp.ninja; var dauer := bL / 15.5; var u := clampf(t / dauer, 0., 1.); var soll := Vector3.ZERO
			if u < 1.:
				soll = (von + bD * bL * (u * u * .35 + u * .65) - o) / maxf(dt, .001); _fahre(o, bD); if fmod(t, .07) < dt: sp.blut.stoss(o + bD * 1.8 + Vector3(0, .3, 0), bD.cross(Vector3.UP) * (2. if randf() < .5 else -2.) + Vector3.UP, 1.3, false, .35)
				var z := (n.global_position - o) * Vector3(1, 0, 1); var pr := z.dot(bD)
				if not getan and pr > -1.6 and pr < 3. and (z - bD * pr).length() < 1.12:
					if n.zustand == Ninja.SPRUNG: getan = true; sp.knapp()
					elif n.unverwundbar <= 0. and n.zustand not in [Ninja.FINAL, Ninja.TOT]: getan = true; n.treffer(o - bD, 1); n.v = bD * 9.
				for g: Samurai in sp.gegner.duplicate(): if is_instance_valid(g) and g != self and g.lebt() and g.global_position.distance_to(o + bD) < 1.3: sp.meer.reisse(g, bD)
				sp.welt.rund(o + bD * 1.6, .9, 2)
			elif not getan or _bei(dauer): getan = true; sp.klang.spiel("wumm", o, 0., .8); sp.ruettel = maxf(sp.ruettel, .6)
			altT = t
			if u >= 1. and t > dauer + .16:
				if kettenI + 1 < kette.size():
					kettenI += 1; _boot_weg(); luft = 0.; direkt = false; _hole_aus()
				elif t > dauer + .5: luft = 0.; direkt = false; _los()
			return soll
	return super(dt, ab, r)
func _pose_eigen() -> PackedFloat32Array:
	if szene == "auftritt" and zustand == EIGEN: return S_["steht"] if t < 2.3 else Bewegung.misch(S_["steht"], S_["ruhe"], smoothstep(2.6, 3.2, t))
	if zustand == SCHLAG and schlagart == "boot": return Posen.ablauf(start, art["keys"], minf(t * .8, .3))
	return super()
func rest() -> float:
	var w: float = sp.meer.rest(); if w < .5: return w
	if eigen and schlagart == "boot": var z := global_position.distance_to(sp.ninja.global_position); return ausT - t + maxf(0., z - 2.6) / 13. if zustand == AUS else 9.
	if eigen and schlagart == "woge": return 9.
	return super()
func reicht(o: Vector3) -> bool: return true if eigen and schlagart in ["boot", "woge"] or sp.meer.rest() < .5 else super(o)
